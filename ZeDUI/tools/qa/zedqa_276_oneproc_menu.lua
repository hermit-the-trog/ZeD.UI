-- ZeDUI/tools/qa/zedqa_276_oneproc_menu.lua  (Dec 1 2026, QA; tag q276m): AT THE MAIN MENU, after a save and exit in the
-- same game process (zedqa_276_oneproc.ps1 sends it with ZEDQA_TH_ROUND = 1 or 2 set before it). What ZeD shows for the
-- throwaway save: the Continue card's picture and the Load preview's (SaveAccess.thumb), each drawn at 256 px at a
-- fixed place (20,20 and 300,20) for the picture q276m_round<N>.png, which the script compares with that round's
-- thumb.png. Round 1 then continues the save (the game's own continueLatestSave). grep "ZEDQA q276m".
local TAG = "q276m"
local R = ZEDQA_TH_ROUND or 0
local function say(s) print("ZEDQA " .. TAG .. " round " .. R .. ": " .. tostring(s)) end
if getPlayer and getPlayer() ~= nil then return end   -- (sent until it runs: in game it waits for the menu)
if _G["ZEDQA_TH_MENU" .. R] then return end
_G["ZEDQA_TH_MENU" .. R] = true
local MM = ZeD and ZeD.MainMenu
local SA = ZeD and ZeD.SaveAccess
local key = "Sandbox" .. getFileSeparator() .. "ZeD-Shots-Thumb"
pcall(function() if MM.view ~= "main" then MM.showView("main") end; MM.refresh() end)
local c = nil
pcall(function() c = MM.continueInfo() end)
local card = c and c.thumb
local load = nil
pcall(function() load = SA.thumb(key) end)
local function w(t) local v = nil; pcall(function() if t and t:isReady() then v = t:getWidth() end end); return v end
say("PASS? the Continue card is the throwaway save: " .. tostring(c and c.title))
say("the Continue card's picture: " .. (card and ("a texture " .. tostring(w(card))) or "none"))
say("the Load preview's picture: " .. (load and ("a texture " .. tostring(w(load))) or "none"))
local panel = ISPanel:new(0, 0, 580, 300)
panel.backgroundColor = { r = 0, g = 0, b = 0, a = 1 }
function panel:render()
    ISPanel.render(self)
    if card then self:drawTextureScaled(card, 20, 20, 256, 256, 1, 1, 1, 1) end
    if load then self:drawTextureScaled(load, 300, 20, 256, 256, 1, 1, 1, 1) end
end
panel:initialise(); panel:addToUIManager(); panel:setAlwaysOnTop(true)
local n = 0
local function tick()
    n = n + 1
    if n == 40 then
        pcall(function() getCore():TakeFullScreenshot("q276m_round" .. R .. ".png") end)
        say("picture q276m_round" .. R)
    elseif n == 160 then
        panel:removeFromUIManager()
        Events.OnFETick.Remove(tick)
        if R == 1 then
            say("continuing the save")
            pcall(function() MainScreen.continueLatestSave("Sandbox", "ZeD-Shots-Thumb") end)
        end
        say("DONE")
    end
end
Events.OnFETick.Add(tick)
