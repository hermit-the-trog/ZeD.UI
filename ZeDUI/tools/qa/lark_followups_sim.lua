-- ZeDUI/tools/qa/lark_followups_sim.lua  (Dec 5 2026)
-- QA's hosted-server check of a player's report (Lark; ZeDUI/qa/regression/2026-12-05_lark_admin_check.md):
--   1. safe mode turned off from the game's own Options mid-game left Escape with an empty pause screen: ZeD's hooks
--      came back on the game's Options while it stood, and its Back ran ZeD's finish, never the game's close (which
--      shows the pause menu again). Now the game's screen, when it is the one up, closes itself.
--   2. ZeD's right-click menus drew no check mark: an option the game or a mod marks (setOptionChecked) now gets the
--      row's checkbox, read live.
-- Runs the hooked close on a fake Options screen and reads the menu row's code.
-- Run: lua.exe ZeDUI/tools/qa/lark_followups_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

-- 1. the Options close
local SRC = slurp("42/media/lua/client/ZeD/ZeD_MainMenuOptions.lua")
local a = assert(SRC:find("function MM.hookOptions(m)", 1, true))
local b = assert(SRC:find("\n    o.showConfirmMonitorSettingsDialog", a, true))
local body = SRC:sub(a, b) .. "\nend\n"
-- (the hook up to the close, closed off: enough to run the close)
MM = {}
JoypadState = {}
assert(loadstring(body))()

local function fakeScreen(shown)
    local o = { visible = shown, closedBy = nil }
    function o:isVisible() return self.visible end
    function o:setVisible(v) self.visible = v end
    o.close = function(self) self.closedBy = "game"; self.visible = false end
    return o
end
local function run(inGame, shown, zedWin)
    local o = fakeScreen(shown)
    local m = { inGame = inGame, mainOptions = o }
    local finished = false
    MM.pauseOpts = zedWin and { finish = function() finished = true end } or nil
    MM.root = nil
    MM._vanillaOptions = nil
    MM.hookOptions(m)
    o:close()
    return o, finished
end

local o, fin = run(true, true, true)
ok(o.closedBy == "game" and not fin, "1: the game's own Options, up in game: its own close (the pause menu comes back)")
o, fin = run(true, false, true)
ok(o.closedBy == nil and fin, "1: ZeD's Options in use: ZeD's finish, as before")
o, fin = run(true, false, false)
ok(o.closedBy == "game", "1: no ZeD window: the game's close, as before")

-- 2. the check mark
local R = slurp("42/media/lua/client/ZeD/ContextMenuRegistry.lua")
local seg = R:match("if option%.checkMark ~= nil then.-\n    end") or ""
ok(seg:find("def.check = function() return option.checkMark == true end", 1, true) ~= nil,
    "2: a marked option's row gets a checkbox, read live")
local L = slurp("42/media/lua/client/ZeD/ZeD_ContextList.lua")
ok(L:find("if def.check ~= nil then", 1, true) ~= nil and L:find("A.drawCheckbox(self", 1, true) ~= nil,
    "2: the menu draws the checkbox for a row with def.check")

print(("lark_followups_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
