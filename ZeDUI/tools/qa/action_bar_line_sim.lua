-- ZeDUI/tools/qa/action_bar_line_sim.lua  (Nov 28 2026, Build; Hermit's call on Loadouts' restock pin)
-- The add-on point ZeD.ActionBar.addLine: an add-on's job step in the thought bubble over the head. The real pieces
-- of ZeD_ActionBar.lua (the line's registry, lineText, lineFor and verboseText) run on stubs. It checks:
--   REG    the same id again replaces the earlier one in its place; a non-function is refused
--   FOR    the first provider with words wins; nil and empty answers are skipped; an error is logged once and left out
--   TEXT   capitals, one space, cut at LINE_MAX with three dots
--   WORDS  a running action keeps its name and count, the job's line takes the item's place (and the walk's "then");
--          a job alone shows its head over its line
--   WIRE   the layer asks for the line every frame, forces the Detailed bubble while one is up, and a job alone has
--          no bar
-- Run from the repo root:  lua51 ZeDUI/tools/qa/action_bar_line_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]action_bar_line_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local f = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_ActionBar.lua", "rb"); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local la = src:find("AB._lineReg = AB._lineReg or {}", 1, true)
local lb = src:find("-- the plain box, no thought bubble", 1, true)
local va = src:find("function AB.verboseText(st)", 1, true)
local vb = va and src:find("\nend\n", va, true)
check("the pieces are found", la and lb and va and vb)
if not (la and lb and va and vb) then print("action_bar_line_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end

local logged = {}
ZeD = { upper = string.upper, logOnce = function(k, m) logged[#logged + 1] = k end,
        tr = function(k, a) if k == "UI_ZeD_ActionBar_Then" then return "THEN " .. tostring(a) end; return k end }
local AB = { _ends = {} }
local fn = assert(loadstring("local AB = ...\n" .. src:sub(la, lb - 1) .. src:sub(va, vb + 4)))
fn(AB)

-- REG
AB.addLine("a", function() return nil end)
AB.addLine("b", function() return { head = "B" } end)
AB.addLine("a", function() return { head = "A2" } end)
check("REG: the same id replaces the earlier one", #AB._lineReg == 2 and AB._lineReg[1].id == "a")
local r = AB.lineFor(0)
check("REG: ... in its place (first)", r and r.head == "A2", r and r.head)
AB.addLine("c", "not a function")
check("REG: a non-function is refused", #AB._lineReg == 2)

-- FOR
AB._lineReg = {}
AB.addLine("err", function() error("boom") end)
AB.addLine("empty", function() return { head = "", line = "" } end)
AB.addLine("none", function() return nil end)
AB.addLine("job", function(pn) return { head = "Restock", line = "Bandage x2", pn = pn } end)
local j, id = AB.lineFor(3)
check("FOR: the first with words wins, past an error, an empty and a nil", j and id == "job" and j.pn == 3, id)
check("FOR: the error is logged by its id", #logged >= 1 and logged[1]:find("err", 1, true) ~= nil)
AB._lineReg = {}
check("FOR: nothing registered, nil", AB.lineFor(0) == nil)

-- TEXT
check("TEXT: capitals and one space", AB.lineText("  Walking  to 2 of 3,   0:40 left ") == "WALKING TO 2 OF 3, 0:40 LEFT", AB.lineText("  Walking  to 2 of 3,   0:40 left "))
local long = AB.lineText(string.rep("abcde ", 12))
check("TEXT: cut at LINE_MAX with three dots", #long <= AB.LINE_MAX and long:sub(-3) == "...", long)
check("TEXT: nil is empty", AB.lineText(nil) == "")

-- WORDS
local L1, R1, L2 = AB.verboseText({ phase = "work", label = "TAKING", item = "BANDAGE", qi = 0, qn = 2, jobLine = "BANDAGE X2 FROM THE CABINET" })
check("WORDS: a running action keeps its name and count", L1 == "TAKING" and R1 == "1/2", L1 .. " " .. R1)
check("WORDS: the job's line takes the item's place", L2 == "BANDAGE X2 FROM THE CABINET", L2)
L1, R1, L2 = AB.verboseText({ phase = "walk", label = "WALKING", next = "TAKING", qi = 0, qn = 1, jobLine = "WALKING TO 2 OF 3" })
check("WORDS: walking, the job's line in place of the then", L2 == "WALKING TO 2 OF 3", L2)
L1, R1, L2 = AB.verboseText({ phase = "work", label = "TAKING", item = "BANDAGE", qi = 0, qn = 1 })
check("WORDS: no job, the item as before", L2 == "BANDAGE", L2)
L1, R1, L2 = AB.verboseText({ phase = "job", label = "RESTOCK", item = "TAKES FROM EACH CONTAINER", noend = true, qi = 0, qn = 1, el = 0 })
check("WORDS: a job alone, its head over its line, no count", L1 == "RESTOCK" and R1 == "" and L2 == "TAKES FROM EACH CONTAINER", L1 .. "|" .. R1 .. "|" .. L2)

-- WIRE (the layer's own code)
check("WIRE: the layer asks for the line", src:find("AB.lineFor(pn)", 1, true) ~= nil)
-- END (Hermit, Nov 28 2026: "The check says done. It doesn't need to say done, done.")
AB._ends[0] = { ms = 1, st = {} }; AB._ends[1] = { ms = 1, st = {} }
AB.clearEnd(0)
check("END: clearEnd drops that player's DONE bubble", AB._ends[0] == nil and AB._ends[1] ~= nil)
AB.clearEnd(nil)
check("END: clearEnd with no player does nothing", AB._ends[1] ~= nil)
local pa = src:find("local job = (#AB._lineReg > 0) and AB.lineFor(pn) or nil", 1, true)
local pb = src:find("local ok, st = pcall(AB.state, chr, pn)", 1, true)
check("END: the layer asks for the line before it picks the end to draw (a clear lands the same frame)", pa and pb and pa < pb)
check("END: the add-on API lists clearEnd", io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_AddonAPI.lua", "rb"):read("*a"):find("ZeD.ActionBar.clearEnd", 1, true) ~= nil)
check("WIRE: the Detailed bubble while a line is up", src:find('(mode == "simple" and not job) and "simple" or "thought"', 1, true) ~= nil)
check("WIRE: a job alone has no bar", src:find('if iconed or st.phase == "job" then return end', 1, true) ~= nil)
check("WIRE: the line is cleared when the job goes", src:find("st.jobLine = nil", 1, true) ~= nil)
local api = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_AddonAPI.lua", "rb"):read("*a")
check("WIRE: the add-on API lists the point", api:find("ZeD.ActionBar.addLine", 1, true) ~= nil)

print("action_bar_line_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
