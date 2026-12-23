-- ZeDUI/tools/qa/mu_lsfolder.lua  (Dec 22 2026, QA; tag lsg): MAIN MENU ONLY, ZeD with Lifestyle: Hobbies. The Lifestyle
-- folder without the real mouse (lifestyle_folder.lua needs it): what the pointer would pick is handed to the window, all
-- else is the window's and the mod's own. The slideshow and its pace against the mod's (a new picture about every three
-- seconds), a picture shown before it has loaded, Art's secret picture, the disco ball out of the folder to the foot of
-- the screen and up again, Escape. grep "ZEDQA lsg". Pictures zqa_lsg_NN.
local tag = "lsg"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local LM = ZeD and ZeD.ModSupport and ZeD.ModSupport.LifestyleMenu
local passes, fails = 0, 0
local function check(ok, what, d) if ok then passes = passes + 1 else fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or "")) end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local e0, shotN = errs(), 0
local function shot(n) shotN = shotN + 1; getCore():TakeFullScreenshot("zqa_lsg_" .. shotN .. "_" .. n) end
local function win() return MM.root and MM.root.lifestyleWin end
local function main() return MainScreen and MainScreen.instance end
local function ready(t) local r = true; pcall(function() r = t:isReady() end); return r end
local X = { want = nil }
local steps = {}
local function st(n, f) steps[#steps + 1] = { n, f } end
-- watch the slideshow for ms: each new picture's time, and how many drawn frames it was not loaded yet
local function watch(theme, ms)
    st(1, function() X.want = theme; X.t0 = getTimestampMs(); X.n, X.at, X.late, X.lateF, X.seen, X.fr = nil, {}, 0, 0, {}, 0 end)
    st(1, function()
        local P, now = LM.P, getTimestampMs()
        X.fr = X.fr + 1
        if P then
            if P.n ~= X.n then X.n = P.n; X.at[#X.at + 1] = now; X.seen[P.n] = true; X.wasLate = false end
            if P.tex and not ready(P.tex) then X.lateF = X.lateF + 1; if not X.wasLate then X.wasLate = true; X.late = X.late + 1 end end
        end
        if now - X.t0 < ms then return "again" end
        local k = 0; for _ in pairs(X.seen) do k = k + 1 end
        X.gap = (#X.at > 1) and (X.at[#X.at] - X.at[1]) / (#X.at - 1) / 1000 or nil
        say(theme .. ": " .. #X.at .. " pictures in " .. string.format("%.1f", (now - X.t0) / 1000) .. " s, " .. k .. " different; one every " .. (X.gap and string.format("%.2f", X.gap) or "?") .. " s; not loaded yet when first shown: " .. X.late .. " (" .. X.lateF .. " drawn frames in all); " .. X.fr .. " ticks")
    end)
end
st(30, function() MM.openLifestyle() end)
st(60, function()
    local w = win()
    check(MM.view == "lifestyle" and w and w:isVisible(), "the Lifestyle folder opens", MM.view)
    w.wanted = function() return X.want end     -- (in place of the pointer, for this run)
    check(LM.P == nil, "nothing plays with nothing pointed at"); shot("folder")
end)
watch("music", 12000)
st(1, function()
    check(LM.P and LM.P.k == "music" and LM.P.tex ~= nil, "pointed at Music, its pictures show", LM.P and LM.P.k)
    check(X.gap ~= nil and X.gap >= 2 and X.gap <= 5, "a new picture about every three seconds, as the mod has it", X.gap and string.format("one every %.2f s", X.gap)); shot("music")
end)
watch("home", 12000)
st(1, function() check(LM.P and LM.P.k == "home", "over to Home, its pictures show", LM.P and LM.P.k) end)
st(1, function() X.want = nil end)
st(30, function()
    check(LM.P == nil, "off them it stops")
    local b = main().bubble_art; X.art = tostring(b and b.texture and b.texture:getName())
    for _ = 1, 12 do win():press("art") end
end)
st(30, function() local b = main().bubble_art; check(tostring(b.texture:getName()):find("bubble_ee", 1, true) ~= nil, "twelve presses on Art bring the mod's secret picture", X.art .. " -> " .. tostring(b.texture:getName())); shot("art") end)
local function ballY() return main().bubble_disco:getY() end
local function rest(what)
    st(1, function() X.t0 = getTimestampMs(); X.top, X.low = ballY(), ballY() end)
    st(1, function()
        local b = main().bubble_disco; local y = b:getY()
        if y < X.top then X.top = y end; if y > X.low then X.low = y end
        if not b.grounded and getTimestampMs() - X.t0 < 25000 then return "again" end
        X.foot = main():getHeight() - b:getHeight() - 5
        say(what .. ": from the top at " .. X.top .. " to " .. y .. " (the foot is " .. X.foot .. ") in " .. string.format("%.1f", (getTimestampMs() - X.t0) / 1000) .. " s; lies still " .. tostring(b.grounded) .. "; size " .. b:getWidth() .. "x" .. b:getHeight())
        X.rest = y
    end)
end
st(20, function() win():press("disco"); check(LM.ballOut() and main().bubble_disco:isVisible(), "Disco throws the ball out of the folder", ballY()); X.from = ballY() end)
st(20, function() shot("ball_falls") end)
rest("thrown")
st(1, function() check(X.rest == X.foot, "it falls and lies at the foot of the screen", X.from .. " -> " .. X.rest); shot("ball_rests"); win():press("disco") end)
rest("thrown again")
st(1, function() check(X.top < X.foot - 100 and X.rest == X.foot, "Disco again throws it up from where it lies, and it falls back", "top " .. X.top .. ", foot " .. X.foot) end)
st(10, function() X.want = "disco" end)
st(60, function() check(LM.P and LM.P.k == "disco", "Disco's pictures show with the ball out", LM.P and LM.P.k); X.want = nil; win():keyEscape() end)
st(40, function()
    check(MM.view ~= "lifestyle" and LM.P == nil, "Escape closes the folder, nothing plays", MM.view); win().wanted = nil
    say("errors new: " .. (errs() - e0) .. "; end: " .. passes .. " pass, " .. fails .. " fail")
end)
local i, n, on = 1, 0, nil
on = function()
    n = n + 1
    local s = steps[i]
    if not s then Events.OnFETick.Remove(on); say("DONE"); return end
    if n < s[1] then return end
    local ok, r = pcall(s[2])
    if ok and r == "again" then return end
    n, i = 0, i + 1
    if not ok then fails = fails + 1; say("ERR step " .. (i - 1) .. ": " .. tostring(r)) end
end
if not MM or not LM or getPlayer() ~= nil then say("NOTE main menu only, with Lifestyle"); say("DONE") else Events.OnFETick.Add(on) end
