-- ZeDUI/tools/qa/names_sim.lua  (Dec 11 2026, 1.2 suggestion 14): names for containers and cars with no game running.
-- The real ZeD_DashProto.lua, ZeD_Names.lua and ZeD_ServerDash.lua run on Lua 5.1 stubs of the game.
--   CAR      no name at first; single player writes the car's modData and sends nothing; a server client writes its
--            copy and sends DP.NAME { veh, name }; an empty name takes it away ("" on the wire); too long is refused
--            with the game's words; spaces trimmed
--   EHAN     Everything Has a Name's glove box name shows while ZeD's is not set; ZeD's wins
--   WHO      single player: any car within reach; a server: the key on him, the key in the ignition, or staff; too
--            far: no
--   ROWS     the car's right-click gets Name this car (not on the menu's test pass, not in safe mode, not without the
--            right); the Vehicle wheel's slice carries the name as its detail
--   CONT     the World window menu's row for the container on show: an object's container only (not the floor, a car's,
--            a bag, a locked one, nor in someone else's safehouse); it opens the game's own rename box; not on the
--            Character window
--   SERVER   the server takes a name from the key holder near the car or staff, writes its copy and sends the car out
--            once; the same name again sends nothing; junk and a far or keyless player are refused; one a second
-- Run from the repo root:  lua51 ZeDUI/tools/qa/names_sim.lua
-- It prints FAIL lines and a last line "names_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]names_sim%.lua$", "")
local CLIENT = ROOT .. "42/media/lua/client/"
local SHARED = ROOT .. "42/media/lua/shared/"
local SERVER = ROOT .. "42/media/lua/server/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

-- ---------------------------------------------------------------------------
-- THE GAME, as far as the names ask
-- ---------------------------------------------------------------------------
local noop = function() end
local env = { client = false, server = false, safe = false, admin = false, mods = {}, sent = {}, halo = {}, boxes = {},
              renamed = {}, safehouseOk = true, clock = 100000 }

require = function() return true end
Events = setmetatable({}, { __index = function() return { Add = noop, Remove = noop } end })
getText = function(k, a) return a and (k .. ":" .. tostring(a)) or k end
getTextOrNull = function() return nil end
isClient = function() return env.client end
isServer = function() return env.server end
isAdmin = function() return env.admin end
getTimestampMs = function() return env.clock end
getActivatedMods = function()
    local l = env.mods
    return { size = function() return #l end, get = function(_, i) return l[i + 1] end }
end
instanceof = function(o, cls) return type(o) == "table" and o._cls == cls end
HaloTextHelper = { addBadText = function(p, t) env.halo[#env.halo + 1] = t end }
JoypadState = { players = {} }
ISTextBox = {}
function ISTextBox:new(x, y, w, h, text, def, target, onclick, player, p1, p2)
    local b = { text = text, def = def, target = target, onclick = onclick, player = player, p1 = p1, p2 = p2 }
    b.initialise, b.addToUIManager = noop, function() env.boxes[#env.boxes + 1] = b end
    return b
end
-- answer a box as its OK (or Cancel) would
local function answer(b, text, internal)
    b.onclick(b.target, { internal = internal or "OK", parent = { entry = { getText = function() return text end } } }, b.p1, b.p2)
end
ISInventoryPage = { onRenameContainer = function(inv, pn) env.renamed[#env.renamed + 1] = { inv = inv, pn = pn } end }
SafeHouse = { isSafehouseAllowInteract = function() return env.safehouseOk end }
ISVehicleMenu = { getVehicleToInteractWith = function(p) return p._near end }

local function newPlayer(keys, x, y)
    local p = { _x = x or 10, _y = y or 10, _keys = keys or {}, _num = 0 }
    function p:getX() return self._x end
    function p:getY() return self._y end
    function p:getVehicle() return self._in end
    function p:getPlayerNum() return self._num end
    function p:isLocalPlayer() return true end
    function p:getUsername() return "zed" end
    function p:getInventory() local me = self; return { haveThisKeyId = function(_, id) return me._keys[id] == true end } end
    return p
end
local carN = 0
local function newCar(x, y)
    carN = carN + 1
    local c = { _x = x or 11, _y = y or 11, _md = nil, _id = carN, _key = 500 + carN, _ign = false, _tx = 0, _parts = {} }
    function c:getX() return self._x end
    function c:getY() return self._y end
    function c:getId() return self._id end
    function c:getKeyId() return self._key end
    function c:isKeysInIgnition() return self._ign end
    function c:hasModData() return self._md ~= nil end
    function c:getModData() self._md = self._md or {}; return self._md end
    function c:transmitModData() self._tx = self._tx + 1 end
    function c:getPartById(id) return self._parts[id] end
    return c
end
local function part(md)
    return { hasModData = function() return md ~= nil end, getModData = function() return md end }
end

ZeD = { tr = function(k, ...) return k end, Safe = { on = function() return env.safe end } }
ZeD.ServerPart = { send = function(mod, cmd, args, p) env.sent[#env.sent + 1] = { mod = mod, cmd = cmd, args = args, p = p }; return true end }
local GP = { givePad = function(box, pn) env.padFor = box end }
ZeD.ItemMenu = GP

dofile(SHARED .. "ZeD/ZeD_DashProto.lua")
local ok, err = pcall(dofile, CLIENT .. "ZeD/ZeD_Names.lua")
check("ZeD_Names.lua loads", ok, err)
local N, DP = ZeD.Names or {}, ZeD.DashProto

-- ---------------------------------------------------------------------------
section("CAR")
local p = newPlayer()
local v = newCar()
check("no name at first", N.car and N.car(v) == nil)
N.nameCar(p, v)
local box = env.boxes[#env.boxes]
check("the box asks with ZeD's words", box and box.text == "UI_ZeD_Names_NameCar", box and box.text)
check("the box starts empty", box and box.def == "")
check("the box takes the pad", env.padFor == box)
answer(box, "  Blue Bird ")
check("single player: the name on the car, trimmed", N.car(v) == "Blue Bird", N.car(v))
check("single player: nothing sent", #env.sent == 0)
N.nameCar(p, v)
box = env.boxes[#env.boxes]
check("the box starts on the name", box.def == "Blue Bird")
answer(box, "x", "CANCEL")
check("Cancel keeps the name", N.car(v) == "Blue Bird")
answer(box, string.rep("a", 29))
check("too long: refused with the game's words", N.car(v) == "Blue Bird" and env.halo[1] == "IGUI_PlayerText_ItemNameTooLong:28", env.halo[1])
answer(box, string.rep("a", 28))
check("the longest name is taken", N.car(v) == string.rep("a", 28))
answer(box, "   ")
check("an empty name takes it away", N.car(v) == nil and v:getModData()[DP.NAME_KEY] == nil)

env.client = true
p._keys[v._key] = true
N.setCar(p, v, "Red")
local s = env.sent[#env.sent]
check("server: this copy shows it now", N.car(v) == "Red")
check("server: DP.NAME sent with the car and the name", s and s.mod == DP.MOD and s.cmd == DP.NAME and s.args.veh == v:getId() and s.args.name == "Red")
check("server: the client never sends the car's whole modData", v._tx == 0)
N.setCar(p, v, nil)
s = env.sent[#env.sent]
check("server: none goes as an empty name", s.args.name == "" and N.car(v) == nil)

-- ---------------------------------------------------------------------------
section("EHAN")
local w = newCar()
w._parts.GloveBox = part({ renameEverything_vehicleName = "Old Faithful" })
check("their name hides while the mod is off", N.car(w) == nil)
env.mods = { "\\EverythingHasAName" }
dofile(CLIENT .. "ZeD/ZeD_Names.lua")
N = ZeD.Names
check("their name shows with the mod on", N.car(w) == "Old Faithful", N.car(w))
w:getModData()[DP.NAME_KEY] = "Mine"
check("ZeD's name wins", N.car(w) == "Mine")
env.mods = {}
dofile(CLIENT .. "ZeD/ZeD_Names.lua")
N = ZeD.Names

-- ---------------------------------------------------------------------------
section("WHO")
env.client = false
local q = newPlayer({})
local c = newCar(12, 12)
check("single player: any car near", N.mayNameCar(q, c))
local far = newCar(40, 40)
check("too far: no", not N.mayNameCar(q, far))
q._in = far
check("in the car: yes, wherever it is", N.mayNameCar(q, far))
q._in = nil
env.client = true
check("server: no key, no", not N.mayNameCar(q, c))
c._ign = true
check("server: the key in the ignition", N.mayNameCar(q, c))
c._ign = false
q._keys[c._key] = true
check("server: the key on him", N.mayNameCar(q, c))
q._keys[c._key] = nil
ZeD.ServerPart.staff = true
check("server: staff", N.mayNameCar(q, c))
ZeD.ServerPart.staff = nil
env.admin = true
check("server: an admin", N.mayNameCar(q, c))
env.admin = false

-- ---------------------------------------------------------------------------
section("ROWS")
local function menu()
    local m = { opts = {} }
    function m:addOption(name, target, fn, a1) self.opts[#self.opts + 1] = { name = name, target = target, fn = fn, a1 = a1 } end
    return m
end
getSpecificPlayer = function() return q end
local sq = { getVehicleContainer = function() return c end }
local objs = { { getSquare = function() return sq end } }
local m = menu()
N._fill(0, m, objs, false)
check("server, no key: no row", #m.opts == 0)
env.client = false
m = menu()
N._fill(0, m, objs, true)
check("not on the menu's test pass", #m.opts == 0)
env.safe = true
N._fill(0, m, objs, false)
check("not in safe mode", #m.opts == 0)
env.safe = false
N._fill(0, m, objs, false)
check("the car's right-click: Name this car", #m.opts == 1 and m.opts[1].name == "UI_ZeD_Names_NameCar")
local nb = #env.boxes
m.opts[1].fn(m.opts[1].target, m.opts[1].a1)
check("the row opens the car's box", #env.boxes == nb + 1 and env.boxes[#env.boxes].p2 == c)
local empty = menu()
N._fill(0, empty, { { getSquare = function() return { getVehicleContainer = function() return nil end } end } }, false)
check("no car: no row", #empty.opts == 0)
q._near = c
c:getModData()[DP.NAME_KEY] = "Rusty"
local e = N.wheelEntry(q)
check("the wheel's slice, its detail the name", e and e.name == "UI_ZeD_Names_NameCar" and e.detail == "Rusty" and e.icon == "pencil")
q._near = nil
check("no car near: no slice", N.wheelEntry(q) == nil)

-- ---------------------------------------------------------------------------
section("CONT")
local win = { playerNum = 0 }
ZeD_WorldWindow = { getWindow = function() return win end }
local square = {}
local crate = { _cls = "IsoObject", getSquare = function() return square end }
local function inv(parent, bag)
    return { getParent = function() return parent end, getContainingItem = function() return bag end }
end
local cinv = inv(crate)
win._containers = { [1] = { inventory = cinv, sourceType = "object" }, [2] = { inventory = inv(nil), isFloor = true, sourceType = "floor" } }
win._activeContainer = 1
local row = N.menuRow(win)
check("a crate on show: the row", row and row.name == "UI_ZeD_Names_NameContainer")
if row then row.onFire() end
check("the row opens the game's own rename box", env.renamed[1] and env.renamed[1].inv == cinv and env.renamed[1].pn == 0)
win._activeContainer = 2
check("the floor: no row", N.menuRow(win) == nil)
win._containers[3] = { inventory = inv({ _cls = "BaseVehicle", getSquare = function() return square end }), sourceType = "object" }
win._activeContainer = 3
check("a car's part: no row", N.menuRow(win) == nil)
win._containers[4] = { inventory = inv(crate), sourceType = "object", locked = true }
win._activeContainer = 4
check("a locked crate: no row", N.menuRow(win) == nil)
win._containers[5] = { inventory = inv(crate, {}), sourceType = "object" }
win._activeContainer = 5
check("a bag on the ground: no row (its own Rename)", N.menuRow(win) == nil)
win._activeContainer = 1
env.safehouseOk = false
check("someone else's safehouse: no row", N.menuRow(win) == nil)
env.safehouseOk = true
win._viewedContainer = 2
check("the container being looked at counts", N.menuRow(win) == nil)
win._viewedContainer = nil
ZeD_WorldWindow = { getWindow = function() return {} end }
check("not the World window: no row", N.menuRow(win) == nil)

-- ---------------------------------------------------------------------------
section("SERVER")
env.server = true
local handlers, actions, bads = {}, {}, {}
ZeD.Srv = {
    modules = {}, CAP_STAFF = "staff", dash = nil, mem = {},
    register = function(mod, cmd, opts, fn) handlers[mod .. "." .. cmd] = fn end,
    can = function(pl, cap) return pl._staff == true and cap == "staff" end,
    bad = function(pl, what) bads[#bads + 1] = what end,
    action = function(kind, who, what, target, detail) actions[#actions + 1] = { kind = kind, what = what, detail = detail } end,
    to = noop,
}
local last = {}
ZeD.Srv.left = function(pl, key, ms) local t = last[key]; if t and env.clock - t < ms then return 1 end return nil end
ZeD.Srv.mark = function(pl, key) last[key] = env.clock end
local cars = {}
getVehicleById = function(id) return cars[id] end
ok, err = pcall(dofile, SERVER .. "ZeD/ZeD_ServerDash.lua")
check("ZeD_ServerDash.lua loads", ok, err)
local H = handlers[DP.MOD .. "." .. DP.NAME]
check("the name command is registered", H ~= nil)
if H then
    local sc = newCar(20, 20)
    cars[sc:getId()] = sc
    local keyed = newPlayer({ [sc._key] = true }, 22, 22)
    H(keyed, { veh = sc:getId(), name = "Bessie" })
    check("the key holder names it, the car sent out once", sc._md and sc._md[DP.NAME_KEY] == "Bessie" and sc._tx == 1)
    check("the action log has it", actions[#actions] and actions[#actions].kind == "vehicle" and actions[#actions].detail == "Bessie")
    env.clock = env.clock + 2000
    H(keyed, { veh = sc:getId(), name = "Bessie" })
    check("the same name again: nothing sent", sc._tx == 1)
    H(keyed, { veh = sc:getId(), name = "Bess" })
    check("one a second", sc._md[DP.NAME_KEY] == "Bessie")
    env.clock = env.clock + 2000
    local stranger = newPlayer({}, 21, 21)
    H(stranger, { veh = sc:getId(), name = "Mine now" })
    check("no key: refused", sc._md[DP.NAME_KEY] == "Bessie")
    env.clock = env.clock + 2000
    stranger._staff = true
    H(stranger, { veh = sc:getId(), name = "Staff car" })
    check("staff: taken", sc._md[DP.NAME_KEY] == "Staff car")
    env.clock = env.clock + 2000
    local farAway = newPlayer({ [sc._key] = true }, 90, 90)
    H(farAway, { veh = sc:getId(), name = "From afar" })
    check("too far: refused", sc._md[DP.NAME_KEY] == "Staff car")
    env.clock = env.clock + 2000
    local nb2 = #bads
    H(keyed, { veh = sc:getId(), name = string.rep("b", 29) })
    check("too long: junk", #bads == nb2 + 1 and sc._md[DP.NAME_KEY] == "Staff car")
    H(keyed, { veh = "x", name = "y" })
    check("a bad car number: junk", #bads == nb2 + 2)
    H(keyed, { veh = sc:getId(), name = "a\nb" })
    check("a line break: junk", #bads == nb2 + 3)
    env.clock = env.clock + 2000
    H(keyed, { veh = sc:getId(), name = "" })
    check("an empty name takes it away", sc._md[DP.NAME_KEY] == nil and sc._tx == 3)
end

print("names_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
