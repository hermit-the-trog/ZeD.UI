-- ZeDUI/tools/qa/zedqa_thumb_probe_game.lua  (Dec 1 2026, QA; tag q276t): THE IN-GAME HALF of zedqa_thumb_probe.lua (the runner keeps main menu code out of in-game scripts). the game's own square save picture on 42.23
-- (Saves/<mode>/<world>/thumb.png, 256x256, world only), for Hermit's question "can the save picture be the world only,
-- cropped square?" (Build's probe request). Runs in game AND at the main menu (zedqa_276_oneproc.ps1 -Probe: the game,
-- the game's own Exit, then the menu, one process). Each place: does fileExists say yes, does getTexture load it from
-- ZeD's code. At the menu also: the texture loaded in game is drawn (picture q276t_menu_before), then Texture.reload
-- (q276t_menu_after); the wrapper compares both with the file the Exit wrote. grep "ZEDQA q276t".
local TAG = "q276t"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local inGame = getPlayer and getPlayer() ~= nil
local where = inGame and "in game" or "at the menu"
local sep = getFileSeparator()
local docs = nil
pcall(function() docs = Core.getMyDocumentFolder() end)
local key = "Sandbox" .. sep .. "ZeD-QA"
local path = tostring(docs) .. sep .. "Saves" .. sep .. key .. sep .. "thumb.png"
say(where .. ": path <docs>" .. sep .. "Saves" .. sep .. key .. sep .. "thumb.png")
local okF, ex = pcall(function() return fileExists(path) end)
say(where .. ": fileExists " .. tostring(okF) .. " " .. tostring(ex))
local okT, tex = pcall(function() return getTexture(path) end)
local w, h = nil, nil
pcall(function() if tex then w, h = tex:getWidth(), tex:getHeight() end end)
say(where .. ": getTexture " .. tostring(okT) .. " " .. (tex and ("a texture " .. tostring(w) .. "x" .. tostring(h)) or ("nil " .. tostring(okT and "" or tex))))
local refused = false
pcall(function() refused = ZeD.Compat.refuses("getTextureFromSaveDir") end)
say(where .. ": getTextureFromSaveDir refused to mods: " .. tostring(refused))

-- (the runner wants DONE from a tick, not from the file's own run)
local function done() Events.OnRenderTick.Remove(done); say("DONE") end
Events.OnRenderTick.Add(done)
