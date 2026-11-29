import sys, json, re, time, os, urllib.request
# Steam profile names for the authors of Vehicles-tagged items in the top 1,300 (public profile XML), for the audit's
# labels. Keyed by the author's numeric id; names already known are kept. Writes names.json.
D = sys.argv[1]
items = json.load(open(D + "/items.json", encoding="utf-8"))["items"]
ids = sorted({x["creator"] for x in items if "Vehicles" in x["tags"] and x["rank"] <= 1300 and x["creator"].isdigit()})
names = json.load(open(D + "/names.json", encoding="utf-8")) if os.path.exists(D + "/names.json") else {}
names = {k: v for k, v in names.items() if k.isdigit()}
UA = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"}
miss = 0
for i in ids:
    if i in names:
        continue
    try:
        t = urllib.request.urlopen(urllib.request.Request("https://steamcommunity.com/profiles/%s/?xml=1" % i, headers=UA), timeout=20).read().decode("utf-8", "replace")
        m = re.search(r"<steamID><!\[CDATA\[(.*?)\]\]></steamID>", t, re.S)
        if m and m.group(1).strip():
            names[i] = m.group(1).strip()
        else:
            miss += 1
    except Exception:
        miss += 1
    time.sleep(1.0)
json.dump(names, open(D + "/names.json", "w", encoding="utf-8"), ensure_ascii=False, indent=0)
print(len(names), "names for", len(ids), "vehicle authors;", miss, "not found")
