-- ZeDUI/tools/qa/fx_look.lua  (Dec 22 2026, QA): a picture of every tab of both windows in the language the game runs in, for
-- the eye: words cut short, words over words. Two tabs a picture, zqa_look_<language>_<n>_<left tab>_<right tab>.png. It checks
-- only that each tab opens and that every window is on the screen. zedqa_prelude.lua and rt_kit.lua first; -Language on the runner.
if not RT then error("fx_look: rt_kit.lua first") end
local Q = RT.make("fx_look")
Q.maxMs = 240000
local S = {}
Q.step(1, function()
    ZEDQA_HOME("fx_look")
    S.was = RT.isOpen()
    RT.pairOpen()
    S.lang = tostring(Translator.getLanguage():name())
end)
Q.step(60, function()
    S.char, S.world = RT.tabs(RT.charStrip()), RT.tabs(RT.worldStrip())
    S.cw, S.ww = RT.cw()._activeTab, RT.ww()._activeTab
    Q.check(#S.char >= 5 and #S.world >= 5, "set-up: both windows offer their tabs", S.lang .. ": " .. table.concat(S.char, " ") .. " | " .. table.concat(S.world, " "))
end)
for n = 1, 12 do
    local a, b
    Q.step(4, function()
        a, b = S.char[n], S.world[n]
        if not (a or b) then return end
        local okA, okB = a == nil or RT.charTab(a), b == nil or RT.worldTab(b)
        Q.check(okA and okB, "tab " .. n .. " of each window opens", tostring(a) .. " " .. tostring(okA) .. ", " .. tostring(b) .. " " .. tostring(okB))
    end)
    Q.step(150, function()
        if not (a or b) then return end
        RT.bounds(Q, tostring(a) .. " and " .. tostring(b))
        getCore():TakeFullScreenshot("zqa_look_" .. S.lang .. "_" .. n .. "_" .. tostring(a) .. "_" .. tostring(b) .. ".png")
    end)
    Q.step(30, function() end)
end
Q.mark()
Q.step(4, function()
    RT.charTab(S.cw)
    RT.worldTab(S.ww)
    if not S.was then RT.pairShut() end
end)
Q.start()
