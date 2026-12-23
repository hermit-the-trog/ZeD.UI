-- ZeDUI/tools/qa/option_lines_sim.lua  (Dec 22 2026, QA): ModOptions.ini keeps the settings of mods that are off.
-- The game's own PZAPI/ModOptions.lua (from the installed game) with ZeD_OptionLines.lua over it; the file is a string.
-- Run from the repo's root:  lua ZeDUI/tools/qa/option_lines_sim.lua [the game's media/lua folder] ["today" = without ZeD's file]
local GAME = arg and arg[1] and arg[1] ~= "" and arg[1] or "E:/Project Zomboid/steamapps/common/ProjectZomboid/media/lua"
local TODAY = arg and arg[2] == "today"
local HERE = "42/media/lua/client/ZeD/ZeD_OptionLines.lua"
do local f = io.open(HERE, "rb"); if f then f:close() else TODAY = true end end   -- (no such file yet: the game as it is)
local SET = "42/media/lua/client/ZeD/Settings.lua"
function require() end
local passes, fails = 0, 0
local function check(what, ok, d) if ok then passes = passes + 1 else fails = fails + 1 end; print((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or "")) end
-- the game's file object: lines() has no line breaks (BufferedReader.readLine), writer() empties the file
local FILE = ""
local function linesOf(s) local t = {}; for l in (s:gsub("\r\n", "\n")):gmatch("([^\n]*)\n") do t[#t + 1] = l end; local rest = s:match("([^\n]+)$"); if rest then t[#t + 1] = rest end; return t end
local writes = 0
GameFile = { MOD_OPTIONS = {
    lines = function() local t = linesOf(FILE); return { size = function() return #t end, get = function(_, i) return t[i + 1] end, _t = t } end,
    writer = function() FILE = ""; writes = writes + 1; return { write = function(_, s) FILE = FILE .. s end, writeln = function(_, s) FILE = FILE .. s .. "\r\n" end, close = function() end } end } }
function iter(l) local i = -1; return function() i = i + 1; if i < l:size() then return i, l:get(i) end end end
luautils = { split = function(s, sep) local t = {}; for p in (s .. sep):gmatch("(.-)" .. sep) do t[#t + 1] = p end; return t end }
Events = setmetatable({}, { __index = function() return { Add = function() end } end })
local function start(mods)     -- a start of the game with these mods on: { id = { {type, id, value}, ... } }
    PZAPI = {}
    local ok, err = pcall(dofile, GAME .. "/client/PZAPI/ModOptions.lua")
    if not (PZAPI.ModOptions and PZAPI.ModOptions.save) then print("SKIP the game's ModOptions.lua did not load: " .. tostring(err)); os.exit(2) end
    if not TODAY then dofile(HERE) end
    early = {}      -- (what Settings.lua reads out of the file as it loads, with its own pattern)
    for _, l in ipairs(linesOf(FILE)) do local o, id, v = l:match("|([%w_]+)|([%w_]+)|(%d*)"); if o then early[o .. "." .. id] = tonumber(v) or false end end
    local MO = PZAPI.ModOptions
    for id, opts in pairs(mods) do
        local o = { modOptionsID = id, data = {}, dict = {} }
        for _, x in ipairs(opts) do
            local op = { type = x[1], id = x[2], value = x[3], selected = x[3], key = x[3], getValue = function(s) return (s.type == "combobox") and s.selected or s.value end }
            o.data[#o.data + 1] = op; o.dict[x[2]] = op
        end
        MO.Data[#MO.Data + 1] = o; MO.Dict[id] = o
    end
    MO:load()
    return MO
end
local function val(MO, m, o) local x = MO.Dict[m].dict[o]; if x.type == "combobox" then return x.selected end; if x.type == "keybind" then return x.key end; return x.value end
local function own(n) local c = 0; for _, l in ipairs(linesOf(FILE)) do if select(2, l:gsub("|", "")) == 3 then c = c + 1 end end; return c == n, c .. " of " .. n .. " lines of their own" end
local Z = { { "combobox", "theme", 1 }, { "combobox", "hudFade", 1 } }
local A = { { "tickbox", "clutch", true }, { "combobox", "gear", 1 }, { "slider", "zoom", 1 }, { "textentry", "name", "x" }, { "keybind", "lamp", 1 } }

-- a mod's settings, saved while it was on
local MO = start({ ZeD_UI = Z, ModA = A })
MO.Dict.ModA.dict.clutch.value = false; MO.Dict.ModA.dict.gear.selected = 3; MO.Dict.ModA.dict.zoom.value = 0.5; MO.Dict.ModA.dict.name.value = "my rig"; MO.Dict.ModA.dict.lamp.key = 46
MO:save(); check("both mods on: every setting has a line", own(7))
-- the mod is off now, and ZeD saves a change of its own, three times over three starts
for i = 1, 3 do
    MO = start({ ZeD_UI = { { "combobox", "theme", 1 }, { "combobox", "hudFade", 1 } } })
    MO.Dict.ZeD_UI.dict.theme.selected = i; MO:save()
    check("mod A off, save " .. i .. ": its settings keep lines of their own", own(7))
end
MO:save(); check("saved twice in one start: the same", own(7))
-- the mod is on again
MO = start({ ZeD_UI = { { "combobox", "theme", 1 }, { "combobox", "hudFade", 1 } }, ModA = { { "tickbox", "clutch", true }, { "combobox", "gear", 1 }, { "slider", "zoom", 1 }, { "textentry", "name", "x" }, { "keybind", "lamp", 1 } } })
check("mod A on again: its settings are as they were left", val(MO, "ModA", "clutch") == false and val(MO, "ModA", "gear") == 3 and val(MO, "ModA", "zoom") == 0.5 and val(MO, "ModA", "name") == "my rig" and val(MO, "ModA", "lamp") == 46,
    tostring(val(MO, "ModA", "clutch")) .. " " .. tostring(val(MO, "ModA", "gear")) .. " " .. tostring(val(MO, "ModA", "zoom")) .. " " .. tostring(val(MO, "ModA", "name")) .. " " .. tostring(val(MO, "ModA", "lamp")))
check("and ZeD's own", val(MO, "ZeD_UI", "theme") == 3)

-- a file where they had already run together (the shape found on this PC): two mods that are off, and two of ZeD's own from a newer version
local JOINED = "combobox|RDO|gearMode|1tickbox|RDO|clutch|falsekeybind|RDO|shiftUp2|46multipletickbox|RDO|explain|true true false keybind|RDO|beltKey2|39colorpicker|RDO|ink|0.5 0.5 0.5 1.0combobox|ZeD_UI|restock|2combobox|ZeD_UI|theme|9"
FILE = "combobox|ZeD_UI|theme|4\r\n" .. JOINED .. "\r\ncombobox|ZeD_UI|hudFade|2\r\n"
MO = start({ ZeD_UI = { { "combobox", "theme", 1 }, { "combobox", "hudFade", 1 }, { "combobox", "restock", 1 } }, RDO = { { "combobox", "gearMode", 2 }, { "tickbox", "clutch", true }, { "keybind", "shiftUp2", 1 }, { "keybind", "beltKey2", 1 } } })
check("run together before: each setting is back", val(MO, "RDO", "gearMode") == 1 and val(MO, "RDO", "clutch") == false and val(MO, "RDO", "shiftUp2") == 46 and val(MO, "RDO", "beltKey2") == 39,
    tostring(val(MO, "RDO", "gearMode")) .. " " .. tostring(val(MO, "RDO", "clutch")) .. " " .. tostring(val(MO, "RDO", "shiftUp2")) .. " " .. tostring(val(MO, "RDO", "beltKey2")))
check("a newer version's own setting too", val(MO, "ZeD_UI", "restock") == 2, val(MO, "ZeD_UI", "restock"))
check("Settings.lua finds it too as it loads (an add-on takes its first value from there)", early["ZeD_UI.restock"] == 2, early["ZeD_UI.restock"])
check("a setting with a line of its own keeps that one, not the older one in the joined line", val(MO, "ZeD_UI", "theme") == 4, val(MO, "ZeD_UI", "theme"))
MO:save(); check("saved after: every setting has a line", own(9))

-- what must not change
writes = 0; FILE = "combobox|ZeD_UI|theme|4\r\ntextentry|ModB|note|a slider|and more\r\ntextentry|ModB|t|\r\n"
MO = start({ ZeD_UI = { { "combobox", "theme", 1 } } })
check("nothing had run together: the file is not written at the start", writes == 0, writes)
MO:save(); check("a typed text with a kind's word in it is left alone", FILE:find("textentry|ModB|note|a slider|and more\r\n", 1, true) ~= nil and FILE:find("textentry|ModB|t|\r\n", 1, true) ~= nil, (FILE:gsub("\r\n", " / ")))
FILE = ""; MO = start({ ZeD_UI = { { "combobox", "theme", 1 } } }); MO:save(); check("no file yet: the first save is right", FILE == "combobox|ZeD_UI|theme|1\r\n", (FILE:gsub("\r\n", " / ")))
-- a game that writes the breaks itself (a later version): no empty lines pile up
FILE = "combobox|ZeD_UI|theme|4\r\n\r\ntickbox|ModA|clutch|false\r\n\r\n"
for _ = 1, 3 do MO = start({ ZeD_UI = { { "combobox", "theme", 1 } } }); MO:save() end
check("empty lines do not pile up", FILE == "combobox|ZeD_UI|theme|4\r\ntickbox|ModA|clutch|false\r\n", (FILE:gsub("\r\n", " / ")))
-- Settings.lua asks for the file before it reads ModOptions.ini itself
local sf = io.open(SET, "rb"); local st = sf and sf:read("*a") or ""; if sf then sf:close() end
local r1, r2 = st:find('require "ZeD/ZeD_OptionLines"', 1, true), st:find('fileReader("ModOptions.ini")', 1, true)
check("Settings.lua asks for ZeD_OptionLines before it reads the file", r1 ~= nil and r2 ~= nil and r1 < r2, tostring(r1) .. " " .. tostring(r2))
print(string.format("option_lines_sim: %d checks, %d failed", passes + fails, fails)); os.exit(fails == 0 and 0 or 1)
