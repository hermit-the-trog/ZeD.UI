"""Collections survey, step 1-2: the biggest Build 42 Workshop collections and the union of their mods.

Reads only public data: the Workshop browse pages (collection ids, read by hand in a browser into cand.txt, since the
browse list is drawn client-side) and the public Steam Web API without a key:
  ISteamRemoteStorage/GetPublishedFileDetails/v1   titles, favorites, views, tags, subscribers of mods
  ISteamRemoteStorage/GetCollectionDetails/v1      a collection's members (filetype 2 = a nested collection)

Steam publishes no subscriber count for a collection (the API answers 0), so collections are ranked by favorites,
the nearest public measure; the browse page's "Most Subscribed" sort returns nothing for collections.

  python collect.py <workdir>          workdir holds cand.txt (collection ids, any whitespace); writes
                                       colls.json (every candidate), top25.json, mods.json (the union)
"""
import json
import os
import sys
import time
import urllib.parse
import urllib.request

UA = "Mozilla/5.0 (compatible; workshop-survey)"
API = "https://api.steampowered.com/ISteamRemoteStorage/"
JAVA_LOADER = "3619862853"   # ZombieBuddy: every Java mod needs it


def post(method, fields):
    data = urllib.parse.urlencode(fields).encode()
    for attempt in range(5):
        try:
            req = urllib.request.Request(API + method + "/v1/", data=data, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=60) as r:
                return json.load(r)["response"]
        except Exception as e:  # 429 / transient
            time.sleep(3 + attempt * 5)
            err = e
    raise err


def file_details(ids):
    out = {}
    ids = list(ids)
    for i in range(0, len(ids), 100):
        chunk = ids[i:i + 100]
        f = {"itemcount": len(chunk)}
        for j, x in enumerate(chunk):
            f["publishedfileids[%d]" % j] = x
        for d in post("GetPublishedFileDetails", f).get("publishedfiledetails", []):
            out[d["publishedfileid"]] = d
        time.sleep(0.5)
    return out


def coll_children(ids):
    out = {}
    ids = list(ids)
    for i in range(0, len(ids), 50):
        chunk = ids[i:i + 50]
        f = {"collectioncount": len(chunk)}
        for j, x in enumerate(chunk):
            f["publishedfileids[%d]" % j] = x
        for d in post("GetCollectionDetails", f).get("collectiondetails", []):
            out[d["publishedfileid"]] = [(c["publishedfileid"], c.get("filetype", 0)) for c in d.get("children", [])]
        time.sleep(0.5)
    return out


def main(wd):
    cand = []
    for tok in open(os.path.join(wd, "cand.txt")).read().split():
        if tok.isdigit() and tok not in cand:
            cand.append(tok)
    det = file_details(cand)
    kids = coll_children(cand)
    # expand nested collections (any depth) for every candidate
    nested_cache = {}

    def expand(cid, seen):
        items = []
        for k, ft in kids.get(cid, []):
            if ft == 2:
                if k in seen:
                    continue
                seen.add(k)
                if k not in kids:
                    kids.update(coll_children([k]))
                    nested_cache[k] = True
                items += expand(k, seen)
            else:
                items.append(k)
        return items

    colls = []
    for c in cand:
        d = det.get(c, {})
        if d.get("result") != 1 or d.get("consumer_app_id") != 108600:
            continue
        members = list(dict.fromkeys(expand(c, {c})))
        nested = [k for k, ft in kids.get(c, []) if ft == 2]
        colls.append({
            "id": c, "title": d.get("title", ""), "creator": d.get("creator"),
            "favorited": d.get("favorited", 0), "lifetime_favorited": d.get("lifetime_favorited", 0),
            "views": d.get("views", 0), "subscriptions": d.get("subscriptions", 0),
            "tags": [t["tag"] for t in d.get("tags", [])], "time_updated": d.get("time_updated"),
            "members": members, "nested": nested,
        })
    # creators of every member, to spot single-author catalogs
    allm = set(m for c in colls for m in c["members"])
    mdet = file_details(allm)
    for c in colls:
        crs = [mdet.get(m, {}).get("creator") for m in c["members"]]
        same = sum(1 for x in crs if x == c["creator"])
        top = max((crs.count(x) for x in set(crs) if x), default=0)
        c["n"] = len(c["members"])
        c["own_share"] = round(same / max(1, len(crs)), 2)
        c["top_author_share"] = round(top / max(1, len(crs)), 2)
        c["java"] = JAVA_LOADER in c["members"]
        t = c["title"].lower()
        c["b41_title"] = ("b41" in t or "build 41" in t or "41.78" in t) and "42" not in t
    colls.sort(key=lambda c: -c["favorited"])
    json.dump(colls, open(os.path.join(wd, "colls.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    json.dump(mdet, open(os.path.join(wd, "member_details.json"), "w", encoding="utf-8"), ensure_ascii=False)


if __name__ == "__main__":
    main(sys.argv[1])
