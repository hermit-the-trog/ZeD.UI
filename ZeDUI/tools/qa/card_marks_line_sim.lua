-- The item card's marks and the lines round them (punch 351, redone Dec 24 2026 on the director's pick: "Line above only").
-- The line between the name and the marks is out, the strip's own line under them stays, the marks stand 6u clear of it
-- and up into the name's row, and the card is as tall as it was. The real strip runs at every scale, both widths.
--   lua51 ZeDUI/tools/qa/card_marks_line_sim.lua
local ROOT = (debug.getinfo(1, "S").source:sub(2):gsub("\\", "/"):match("^(.*)/ZeDUI/tools/qa/") or ".") .. "/42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p) local f = assert(io.open(ROOT .. p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end
local MOL, ORG = read("Molecules.lua"), read("ItemCardOrganism.lua")
local function cut(s, a, b) local i = assert(s:find(a, 1, true), a); local _, j = s:find(b, i, true); return s:sub(i, assert(j, b)) end

local src = cut(MOL, "local _partFocus = {}", "\nend\n") .. cut(MOL, "local FLAG_CHIPS = {", "\n    return h\nend\n")
local chips, lines
local function at(s)
    local px = function(n) return math.floor(n * s + 0.5) end
    ZeD = { T = { px = px, line = function(n) return math.max(1, px(n)) end, borderW = 1, fontF1 = 1, fontF1H = px(10), textDim = { r = 1, g = 1, b = 1 } },
        TM = { MeasureStringX = function(_, _, t) return px(6) * #t end }, tr = function(k) return k end, Molecules = {},
        Atoms = { FLAG_CHIP_H = 22, flagChipW = function() return px(22) end, mouseIn = function() return false end,
            drawDividerH = function(_, x, y, w) lines[#lines + 1] = y end,
            drawFlagChip = function(_, x, y) chips[#chips + 1] = { y, y + px(22) }; return px(22) end } }
    assert(loadstring("local NO_OPTS = {}\n" .. src))()
    return px
end
local bad = { clear = 0, tall = 0, lift = 0, up = 0, lines = 0 }
for s100 = 50, 400 do
    local s = s100 / 100
    local px = at(s)
    for _, compact in ipairs({ true, false }) do
        chips, lines = {}, {}
        local h = ZeD.Molecules.drawCardFlagStrip({ drawText = function() end }, 0, 0, px(400), {}, compact, {}, nil)
        if h ~= px(compact and 24 or 28) then bad.tall = bad.tall + 1 end
        if #lines ~= 1 then bad.lines = bad.lines + 1 end
        for _, c in ipairs(chips) do
            if lines[1] - c[2] ~= px(6) then bad.clear = bad.clear + 1 end
            if math.max(0, -c[1]) ~= ZeD.Molecules.cardFlagLift(compact) then bad.lift = bad.lift + 1 end
            -- the name's row leaves at least 8u under the name: the marks take 5 or 6 of them on a narrow card
            if -c[1] > px(7) then bad.up = bad.up + 1 end
        end
    end
end
check("the marks stand 6u clear of the line under them, at every scale", bad.clear == 0, bad.clear)
check("the strip is as tall as it was", bad.tall == 0, bad.tall)
check("it draws one line, the one the body scrolls under", bad.lines == 0, bad.lines)
check("cardFlagLift says how far they stand up into the name's row", bad.lift == 0, bad.lift)
check("  ... no more than the room under the name", bad.up == 0, bad.up)

-- the name's row: its own line is drawn only where no marks follow, and its press ends over the marks
local row = cut(ORG, "local hasMarks =", "\n    -- 2) Flag strip")
check("the name's line is drawn only without marks (Lite)", row:find("if hasMarks then\n            pressH = rowH - M.cardFlagLift(compact) - T.px(3)\n        else\n            local nsep = T.border\n            self:drawRect(0, cy + rowH", 1, true) ~= nil)
check("the wash, the controller's mark and the press end over the marks", select(2, row:gsub("cy, w, pressH", "")) == 3
    and row:find("h = hasMarks and pressH or rowH", 1, true) ~= nil)
check("the marks follow the same switch", ORG:find("if hasMarks then fsH = M.drawCardFlagStrip(self, 0, cy, w", 1, true) ~= nil)

print(string.format("card_marks_line_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
