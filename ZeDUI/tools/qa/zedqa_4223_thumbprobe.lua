-- ZeDUI/tools/qa/zedqa_4223_thumbprobe.lua  (Nov 30 2026, QA; tag q4223t): MAIN MENU ONLY, pushed through the QA bridge.
-- For Hermit's own save pictures on 42.23 (Build, punch 276): can a mod load a picture it took with
-- TakeFullScreenshot back as a texture? Takes Screenshots/zedqa_thumbprobe.png, then tries getTexture and
-- Texture.getSharedTexture on the file by several path forms; with the first form that loads, loads a big 4K in-game
-- picture (Screenshots/q4223/q4223_guide_clip.png, about 11 MB) and counts the frames until isReady and the slowest
-- frame meanwhile; draws the loaded picture small for one shot (q4223t_drawn). Prints the forms only, never the user
-- folder. The run script removes zedqa_thumbprobe.png and q4223t_drawn.png after.
local TAG = "q4223t"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { f = 0, step = 1 }
local docs = nil
pcall(function() docs = Core.getMyDocumentFolder() end)
say("document folder found " .. tostring(docs ~= nil))

-- the path forms: each turns a name under Screenshots into what it hands the loader
local FORMS = {
    { "getTexture, absolute with backslashes", function(rel) return getTexture(docs .. "\\Screenshots\\" .. rel:gsub("/", "\\")) end },
    { "getTexture, absolute with forward slashes", function(rel) return getTexture((docs:gsub("\\", "/")) .. "/Screenshots/" .. rel) end },
    { "getTexture, Screenshots/<file>", function(rel) return getTexture("Screenshots/" .. rel) end },
    { "Texture.getSharedTexture, absolute with backslashes", function(rel) return Texture.getSharedTexture(docs .. "\\Screenshots\\" .. rel:gsub("/", "\\")) end },
    { "Texture.getSharedTexture, absolute with forward slashes", function(rel) return Texture.getSharedTexture((docs:gsub("\\", "/")) .. "/Screenshots/" .. rel) end },
    { "Texture.getSharedTexture, Screenshots/<file>", function(rel) return Texture.getSharedTexture("Screenshots/" .. rel) end },
}
local function info(tex)
    local w, h, ready = nil, nil, nil
    pcall(function() ready = tex:isReady() end)
    pcall(function() w = tex:getWidth(); h = tex:getHeight() end)
    return w, h, ready
end

local function run()
    S.f = S.f + 1
    local now = getTimestampMs()
    if S.last then local dt = now - S.last; if S.measure and dt > (S.worst or 0) then S.worst = dt end end
    S.last = now
    if S.step == 1 and S.f > 30 then
        local ok, err = pcall(function() getCore():TakeFullScreenshot("zedqa_thumbprobe.png") end)
        say("shot zedqa_thumbprobe.png: " .. tostring(ok) .. (ok and "" or (" | " .. tostring(err))))
        S.step, S.f = 2, 0
    elseif S.step == 2 and S.f > 120 then
        for i, f in ipairs(FORMS) do
            local ok, tex = false, nil
            if docs or i == 3 or i == 6 then ok, tex = pcall(f[2], "zedqa_thumbprobe.png") end
            local w, h, ready = nil, nil, nil
            if ok and tex then w, h, ready = info(tex) end
            say(string.format("load %s: ok %s, texture %s, ready %s, size %sx%s%s", f[1], tostring(ok), tostring(ok and tex ~= nil),
                tostring(ready), tostring(w), tostring(h), (ok or not tex) and "" or (" | " .. tostring(tex))))
            if ok and tex and not S.fi then S.fi, S.tex = i, tex end
        end
        say("first form that gave a texture: " .. tostring(S.fi and FORMS[S.fi][1]))
        S.step, S.f = 3, 0
    elseif S.step == 3 then
        -- the small picture's own readiness, frame by frame (at most 120)
        local w, h, ready = nil, nil, nil
        if S.tex then w, h, ready = info(S.tex) end
        if not S.tex or (ready and w and w > 0) or S.f > 120 then
            say("small picture: ready " .. tostring(ready) .. " after " .. S.f .. " frame(s), size " .. tostring(w) .. "x" .. tostring(h))
            S.okSmall = S.tex ~= nil and ready and w and w > 0
            S.step, S.f = 4, 0
        end
    elseif S.step == 4 then
        if S.fi then
            S.big = nil
            S.measure, S.worst, S.t0 = true, 0, now
            local ok, tex = pcall(FORMS[S.fi][2], "q4223/q4223_guide_clip.png")
            S.big = ok and tex or nil
            say("big picture (q4223/q4223_guide_clip.png, about 11 MB): load call took " .. (getTimestampMs() - now) .. " ms, texture " .. tostring(S.big ~= nil))
        end
        S.step, S.f = 5, 0
    elseif S.step == 5 then
        local w, h, ready = nil, nil, nil
        if S.big then w, h, ready = info(S.big) end
        if not S.big or (ready and w and w > 0) or S.f > 300 then
            say("big picture: ready " .. tostring(ready) .. " after " .. S.f .. " frame(s) and " .. (now - (S.t0 or now)) .. " ms, size "
                .. tostring(w) .. "x" .. tostring(h) .. ", slowest frame meanwhile " .. tostring(S.worst) .. " ms")
            S.measure = false
            S.step, S.f = 6, 0
        end
    elseif S.step == 6 and S.f > 10 then
        local tex = S.big or S.tex
        if tex then
            local p = ISPanel:new(80, 80, 640, 360)
            p:initialise()
            p.backgroundColor = { r = 0, g = 0, b = 0, a = 1 }
            p.render = function(self) self:drawTextureScaledAspect(tex, 0, 0, self.width, self.height, 1, 1, 1, 1) end
            p:addToUIManager()
            p:setAlwaysOnTop(true)
            S.panel = p
        end
        S.step, S.f = 7, 0
    elseif S.step == 7 and S.f > 30 then
        if S.panel then pcall(function() getCore():TakeFullScreenshot("q4223t_drawn.png") end); say("shot q4223t_drawn (the loaded picture drawn small, top left)") end
        S.step, S.f = 8, 0
    elseif S.step == 8 and S.f > 30 then
        if S.panel then pcall(function() S.panel:removeFromUIManager() end) end
        say((S.okSmall and "VERDICT PASS 1" or "VERDICT FAIL 1"))
        S.step, S.f = 9, 0
    elseif S.step == 9 and S.f > 3 then
        Events.OnFETick.Remove(run)
        say("DONE")
    end
end
Events.OnFETick.Add(run)
