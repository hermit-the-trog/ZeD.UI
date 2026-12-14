-- ZeDUI/tools/qa/skill_tip_lines_sim.lua  (Dec 14 2026, 1.2): the lines other mods add to the game's skill tooltip, in
-- ZeD's skill card, with no game running. Runs the real ZeD_SkillTipLines.lua against the game's tooltip function in
-- short and a few made-up mods (no mod's code).
--   * no mod's function: no lines and the function is not run
--   * a mod's lines: the game's own words and the tags gone, whole lines kept in order, at most 16
--   * a translation's own copy of the function: nothing added
--   * Skill Recovery Journal's lines left out when ZeD's support has them, the next mod's kept
--   * all ten levels, a book's multiplier, a boost
--   * an error: no lines, after five the mod's function is left alone; safe mode: none
-- Run from the repo root:  lua51 ZeDUI/tools/qa/skill_tip_lines_sim.lua
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end
local LOG = {}
print = function(s) LOG[#LOG + 1] = tostring(s) end
function require() end
local WORDS = { IGUI_XP_tooltipxp = "%s / %s xp", IGUI_XP_tooltipxpboost = "XP boost %s", IGUI_skills_Multiplier = "x%s book",
    IGUI_perks_Axe_Description = "Chopping. <LINE> Also trees.", IGUI_perks_Axe_Description3 = "Third level." }
function getText(k, ...) return select("#", ...) > 0 and string.format(WORDS[k] or k, ...) or WORDS[k] or k end
function getTextOrNull(k) return WORDS[k] end
function round(n, d) local m = 10 ^ (d or 0); return math.floor(n * m + 0.5) / m end
local NOW = 1000
function getTimestampMs() return NOW end
xpSystemText = { lvl = "level", unlocked = "Unlocked", locked = "Locked" }
local OWNER, SAFE, EX = nil, false, {}
ZeD = { Safe = { on = function() return SAFE end }, SkillsTab = { addExtras = function(id, d) EX[id] = d end },
    StepAside = { mods = function() return {} end, ownerOfFn = function() return OWNER end } }
local boost, book = 0, 0
local xpo = { getXP = function() return 112.345 end, getMultiplier = function() return book end, getPerkBoost = function() return boost end }
local char = { getXp = function() return xpo end, getPlayerNum = function() return 0 end, getPerkLevel = function() return 2 end }
local perk = { getName = function() return "Axe" end, getId = function() return "Axe" end, getType = function() return "AXE" end }
local RUNS = 0
ISSkillProgressBar = { getXpForLvl = function() return 150 end, getPerkXp = function(s) return s.char:getXp():getXP() - 75 end }
-- the game's function, in short
local function game(self, at)
    RUNS = RUNS + 1
    self.message = self.perk:getName() .. " " .. xpSystemText.lvl .. " " .. at + 1
    if at < self.level then self.message = self.message .. " <LINE> " .. xpSystemText.unlocked
    elseif at == self.level then
        self.message = self.message .. " <LINE> " .. getText("IGUI_XP_tooltipxp", round(self.xp, 2), self.xpForLvl)
        if book > 0 then self.message = self.message .. " <LINE> " .. getText("IGUI_skills_Multiplier", round(book, 2)) end
    else self.message = self.message .. " <LINE> " .. xpSystemText.locked end
    self.message = self.message .. " <LINE><LINE> " .. getText("IGUI_perks_Axe_Description")
    local l = getTextOrNull("IGUI_perks_Axe_Description" .. at + 1)
    if l then self.message = self.message .. " <LINE><LINE> " .. l end
    if boost > 0 then self.message = self.message .. " <LINE> " .. getText("IGUI_XP_tooltipxpboost", ({ "75%", "100%", "125%" })[boost]) end
end
local function load_(owner, fn)
    OWNER, ISSkillProgressBar.updateTooltip, RUNS, NOW = owner, fn, 0, NOW + 5000
    ZeD.SkillTipLines = nil
    dofile("42/media/lua/client/ZeD/ZeD_SkillTipLines.lua")
    return function(level) NOW = NOW + 5000; return EX.SkillTipLines.cardLines(char, perk, { level = level or 2 }) end
end
local function text(ls) local t = {}; for _, l in ipairs(ls or {}) do t[#t + 1] = l.text end; return table.concat(t, "|") end
local function more(words) return function(s, at) game(s, at); s.message = s.message .. words end end

local ask = load_(nil, game)
ok(ask() == nil and RUNS == 0, "the game's own function: not run")
boost, book = 2, 3
ask = load_({ name = "Copy" }, game)
for _, lv in ipairs({ 0, 2, 9, 10 }) do ok(text(ask(lv)) == "", "only the game's words: nothing, level " .. lv) end
ask = load_({ name = "Tips" }, more(" <LINE><LINE> <RGB:0.3,0.3,0.3> Each level <SPACE> gives: <LINE> <RGB:1,1,1> +5% damage"))
ok(text(ask()) == "Each level gives:|+5% damage", "the mod's lines, tags gone: " .. text(ask()))
ok(text(ask(10)) == "Each level gives:|+5% damage", "at ten levels")
local n = RUNS
EX.SkillTipLines.cardLines(char, perk, { level = 10 }); EX.SkillTipLines.cardLines(char, perk, { level = 10 })
ok(RUNS == n, "kept half a second")
SAFE = true; ok(ask() == nil, "safe mode: none"); SAFE = false
local srj = " <LINE><LINE> <RGB:0.3,0.3,0.3> Skill Recovery Journal <LINE> Starting level: 0 <LINE> Total XP: 12"
ask = load_({ name = "Two" }, more(srj .. " <LINE> <LINE> Aim bonus"))
ok(text(ask()) == "Skill Recovery Journal|Starting level: 0|Total XP: 12|Aim bonus", "without ZeD's support: all")
ZeD.ModSupport = { SkillRecoveryJournal = {} }
ok(text(ask()) == "Aim bonus", "with it: the other mod's only")
ask = load_({ name = "Long" }, more(string.rep(" <LINE> line ~", 40)))
ok(#ask() == 16, "sixteen at most")
ask = load_({ name = "Bad" }, function() RUNS = RUNS + 1; error("broken") end)
local before = #LOG
for _ = 1, 9 do ok(ask() == nil, "an error: no lines") end
ok(RUNS == 5, "left alone after five"); ok(#LOG == before + 2, "said once")
local f = assert(io.open("42/media/lua/client/ZeD/ZeD_SkillTipLines.lua", "rb")); local src = f:read("*a"); f:close()
ok(not src:find("[\128-\255]") and not src:find("%f[%w]next%(") and not src:find("rawset"), "plain")
io.write(string.format("skill_tip_lines_sim: %d checks, %d failed\n", pass, fail))
os.exit(fail == 0 and 0 or 1)
