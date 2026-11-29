import sys, re, json, time, urllib.request, urllib.parse
# The Project Zomboid Workshop, Build 42 tag, most subscribed first (Steam's public browse pages, 30 an item page).
# Writes items.json: one record a Workshop item, in Steam's order.
out_dir = sys.argv[1]
pages = int(sys.argv[2]) if len(sys.argv) > 2 else 100
UA = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)", "Accept-Language": "en-US,en;q=0.9"}


def page(p):
    q = {"appid": "108600", "browsesort": "totaluniquesubscribers", "section": "readytouseitems",
         "requiredtags[]": "Build 42", "p": str(p)}
    url = "https://steamcommunity.com/workshop/browse/?" + urllib.parse.urlencode(q)
    t = urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=40).read().decode("utf-8", "replace")
    m = re.search(r'<script type="application/json" id="valve-ssr-data"[^>]*>(.*?)</script>', t, re.S)
    if not m:
        return None, None
    outer = json.loads(m.group(1))
    # (the item list is in renderContext's dehydrated query state, JSON inside a string)
    found = find_results(outer)
    return found if found else (None, None)


def find_results(o):
    if isinstance(o, dict):
        if isinstance(o.get("results"), list) and "total_count" in o:
            return o["results"], o
        for v in o.values():
            r = find_results(v)
            if r:
                return r
    elif isinstance(o, list):
        for v in o:
            r = find_results(v)
            if r:
                return r
    elif isinstance(o, str) and len(o) > 50 and o[:1] in "{[" and "publishedfileid" in o:
        # (JSON inside a JSON string: Steam's dehydrated query state)
        try:
            return find_results(json.loads(o))
        except Exception:
            return None
    return None


items, seen = [], set()
total = None
for p in range(1, pages + 1):
    for attempt in range(3):
        try:
            res, meta = page(p)
            break
        except Exception as e:
            print("page", p, "try", attempt + 1, "error", e, flush=True)
            res, meta = None, None
            time.sleep(5)
    if not res:
        print("page", p, "no results; stopping", flush=True)
        break
    total = meta.get("total_count")
    for r in res:
        pid = str(r.get("publishedfileid"))
        if pid in seen:
            continue
        seen.add(pid)
        items.append({
            "rank": len(items) + 1,
            "id": pid,
            "title": r.get("title", ""),
            "creator": str(r.get("creator", "")),
            "subs": r.get("subscriptions"),
            "tags": [t.get("tag") for t in r.get("tags", [])],
            "updated": r.get("time_updated"),
            "desc": (r.get("short_description") or "")[:300],
        })
    if p % 10 == 0:
        print("page", p, "items", len(items), "of", total, flush=True)
    time.sleep(1.5)
json.dump({"total_build42": total, "items": items}, open(out_dir + "/items.json", "w", encoding="utf-8"), ensure_ascii=False, indent=0)
print("DONE", len(items), "items; Build 42 total", total, flush=True)
