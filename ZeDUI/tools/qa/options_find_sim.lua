-- ZeDUI/tools/qa/options_find_sim.lua  (Dec 11 2026, 1.2: Options Search's asks in ZeD's Options > Find)
-- The real ZeD_MainMenuOptionGroups.lua runs on Lua 5.1 against a few stub pages. It checks:
--   WORDS     several words each must match, in any order; a word that is nowhere finds nothing
--   ACCENTS   accents and case are ignored both ways (Lumi\232re found by lumiere, cafe by caf\233); an accented
--             letter is made from its code as the game's strings carry it (one character a letter)
--   NAMES     a page's, a section's or a mod's name finds all its options
--   COUNTS    how many each page found, by page number (the page list draws them); 0 for a page with none
--   EMPTY     only spaces: no rows, no counts
--   OWN       ZeD's own options are still found on ZeD setup only (the rule G.findRows keeps)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/options_find_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]options_find_sim%.lua$", "")
local ZDIR = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

-- the stubs the file needs to load
require = function() end
getText = function(k) return k end
getTextOrNull = function(k) return nil end
local MM = {}
ZeD = { MainMenu = MM, tr = function(k) return k end, btnCase = function(s) return s end }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local f, err = loadfile(ZDIR .. "ZeD_MainMenuOptionGroups.lua")
if not f then print("options_find_sim: " .. tostring(err)); os.exit(1) end
f()
local G = MM.optionGroups

local E = string.char(232)   -- e grave, as the game's strings carry it (one character)
local EA = string.char(233)  -- e acute
local OU = string.char(214)  -- O umlaut, a capital

local pages = {
    { title = "ZeD setup", setup = true },
    { title = "Display" },
    { title = "Better Lighting", sub = true },
    { title = "Audio" },
}
local rowsOf = {
    ["ZeD setup"] = { { kind = "header", text = "Look" }, { kind = "combo", label = "Accent color", zedOwn = true },
                      { kind = "combo", label = "Font size", zedOwn = false } },
    ["Display"] = { { kind = "header", text = "Lighting" }, { kind = "combo", label = "Lighting quality", help = "How many lights and shadows" },
                    { kind = "combo", label = "Sun shadows", help = "Shadows cast by the sun" },
                    { kind = "header", text = "Screen" }, { kind = "combo", label = "Resolution", help = "How sharp the picture is" },
                    { kind = "note", label = "shadow light note" } },
    ["Better Lighting"] = { { kind = "combo", label = "Light radius" }, { kind = "combo", label = "Soft shadows" },
                            { kind = "combo", label = "Lumi" .. E .. "re du soir" }, { kind = "combo", label = "Caf" .. EA .. " lamp" } },
    ["Audio"] = { { kind = "combo", label = "Music volume", help = OU .. "l lamp hum" } },
}
local function rowsFor(p) return rowsOf[p.title] end
local function hay(r) return tostring(r.label or "") .. " " .. tostring(r.help or "") end

local function labels(rows)
    local t = {}
    for _, r in ipairs(rows) do t[#t + 1] = (r.kind == "header" and "#" or "") .. tostring(r.label or r.text) end
    return table.concat(t, ",")
end

check("findRows is there", type(G.findRows) == "function")

-- WORDS
local rows, counts = G.findRows(pages, rowsFor, "shadow light", hay)
check("WORDS: two words, both must match", labels(rows) == "#Display,Lighting quality,Sun shadows,#Better Lighting,Soft shadows", labels(rows))
local rows2 = G.findRows(pages, rowsFor, "light shadow", hay)
check("WORDS: in any order", labels(rows2) == labels(rows), labels(rows2))
check("WORDS: a word found nowhere finds nothing", #G.findRows(pages, rowsFor, "shadow zebra", hay) == 0)
check("WORDS: a note row is never a hit", not labels(rows):find("note", 1, true))

-- ACCENTS
local r3 = G.findRows(pages, rowsFor, "lumiere", hay)
check("ACCENTS: lumiere finds Lumi" .. E .. "re", labels(r3) == "#Better Lighting,Lumi" .. E .. "re du soir", labels(r3))
local r4 = G.findRows(pages, rowsFor, "caf" .. string.char(201), hay)   -- (E acute, a capital)
check("ACCENTS: an accented capital in Find finds the plain word", labels(r4) == "#Better Lighting,Caf" .. EA .. " lamp", labels(r4))
local r5 = G.findRows(pages, rowsFor, "ol lamp", hay)
check("ACCENTS: a capital O umlaut in the help is found as o", labels(r5) == "#Audio,Music volume", labels(r5))
check("ACCENTS: fold leaves plain words alone", G.fold("Sun Shadows") == "sun shadows")
check("ACCENTS: fold takes the accents off", G.fold("Lumi" .. E .. "re " .. OU) == "lumiere o", G.fold("Lumi" .. E .. "re " .. OU))

-- NAMES
local r6, c6 = G.findRows(pages, rowsFor, "better lighting", hay)
check("NAMES: a mod's name finds all its options", labels(r6) == "#Better Lighting,Light radius,Soft shadows,Lumi" .. E .. "re du soir,Caf" .. EA .. " lamp", labels(r6))
local r7 = G.findRows(pages, rowsFor, "screen", hay)
check("NAMES: a section's name finds its options", labels(r7) == "#Display,Resolution", labels(r7))
local r8 = G.findRows(pages, rowsFor, "display sun", hay)
check("NAMES: a page's name with a word narrows to its rows", labels(r8) == "#Display,Sun shadows", labels(r8))

-- COUNTS
check("COUNTS: a count per page", counts and counts[1] == 0 and counts[2] == 2 and counts[3] == 1 and counts[4] == 0,
      counts and (tostring(counts[1]) .. "/" .. tostring(counts[2]) .. "/" .. tostring(counts[3]) .. "/" .. tostring(counts[4])))

-- EMPTY
local r9, c9 = G.findRows(pages, rowsFor, "   ", hay)
check("EMPTY: only spaces finds nothing", #r9 == 0 and c9 and c9[2] == nil)

-- OWN
local r10 = G.findRows(pages, rowsFor, "accent", hay)
check("OWN: ZeD's own option on ZeD setup", labels(r10) == "#ZeD setup,Accent color", labels(r10))
local r11 = G.findRows(pages, rowsFor, "font", hay)
check("OWN: a copy of the game's setting is not found on ZeD setup", #r11 == 0, labels(r11))

print("options_find_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
