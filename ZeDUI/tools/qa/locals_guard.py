"""Guard (Dec 11 2026, QA: AnimalsTab.lua used ovState one line before `local ovState = ...`, so the overview indexed a
nil global and ZeD stepped aside). For every ZeD Lua file: a name declared `local NAME =` inside a function that is
read on an earlier line of that same function, at the same or a deeper indent, and is not a global, a parameter or an
earlier local of that name, is reported. A cheap read of the text, not a parser: it flags lines like
    if ovState.x == nil then ... end
    local ovState = win.state
Run from the repo root:  py ZeDUI/tools/qa/locals_guard.py"""
import os, re, sys
ROOT = os.path.join("42", "media", "lua")
fails = []
checked = 0
decl = re.compile(r"^(\s*)local\s+([A-Za-z_][A-Za-z0-9_]*)\s*=")
for dp, _, fs in os.walk(ROOT):
    for f in fs:
        if not f.endswith(".lua"):
            continue
        p = os.path.join(dp, f)
        lines = open(p, encoding="utf8", errors="replace").read().split("\n")
        for i, ln in enumerate(lines):
            m = decl.match(ln)
            if not m:
                continue
            ind, name = len(m.group(1)), m.group(2)
            if ind == 0:
                continue
            checked += 1
            use = re.compile(r"(?<![\w.:])" + re.escape(name) + r"\s*[.\[:]")
            # look back up to 3 lines at the same indent within the block
            for j in range(i - 1, max(-1, i - 4), -1):
                prev = lines[j]
                if not prev.strip() or prev.strip().startswith("--"):
                    continue
                pind = len(prev) - len(prev.lstrip())
                if pind < ind:
                    break
                body = prev.split("--")[0]
                if use.search(body) and not re.search(r"\blocal\b[^=]*\b" + re.escape(name) + r"\b", body) \
                        and not re.search(r"function[^(]*\([^)]*\b" + re.escape(name) + r"\b", body):
                    # an earlier local of the same name further up in the function is fine
                    earlier = any(re.match(r"\s*local\s+(?:[\w, ]*,\s*)?" + re.escape(name) + r"\b", lines[k]) for k in range(max(0, i - 400), j))
                    params = any(re.search(r"function[^(]*\([^)]*\b" + re.escape(name) + r"\b", lines[k]) for k in range(max(0, i - 400), j))
                    if not earlier and not params:
                        fails.append("%s:%d uses %s before its local on line %d" % (p, j + 1, name, i + 1))
                    break
for x in fails:
    print("FAIL " + x)
print("locals_guard: %d locals, %d failed" % (checked, len(fails)))
if checked == 0:
    print("FAIL nothing was read: is this the right folder?")
print("RESULT: " + ("FAIL" if fails or checked == 0 else "PASS"))
sys.exit(1 if fails or checked == 0 else 0)
