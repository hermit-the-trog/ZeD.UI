"""Kahlua guard (Nov 8 2026): the game's Lua (Kahlua) lacks functions real Lua 5.1 has, so a sim on real Lua can pass
code that fails in game. Beta 8 shipped three next() calls to QA that way. This scans ZeD's game Lua for calls to
globals Kahlua does not have and exits 1 if any are found. Run it with the sims: python -I kahlua_guard.py
--path DIR scans another folder of game Lua instead (the mods built from ZeD-GUI's files, products/<mod>/42/media/lua),
relative to the current folder or absolute."""
import os, re, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "42", "media", "lua")
if "--path" in sys.argv:
    i = sys.argv.index("--path")
    if i + 1 >= len(sys.argv):
        print("kahlua_guard: --path needs a folder")
        sys.exit(2)
    ROOT = os.path.abspath(sys.argv[i + 1])
    if not os.path.isdir(ROOT):
        print("kahlua_guard: no folder %s" % ROOT)
        sys.exit(2)
MISSING = ["next"]   # add others as they are found (verify against the game first)
pat = re.compile(r"(?<![\w.:])(%s)\s*\(" % "|".join(MISSING))
MULTI = re.compile(r"(?<![\w.:])tonumber\s*\(\s*(ZeD\.API|API)\.call\s*\(")   # functions that return two values
MADE = re.compile(r"^([A-Za-z_][\w.]*)\s*=\s*(?!nil\b)\S")   # a table made at the file's top level
METHOD = re.compile(r"^function\s+([A-Za-z_][\w.]*)[:.]\w+\s*\(")
bad, seen = [], 0
for d, _, fs in os.walk(ROOT):
    for f in fs:
        if not f.endswith(".lua"):
            continue
        p = os.path.join(d, f)
        seen += 1
        # A method on a table the file makes further down: the file stops at that line in game, and a sim that
        # stubs the table never sees it (QA, Dec 11 2026: ZeD_MMServer:fillWorkshop above its derive, an all-black
        # Manage settings screen).
        lines = open(p, encoding="utf-8", errors="replace").read().split("\n")
        made = {}
        for n, line in enumerate(lines, 1):
            m = MADE.match(line)
            if m and m.group(1) not in made:
                made[m.group(1)] = n
        for n, line in enumerate(lines, 1):
            m = METHOD.match(line)
            if m and m.group(1) in made and n < made[m.group(1)]:
                bad.append("%s:%d: %s defined before line %d makes %s" % (os.path.relpath(p, ROOT), n, line.strip(), made[m.group(1)], m.group(1)))
        for n, line in enumerate(open(p, encoding="utf-8", errors="replace"), 1):
            code = line.split("--", 1)[0]
            # Kahlua's tonumber takes a nil second argument as a base and throws on a number, so a call that returns
            # two values must sit in its own parentheses inside tonumber (QA batch 1, Nov 24 2026: ZeD.API.call).
            if pat.search(code) or MULTI.search(code):
                bad.append("%s:%d: %s" % (os.path.relpath(p, ROOT), n, line.strip()))
for b in bad:
    print("KAHLUA:", b)
print("kahlua_guard: %d files, %d lines the game's Lua can't run" % (seen, len(bad)))
print("RESULT:", "FAIL" if bad or not seen else "PASS")      # (Dec 22 2026: a folder with no Lua in it passed)
sys.exit(1 if bad or not seen else 0)
