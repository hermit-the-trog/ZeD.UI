-- ZeDUI/tools/qa/fx_next.lua  (Dec 22 2026, QA): what came after 1.1.8 and 1.2.4, pressed in the running game. In a pause.
--   punch 339, 340  Options over the pause page with ZeD's Nearby loot key changed and not applied: Escape asks, Escape again
--                   keeps editing, Discard changes goes on to the game with the old key. With nothing changed Escape goes at once
-- On 1.1.8 and 1.2.4 the first check fails: the pause page shut and the change was gone. zedqa_prelude.lua and rt_kit.lua first.
if not RT then error("fx_next: rt_kit.lua first") end
local Q = RT.make("fx_next")
Q.maxMs = 120000
local S = { ok = true }
local MM = ZeD.MainMenu
local function up()
    local ms = MainScreen.instance
    return ms ~= nil and ms.inGame and ms:isVisible() and true or false
end
local function esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function press(w, id)
    for _, b in ipairs(w._specs or {}) do if b.id == id and b.fn and not b.disabled then b.fn(); return true end end
    return false
end
local function words()
    local w = MM.pauseOpts
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", key " .. tostring(S.el and S.el.keyCode)
end

Q.step(1, function() ZEDQA_HOME("fx_next"); S.was = RT.isOpen(); RT.pairShut() end)
step(30, function()
    if need(MM.pause ~= nil and MM.pauseOpts ~= nil and not up(), "set-up: the pause page and its Options are there and not up", words()) then esc() end
end)
step(40, function() if need(up(), "set-up: Escape brings the pause page", words()) then MM.openOptions() end end)
step(60, function()
    local opt = ZeD.Settings.nearbyLootKeyOption
    S.el = opt and opt.element
    if not need(MM.pauseView == "options" and type(S.el) == "table", "set-up: Options is up, and the Nearby loot key has its row", words()) then return end
    S.keep = { S.el.keyCode, S.el.shift, S.el.ctrl, S.el.alt }
    local held = {}
    for _, v in ipairs(MainOptions.keyText) do if not v.value and v.keyCode then held[v.keyCode] = true end end
    for _, k in ipairs({ Keyboard.KEY_APOSTROPHE, Keyboard.KEY_SEMICOLON, Keyboard.KEY_BACKSLASH, Keyboard.KEY_SLASH, Keyboard.KEY_EQUALS, Keyboard.KEY_COMMA }) do
        if not S.code and not held[k] then S.code = k end
    end
    MM.pauseOpts:startCapture(S.el)
end)
step(10, function()
    local w = MM.pauseOpts
    if not need(S.code and w.confirm == "key" and w.catcher, "set-up: the row waits for its key, and one is free", words()) then return end
    w.catcher:onKeyRelease(S.code)
    need(S.el.keyCode == S.code and not w.confirm, "set-up: the key is taken", words())
end)
step(20, esc)
step(20, function()
    local w = MM.pauseOpts
    S.asked = Q.check(up() and MM.pauseView == "options" and w.confirm == "back" and S.el.keyCode == S.code, "punch 339, 340: Escape with a changed key not applied asks first", words())
    S.ok = S.asked
end)
step(1, esc)
step(20, function()
    local w = MM.pauseOpts
    Q.check(up() and MM.pauseView == "options" and not w.confirm and S.el.keyCode == S.code, "punch 339: Escape at the question keeps editing, and the change is still there", words())
end)
step(1, esc)
step(20, function()
    getCore():TakeFullScreenshot("zqa_fx_next_escape_asks.png")
end)
step(60, function() need(press(MM.pauseOpts, "confirm:yes"), "set-up: Discard changes is there to press", words()) end)
step(40, function()
    Q.check(not up() and S.el.keyCode == S.keep[1], "punch 339: Discard changes goes on to the game, with the old key", words() .. ", it was " .. tostring(S.keep[1]))
end)
step(20, function() if not up() then esc() end end)
step(40, function() MM.openOptions() end)
step(40, function() if need(up() and MM.pauseView == "options", "set-up: Options up once more", words()) then esc() end end)
step(30, function() Q.check(not up(), "punch 339 (guard): with nothing changed Escape goes back to the game at once", words()) end)

Q.mark()
Q.step(5, function()
    local w, o = MM.pauseOpts, MainScreen.instance and MainScreen.instance.mainOptions
    if S.el and S.keep and S.el.keyCode ~= S.keep[1] then
        S.el.keyCode, S.el.shift, S.el.ctrl, S.el.alt = S.keep[1], S.keep[2], S.keep[3], S.keep[4]
        if o and o.gameOptions then o.gameOptions.changed = false end
    end
    if w and w.confirm then w:setConfirm(false) end
    if up() then esc() end
end)
Q.step(20, function()
    Q.check(not up(), "put back: no pause", words())
    if S.was then RT.pairOpen() end
end)
Q.start()
