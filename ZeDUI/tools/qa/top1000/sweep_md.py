import sys, os, re, csv, collections
# Writes the sweep's results section into the audit .md (Nov 29 2026, QA), between two marker lines, from the CSV's
# result columns (sweep_report.py) and the ZeD-side findings file.
#   sweep_md.py <zed_findings.md> <build hash>
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sweep
FIND, HASH = sys.argv[1], sys.argv[2]
MD = sweep.CSV[:-4] + ".md"
rows = list(csv.DictReader(open(sweep.CSV, encoding="utf-8-sig")))
cnt = collections.Counter(r["zed_result"] for r in rows)
link = lambda r: "[%s](https://steamcommunity.com/sharedfiles/filedetails/?id=%s)" % (r["name"].replace("|", "/").replace("[", "(").replace("]", ")"), r["workshop_id"])
cell = lambda s: (s or "").replace("|", "/").replace("\n", " ")
subs = lambda r: int(r["subscribers"] or 0)
ORDER = ["Supported, loads with no errors", "Supported, loads (the mod's own errors)", "Loads with no errors", "Loads (the mod's own errors)",
         "Conflict", "Problem with ZeD", "Errors, not yet compared with ZeD off", "Breaks the game on 42.22", "Did not load", "Not testable", "Not tested"]
L = ["<!-- sweep results: begin -->", "## Tested with ZeD in game (Nov 28-29 2026, QA)", "",
     "Every entry was turned on in the QA save with ZeD-GUI last, in batches of about 50, and played through the same "
     "checks the collection run uses: ZeD's start check and step aside, both windows on every tab, the right-click menus, "
     "the Health tab with wounds, Messages and the pause window's Mods page. Where a run logged Lua errors, the same "
     "mods ran again with ZeD off. An error that shows with ZeD off too is the mod's own; one that shows only with ZeD "
     "on is a problem with ZeD. Build " + HASH + ", game 42.22.2, 4K. The CSV's columns zed_result, tested_mod, "
     "result_note and tested_on hold each entry's result.", "",
     "| Result | Entries |", "|---|---|"]
for k in ORDER + sorted(set(cnt) - set(ORDER)):
    if cnt.get(k):
        L.append("| %s | %d |" % (k, cnt[k]))
# (Hermit, Nov 29 2026: "We can't say that it's compatible if you haven't checked.")
L += ["", "Loads with no errors means it loaded and ran beside ZeD through those checks with no Lua error from ZeD's "
      "side. It does not mean the mod's own parts were seen working: a mod that draws in a game window ZeD replaces "
      "(the inventory, for one) can load with no errors and still not show. Say \"compatible\" or \"works with\" "
      "only for a mod checked in the game. The mod's own errors means it logs Lua errors on 42.22 whether ZeD is "
      "on or off.", ""]


def table(title, pick, cols=("note",), limit=None, intro=None):
    rs = sorted([r for r in rows if pick(r)], key=lambda r: -subs(r))
    if not rs:
        return
    L.append("### %s (%d)" % (title, len(rs)))
    L.append("")
    if intro:
        L.extend([intro, ""])
    L.append("| # | Mod | Subscribers | What happens |")
    L.append("|---|---|---|---|")
    for r in rs[:limit] if limit else rs:
        L.append("| %s | %s | {:,} | %s |".format(subs(r)) % (r["n"], link(r), cell(r["result_note"])[:300]))
    if limit and len(rs) > limit:
        L.append("")
        L.append("(%d more in the CSV.)" % (len(rs) - limit))
    L.append("")


table("Conflicts", lambda r: r["zed_result"] == "Conflict")
table("Problems with ZeD", lambda r: r["zed_result"] == "Problem with ZeD")
table("Breaks the game on 42.22, with or without ZeD", lambda r: r["zed_result"] == "Breaks the game on 42.22")
table("Did not load", lambda r: r["zed_result"] == "Did not load")
table("Errors not yet compared with ZeD off", lambda r: r["zed_result"].startswith("Errors, not yet"))
table("Not testable here", lambda r: r["zed_result"] == "Not testable", limit=60,
      intro="Mostly Java mods (they need ZombieBuddy's files copied into the game's folder by hand), mods made only for "
            "other game versions, and items gone from Steam.")
table("Loads, with the mod's own errors (the 40 most subscribed)", lambda r: r["zed_result"].endswith("(the mod's own errors)"), limit=40)
if os.path.isfile(FIND):
    L += ["### What the sweep found on ZeD's side", ""]
    for ln in open(FIND, encoding="utf-8"):
        if re.match(r"^\d+\.", ln):
            L.append(ln.rstrip())
    L.append("")
L.append("<!-- sweep results: end -->")
t = open(MD, encoding="utf-8").read()
blk = "\n".join(L) + "\n"
if "<!-- sweep results: begin -->" in t:
    t = re.sub(r"<!-- sweep results: begin -->.*?<!-- sweep results: end -->\n", lambda m: blk, t, flags=re.S)
else:
    k = t.index("## The 50 most subscribed")
    t = t[:k] + blk + "\n" + t[k:]
# (the audit's own lists from before the sweep stay, marked as such)
t = t.replace("## Where ZeD stands\n", "## Where ZeD stood before the sweep (Nov 28)\n", 1)
t = t.replace("## The 50 most subscribed with no support file and no test", "## Before the sweep: the 50 most subscribed with no support file and no test", 1)
open(MD, "w", encoding="utf-8", newline="\n").write(t)
print(dict(cnt))
