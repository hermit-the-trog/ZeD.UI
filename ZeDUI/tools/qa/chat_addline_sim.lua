-- ZeDUI/tools/qa/chat_addline_sim.lua  (Dec 11 2026, 1.2): a line a mod puts straight in the game's chat
-- Ping Items! Friends (3776262249) shows a ping in the chat with ISChat.addLineInChat(message, tabID), not through
-- the game's OnAddMessage event, which is all ZeD's chat window read; on a server under ZeD the ping line was lost.
-- This sim loads the real ZeD_Chat.lua with stand-ins and checks:
--   MOD    a mod's own message (a Lua table with getText) given to ISChat.addLineInChat is a line in ZeD's chat, and
--          the game's own function still gets it
--   ONCE   a message the game's event brings to both ZeD's handler and the wrapped function is one line
--   SAFE   in safe mode the line goes to the game's chat alone
-- Run from the repo root:  lua51 ZeDUI/tools/qa/chat_addline_sim.lua
-- It prints FAIL lines and a last line "chat_addline_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]chat_addline_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function done()
    print("chat_addline_sim: " .. checks .. " checks, " .. failed .. " failed")
    os.exit(failed == 0 and 0 or 1)
end

-- the game's pieces
function getTimestampMs() return 1000 end
function isClient() return true end
function getText(k) return k end
function getCore() return { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end } end
function getPlayer() return nil end
function getFileReader() return nil end
function getFileWriter() return { write = function() end, close = function() end } end
Keyboard, Joypad, JoypadState = { KEY_ESCAPE = 1 }, {}, { players = {} }
local handlers = {}
Events = setmetatable({}, { __index = function(t, k)
    local e = { Add = function(fn) handlers[k] = handlers[k] or {}; table.insert(handlers[k], fn) end, Remove = function() end }
    rawset(t, k, e); return e end })
local gameLines = {}
ISChat = { addLineInChat = function(message, tabID) gameLines[#gameLines + 1] = message end }
local gameAddLine = ISChat.addLineInChat
require = function() end
local safeOn = false
ZeD = { tr = function(k) return k end, trDefaults = function() end, logOnce = function() end,
        Safe = { on = function() return safeOn end, register = function() end } }
-- the class pieces ZeD_Chat.lua derives from at load
local function class() local c = {}; c.__index = c; function c:derive() local d = setmetatable({}, { __index = self }); d.__index = d; return d end; return c end
ZeD_Window, ISPanel, ISUIElement = class(), class(), class()

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local fn, err = loadfile(ROOT .. "42/media/lua/client/ZeD/ZeD_Chat.lua")
check("ZeD_Chat.lua loads", fn, err)
if not fn then done() end
local ok, e2 = pcall(fn)
check("ZeD_Chat.lua runs", ok, e2)
if not ok then done() end
local C = ZeD.Chat
check("ZeD.Chat is there", C and C.lines)
if not (C and C.lines) then done() end

-- MOD
local ping = { text = "Ping: Axe", getText = function(self) return self.text end, getAuthor = function() return nil end }
ISChat.addLineInChat(ping, 0)
check("MOD: the ping is a line in ZeD's chat", #C.lines == 1 and C.lines[1].text == "Ping: Axe", #C.lines)
check("MOD: and the game's chat got it", gameLines[1] == ping)

-- ONCE: the game's event calls ZeD's handler and (registered at the chat's start) the wrapped function
local msg = { getText = function() return "hello" end, getAuthor = function() return "bob" end }
for _, h in ipairs(handlers.OnAddMessage or {}) do h(msg) end
ISChat.addLineInChat(msg, 0)
check("ONCE: the event's message is one line", #C.lines == 2, #C.lines)

-- SAFE
safeOn = true
ISChat.addLineInChat({ getText = function() return "later" end }, 0)
check("SAFE: in safe mode ZeD's chat takes nothing", #C.lines == 2, #C.lines)
check("SAFE: the game's chat still does", #gameLines == 3, #gameLines)
check("the game's own function is kept for a reload", C._origAddLine == gameAddLine)

done()
