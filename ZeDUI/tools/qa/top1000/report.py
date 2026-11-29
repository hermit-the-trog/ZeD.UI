import sys, json, collections, shutil
# The audit's report: ZeDUI/qa/audits/2026-11-28_top1000_b42.md (and the CSV beside it).
D, OUT = sys.argv[1], sys.argv[2]
a = json.load(open(D + "/audit.json", encoding="utf-8"))
rows, excl = a["rows"], a["excluded"]
total = json.load(open(D + "/items.json", encoding="utf-8"))["total_build42"]


def cell(s):
    return str(s).replace("|", "/").replace("\n", " ")


def subs(n):
    return "{:,}".format(n or 0)


st = collections.Counter(r["status"] for r in rows)
kinds = collections.Counter(r["kind"] for r in rows)
ex = collections.Counter(e["why"] for e in excl)
L = []
L.append("# The top 1,000 Build 42 mods against ZeD-GUI's support (Nov 28 2026, QA)")
L.append("")
L.append("Hermit's ask: an honest list of the top 1,000 separate Workshop mods that work with Build 42, vehicle packs "
         "counted as one mod per author, True Music and other mods with add-ons counted as one, no translations; "
         "compared against what ZeD supports and what QA has tested.")
L.append("")
L.append("## How the list was made")
L.append("")
L.append("- Source: the Project Zomboid Workshop's public browse pages, Ready-to-use items with the **Build 42** tag, "
         "Steam's **Most Subscribed** order, read Nov 28 2026. The first 3,000 of %s Build 42 items were read." % "{:,}".format(total))
L.append("- Out: %d translations (the Language/Translation tag, or a translation in the title), %d that say deprecated, "
         "discontinued or obsolete in their title, %d that says Build 41 only." % (ex["translation"], ex["says deprecated"], ex["says Build 41 only"]))
L.append("- One entry each: every author's vehicle packs (Steam's Vehicles tag; an author's car library goes with them, "
         "as KI5's that DAMN Library); True Music with all its packs; an item titled add-on, folded into its base when the base is in the list.")
L.append("- The 1,000 entries reach down to Steam's rank %d." % a["last_steam_rank"])
L.append("- Limits: Build 42 is the author's own tag (a mod can carry it and still be broken on 42.22); Subscribers is "
         "Steam's current count for the entry's best item; Tested means the mod is in one of QA's test lists, not that "
         "it passed there (the past rounds' results are in ZeDUI/qa/regression).")
L.append("")
L.append("## Where ZeD stands")
L.append("")
L.append("| | Entries |")
L.append("|---|---|")
for k, label in [("supported", "ZeD has a support file for it (ModSupport)"), ("tested", "In a QA test list, no support file"),
                 ("installed, untested", "Installed on the QA machine, in no test list"), ("not installed", "Not installed here")]:
    L.append("| %s | %d |" % (label, st[k]))
L.append("")
L.append("Kinds: %d single mods, %d vehicle families, %d add-on families, %d patches, %d add-ons whose base is not in the list." %
         (kinds["mod"], kinds["vehicle family"], kinds["add-on family"], kinds["patch"], kinds["add-on (base not in the list)"]))
L.append("")
L.append("## The 50 most subscribed with no support file and no test")
L.append("")
L.append("| # | Mod | Subscribers | Here | Tags |")
L.append("|---|---|---|---|---|")
n = 0
for r in rows:
    if r["status"] in ("installed, untested", "not installed"):
        n += 1
        L.append("| %d | [%s](https://steamcommunity.com/sharedfiles/filedetails/?id=%s) | %s | %s | %s |" %
                 (r["n"], cell(r["name"]), r["workshop_id"], subs(r["subscribers"]), "installed" if r["status"] == "installed, untested" else "no", cell(r["tags"])))
        if n == 50:
            break
L.append("")
L.append("## For us to settle together")
L.append("")
L.append("These were kept as their own entries, or folded, by the title alone. Each one is a call for Hermit.")
L.append("")
L.append("| # | Entry | Kind | Folded in |")
L.append("|---|---|---|---|")
for r in rows:
    if r["kind"] in ("add-on family", "patch", "add-on (base not in the list)"):
        L.append("| %d | %s | %s | %s |" % (r["n"], cell(r["name"]), r["kind"], cell(r["members"]) or "nothing"))
L.append("")
L.append("### The same mod under more than one Workshop item?")
L.append("")
L.append("Entries whose titles match once version tags like [B42] are taken off. Kept apart in the count; each pair is a call.")
L.append("")
import re as _re


def _key(t):
    t = _re.sub(r"\[[^\]]*\]|\([^)]*\)|【[^】]*】", " ", t.lower())
    w = [x for x in _re.findall(r"[a-z0-9']+", t) if x not in ("b42", "b41", "b40", "build", "42", "41", "the", "for", "mod", "fix", "fixed", "continued", "updated", "reupload", "unofficial", "version", "mp", "sp")
         and not _re.match(r"^\d+(\.\d+)*$", x)]
    return " ".join(w)


groups = collections.defaultdict(list)
for r in rows:
    if r["kind"] == "mod":
        k = _key(r["name"])
        if k:
            groups[k].append(r)
pairs = [g for g in groups.values() if len(g) > 1]
if pairs:
    L.append("| Entries | Titles |")
    L.append("|---|---|")
    for g in sorted(pairs, key=lambda g: g[0]["n"]):
        L.append("| %s | %s |" % (", ".join("#%d" % r["n"] for r in g), " / ".join(cell(r["name"]) for r in g)))
else:
    L.append("None found.")
L.append("")
L.append("### Vehicle families (one entry each)")
L.append("")
L.append("| # | Author | Items | Subscribers (best) | Status |")
L.append("|---|---|---|---|---|")
for r in sorted([r for r in rows if r["kind"] == "vehicle family"], key=lambda r: -r["items"]):
    if r["items"] > 1:
        L.append("| %d | %s | %d | %s | %s |" % (r["n"], cell(r["name"]), r["items"], subs(r["subscribers"]), r["status"]))
L.append("")
L.append("Plus %d authors with a single vehicle item in the list." % sum(1 for r in rows if r["kind"] == "vehicle family" and r["items"] == 1))
L.append("")
L.append("## All 1,000")
L.append("")
L.append("The same list with its Workshop links, tags, ZeD support files and QA lists is in the CSV beside this file.")
L.append("")
L.append("| # | Mod | Kind | Subscribers | Status | ZeD support |")
L.append("|---|---|---|---|---|---|")
for r in rows:
    name = cell(r["name"]) + (" (%d items)" % r["items"] if r["items"] > 1 else "")
    L.append("| %d | [%s](https://steamcommunity.com/sharedfiles/filedetails/?id=%s) | %s | %s | %s | %s |" %
             (r["n"], name, r["workshop_id"], r["kind"], subs(r["subscribers"]), r["status"], cell(r["zed_support"])))
L.append("")
L.append("## Left out")
L.append("")
L.append("| Steam rank | Item | Why |")
L.append("|---|---|---|")
for e in excl:
    if e["rank"] <= a["last_steam_rank"]:
        L.append("| %d | %s | %s |" % (e["rank"], cell(e["title"]), e["why"]))
open(OUT + ".md", "w", encoding="utf-8", newline="\n").write("\n".join(L) + "\n")
shutil.copyfile(D + "/audit.csv", OUT + ".csv")
print("wrote", OUT + ".md", len(L), "lines")
