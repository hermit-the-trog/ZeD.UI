-- ZeDUI/tools/qa/debug_locals_sim.lua (Dec 22 2026, Build). With -debug the game's Lua compiler keeps the line of every
-- local in a table 200 long, one place for each local a function ever declares, closed blocks and loops included
-- (LexState.new_localvar, FuncState.actvarline). The 201st stops the file: ArrayIndexOutOfBoundsException, "Index 200 out
-- of bounds for length 200", and ZeD goes on without it. Without -debug nothing happens, and stock Lua says nothing
-- either (its limit is 200 at one time). Settings.lua went over on Dec 22 and only the run with -debug showed it.
-- This counts them from the compiled file, the same count, and fails at more than 200; the list says who is close.
--   lua51 ZeDUI/tools/qa/debug_locals_sim.lua            from the repo root
local LIMIT, NEAR = 200, 180
local function counts(path)
    local fn, err = loadfile(path)
    if not fn then return nil, err end
    local d, at = string.dump(fn), 1
    local function byte() local b = d:byte(at); at = at + 1; return b end
    at = 5
    byte(); byte(); byte()
    local szInt, szSize, szIns, szNum = byte(), byte(), byte(), byte()
    byte()
    local function num(n) local v, m = 0, 1; for _ = 1, n do v = v + byte() * m; m = m * 256 end return v end
    local function int() return num(szInt) end
    local function str() local n = num(szSize); local s = d:sub(at, at + n - 2); at = at + n; return s end
    local out = {}
    local function proto()
        str(); local line = int(); int(); at = at + 4
        local ins = int(); at = at + ins * szIns
        for _ = 1, int() do
            local t = byte()
            if t == 1 then byte() elseif t == 3 then at = at + szNum elseif t == 4 then str() end
        end
        for _ = 1, int() do proto() end
        local lines = int(); at = at + lines * szInt
        local n = int()
        for _ = 1, n do str(); int(); int() end
        for _ = 1, int() do str() end
        out[#out + 1] = { line = line, n = n }
    end
    proto()
    return out
end
local files, fails, near, funcs = {}, 0, {}, 0
local win = package.config:sub(1, 1) == "\\"
local p = io.popen(win and 'dir /s /b "42\\media\\lua\\*.lua"' or 'find 42/media/lua -name "*.lua"')
for l in p:lines() do files[#files + 1] = (l:gsub("[\r\n]", "")) end
p:close()
for _, f in ipairs(files) do
    local c, err = counts(f)
    local short = f:gsub("\\", "/"):gsub("^.*/42/media/lua/", "")
    if not c then fails = fails + 1; print("FAIL " .. short .. " does not load: " .. tostring(err)) else
        for _, x in ipairs(c) do
            funcs = funcs + 1
            local where = short .. (x.line == 0 and " (the file itself)" or (":" .. x.line))
            if x.n > LIMIT then fails = fails + 1; print("FAIL " .. where .. " declares " .. x.n .. " locals; with -debug the game takes " .. LIMIT)
            elseif x.n >= NEAR then near[#near + 1] = where .. " " .. x.n end
        end
    end
end
table.sort(near)
for _, n in ipairs(near) do print("near " .. n) end
print("debug_locals_sim: " .. #files .. " files, " .. funcs .. " checks, " .. fails .. " failed")
print("RESULT: " .. ((fails > 0 or #files == 0) and "FAIL" or "PASS"))
os.exit((fails > 0 or #files == 0) and 1 or 0)
