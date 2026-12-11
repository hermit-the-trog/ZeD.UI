-- ZeDUI/tools/qa/mods_nag_sim.lua  (Dec 10 2026, 1.2): the About Mods warning and a mod that does away with it
-- (No Welcome Window). The real hookNag cut out of Overrides/Prompts.lua, on stand-ins; no game running:
--   * no such mod: ZeD's note, once a run
--   * a mod's function drawing the game's panel: no note, and the game's once-a-run flag set
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mods_nag_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mods_nag_sim%.lua$", "")
local pass, fail = 0, 0
local function check(name, ok) if ok then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end
local f = assert(io.open(ROOT .. "42/media/lua/client/ZeD/Overrides/Prompts.lua", "rb"))
local src = f:read("*a"):gsub("\r", ""); f:close()
local a = src:find("local function hookNag()", 1, true)
local b = a and select(2, src:find("\nend\n", a, true))
check("hookNag is found", a ~= nil and b ~= nil)

local function run(theirs)
    local done, notes = false, 0
    local paint = function() end
    ZeD = { StepAside = { ownerOfFn = function(fn) return theirs and fn == paint and { id = "X" } or nil end } }
    ISModsNagPanel = { render = paint }
    ModSelector = { showNagPanel = function() notes = notes + 100 end }
    ISModalRichText = { new = function() notes = notes + 1
        return { kind = "rich", initialise = function() end, addToUIManager = function() end } end }
    getCore = function() return { isModsPopupDone = function() return done end, setModsPopupDone = function(_, v) done = v end,
        getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end } end
    getDebug = function() return false end
    getText = function(k) return k end
    JoypadState = nil
    assert(loadstring("local function ready() return true end\n" .. src:sub(a, b) .. "hookNag()", "hookNag"))()
    ModSelector.showNagPanel()
    ModSelector.showNagPanel()
    return notes, done
end
local n, d = run(false)
check("no such mod: ZeD's note, once", n == 1 and d == true)
n, d = run(true)
check("the mod: no note, and none later", n == 0 and d == true)

print(string.format("mods_nag_sim: %d pass, %d fail", pass, fail))
if fail > 0 then os.exit(1) end
