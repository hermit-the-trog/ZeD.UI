-- ZeDUI/tools/qa/line_gap_sim.lua  (Dec 23 2026, Build): punch 351, "Look for divider lines that are drawn too close to buttons".
-- A pressed thing stands 6u clear of a line over or under it, and one function holds the number: ZeD.Atoms.ctlRowH.
--   lua ZeDUI/tools/qa/line_gap_sim.lua      (from the repo root; Lua 5.1)
-- (the game itself is measured by collections/gap_watch.lua: whole_run.py 0 --look look_gaps --gaps)
local DIR = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(what, ok, got) checks = checks + 1; if not ok then failed = failed + 1; print("FAIL " .. what .. (got ~= nil and ("  (" .. tostring(got) .. ")") or "")) end end
local function read(f) local h = io.open(DIR .. f, "rb"); if not h then return "" end; local t = h:read("*a"):gsub("\r\n", "\n"); h:close(); return t end
local function cut(src, head) local a = src:find(head, 1, true); if not a then return nil end; local b = src:find("\nend\n", a, true); return src:sub(a, b + 4) end
local ATOMS, MOL = read("Atoms.lua"), read("Molecules.lua")

-- 1. the function and the parts that read it, at both text sizes and the usual UI scales
ZeD = { Atoms = { FLAG_CHIP_H = 22 }, Molecules = {} }
local rowSrc, bandSrc = cut(ATOMS, "function ZeD.Atoms.ctlRowH("), cut(MOL, "function ZeD.Molecules.bandH(")
check("Atoms.ctlRowH is there", rowSrc ~= nil)
check("Molecules.bandH is there", bandSrc ~= nil)
assert(loadstring(rowSrc or ""))(); assert(loadstring(bandSrc or ""))()
for _, scale in ipairs({ 1, 1.25, 1.5, 1.75, 2 }) do
    for size, b in pairs({ small = { 26, 1 }, large = { 30, 1.15 } }) do
        local k = scale * b[2]
        ZeD.T = { px = function(n) return math.floor(n * k + 0.5) end, buttonH = math.floor(b[1] * scale + 0.5) }
        local T, line = ZeD.T, math.max(1, math.floor(scale + 0.5))
        for name, h in pairs({ button = T.buttonH, ["small button"] = T.buttonH - T.px(4), chip = T.px(22), ["tick box"] = T.px(13) }) do
            local row = ZeD.Atoms.ctlRowH(h)
            local top = math.floor((row - h) / 2)
            local under = row - top - h - line
            check("a " .. name .. " in its row, " .. size .. " at " .. scale .. ": 6u clear over it", top - line >= 5.4 * scale, (top - line) / scale)
            check("a " .. name .. " in its row, " .. size .. " at " .. scale .. ": 6u clear under it", under >= 5.4 * scale, under / scale)
        end
        check("the foot band is a push button's row, " .. size .. " at " .. scale, ZeD.Molecules.bandH() == ZeD.Atoms.ctlRowH(T.buttonH))
    end
end

-- 2. the shared strips ask it
local strip = cut(MOL, "function ZeD.Molecules.drawCardFlagStrip(") or ""
check("the item card's marks strip asks ctlRowH (the director's example)", strip:find("local h = A.ctlRowH(chipH)", 1, true) ~= nil)
check("the alternatives strip asks ctlRowH", (cut(MOL, "function ZeD.Molecules.drawAltBackStrip(") or ""):find("A.ctlRowH(keySz)", 1, true) ~= nil)
-- (what the second reading found, Dec 23 2026)
do
    local n = 0
    for k in (cut(MOL, "function ZeD.Molecules.drawAltBackStrip(") or ""):gmatch("x %+ T%.px%((%d+)%)") do if k == "7" then n = n + 1 end end
    check("its Back key stands 6 clear of the pane's line, drawn and pressed", n == 2, n)
    -- the frame gives every window the shared least size on each draw, so a window's own goes after it
    local con = cut(read("ZeD_DebugConsole.lua"), "function W:prerender()") or ""
    local fr, mn = con:find("ZeD_Window.prerender(self)", 1, true), con:find("self.minimumWidth, self.minimumHeight = px(U.MIN_W), px(U.MIN_H)", 1, true)
    check("the Lua console's least size is set after the frame's", fr and mn and mn > fr)
    -- the tabs' Find field: one x, the text box's own, as in every other Find field
    local tf = read("TabFind.lua")
    local rn = cut(tf, "function ZeD_TabFindField:render()") or ""
    check("the tabs' Find field draws no x of its own", rn:find("_clearR = r", 1, true) ~= nil and rn:find("drawText(", 1, true) == nil and rn:find("drawRect", 1, true) == nil)
    check("and leaves the text box's x on", tf:find("setClearButton", 1, true) == nil)
    -- the item card in the shortest window: a care band with no room is left out
    local ic = read("ItemCardOrganism.lua")
    local a1, b1 = ic:find("if self:getHeight() - self._headH < M.bandH() then maintVerbs = {} end", 1, true), ic:find("local verbStripResvH = (#maintVerbs > 0) and M.bandH() or 0", 1, true)
    check("the item card's care band never covers its marks or Cancel", a1 and b1 and a1 < b1)
end
check("the band's buttons stand in the middle of it", (cut(MOL, "function ZeD.Molecules.drawBand(") or ""):find("local by = y + math.floor((H - bh) / 2)", 1, true) ~= nil)

-- 2b. (353, B12) Lite's Off and On, a circle with its word each: Off stood on the circle of On
do
    local LITE = false
    local size = cut(ATOMS, "function ZeD.Atoms.radioSize(")
    check("Atoms.radioSize is there", size ~= nil)
    assert(loadstring((ATOMS:match("\nlocal RADIO_N[^\n]*\n") or "") .. (size or "")))()
    ZeD.Settings = { lite = function() return LITE end }
    ZeD.btnCase = function(t) return t end
    for _, p in ipairs({ { "PlainFace.lua", "local function isLite() return", "local function segW()", "segW" }, { "StationAppliance.lua", "local function liteOn() return", "local function pSegW()", "pSegW" } }) do
        local src = read(p[1])
        local a = src:find(p[2], 1, true)
        local half = a and cut(src, p[3])
        check(p[1] .. ": its Lite test stands over the width that asks it", a and half and a < src:find(p[3], 1, true))
        local w = assert(loadstring((a and src:sub(a, src:find("\n", a, true)) or "") .. (half or "") .. "return " .. p[4]))()
        for _, k in ipairs({ 0.75, 1, 1.5, 2 }) do
            for lang, off in pairs({ English = 3, long = 7 }) do
                ZeD.T = { px = function(n) return math.floor(n * k + 0.5) end, fontF3 = "f3", hair = math.max(1, math.floor(k + 0.5)) }
                ZeD.tr = function(key) return string.rep("m", key == "UI_Off" and off or 2) end
                ZeD.TM = { MeasureStringX = function(_, _, s) return math.floor(#s * 8 * k + 0.5) end }
                LITE = false; local plain = w()
                LITE = true
                local T, sw = ZeD.T, w()
                local over = sw + T.px(2) - (ZeD.Atoms.radioSize() + T.px(4) + ZeD.TM:MeasureStringX(nil, ZeD.tr("UI_Off")))
                check(p[1] .. ", Lite, " .. lang .. " words at " .. k .. ": Off ends 8 or more before the circle of On", over >= T.px(8), over / k)
                check(p[1] .. ", " .. lang .. " words at " .. k .. ": never narrower than the push buttons", sw >= plain)
            end
        end
    end
end

-- 3. no file counts its own room round a push button: the sums the item found, anywhere in the mod's drawing code
local BAD = {
    { "%f[%w_]by%s*=%s*[%w_%.]+%s*%+%s*[T%.]*px%(5%)", "a band's control placed 5u down" },
    { "bandY%s*%+%s*[T%.]*px%(5%)", "a band's control placed 5u down" },
    { "T%.buttonH%s*%+%s*2%s*%*%s*T%.px%([1-6]%)", "a row round a push button with less than the gap" },
    { "T%.buttonH%s*%+%s*T%.px%([2-9]%)%s*%)", "a row round a push button with less than the gap" },
}
-- (not a line's row: the width kept for the pop-out key, and the rows of other mods' buttons, 4u apart with no line near)
local FINE = { "px_%.iconW", "rows %* %(T%.buttonH" }
local list = io.popen((package.config:sub(1, 1) == "\\") and ('dir /b /s "' .. DIR:gsub("/", "\\") .. '*.lua"') or ('find "' .. DIR .. '" -name "*.lua"'))
local n = 0
for path in list:lines() do
    local rel = path:gsub("\\", "/"):match("client/ZeD/(.+)$")
    if rel then
        n = n + 1
        local ln = 0
        for line in (read(rel) .. "\n"):gmatch("(.-)\n") do
            ln = ln + 1
            local fine = line:match("^%s*%-%-")
            for _, f in ipairs(FINE) do if line:find(f) then fine = true end end
            if not fine then
                for _, b in ipairs(BAD) do if line:find(b[1]) then check(rel .. ":" .. ln .. " " .. b[2], false, line:match("^%s*(.-)%s*$"):sub(1, 110)) end end
            end
        end
    end
end
list:close()
check("every file of the mod read", n > 150, n)

print("line_gap_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
