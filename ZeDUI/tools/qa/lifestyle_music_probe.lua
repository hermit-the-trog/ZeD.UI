-- ZeDUI/tools/qa/lifestyle_music_probe.lua  (Dec 4 2026, QA; tag lsq): AT THE MAIN MENU, Lifestyle: Hobbies on, ZeD on
-- or off (the same calls either way). Is the mod's menu song heard at all? The mod, pointed at a bubble, saves the
-- music volume, sets it to 0 (to quiet the menu music), then playMusic(its song); ZeD's Lifestyle folder makes the same
-- calls (Build, Dec 4). Here those calls run one at a time with a clock line before each, while ZeDUI's QA sound meter
-- (Windows' own peak meter on the playback device, run beside the game) listens:
--   A. the menu as it is;  B. the music volume 0, nothing started;  C. the volume back;
--   D. the mod's way: the volume 0, then its song;  E. its song stopped, the volume still 0;  F. the volume back;
--   G. its song with the volume up (the song itself is fine);  H. stopped.
-- D louder than B, and E falling back to B, says the song is heard the mod's way; D as quiet as B says the mod's own
-- volume 0 mutes its song too. Needs the game's Music Volume option above 0 (at 0 playMusic plays nothing at all).
-- Run by zedqa_menu_mods_run.ps1 (-NoZeD with lifestyle_van_mods.txt for the mod alone). grep "ZEDQA lsq".
local TAG = "lsq"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local SONG = "GuitarAcoustic06MyOldKentuckyHomeLOOP"   -- the mod's Music bubble song
-- (Dec 4 2026) the menu's own sound under it plays much the same way at every launch, so a run with CONTROL = true
-- (the same timeline, no song) is subtracted from a normal run, bin by bin. Result that day (42.23.0-RC2, ambience
-- off, the Music option 7): where neither run played the song the two still differed by -0.08 to +0.14 per half
-- second, as much as the song added either way, so the meter could not tell heard from silent
-- (qa/regression/2026-12-03_lifestyle_piece5.md, "The music with the game's Music option raised").
local CONTROL = false
local function sm() return getSoundManager() end
local function sound()
    local v, p, n, o = nil, nil, nil, nil
    pcall(function() v = sm():getMusicVolume(); p = sm():isPlayingMusic(); n = sm():getCurrentMusicName() end)
    pcall(function() o = getCore():getOptionMusicVolume() end)
    return "music volume " .. tostring(v) .. ", playing " .. tostring(p) .. ", name " .. tostring(n) .. "; the option " .. tostring(o)
end
local function clock(label) say("clock: " .. label .. " at " .. string.format("%.0f", getTimestampMs())) end
local S = {}

local Q, qi, tNext = {}, 0, nil
local function step(ms, fn) Q[#Q + 1] = { ms = ms, fn = fn } end

step(6000, function()
    S.vol = sm():getMusicVolume()
    say("start: " .. sound())
    clock("A the menu as it is")
end)
step(4000, function() sm():setMusicVolume(0); clock("B the volume 0, nothing started") end)
step(4000, function() sm():setMusicVolume(S.vol); clock("C the volume back") end)
step(4000, function()
    sm():setMusicVolume(0)
    if not CONTROL then sm():playMusic(SONG) end
    clock("D the mod's way, the volume 0 then its song" .. (CONTROL and " (control: no song)" or ""))
end)
step(2500, function() say("D: " .. sound()) end)
step(2500, function() sm():stopMusic(SONG); clock("E its song stopped, the volume still 0") end)
step(4000, function() sm():setMusicVolume(S.vol); clock("F the volume back") end)
step(4000, function()
    if not CONTROL then sm():playMusic(SONG) end
    clock("G its song with the volume up" .. (CONTROL and " (control: no song)" or ""))
end)
step(2500, function() say("G: " .. sound()) end)
step(2500, function() sm():stopMusic(SONG); clock("H stopped") end)
step(3000, function()
    clock("I end")
    sm():setMusicVolume(S.vol)
    say("end: " .. sound())
    say("DONE")
end)

local function tick()
    local now = getTimestampMs()
    if qi == 0 then qi, tNext = 1, now + Q[1].ms end
    local it = Q[qi]
    if not it then Events.OnFETick.Remove(tick); return end
    if now < tNext then return end
    local ok, r = pcall(it.fn)
    if not ok then say("ERR step " .. qi .. ": " .. tostring(r)) end
    if ok and r == "wait" then return end
    qi = qi + 1
    if Q[qi] then tNext = now + Q[qi].ms end
end
Events.OnFETick.Add(tick)
