-- ZeDUI/tools/qa/tv_pictures_sim.lua  (1.2, Dec 11 2026): a mod's own picture on ZeD's TV screens
-- (ZeD_RadioExtras.lua's RX.addPicture / RX.picture, ModSupport/TVRadio_ReInvented.lua, RtvFace.lua's drawScreen),
-- no game running. A stand-in for TV & Radio ReInvented's RWMMergedTV picks a clip by channel as the mod does.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/tv_pictures_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local FRAMES
local function clip(name) return { name = name, RenderFrame = function() FRAMES = FRAMES + 1 end } end
local function fresh(active, withMod)
    PRINTED, FRAMES = {}, 0
    require = function() end
    getActivatedMods = function() return jlist(active) end
    getFilenameOfClosure = function() return nil end
    getTexture = function(p) return p == "media/ui/TV_and_Radio/noSignal.png" and { name = "noSignal" } or nil end
    getTimestampMs = function() return 0 end
    Events = { OnGameStart = { Add = function() end } }
    ZeD = {}
    RWMMergedTV = nil
    if withMod then withMod() end
    for _, f in ipairs({ "ZeD_StepAside.lua", "ZeD_RadioExtras.lua", "ModSupport/TVRadio_ReInvented.lua" }) do
        assert(loadfile(ROOT .. f))()
    end
    return ZeD.RadioExtras
end
local function tv(ch, isTv)
    return {}, { ch = ch, getChannel = function(s) return s.ch end, getIsTelevision = function() return isTv ~= false end }
end
-- the mod's class as it is: videos on the class, chooseVideo setting self.video
local function theMod()
    RWMMergedTV = { videos = { ["TV_200.bik"] = clip("TV_200"), ["TV_201.bik"] = clip("TV_201") } }
    function RWMMergedTV:chooseVideo()
        local ch = self.deviceData:getChannel()
        if ch == 200 then self.video = self.videos["TV_200.bik"]
        elseif ch == 201 then self.video = self.videos["TV_201.bik"]
        elseif ch == 666 then error("boom") end
    end
end

-- without the mod: nothing registered, the face asks nothing
local RX = fresh({ "ZeD_UI" })
ok(type(RX.addPicture) == "function", "RX.addPicture exists")
ok(RX.pics and #RX.pics == 0, "no mod: no picture registered")
local dev, dd = tv(200)
ok(RX.picture and RX.picture(dev, dd) == nil, "no mod: ZeD's own screen")

-- with the mod: its clip for the channel, a frame drawn each time asked
RX = fresh({ "ZeD_UI", "TVRadio_ReInvented" }, theMod)
ok(#RX.pics == 1, "the mod registers one picture")
dev, dd = tv(200)
local p = RX.picture(dev, dd)
ok(p and p.name == "TV_200", "channel 200: the mod's clip", p and p.name)
ok(FRAMES == 1, "the clip moves on a frame each time it is drawn", FRAMES)
dd.ch = 201
p = RX.picture(dev, dd)
ok(p and p.name == "TV_201", "a new channel: the mod's next clip")
local dev2, dd2 = tv(999)
p = RX.picture(dev2, dd2)
ok(p and p.name == "noSignal", "no clip for the channel: the mod's no-signal picture")
local dev3, dd3 = tv(200, false)
ok(RX.picture(dev3, dd3) == nil, "a radio: nothing")
ok(RWMMergedTV.video == nil, "the mod's class itself is untouched (each set has its own stand-in)")

-- the mod's errors: said once, left alone after three, never ZeD's safe mode
local dev4, dd4 = tv(666)
for _ = 1, 5 do RX.picture(dev4, dd4) end
local said = 0
for _, l in ipairs(PRINTED) do if l:find("RadioExtras: picture TVRadio_ReInvented", 1, true) then said = said + 1 end end
ok(said == 1, "an error is said once", said)
ok(RX.picture(dev, dd) == nil, "after three errors the mod's picture is left alone")

-- the face asks for it, fitted, before its own screen
local face = slurp(ROOT .. "RtvFace.lua")
ok(face:find("RX.picture(st.dev, st.dd)", 1, true) ~= nil, "RtvFace's screen asks RX.picture")
ok(face:find("RX.pics[1]", 1, true) ~= nil, "RtvFace asks only when something is registered")

print = realPrint
print(string.format("tv_pictures_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
