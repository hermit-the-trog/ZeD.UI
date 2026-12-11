-- ZeDUI/tools/qa/admin_mod_buttons_sim.lua  (Dec 11 2026, 1.2): buttons mods add to the game's admin panel
-- RV Interior Manager (3704055215), PhunInteriors and VFE wrap ISAdminPanelUI:create to add a
-- button of their own. On a server ZeD hides the game's Admin button (its Admin tab holds the admin's tools), so those
-- buttons were out of reach. This sim cuts A.modButtons out of the real AdminTab.lua and runs it with stand-ins:
--   GAME   with the game's own create nothing is made and no row is added
--   MOD    a mod's create: its button is a row (its words), the stand-in panel is made once, the game's
--          ISAdminPanelUI.instance is put back
--   GAMES  the game's own buttons are left out even when a mod wrapped their click
--   ERROR  a create that throws: no rows, said once
--   WIRED  the More tools rows and the press take them (in the source)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/admin_mod_buttons_sim.lua
-- It prints FAIL lines and a last line "admin_mod_buttons_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]admin_mod_buttons_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function done()
    print("admin_mod_buttons_sim: " .. checks .. " checks, " .. failed .. " failed")
    os.exit(failed == 0 and 0 or 1)
end

local f = io.open(ROOT .. "42/media/lua/client/ZeD/AdminTab.lua", "rb")
local src = f and f:read("*a") or ""
if f then f:close() end
local a = src:find("local GAME_BTNS = {", 1, true)
local b = a and src:find("\nend", src:find("function A.modButtons()", a, true), true)
check("A.modButtons is in AdminTab.lua", a and b)
if not (a and b) then done() end

-- the stand-ins
local logged = 0
local owners = {}
ZeD = { logOnce = function() logged = logged + 1 end,
        StepAside = { ownerOfFn = function(fn) return owners[fn] end },
        MenuItems = { buttonsOn = function(panel, skip)
            local out = {}
            for _, e in ipairs(panel.childrenInOrder) do
                if not skip[e] and owners[e.onclick] then out[#out + 1] = { text = e.title, fn = function() e.onclick(e.target, e) end } end
            end
            return out
        end } }
local made = 0
local function gameCreate(self)
    self.childrenInOrder[#self.childrenInOrder + 1] = { title = "Item list", onclick = function() end }
end
ISAdminPanelUI = { create = gameCreate }
function ISAdminPanelUI:new()
    made = made + 1
    local o = setmetatable({ childrenInOrder = {} }, { __index = ISAdminPanelUI })
    ISAdminPanelUI.instance = o
    return o
end
function ISAdminPanelUI:initialise() self:create() end

local function load()
    local A = {}
    local fn, err = loadstring("local A = ...\n" .. src:sub(a, b + 4), "modButtons")
    check("the cut compiles", fn, err)
    if fn then fn(A) end
    return A
end

-- GAME
local A = load()
check("GAME: no rows", A.modButtons and #A.modButtons() == 0)
check("GAME: no stand-in made", made == 0, made)

-- MOD
local opened = 0
local function rvOpen() opened = opened + 1 end
local function rvCreate(self)
    self.childrenInOrder[#self.childrenInOrder + 1] = { title = "RV interiors", onclick = rvOpen, target = self }
    gameCreate(self)
end
owners[rvCreate], owners[rvOpen] = { id = "rvinteriormanager" }, { id = "rvinteriormanager" }
ISAdminPanelUI.create = rvCreate
local real = { real = true }
ISAdminPanelUI.instance = real
A = load()
local rows = A.modButtons()
check("MOD: the mod's button is one row", #rows == 1 and rows[1].text == "RV interiors", #rows)
check("MOD: the game's instance is put back", ISAdminPanelUI.instance == real)
A.modButtons()
check("MOD: the stand-in is made once", made == 1, made)
rows[1].fn()
check("MOD: the row presses the mod's button", opened == 1)

-- GAMES: a mod wraps the game's click, so the game's buttons carry the mod's function
local wrapped = function() end
owners[wrapped] = { id = "wrapper" }
local function wrapCreate(self)
    local b = { title = "Item list", onclick = wrapped }
    self.itemListBtn = b
    self.childrenInOrder[#self.childrenInOrder + 1] = b
end
owners[wrapCreate] = { id = "wrapper" }
ISAdminPanelUI.create = wrapCreate
A = load()
check("GAMES: the game's button is not a row", #A.modButtons() == 0, #A.modButtons())

-- ERROR
ISAdminPanelUI.create = function() error("boom") end
owners[ISAdminPanelUI.create] = { id = "broken" }
A = load()
check("ERROR: no rows", #A.modButtons() == 0)
check("ERROR: said once", logged == 1, logged)

-- WIRED
check("WIRED: More tools lists them", src:find('for i, mb in ipairs(A.modButtons()) do more[#more + 1] = B("mod:" .. i', 1, true) ~= nil)
check("WIRED: a press runs the row", src:find('A.modButtons()[tonumber(id:sub(5))]', 1, true) ~= nil)

done()
