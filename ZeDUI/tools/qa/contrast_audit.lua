-- ZeDUI/tools/qa/contrast_audit.lua  (Nov 20 2026, QA): a static check, no game. Every base theme x accent x
-- status set through ZeD.buildColors (Tokens.lua), then the contrast of every text color on every surface it is
-- drawn on, composited as the game draws it (text alpha over the surface, the surface over a mid-gray world where
-- it is see-through). Prints one line per pair under its floor and a summary.
-- Run (LuaJIT or Lua 5.1, from the repo root):
--   lua ZeDUI/tools/qa/contrast_audit.lua [100 to 60: every theme at that See-through]
-- Floors: body and secondary text 4.5 : 1, dim and grayed text 3.0 : 1, an accent used as words 3.0 : 1 (large or
-- bold), words on an accent or status fill 4.5 : 1.
UIFont = setmetatable({}, { __index = function(_, k) return k end })
dofile("42/media/lua/shared/ZeD/Tokens.lua")

local function lin(v) return (v <= 0.03928) and (v / 12.92) or (((v + 0.055) / 1.055) ^ 2.4) end
local function lum(c) return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b) end
local function over(top, under, a)
    a = a or top.a or 1
    return { r = top.r * a + under.r * (1 - a), g = top.g * a + under.g * (1 - a), b = top.b * a + under.b * (1 - a), a = 1 }
end
local function ratio(fg, bg)
    local a, b = lum(fg), lum(bg)
    if a < b then a, b = b, a end
    return (a + 0.05) / (b + 0.05)
end
-- the world behind a see-through surface: the worst case of a dark night street and a bright noon lawn
local WORLDS = { { r = 0.05, g = 0.05, b = 0.06, a = 1 }, { r = 0.55, g = 0.60, b = 0.45, a = 1 } }

local bases = { "dark", "light", "hicon" }
local accents = {}
for k in pairs(ZeD.AccentColors) do accents[#accents + 1] = k end
table.sort(accents)
local statuses = { "standard", "cb" }
local SURFS = { "base", "surf1", "surf2", "surf3", "surf4" }
local TEXTS = {
    { "text", 4.5 }, { "textHead", 4.5 }, { "textSec", 4.5 }, { "textDim", 3.0 },
    { "accentText", 4.5 }, { "positiveText", 4.5 }, { "dangerText", 4.5 }, { "warningText", 4.5 }, { "infoText", 4.5 },
    -- (the raw status and accent colors: dots, tags and lamps, never words; 3 : 1 as a graphic)
    { "accent", 3.0 }, { "positive", 3.0 }, { "danger", 3.0 }, { "warning", 3.0 }, { "info", 3.0 },
    { "markBlue", 3.0 }, { "markRed", 3.0 }, { "markGold", 3.0 },
}
local bad, n = {}, 0
local function note(key, line) if not bad[key] then bad[key] = line end end

-- (Dec 22 2026: every theme has See-through. Each is read at the step it starts on, or all at the one given)
local step = tonumber(arg and arg[1])
for _, b in ipairs(bases) do
    for _, a in ipairs(accents) do
        for _, s in ipairs(statuses) do
            local T = {}
            local ok, err = pcall(ZeD.buildColors, T, b, a, s, step and step / 100 or ZeD.surfacePicks[b])
            if not ok then print("ERR buildColors " .. b .. " " .. a .. " " .. s .. ": " .. tostring(err)); break end
            for _, sn in ipairs(SURFS) do
                local surf = T[sn]
                if surf then
                    for _, w in ipairs(WORLDS) do
                        local bg = over(surf, w, surf.a or 1)
                        for _, tx in ipairs(TEXTS) do
                            local c = T[tx[1]]
                            if type(c) == "table" and c.r then
                                n = n + 1
                                local r = ratio(over(c, bg, c.a or 1), bg)
                                if r < tx[2] then
                                    note(table.concat({ b, a, s, tx[1], sn }, "|"),
                                        string.format("%-6s %-7s %-8s %-12s on %-5s %.2f : 1 (floor %.1f)", b, a, s, tx[1], sn, r, tx[2]))
                                end
                                -- grayed text: the same color at the theme's disabled alpha
                                if tx[1] == "text" and T.disabledAlpha then
                                    local rd = ratio(over(c, bg, (c.a or 1) * T.disabledAlpha), bg)
                                    if rd < 3.0 then
                                        note(table.concat({ b, a, s, "disabled", sn }, "|"),
                                            string.format("%-6s %-7s %-8s %-12s on %-5s %.2f : 1 (floor 3.0)", b, a, s, "text grayed", sn, rd))
                                    end
                                end
                            end
                        end
                        -- a selected row: the accent at selectionA over the surface, body text on it
                        if T.accent and T.selectionA and T.text then
                            local sel = over(T.accent, bg, T.selectionA)
                            local r = ratio(over(T.text, sel, T.text.a or 1), sel)
                            if r < 4.5 then
                                note(table.concat({ b, a, s, "sel", sn }, "|"),
                                    string.format("%-6s %-7s %-8s %-12s on %-5s %.2f : 1 (floor 4.5)", b, a, s, "text/selected", sn, r))
                            end
                        end
                        -- a colored folder row (ZeD_MMMods.FOLDER_TINT_A 0.18): every accent's wash under body text
                        for _, fa in ipairs(accents) do
                            local set = ZeD.AccentColors[fa]
                            local tone = set[(b == "light") and "light" or "dark"] or set.dark
                            if tone and tone.accent and T.text then
                                local wash = over(tone.accent, bg, 0.18)
                                local r = ratio(over(T.text, wash, T.text.a or 1), wash)
                                if r < 4.5 then
                                    note(table.concat({ b, "folder", fa, sn }, "|"),
                                        string.format("%-6s folder %-7s wash, text on %-5s %.2f : 1 (floor 4.5)", b, fa, sn, r))
                                end
                            end
                        end
                    end
                end
            end
            -- words on the accent fill (a primary button, a lit tab)
            if T.accent and T.textOnAccent then
                local r = ratio(T.textOnAccent, T.accent)
                if r < 4.5 then
                    note(table.concat({ b, a, s, "onAccent" }, "|"),
                        string.format("%-6s %-7s %-8s textOnAccent on accent %.2f : 1 (floor 4.5)", b, a, s, r))
                end
            end
        end
    end
end
-- (Hermit, Dec 2 2026: "The error cards should be dark colors only if there's going to be white text") the error
-- cards behind the notice and the count badges on the notice, the dash's note and the belt's chat: every fill they
-- can take (each error source's color, the game's, ZeD's red, the gray, the accent), the words ZeD.textOn picks on it,
-- in every theme. Floor 4.5 : 1, and a dark fill (one where near-white reads better) must carry the near-white words.
ZeD.tr = function(k) return k end
dofile("42/media/lua/client/ZeD/ZeD_ErrorColors.lua")
local EC = ZeD.ErrorColors
for _, b in ipairs(bases) do
    for _, a in ipairs(accents) do
        for _, s in ipairs(statuses) do
            local T = {}
            if pcall(ZeD.buildColors, T, b, a, s, ZeD.surfacePicks[b]) then
                local fills = { { "game", EC.GAME }, { "danger", T.danger }, { "textDim", T.textDim }, { "accent", T.accent } }
                for i, c in ipairs(EC.PALETTE) do fills[#fills + 1] = { "mod" .. i, c } end
                for _, f in ipairs(fills) do
                    local fill = { r = f[2].r, g = f[2].g, b = f[2].b, a = 1 }
                    local ink = ZeD.textOn(fill)
                    n = n + 1
                    local r = ratio(ink, fill)
                    local light = { r = 1, g = 1, b = 1 }
                    local dark = { r = 0, g = 0, b = 0 }
                    local isDark = ratio(light, fill) > ratio(dark, fill)
                    if r < 4.5 or (isDark and lum(ink) < 0.5) or ((not isDark) and lum(ink) > 0.5) then
                        note(table.concat({ b, a, s, "errcard", f[1] }, "|"),
                            string.format("%-6s %-7s %-8s error card %-8s words %.2f : 1 (%s fill, %s words)", b, a, s, f[1], r,
                                isDark and "dark" or "light", lum(ink) < 0.5 and "dark" or "light"))
                    end
                end
            end
        end
    end
end
-- and the cards and badges draw their words that way, not in the theme's background color
for _, file in ipairs({ "ZeD_ErrorBox", "ZeD_MessagesWindow", "ZeD_Belt" }) do
    local fh = assert(io.open("42/media/lua/client/ZeD/" .. file .. ".lua", "rb"))
    local src = fh:read("*a"); fh:close()
    n = n + 1
    if string.find(src, "ink = T.base", 1, true) or string.find(src, "ik = T.base", 1, true) then
        note("src|" .. file, file .. ".lua: a badge or card still writes in T.base")
    end
end

local lines = {}
for _, l in pairs(bad) do lines[#lines + 1] = l end
table.sort(lines)
for _, l in ipairs(lines) do print(l) end
print(string.format("contrast_audit: %d pairs checked, %d under their floor", n, #lines))
