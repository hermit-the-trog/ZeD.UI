-- ZeDUI/tools/qa/collections/look_optionpages.lua  (Dec 23 2026, Build; tag lok): punch 353, B11. Options' own pages, Button map
-- and test and Game sounds: the first page's Find field lay over their first line. Off there, back after.
-- Pictures look_optionpages_<size>_<pad|sounds|back>.png.
--   py -3 whole_run.py 0 --look look_optionpages --menu --wait 15 --gamecam [--small]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local MM = ZeD.MainMenu
local steps, i, at, fails = {}, 1, getTimestampMs(), 0
local size0 = ZeD.currentSize
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function check(ok, name, d) if not ok then fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "")) end
local function vwin(view) for _, rv in ipairs(MM.views) do if rv.view == view then return MM.root[rv.field] end end end
local function shot(name) step(300, function() getCore():TakeFullScreenshot("look_optionpages_" .. name .. ".png") end); step(2500, function() end) end
for _, size in ipairs({ "small", "large" }) do
    step(300, function() MM.showView("main"); ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size) end)
    step(1200, function() MM.showView("options") end)
    for _, sub in ipairs({ "pad", "sounds" }) do
        step(1200, function() local w = vwin("options"); check(w and w.find and w.find:isVisible() == true, "the first page has its Find field"); w:openSub(sub) end)
        step(1200, function() local w = vwin("options"); check(w.sub == sub and w.find:isVisible() == false, sub .. ": no Find field over it", tostring(w.sub)) end)
        shot(size .. "_" .. sub)
        step(300, function() vwin("options"):closeSub() end)
    end
    step(900, function() local w = vwin("options"); check(w.sub == nil and w.find:isVisible() == true, "back, with its Find field") end)
    shot(size .. "_back")
end
step(500, function()
    MM.showView("main"); ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size0)
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local tick
tick = function()
    local s = steps[i]
    if not s then Events.OnFETick.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnFETick.Add(tick)
say("start, scale " .. ZeD.T.scale .. ", " .. #steps .. " steps")
