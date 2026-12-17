-- ZeDUI/tools/qa/mod_storage_sim.lua (Dec 12 2026, punch 314): ZeD.Compat's file helpers with no game running.
-- 42.23 logs a notice for each getFileReader / getFileWriter a mod calls; ZeD's files go through
-- ZeD.Compat.fileReader / fileWriter, which use getModStorage():reader / writer / appender where the game has it and
-- the old calls on 42.22 or when the storage refuses a name. Checks: each game's path, the storage kept once found,
-- a missing file reads nil (no fallback to the old call), a refused name falls back, and no ZeD file outside the
-- three Lua Console 93 carries (and the dev-only QA bridge, the mod reset that reaches other mods' files and the
-- console's own helper) calls the old functions any more.
-- Run from the repo root:  lua.exe ZeDUI/tools/qa/mod_storage_sim.lua

local pass, fail = 0, 0
local function ok(c, m) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. m) end end
local ROOT = string.gsub(arg and arg[0] or "", "mod_storage_sim%.lua$", "") .. "../../../"

local calls = {}
local function note(s) calls[#calls + 1] = s end
local function last() return calls[#calls] end

-- the old calls, as the game's (getFileReader(name, create), getFileWriter(name, create, append))
local DISK = { ["old.txt"] = { "one" } }
function getFileReader(name, create)
    note("old reader " .. name .. " " .. tostring(create))
    if not DISK[name] then return nil end
    local i = 0
    return { readLine = function() i = i + 1; return DISK[name][i] end, close = function() end }
end
function getFileWriter(name, create, append)
    note("old writer " .. name .. " " .. tostring(create) .. " " .. tostring(append))
    return { write = function() end, close = function() end }
end

local function loadCompat()
    ZeD = {}
    dofile(ROOT .. "42/media/lua/shared/ZeD/GameCompat.lua")
    return ZeD.Compat
end

-- 42.22: no getModStorage, the old calls
getModStorage = nil
local C = loadCompat()
calls = {}
local r = C.fileReader("old.txt")
ok(r and r:readLine() == "one" and last() == "old reader old.txt false", "42.22: the old reader (" .. tostring(last()) .. ")")
ok(C.fileReader("none.txt") == nil, "42.22: no file, nil")
C.fileWriter("w.txt")
ok(last() == "old writer w.txt true false", "42.22: the old writer, emptied first (" .. tostring(last()) .. ")")
C.fileWriter("w.txt", true)
ok(last() == "old writer w.txt true true", "42.22: append goes through as append")

-- 42.23: the storage
local made = 0
local refuse = {}
local function storage()
    made = made + 1
    local ms = {}
    function ms:reader(name)
        if refuse[name] then error("Invalid storage file name: " .. name) end
        note("ms reader " .. name)
        if name == "here.txt" then return { readLine = function() return nil end, close = function() end } end
        return nil
    end
    function ms:writer(name)
        if refuse[name] then error("Invalid storage file name: " .. name) end
        note("ms writer " .. name); return { write = function() end, close = function() end }
    end
    function ms:appender(name) note("ms appender " .. name); return { write = function() end, close = function() end } end
    return ms
end
getModStorage = function() return storage() end
C = loadCompat()
calls = {}
ok(C.fileReader("here.txt") ~= nil and last() == "ms reader here.txt", "42.23: the storage's reader")
calls = {}
ok(C.fileReader("gone.txt") == nil and #calls == 1, "42.23: a file not there reads nil, with no old call after")
C.fileWriter("w.txt")
ok(last() == "ms writer w.txt", "42.23: the storage's writer")
C.fileWriter("w.txt", true)
ok(last() == "ms appender w.txt", "42.23: append goes to the appender")
ok(made == 1, "42.23: the storage is asked for once and kept (" .. made .. ")")
refuse["bad/../x.txt"] = true
C.fileReader("bad/../x.txt")
ok(last() == "old reader bad/../x.txt false", "42.23: a name the storage refuses falls back to the old reader")
C.fileWriter("bad/../x.txt")
ok(last() == "old writer bad/../x.txt true false", "42.23: and to the old writer")

-- 42.23 with no calling mod found (getModStorage errors): the old calls, and the storage asked again next time
local tries = 0
getModStorage = function() tries = tries + 1; error("No calling mod found in stack") end
C = loadCompat()
ok(tries == 1, "the storage is asked for as the file loads (Dec 17: on the Mods screen the stack was read as the game's)")
C.fileReader("old.txt")
ok(last() == "old reader old.txt false", "no storage to be had: the old reader")
C.fileReader("old.txt")
ok(tries == 3, "a storage not found is asked for again", tries)

-- the source: no ZeD file but the listed ones calls the old functions
local LEFT = { ["QABridge.lua"] = true, ["ZeD_ModReset.lua"] = true, ["ZeD_ConsoleLog.lua"] = true, ["GameCompat.lua"] = true,
               ["Atoms.lua"] = true, ["SafeMode.lua"] = true, ["ZeD_Messages.lua"] = true }
local list = io.popen('git -C "' .. ROOT .. '" ls-files "42/media/lua/*.lua"')
local seen, bad = 0, {}
for path in list:lines() do
    local name = path:match("([^/]+)$")
    local f = io.open(ROOT .. path, "r")
    if f then
        local src = f:read("*a"); f:close()
        seen = seen + 1
        for line in src:gmatch("[^\n]+") do
            if not line:match("^%s*%-%-") and (line:find("getFileReader(", 1, true) or line:find("getFileWriter(", 1, true))
               and not line:find("getModFileReader(", 1, true) and not LEFT[name] then
                bad[#bad + 1] = path .. ": " .. line
            end
        end
    end
end
list:close()
ok(seen > 100, "the mod's Lua files read (" .. seen .. ")")
ok(#bad == 0, "no old file call outside the listed files:\n  " .. table.concat(bad, "\n  "))
-- the three files Lua Console 93 carries fall back to the old calls when ZeD.Compat is not there
for _, fn in ipairs({ "SafeMode.lua", "ZeD_Messages.lua" }) do
    local f = io.open(ROOT .. "42/media/lua/client/ZeD/" .. fn, "r"); local src = f:read("*a"); f:close()
    ok(src:find("local function compatReader", 1, true) and src:find("if C and C.fileReader then", 1, true), fn .. ": its guarded helpers")
end

print(string.format("mod_storage_sim: %d checks, %d failed", pass + fail, fail))
os.exit(fail == 0 and 0 or 1)
