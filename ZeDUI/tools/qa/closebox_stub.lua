-- ZeDUI/tools/qa/closebox_stub.lua
-- For the sims that stub ZeD.Atoms: puts the REAL close-box rect, hit and pop-out functions (AtomExtensions.lua,
-- closeBoxRect .. popCloseUp; Dec 1 2026) on the stub table, so ZeD_Window's title bar and the pop-outs run as in game.
-- drawCloseBox stays the sim's own (a no-op when it has none); T.closeBoxSz, T.px and T.sp.sm get defaults if unset.
--   dofile(ROOT .. "ZeDUI/tools/qa/closebox_stub.lua")(ROOT)
return function(ROOT)
    local f = assert(io.open(ROOT .. "42/media/lua/client/ZeD/AtomExtensions.lua", "rb"))
    local src = f:read("*a"):gsub("\r\n", "\n")
    f:close()
    local a = src:find("function ZeD.Atoms.closeBoxRect(", 1, true)
    local b = src:find("function ZeD.Atoms.popCloseUp(", 1, true)
    local e = b and src:find("\nend\n", b, true)
    assert(a and e, "closebox_stub: the close-box block is not in AtomExtensions.lua")
    ZeD.Atoms = ZeD.Atoms or {}
    ZeD.Atoms.drawCloseBox = ZeD.Atoms.drawCloseBox or function() end
    ZeD.T = ZeD.T or {}
    local T = ZeD.T
    T.closeBoxSz = T.closeBoxSz or 13
    T.px = T.px or function(n) return n end
    T.sp = T.sp or {}
    T.sp.sm = T.sp.sm or 4
    assert(loadstring(src:sub(a, e + 4), "=AtomExtensions.lua (close box)"))()
end
