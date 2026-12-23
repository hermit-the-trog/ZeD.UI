-- ZeDUI/qa/bughunt_20261222/pz_tostring.lua  (Dec 22 2026, QA): for a sim on plain Lua 5.1, LUA_INIT=@<this file> gives it the game's tostring.
-- the game's tostring of a table: its address and what it holds (one level), as KahluaTableImpl writes it
local raw, mt, next, type, rawget, table = tostring, getmetatable, next, type, rawget, { concat = table.concat }
function tostring(v)
    if type(v) ~= "table" then return raw(v) end
    local m = mt(v)
    if type(m) == "table" and rawget(m, "__tostring") then return raw(v) end
    local t = {}
    for k, x in next, v do t[#t + 1] = raw(k) .. "=" .. (type(x) == "string" and x or raw(x)) end
    return raw(v) .. "{ " .. table.concat(t, ", ") .. " }"
end
