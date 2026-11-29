-- ZeDUI/tools/qa/prof_buckle_sim.lua  (Nov 28 2026, Build; Hermit: "Use the belt buckle art in the new game professions
-- selection"). The real profBuckle of ZeD_MainMenuTraits.lua, cut out and run on stubs. It checks:
--   ID     the id is the profession's name after "base:", lowercased, as the belt reads it
--   FILE   it asks for media/textures/ZeD/buckles/buckle_<id>.png, nearest filtered, once per id
--   NONE   a profession with no buckle (a mod's) gives nil, so the row keeps its own icon
--   DRAW   the row draws the buckle at a whole multiple (58 x 40 times k), no taller than 80 percent of the row
--          (Nov 28 2026: the rows 60 tall, the buckles spaced out), and falls back to the icon
-- Run from the repo root:  lua51 ZeDUI/tools/qa/prof_buckle_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]prof_buckle_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local f = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_MainMenuTraits.lua", "rb"); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local a = src:find("local BUCKLE_DIR, BUCKLE_W, BUCKLE_H, NEAREST", 1, true)
local b = src:find("ZeD_MainMenuTraitsBuckle = profBuckle", 1, true)
check("the pieces are found", a and b)
if not (a and b) then print("prof_buckle_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
local asked = {}
Texture = { getSharedTexture = function(path, filt)
    asked[#asked + 1] = { path = path, filt = filt }
    if path:find("buckle_farmer.png", 1, true) then return { name = "farmer" } end
    return nil
end }
local profBuckle = assert(loadstring(src:sub(a, b - 1) .. "\nreturn profBuckle"))()
local function prof(name) return { getType = function() return { getName = function() return name end } end } end

local t = profBuckle(prof("base:Farmer"))
check("ID/FILE: base:Farmer gives the farmer buckle", t and t.name == "farmer")
check("FILE: the path and nearest filtering", asked[1] and asked[1].path == "media/textures/ZeD/buckles/buckle_farmer.png" and asked[1].filt == 3, asked[1] and asked[1].path)
profBuckle(prof("base:farmer"))
check("FILE: asked once per id", #asked == 1, #asked)
check("NONE: a mod's profession with no buckle gives nil", profBuckle(prof("mymod:Astronaut")) == nil)
check("NONE: a profession that cannot name itself gives nil", profBuckle({ getType = function() error("no") end }) == nil)
check("DRAW: the row draws the buckle at a whole multiple", src:find("pw, ph = BUCKLE_W * k, BUCKLE_H * k", 1, true) ~= nil
    and src:find("math.max(1, math.floor(h * 0.8 / BUCKLE_H))", 1, true) ~= nil)
check("DRAW: no buckle, the profession's own icon", src:find("local tex = pr:getTexture()", 1, true) ~= nil)
print("prof_buckle_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
