-- ZeD-UI/42/media/lua/client/ZeD/ZeD_OptionLines.lua
-- ============================================================================
-- MODOPTIONS.INI KEEPS THE SETTINGS OF MODS THAT ARE OFF.
--
-- The game keeps every mod's settings in one file, Zomboid/Lua/ModOptions.ini,
-- a line for each. A mod that is off now has lines too, and the game puts them
-- back as it saves. On 42.23 it puts them back without a line break, so they
-- run together into one line, and the next time that mod is on its settings are
-- gone. The game saves when Options is applied; ZeD saves at every change to a
-- setting of its own, so ZeD makes it happen far more often (QA, Dec 22 2026:
-- found in the file on this PC).
--
-- Two small things:
--   as this file loads   a file where they already ran together is taken apart,
--                        so settings lost this way come back (Settings.lua asks
--                        for this file first: it reads the same file, and so
--                        does the game, later)
--   as the game saves    each of those lines gets its line break first
-- A game that writes the line breaks itself is left as it is: no line gets two.
-- ============================================================================

require "PZAPI/ModOptions"

local MO = PZAPI and PZAPI.ModOptions
if not (MO and MO.save) or MO._zedLines then return end
MO._zedLines = true

-- ---- save: a line break for each line of a mod that is off -----------------
local save = MO.save
function MO.save(self, ...)
    local t = {}
    for _, line in ipairs(MO.OtherOptions or {}) do
        line = tostring(line):gsub("[\r\n]+$", "")
        if line ~= "" then t[#t + 1] = line .. "\r\n" end
    end
    MO.OtherOptions = t
    return save(self, ...)
end

-- ---- lines that ran together, taken apart ----------------------------------
-- a line is <kind>|<mod>|<setting>|<value>; the kinds the game writes:
local KINDS = { "textentry|", "tickbox|", "slider|", "multipletickbox|", "combobox|", "colorpicker|", "keybind|" }

-- the first kind at or after i: where it starts and where it ends (multipletickbox starts before the tickbox in it)
local function nextKind(line, i)
    local a, b
    for _, k in ipairs(KINDS) do
        local x, y = line:find(k, i, true)
        if x and (not a or x < a) then a, b = x, y end
    end
    return a, b
end

-- the <kind>|<mod>|<setting>| a line starts with, or nil
local function keyOf(line)
    local at = 0
    for _ = 1, 3 do
        at = line:find("|", at + 1, true)
        if not at then return nil end
    end
    return line:sub(1, at)
end

-- a line's settings, one each, or nil when it is one setting (or not a setting's line)
local function apart(line)
    local out = {}
    local a, b = nextKind(line, 1)
    if a ~= 1 then return nil end
    while a do
        local a2, b2 = nextKind(line, b + 1)
        local one = line:sub(a, (a2 or #line + 1) - 1)
        if not keyOf(one) then return nil end      -- (a kind's word inside a typed text: left alone)
        out[#out + 1] = one
        a, b = a2, b2
    end
    return #out > 1 and out or nil
end

-- the lines the file should have: the same ones, with those that ran together taken apart. A setting that has a line
-- of its own keeps that one. nil when nothing had run together. (The second answer: how many settings were taken apart.)
local function mended(lines)
    local out, own, n = {}, {}, 0
    for _, line in ipairs(lines) do
        local pieces = apart(line)
        if pieces then n = n + #pieces
        else local k = keyOf(line); if k then own[k] = true end end
    end
    if n == 0 then return nil end
    for _, line in ipairs(lines) do
        local pieces = apart(line)
        if not pieces then out[#out + 1] = line end
        for _, one in ipairs(pieces or {}) do
            local k = keyOf(one)
            if not own[k] then own[k] = true; out[#out + 1] = one end
        end
    end
    return out, n
end

-- (GameFile came with 42.23: an older game has nothing to mend it with)
local ok, err = pcall(function()
    local f = GameFile and GameFile.MOD_OPTIONS
    if not f then return end
    local list, lines = f:lines(), {}
    for i = 0, list:size() - 1 do lines[#lines + 1] = list:get(i) end
    local new, n = mended(lines)
    if not new then return end
    local text = table.concat(new, "\r\n") .. "\r\n"
    local w = f:writer()
    w:write(text)
    w:close()
    print("[ZeD] ModOptions.ini: " .. n .. " settings that had run together are on lines of their own again")
end)
if not ok then print("[ZeD] ModOptions.ini lines: " .. tostring(err)) end
