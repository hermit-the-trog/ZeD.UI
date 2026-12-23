-- ZeDUI/tools/qa/fx_offmods.lua  (Dec 22 2026, QA): N18 pressed in the running game. A mod that is off has lines in
-- Lua/ModOptions.ini; the game puts them back as one line at every save, and ZeD saves at each change to a setting of its own.
--   the save half   three made-up settings of a mod that is off, two saves of ZeD's, each still on a line of its own
--   the other half  the same three run together, as 1.1.7 left them: the file that loads first takes them apart
-- Reads and writes the file the game reads and writes (a run's own test folder); it is put back line for line at the end.
-- 1.1.7 and earlier fail it. zedqa_prelude.lua and rt_kit.lua first.
if not RT then error("fx_offmods: rt_kit.lua first") end
local Q = RT.make("fx_offmods")
Q.maxMs = 60000
local MO = PZAPI.ModOptions
local MINE = { "tickbox|zqaOff|one|true", "slider|zqaOff|two|37", "textentry|zqaOff|three|two words" }
local S = {}
local function read()
    local out, l = {}, GameFile.MOD_OPTIONS:lines()
    for i = 0, l:size() - 1 do out[#out + 1] = l:get(i) end
    return out
end
local function write(lines)
    local w = GameFile.MOD_OPTIONS:writer()
    w:write(table.concat(lines, "\r\n") .. "\r\n")
    w:close()
end
-- how many of the three stand on a line of their own, and the lines that hold any of them
local function own(lines)
    local n, holds = 0, 0
    for _, l in ipairs(lines) do
        for _, m in ipairs(MINE) do if l == m then n = n + 1 end end
        if string.find(l, "|zqaOff|", 1, true) then holds = holds + 1 end
    end
    return n, holds
end
local function without(lines)
    local out = {}
    for _, l in ipairs(lines) do if not string.find(l, "|zqaOff|", 1, true) then out[#out + 1] = l end end
    return out
end

Q.step(5, function()
    S.was, S.others = read(), MO.OtherOptions
    local with = without(S.was)
    S.n = #with
    for _, m in ipairs(MINE) do with[#with + 1] = m end
    write(with)
    -- (what the game's own load does with a line of a mod that is off, without touching any other mod's values)
    MO.OtherOptions = without(MO.OtherOptions or {})
    for _, m in ipairs(MINE) do MO.OtherOptions[#MO.OtherOptions + 1] = m end
    ZeD.Settings.save()
    S.a = read()
    ZeD.Settings.save()
    S.b = read()
end)
Q.step(5, function()
    local n, h = own(S.a)
    Q.check(n == 3 and h == 3, "N18: after ZeD saves a setting, a mod that is off keeps its three settings on lines of their own", n .. " alone, on " .. h .. " lines, " .. #S.a .. " lines in all")
    n, h = own(S.b)
    Q.check(n == 3 and h == 3 and #S.b == #S.a, "N18: and after a second save, with no line more", n .. " alone, on " .. h .. " lines, " .. #S.b .. " lines in all")
end)
Q.step(5, function()
    local with = without(S.b)
    with[#with + 1] = table.concat(MINE)
    write(with)
    local n, h = own(read())
    if not Q.check(n == 0 and h == 1, "set-up: the three run together in one line", n .. " alone, on " .. h .. " lines") then return end
    local save, there = MO.save, MO._zedLines
    MO._zedLines = nil
    local ok, err = pcall(reloadLuaFile, getMyDocumentFolder() .. "/mods/ZeD-UI/42/media/lua/client/ZeD/ZeD_OptionLines.lua")
    MO.save, MO._zedLines = save, there
    n, h = own(read())
    Q.check(ok and there and n == 3 and h == 3, "N18: a file where they had run together is taken apart as ZeD loads", n .. " alone, on " .. h .. " lines, " .. tostring(err))
end)
Q.mark()
Q.step(5, function()
    if not S.was then return end
    MO.OtherOptions = S.others
    write(S.was)
    local now, same = read(), true
    for i = 1, math.max(#now, #S.was) do if now[i] ~= S.was[i] then same = false end end
    Q.check(same, "put back: the file as it was", #now .. " lines")
end)
Q.start()
