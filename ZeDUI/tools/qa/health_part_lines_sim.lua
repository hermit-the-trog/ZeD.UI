-- ZeDUI/tools/qa/health_part_lines_sim.lua  (Dec 14 2026, 1.2): the lines other mods write under a body part on the
-- game's Health page, on ZeD's Health tab, with no game running. Runs the real ZeD_HealthPartLines.lua (and the tab's
-- own extraLines, cut from HealthTab.lua) against the game's drawing in short and a few made-up mods (no mod's code).
--   * no mod's function, or a mod ZeD supports itself: no lines and the function is not run
--   * a mod's lines: the game's own, the part's name and the cheat's numbers left out; the color and what it means
--   * nothing is drawn; the patient and the doctor's level are the character's
--   * at most 8 a part; an error: no lines, after five the mod is left alone; safe mode: none
--   * the tab shows the same words from two support files once
-- Run from the repo root:  lua51 ZeDUI/tools/qa/health_part_lines_sim.lua
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local LOG = {}
print = function(s) LOG[#LOG + 1] = tostring(s) end
function require() end
local WORDS = { IGUI_health_Bandaged = "Bandaged", IGUI_health_Splinted = "Splinted", IGUI_health_Severe = "Severe", IGUI_health_Cut = "Laceration" }
function getText(k) return WORDS[k] or k end
UIFont, Perks = { Small = 1 }, { Doctor = "Doctor" }
BodyPartType = { getDisplayName = function(t) return "Left " .. t end }
local OWNER, SAFE, EX, RUNS, DRAWN = nil, false, {}, 0, 0
ZeD = { Safe = { on = function() return SAFE end }, HealthTab = { addExtras = function(id, d) EX[id] = d end },
    StepAside = { SUPPORTED = { Own = true }, mods = function() return {} end, ownerOfFn = function() return OWNER end } }
ISHealthPanel = { cheat = false, getWhat = function() return "the class" end }
local pen = function() DRAWN = DRAWN + 1 end
ISHealthBodyPartListBox = { drawText = pen, drawRect = pen, drawProgressBar = pen, drawTexture = pen }
local char = { getPerkLevel = function(_, p) return p == "Doctor" and 7 or 0 end, getUsername = function() return "jon" end }
local function part(t) return { getType = function() return t.name or "Hand" end, t = t } end
-- the game's function, in short
local function game(self, y, item)
    RUNS = RUNS + 1
    local bp = item.item.bodyPart
    if item.itemindex == self.selected then self:drawRect(0, y, self:getWidth(), item.height) end
    self:drawText(BodyPartType.getDisplayName(bp:getType()) .. (ISHealthPanel.cheat and "(health=100)" or ""), 0, y, 1, 1, 1, 1, UIFont.Small)
    if self.parent.actions[1] then self:drawProgressBar() end
    if bp.t.cut then self:drawText("- " .. getText("IGUI_health_Cut") .. " (" .. getText("IGUI_health_Severe") .. ")", 15, y, 0.89, 0.28, 0.28, 1) end
    if bp.t.splint then
        self:drawText("- " .. getText("IGUI_health_Splinted") .. "  (" .. getText("IGUI_health_Severe") .. ")", 15, y, 0.28, 0.89, 0.28, 1)
        self:drawText("     - splint Factor 3", 15, y, 1, 0, 0, 1)
    end
    if bp.t.band then self:drawText("- " .. getText("IGUI_health_Bandaged"), 15, y, 0.28, 0.89, 0.28, 1) end
    return y + 5
end
local function load_(owner, fn)
    OWNER, ISHealthBodyPartListBox.doDrawItem, RUNS = owner, fn, 0
    ZeD.HealthPartLines = nil
    dofile("42/media/lua/client/ZeD/ZeD_HealthPartLines.lua")
    return function(t) return EX.HealthPartLines.partLines(char, part(t or {})) end
end
local function text(ls) local t = {}; for _, l in ipairs(ls or {}) do t[#t + 1] = l.text .. "/" .. l.severity end; return table.concat(t, "|") end

local ask = load_(nil, game)
ok(ask({ cut = true }) == nil and RUNS == 0, "the game's own function: not run")
ask = load_({ id = "Own", name = "Own" }, game)
ok(ask({ cut = true }) == nil and RUNS == 0, "a mod with a support file of its own: not run")
ask = load_({ id = "Copy", name = "Copy" }, game)
ok(ask({ cut = true, splint = true, band = true }) == nil and RUNS == 1, "only the game's words: nothing")

local function mod(self, y, item)
    y = game(self, y, item)
    local bp = item.item.bodyPart
    if bp.t.splint then
        self:drawText("- Not healed yet (" .. self.parent.doctorLevel .. ")", 15, y, 0.89, 0.28, 0.28, 1)
        self:drawText("- Healed", 15, y, 0.28, 0.89, 0.28, 1)
        self:drawTextRight("Sepsis 12%", 15, y, 0.95, 0.7, 0.2, 1)
        self:drawTexture("x")
    end
    if bp.t.who then self:drawText("- " .. self.parent.character:getUsername() .. self.parent:getPatient():getUsername() .. self.parent:getWhat(), 0, 0, 1, 1, 1, 1) end
    if bp.t.many then for i = 1, 20 do self:drawText("- n" .. i, 0, 0, 1, 1, 1, 1) end end
    return y
end
ask = load_({ id = "Bones", name = "Bones" }, mod)
ok(ask({ cut = true, band = true }) == nil, "a part the mod has nothing on: nothing")
local r = ask({ splint = true, cut = true })
ok(text(r) == "Not healed yet (7)/danger|Healed/positive|Sepsis 12%/warning", "its lines, without the game's: " .. text(r))
ok(r and r[1].color.r == 0.89 and r[2].color.g == 0.89 and r[1].color.a == 1, "their colors")
ok(text(ask({ who = true })) == "jonjonthe class/warning", "the patient is the character; the panel knows the game's class")
ok(#(ask({ many = true }) or {}) == 8, "at most eight")
ok(DRAWN == 0, "nothing was drawn")
ISHealthPanel.cheat = true
ok(ask({ cut = true }) == nil, "debug mode: the part's name with its health after it is not a line")
ISHealthPanel.cheat = false
SAFE = true
ok(ask({ splint = true }) == nil, "safe mode: none")
SAFE = false
local said = 0
for _, l in ipairs(LOG) do if l:find("Bones's lines", 1, true) then said = said + 1 end end
ok(said == 1, "told in the log once")

ask = load_({ id = "Bad", name = "Bad" }, function(self, y, item) game(self, y, item); error("oops") end)
for _ = 1, 9 do ok(ask({ cut = true }) == nil, "an error: nothing") end
ok(RUNS == 5, "left alone after five: " .. RUNS)

-- the tab's own list of every extra's lines
local src = slurp("42/media/lua/client/ZeD/HealthTab.lua")
local a = src:find("local function extraLines(", 1, true)
local b = src:find("\nend\n", a, true)
local extraLines = assert(loadstring(src:sub(a, b + 4) .. "return extraLines"))()
local function gives(...) local t = {}; for _, s in ipairs({ ... }) do t[#t + 1] = { text = s } end; return { partLines = function() return t end } end
ZeD.HealthTab.extras = { gives("Sprain", "Numb"), gives(), gives("Numb", "Healed"), { partLines = function() error("x") end } }
local t = {}
for _, l in ipairs(extraLines(char, part({})) or {}) do t[#t + 1] = l.text end
ok(table.concat(t, "|") == "Sprain|Numb|Healed", "the same words from two: once: " .. table.concat(t, "|"))
ZeD.HealthTab.extras = {}
ok(extraLines(char, part({})) == nil, "none: nil")

io.write(string.format("%d checks, %d failed\n", pass + fail, fail))
os.exit(fail == 0 and 0 or 1)
