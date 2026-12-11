-- ZeDUI/tools/qa/radio_extras_sim.lua  (1.2, Dec 10 2026): what other mods add to the game's radio window, on ZeD's
-- radios and TVs (ZeD_RadioExtras.lua; Overrides/RadioWindow.lua's way to Multi-VHS TVs' window), no game running.
-- Runs the real files with ZeD_StepAside.lua's ownerOfFn, against stand-in mods written here:
--   Name   the channel's name in the window's lines (Unseasonal Weather's kind)
--   Song   lines of its own under them (True Music Radio's kind)
--   Chan   a channel put on the TV as its list is read (True Music Radio's kind)
--   Tapes  a set with a window of the mod's own (Multi-VHS TVs' kind)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/radio_extras_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function count(s) local n = 0; for _, p in ipairs(PRINTED) do if p:find(s, 1, true) then n = n + 1 end end; return n end
local function modFn(id, src) return assert(loadstring("return " .. src, "@C:/Z/mods/" .. id .. "/42/media/lua/client/x.lua"))() end
local function gameFn(src) return assert(loadstring("return " .. src, "@E:/Game/media/lua/client/RadioCom/x.lua"))() end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local CLOCK, ACTIVE
local function fresh(active, withMod)
    CLOCK, ACTIVE, PRINTED = 1000, active, {}
    require = function() end
    instanceof = function(v, c) if type(v) == "table" then return v.class == c end return c == "LuaClosure" end
    getFilenameOfClosure = function(fn) return (debug.getinfo(fn, "S").source:gsub("^@", "")) end
    getActivatedMods = function() return jlist(ACTIVE) end
    getModInfoByID = function(id)
        id = id:gsub("^\\", "")
        return { getDir = function() return "C:/Z/mods/" .. id end, getName = function() return id end, getId = function() return id end }
    end
    getFileReader, getFileWriter = function() end, function() end
    getTimestampMs = function() return CLOCK end
    getText, getTextOrNull = function(k) return k end, function(k) return k end
    getSpecificPlayer = function(n) return "player " .. n end
    getZomboidRadio = function() return { getChannelName = function(_, c) return c == 98000 and "NNR Radio" or nil end } end
    local gs = {}
    Events = { OnGameStart = { Add = function(f) gs[#gs + 1] = f end }, OnTick = { Add = function() end, Remove = function() end }, OnMainMenuEnter = { Add = function() end } }
    RWMGeneral = {
        addInfoLine = function(s, p, l) table.insert(s.infoLines, { prefix = p, line = l }) end,
        setInfoLines = gameFn([[function(self)
            self.infoLines = {}
            local dd = self.deviceData
            self:addInfoLine(getText("IGUI_RadioChannel") .. ":   ", getZomboidRadio():getChannelName(dd:getChannel()) or getText("IGUI_RadioUknownChannel"))
            if not dd:getIsTelevision() then self:addInfoLine(getText("IGUI_RadioFrequency") .. ":   ", "98 MHz") end
        end]]) }
    RWMChannelTV = { readPresets = gameFn([[function(self)
        self.comboBox.options = {}
        self.presets = self.deviceData:getDevicePresets():getPresets()
        for i = 0, self.presets:size() - 1 do self:addComboOption(self.presets:get(i)) end
    end]]) }
    ZeD = { logOnce = function() error("a mod's error went to ZeD.logOnce (safe mode)") end }
    if withMod then withMod() end
    for _, f in ipairs({ "ZeD_StepAside.lua", "ZeD_RadioExtras.lua" }) do assert(loadfile(ROOT .. f))() end
    for _, f in ipairs(gs) do f() end
    return ZeD.RadioExtras
end
local function set(ch, tv)
    local pres = { "one" }
    local dd = { ch = ch, pres = pres, getChannel = function(s) return s.ch end, getIsTelevision = function() return tv == true end,
        getDevicePresets = function() return { getPresets = function() return jlist(pres) end, addPreset = function(_, n) pres[#pres + 1] = n end } end }
    return { class = "InventoryItem" }, dd
end
local function names(id, src) return function() RWMGeneral.setInfoLines = modFn(id, src)(RWMGeneral.setInfoLines) end end

-- none
local RX = fresh({ "ZeD_UI", "Other" })
local dev, dd = set(112200)
ok(RX.name(dev, dd) == nil and #RX.lines(dev, dd) == 0, "no mod: the game's name, no rows")
local tvd, tvdd = set(203, true)
RX.presets(tvd, tvdd)
ok(#tvdd.pres == 1, "no mod: the TV's channels as they are")

-- a channel's name
RX = fresh({ "ZeD_UI", "Name" }, names("Name", [[function(old) return function(self)
    old(self)
    if self.deviceData:getChannel() ~= 112200 then return end
    for _, l in ipairs(self.infoLines) do if l.prefix == "IGUI_RadioChannel:   " then l.line = "Weather Network" end end
end end]]))
ok(RX.name(dev, dd) == "Weather Network", "a mod's name for a channel", RX.name(dev, dd))
ok(#RX.lines(dev, dd) == 0, "the game's own lines are not rows")
dd.ch = 98000
ok(RX.name(dev, dd) == nil, "tuned away: the game's name at once")

-- lines of its own
SONG, RUNS = "Song One", 0
RX = fresh({ "ZeD_UI", "Song" }, names("Song", [[function(old) return function(self)
    old(self)
    RUNS = RUNS + 1
    if self.width < 50 or not self.player then error("no window") end
    self:addInfoLine("RDS: ", "Now Playing...")
    self:addInfoLine("The Ba", "nd  ")
    self:addInfoLine(" ", "")
    self:addInfoLine("", SONG)
end end]]))
local l = RX.lines(dev, dd)
ok(table.concat(l, "|") == "RDS: Now Playing...|The Band|Song One", "a mod's lines: joined, blank ones left out", table.concat(l, "|"))
RX.lines(dev, dd); RX.name(dev, dd)
ok(RUNS == 1, "read at most every half second", RUNS)
SONG = "Song Two"
CLOCK = CLOCK + 600
ok(RX.lines(dev, dd)[3] == "Song Two", "and again after")

-- an error
RX = fresh({ "ZeD_UI", "Bad" }, names("Bad", "function(old) return function(self) RUNS = RUNS + 1; error('radio broke') end end"))
RUNS = 0
for _ = 1, 8 do CLOCK = CLOCK + 600; RX.lines(dev, dd) end
ok(RUNS == 3 and count("radio broke") == 1, "a mod's error: three tries, said once", RUNS)

-- the TV's channels
RX = fresh({ "ZeD_UI", "Chan" }, function()
    RWMChannelTV.readPresets = modFn("Chan", [[function(old) return function(self)
        self.presets = self.deviceData:getDevicePresets():getPresets()
        self:addComboOption(1, "x")
        self.deviceData:getDevicePresets():addPreset("Music TV", 222)
        old(self)
    end end]])(RWMChannelTV.readPresets)
end)
RX.presets(tvd, tvdd)
ok(tvdd.pres[2] == "Music TV", "a channel a mod adds to the TV is on the set")

-- Multi-VHS TVs: the mod's wrapper under ZeD's
local function routes(withMod)
    local S = slurp(ROOT .. "Overrides/RadioWindow.lua")
    local a = assert(S:find("local function modsOwn(", 1, true))
    local b = select(2, S:find("\nend\n", S:find("local function hookActivate()", 1, true), true))
    local went
    ZeD = { Safe = { on = function() return false end }, WorldRoutes = { radio = function() went = "zed"; return true end } }
    ISRadioWindow = { activate = function(_, d) went = (withMod and d.tapes) and "mod" or "game" end }
    TunaMV = withMod and { isMultiVHS = function(d) return d.tapes end } or nil
    assert(loadstring(S:sub(a, b) .. "\nhookActivate()"))()
    return function(d) went = nil; ISRadioWindow.activate("p", d); return went end
end
local go = routes(true)
ok(go({ tapes = true }) == "mod", "a TV of many tapes opens the mod's window")
ok(go({ tapes = false }) == "zed", "any other TV is ZeD's")
ok(routes(false)({}) == "zed", "and without the mod")

-- the wiring
for _, f in ipairs({ "RtvFace.lua", "TwoWayFace.lua", "ZeD_RadioOps.lua" }) do
    ok(slurp(ROOT .. f):find("ZeD.RadioExtras.name(", 1, true), f .. " asks for the name")
end
local rt = slurp(ROOT .. "RadioTab.lua")
ok(rt:find("RX.presets(dev, dd0, win._playerObj)", 1, true) and rt:find("RX.lines(dev, dd, win._playerObj)", 1, true), "the Radio tab asks for the rows and the channels")

print = realPrint
print("radio_extras_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
