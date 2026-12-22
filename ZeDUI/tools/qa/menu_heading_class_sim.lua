-- ZeDUI/tools/qa/menu_heading_class_sim.lua  (Dec 5 2026)
-- A player's report on ZeD-GUI 1.0.17 (Lark, a hosted server): seven "attempted index: getName of non-table: class
-- zombie.iso.IsoObject" errors from the right-click menu's heading (ContextMenuRegistry pickWorldObject's corpse pass
-- read getName from the java.lang.Class that getClass returns; Lua can't index that object, and the lookup threw
-- before safeCall's pcall). Runs the file's own safeCall on objects whose lookup throws, and reads the corpse pass:
--   * safeCall returns nil for an object whose method lookup throws (no error)
--   * safeCall still calls a method that is there, and returns nil when the method itself fails
--   * the corpse pass asks instanceof(obj, "IsoDeadBody") inside a pcall, and no longer reads getClass
-- Run: lua.exe ZeDUI/tools/qa/menu_heading_class_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function cut(src, head)
    local a = assert(src:find(head, 1, true), head)
    local _, b = src:find("\nend\n", a, true)
    return src:sub(a, b)
end
local SRC = slurp("42/media/lua/client/ZeD/ContextMenuRegistry.lua")

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

-- (its field reader stands on the line above it since Dec 22 2026)
local safeCall = assert(loadstring(cut(SRC, "local function getField(") .. "\nreturn safeCall"))()

-- a Java object Lua can't index: every lookup throws, as Kahlua does
local classObj = setmetatable({}, { __index = function(_, k) error("attempted index: " .. k .. " of non-table") end })
local okA, r = pcall(safeCall, classObj, "getName")
ok(okA and r == nil, "an object whose lookup throws: nil, no error")

local thing = { getName = function(self) return "Hammer" end, broken = function() error("boom") end }
ok(safeCall(thing, "getName") == "Hammer", "a method that is there is called")
ok(safeCall(thing, "broken") == nil, "a method that fails gives nil")
ok(safeCall(thing, "missing") == nil, "a missing method gives nil")

local p3 = SRC:match("%-%- Pass 3: corpses.-return nil\nend")
ok(p3 ~= nil, "the corpse pass is found")
p3 = p3 or ""
ok(p3:find('instanceof(obj, "IsoDeadBody")', 1, true) ~= nil, "the corpse pass asks instanceof")
ok(p3:find("pcall(function() return instanceof", 1, true) ~= nil, "inside a pcall")
ok(p3:find('safeCall(obj, "getClass")', 1, true) == nil and p3:find('safeCall(cls, "getName")', 1, true) == nil,
    "no getClass and no Class:getName left")

print(("menu_heading_class_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
