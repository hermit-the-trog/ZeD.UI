"""The 1.0 release, three Workshop items together (Nov 30 2026; the director, Nov 29: "Everybody gets a 1.0", all
three go up together, only on his go).

    ZeD-GUI 1.0          a NEW item (the beta, 3824968485, stays up as the Unstable channel)
    ZeD-GUI: Loadouts    a NEW item
    ZeD-GUI: Multi-Slot  an update of 3841153250 ([BETA] dropped); its own repo stages it

usage (from the ZeD-UI mod folder, main checked out):
    py ZeDUI/tools/release/release_1_0.py check          the dry run: every page, picture and file checked, nothing written
    py ZeDUI/tools/release/release_1_0.py stage          stage ZeD-GUI and Loadouts (Hidden), each with its workshop.txt
    py ZeDUI/tools/release/release_1_0.py ids            after each Upload: read the new ids, fill them into every page,
                                                          re-stage Multi-Slot with ZeD-GUI's id, write the paste-ready pages
    py ZeDUI/tools/release/release_1_0.py verify         after going public: Steam's public record of all four items
    py ZeDUI/tools/release/release_1_0.py steam-final [--go]   while Hidden: the final files and covers through SteamCMD
    py ZeDUI/tools/release/release_1_0.py steam-golive [--go]  release day: all three Public, the beta retitled Unstable

The order, and who does what, is RELEASE_1_0_MAP.md beside this file. Only steam-final and steam-golive upload, and only with --go (SteamCMD with its kept login).

Why the game's Upload makes the two new items: SteamCMD cannot set a new item's tags, the game's upload does. The
game adds its own "Workshop ID" and "Mod ID" lines at the foot of the page; our top line names the Workshop ID too,
so it says ZEDGUI_ID until the item exists, and the finished page (with the id) goes in after: `ids` writes it.
"""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))           # the ZeD-UI mod folder
ZOMBOID = os.path.join(os.path.expanduser("~"), "Zomboid")                # (not from REPO: a worktree sits elsewhere)
WS = os.path.join(ZOMBOID, "Workshop")
MODS = os.path.join(ZOMBOID, "mods")
WSD = os.path.join(REPO, "ZeDUI", "workshop")
OUT = os.path.join(WSD, "release_1_0")                                  # the paste-ready pages, written by `ids`
MS_REPO = os.path.join(ZOMBOID, "ZeD-MultiSlot")
LIMIT = 8000 - 60                                                        # Steam's 8,000 BYTES less the game's own foot lines
# (Steamworks: k_cchPublishedDocumentDescriptionMax, "the maximum size in bytes"; an emoji or a Thai, Russian or Chinese
# letter is two to four bytes in UTF-8, so a page is measured with nbytes, not len: Dec 4 2026)
def nbytes(text):
    return len(text.encode("utf-8"))


BETA_ID = "3824968485"
MS_ID = "3841153250"
LINK = "https://steamcommunity.com/sharedfiles/filedetails/?id="

ITEMS = {
    "zed": dict(folder="ZeD-GUI", title="ZeD-GUI [STABLE] [v1.0]", tags="Build 42;Interface;QoL",
                page=os.path.join(WSD, "description_1.0_v4.bbcode"),   # (Dec 4 2026: the Add-ons row; v3 was the page live until v4 is sent)
                preview=os.path.join(WSD, "thumbnail", "year_1993_dark_512.png"),
                gif=os.path.join(WSD, "thumbnail", "year_1993_dark_animated.gif"),
                gallery=os.path.join(WSD, "gallery", "upload_1_0")),
    "loadouts": dict(folder="ZeD-Loadouts", title="ZeD-GUI: Loadouts", tags="Build 42;Interface;QoL",
                     page=os.path.join(WSD, "addons", "loadouts_description_1.0.bbcode"),
                     preview=os.path.join(WSD, "thumbnail", "addons", "loadouts_512.png"),
                     src=os.path.join(MODS, "ZeD-Loadouts"),
                     # the Loadouts session owns its gallery and threads (Nov 30 2026: full game screens, no book page)
                     gallery=os.path.join(MODS, "ZeD-Loadouts", "workshop", "gallery"),
                     threads=os.path.join(MODS, "ZeD-Loadouts", "workshop", "threads")),
    "multislot": dict(folder="ZeD-MultiSlot", title="ZeD-GUI: Multi-Slot",
                      page=os.path.join(MS_REPO, "workshop", "description.bbcode"),   # its own repo owns it (Nov 30)
                      preview=os.path.join(WSD, "thumbnail", "addons", "multislot_512.png")),
}

problems, notes = [], []


def bad(msg):
    problems.append(msg)
    print("  PROBLEM " + msg)


def ok(msg):
    print("  ok      " + msg)


def read(p):
    return open(p, encoding="utf8").read().replace("\r\n", "\n").strip()


def ws_id(folder):
    p = os.path.join(WS, folder, "workshop.txt")
    if os.path.isfile(p):
        for line in open(p, encoding="utf8"):
            if line.startswith("id="):
                return line.strip()[3:]
    return None


def fill(text, zed_id, lo_id):
    """The placeholders, filled as far as the ids are known."""
    if zed_id:
        text = text.replace("ZEDGUI_LINK", LINK + zed_id).replace("ZEDGUI_ID", zed_id)
    if lo_id:
        text = text.replace("LOADOUTS_LINK", LINK + lo_id).replace("LOADOUTS_ID", lo_id)
    return text


def placeholders(text):
    found = set(re.findall(r"\b(ZEDGUI_(?:LINK|ID)|LOADOUTS_(?:LINK|ID))\b", text))
    found |= set(re.findall(r"\[KEY\]|\bTODO\b|\bTBD\b", text))      # words the writer left to fill
    return sorted(found)


# ---------------------------------------------------------------------------------------------------------------- check
def check_page(key, zed_id, lo_id):
    it = ITEMS[key]
    text = read(it["page"])
    full = fill(text, zed_id or "3999999999", lo_id or "3999999998")     # a stand-in id the length of a real one
    left = placeholders(full)
    if left:
        bad("%s page: placeholders with no id to fill: %s" % (key, ", ".join(left)))
    if nbytes(full) > LIMIT:
        bad("%s page: %d bytes with the ids filled, over %d" % (key, nbytes(full), LIMIT))
    else:
        ok("%s page: %d bytes with the ids filled (limit %d); waits for %s" % (
            key, nbytes(full), LIMIT, ", ".join(placeholders(text)) or "nothing"))
    for url in re.findall(r"\[img\]([^\[]+)\[/img\]", text):
        m = re.search(r"/ZeD\.UI/main/(.+)$", url)
        if not m:
            bad("%s page: a picture not from the repo: %s" % (key, url)); continue
        rel = m.group(1)
        pushed = subprocess.run(["git", "-C", REPO, "cat-file", "-e", "origin/main:" + rel],
                                capture_output=True).returncode == 0
        (ok if pushed else bad)("%s page picture %s %s" % (key, rel, "is on GitHub" if pushed else "is NOT on GitHub's main"))
    for bit in ("·",):
        if bit in text:
            bad("%s page: a middle dot" % key)
    return full


def check_preview(key):
    from PIL import Image
    p = ITEMS[key]["preview"]
    if not os.path.isfile(p):
        bad("%s preview missing: %s" % (key, p)); return
    im = Image.open(p)
    good = im.size in ((512, 512), (256, 256)) and os.path.getsize(p) < 1_000_000
    (ok if good else bad)("%s preview %s %dx%d %d KB" % (key, os.path.basename(p), im.size[0], im.size[1], os.path.getsize(p) // 1024))
    g = ITEMS[key].get("gif")
    if g:
        sz = os.path.getsize(g)
        (ok if sz < 1_000_000 else bad)("%s animated preview %s %d KB (set after the upload, set_preview_gif.ps1)" % (key, os.path.basename(g), sz // 1024))


def check_gallery(key):
    from PIL import Image
    g = ITEMS[key].get("gallery")
    if not g:
        notes.append("%s: gallery unchanged (the pictures already on the page stay)" % key); return
    if not os.path.isdir(g):
        bad("%s gallery folder missing: %s" % (key, os.path.relpath(g, REPO))); return
    pics = sorted(f for f in os.listdir(g) if f.lower().endswith(".jpg") and f != "contact.jpg")
    wrong = []
    for f in pics:
        p = os.path.join(g, f)
        im = Image.open(p)
        if im.size != (1920, 1080) or os.path.getsize(p) >= 1_000_000:
            wrong.append("%s %dx%d %d KB" % (f, im.size[0], im.size[1], os.path.getsize(p) // 1024))
    if wrong:
        bad("%s gallery: %d pictures off size or over 1 MB: %s" % (key, len(wrong), "; ".join(wrong[:5])))
    elif pics:
        ok("%s gallery: %d pictures, all 1920x1080 and under 1 MB, upload in file-name order (%s ... %s)" % (key, len(pics), pics[0], pics[-1]))
    else:
        bad("%s gallery: no pictures in %s" % (key, os.path.relpath(g, REPO)))


def check_mod_info(path, want_name, want_version):
    t = read(path)
    name = re.search(r"(?m)^name=(.*)$", t)
    ver = re.search(r"(?m)^modversion=(.*)$", t)
    good = name and name.group(1).strip() == want_name and ver and ver.group(1).strip() == want_version
    (ok if good else bad)("%s: name=%s modversion=%s" % (os.path.relpath(path, ZOMBOID),
                          name.group(1) if name else "?", ver.group(1) if ver else "?"))


def check_git(path, label):
    r = subprocess.run(["git", "-C", path, "status", "--porcelain", "--", "42", "common"], capture_output=True, text=True)
    dirty = [l for l in r.stdout.splitlines() if l.strip()]
    (ok if not dirty else bad)("%s: %s" % (label, "42/ and common/ committed" if not dirty else "%d uncommitted files in 42/ or common/" % len(dirty)))
    r = subprocess.run(["git", "-C", path, "status", "-sb"], capture_output=True, text=True)
    head = r.stdout.splitlines()[0] if r.stdout else "?"
    (bad if "ahead" in head else ok)("%s: %s" % (label, head))


def cmd_check():
    zed_id, lo_id = ws_id(ITEMS["zed"]["folder"]), ws_id(ITEMS["loadouts"]["folder"])
    print("ids now: ZeD-GUI 1.0 %s, Loadouts %s, Multi-Slot %s, beta %s" % (zed_id or "not made yet", lo_id or "not made yet", ws_id("ZeD-MultiSlot") or "?", ws_id("ZeD-UI") or "?"))
    if ws_id("ZeD-UI") != BETA_ID:
        bad("Workshop/ZeD-UI/workshop.txt does not hold the beta's id %s" % BETA_ID)
    if ws_id("ZeD-MultiSlot") != MS_ID:
        bad("Workshop/ZeD-MultiSlot/workshop.txt does not hold Multi-Slot's id %s" % MS_ID)
    if zed_id == BETA_ID:
        bad("Workshop/ZeD-GUI holds the BETA's id: an Upload there would overwrite the beta")
    print("\nThe mods")
    check_mod_info(os.path.join(REPO, "42", "mod.info"), "ZeD-GUI", "1.0.0")
    check_mod_info(os.path.join(MODS, "ZeD-Loadouts", "42", "mod.info"), "ZeD-GUI: Loadouts", "1.0.0")
    msi = os.path.join(WS, "ZeD-MultiSlot", "Contents", "mods", "ZeD-MultiSlot", "42", "mod.info")
    if os.path.isfile(msi):
        check_mod_info(msi, "ZeD-GUI: Multi-Slot", "1.0.0")
    else:
        bad("Multi-Slot is not staged (python -I tools/stage_workshop.py in its repo)")
    check_git(REPO, "ZeD-GUI repo")
    check_git(os.path.join(MODS, "ZeD-Loadouts"), "Loadouts repo")
    if os.path.isdir(MS_REPO):
        check_git(MS_REPO, "Multi-Slot repo")
    print("\nThe pages")
    for k in ITEMS:
        check_page(k, zed_id, lo_id)
    print("\nThe covers")
    for k in ITEMS:
        check_preview(k)
    print("\nThe galleries")
    for k in ITEMS:
        check_gallery(k)
    print("\nThe threads")
    td = os.path.join(WSD, "steam_threads_1.0")
    if os.path.isdir(td):
        for f in sorted(os.listdir(td)):
            if f.endswith(".txt"):
                t = read(os.path.join(td, f))
                good = t.startswith("TITLE: ") and len(t) < 8000 and "·" not in t
                (ok if good else bad)("%s, %d characters%s" % (f, len(t), ", waits for " + ", ".join(placeholders(t)) if placeholders(t) else ""))
    else:
        bad("no ZeDUI/workshop/steam_threads_1.0 folder")
    lt = ITEMS["loadouts"]["threads"]
    for f in sorted(os.listdir(lt)) if os.path.isdir(lt) else []:
        if f.endswith(".txt"):
            t = read(os.path.join(lt, f))
            good = t.startswith("TITLE: ") and len(t) < 8000 and "·" not in t
            (ok if good else bad)("Loadouts %s, %d characters%s" % (f, len(t), ", waits for " + ", ".join(placeholders(t)) if placeholders(t) else ""))
    if not os.path.isdir(lt):
        bad("no Loadouts threads folder: " + lt)
    print("\nThe change notes")
    for folder, p in NOTES.items():
        t = read(p) if os.path.isfile(p) else ""
        good = t.startswith("1.0.0") and len(t) < 8000 and "·" not in t and not placeholders(t)
        (ok if good else bad)("%s: %s, %d characters" % (folder, os.path.basename(p), len(t)))
    print("\nThe staging folders")
    for k in ("zed", "loadouts"):
        d = os.path.join(WS, ITEMS[k]["folder"])
        c = os.path.join(d, "Contents")
        print("  " + ("staged  " if os.path.isdir(c) else "not yet ") + os.path.relpath(c, ZOMBOID))
    for n in notes:
        print("  note    " + n)
    print("\n%s" % ("READY: nothing stands in the way" if not problems else "%d PROBLEMS (above)" % len(problems)))
    return 1 if problems else 0


# ---------------------------------------------------------------------------------------------------------------- stage
def write_ws_txt(folder, title, page_text, tags, visibility):
    d = os.path.join(WS, folder)
    os.makedirs(d, exist_ok=True)
    keep = ws_id(folder)
    if keep == BETA_ID:
        raise SystemExit("STOP: %s holds the beta's id" % d)
    rows = ["version=1"] + (["id=" + keep] if keep else []) + ["title=" + title]
    rows += ["description=" + line for line in page_text.split("\n")]
    rows += ["tags=" + tags, "visibility=" + visibility]
    open(os.path.join(d, "workshop.txt"), "w", encoding="utf8", newline="\n").write("\n".join(rows) + "\n")
    return keep


NOTES = {"ZeD-GUI": os.path.join(WSD, "changenote_1.0.0.txt"),
         "ZeD-Loadouts": os.path.join(WSD, "addons", "loadouts_changenote_1.0.0.txt")}


def write_notes():
    """The game's Workshop window (ZeD's) reads each folder's change note from Zomboid/Lua/ZeD_workshop.txt:
    "picked=<folder>", then "note <folder>" and the note's lines, each after a "|". Other folders' notes are kept."""
    keep = os.path.join(ZOMBOID, "Lua", "ZeD_workshop.txt")
    notes, cur = {}, None
    if os.path.isfile(keep):
        for line in open(keep, encoding="utf8").read().split("\n"):
            if line.startswith("note "):
                cur = line[5:]; notes[cur] = []
            elif line.startswith("|") and cur:
                notes[cur].append(line[1:])
    for folder, p in NOTES.items():
        notes[folder] = read(p).split("\n")
    out = ["ZeD-UI Workshop window: the folder picked last, and the change notes not uploaded yet", "picked=ZeD-GUI"]
    for folder, lines in notes.items():
        out.append("note " + folder)
        out += ["|" + l for l in lines]
    open(keep, "w", encoding="utf8", newline="\n").write("\n".join(out) + "\n")
    print("change notes written for", ", ".join(NOTES))


def visibility_now(folder):
    p = os.path.join(WS, folder, "workshop.txt")
    if os.path.isfile(p):
        for line in open(p, encoding="utf8"):
            if line.startswith("visibility="):
                return line.strip()[11:]
    return "private"                                    # new items start Hidden, then go public after the check


def cmd_stage():
    zed_id, lo_id = ws_id("ZeD-GUI"), ws_id("ZeD-Loadouts")
    z = ITEMS["zed"]
    r = subprocess.run(["pwsh", "-File", os.path.join(HERE, "stage_workshop.ps1"), "-ItemFolder", z["folder"],
                        "-Version", "1.0.0", "-Preview", os.path.relpath(z["preview"], REPO)])
    if r.returncode:
        raise SystemExit("STOP: ZeD-GUI staging refused")
    write_ws_txt(z["folder"], z["title"], fill(read(z["page"]), zed_id, lo_id), z["tags"], visibility_now(z["folder"]))
    print("ZeD-GUI 1.0: workshop.txt written (%s, %s)" % (zed_id or "new item", visibility_now(z["folder"])))

    # Loadouts stages with its own tool (the Loadouts session's; same output this script made before): Hidden first,
    # ZEDGUI_LINK from the ZeD-GUI id once there is one, LOADOUTS_ID on a run after its first Upload
    r = subprocess.run([sys.executable, "-I", os.path.join(MODS, "ZeD-Loadouts", "tools", "stage_workshop.py")]
                       + ([zed_id] if zed_id else []))
    if r.returncode:
        raise SystemExit("STOP: Loadouts staging refused")
    write_notes()                                       # both new items' change notes, for the game's Upload


# ------------------------------------------------------------------------------------------------------------------ ids
def cmd_ids():
    zed_id, lo_id = ws_id("ZeD-GUI"), ws_id("ZeD-Loadouts")
    print("ZeD-GUI 1.0: %s   Loadouts: %s" % (zed_id or "NOT MADE YET", lo_id or "not made yet"))
    if not zed_id:
        raise SystemExit("Upload ZeD-GUI 1.0 first: its workshop.txt has no id yet")
    os.makedirs(OUT, exist_ok=True)
    for k in ITEMS:
        t = fill(read(ITEMS[k]["page"]), zed_id, lo_id)
        open(os.path.join(OUT, k + "_page.bbcode"), "w", encoding="utf8", newline="\n").write(t + "\n")
        print("  %s page: %d characters, %s" % (k, len(t), "still waits for " + ", ".join(placeholders(t)) if placeholders(t) else "complete"))
    t = fill(read(os.path.join(WSD, "unstable_1.0.bbcode")), zed_id, lo_id)   # the Unstable channel's page
    open(os.path.join(OUT, "unstable_page.bbcode"), "w", encoding="utf8", newline="\n").write(t + "\n")
    td = os.path.join(WSD, "steam_threads_1.0")
    for f in sorted(os.listdir(td)) if os.path.isdir(td) else []:
        if f.endswith(".txt"):
            t = fill(read(os.path.join(td, f)), zed_id, lo_id)
            open(os.path.join(OUT, "thread_" + f), "w", encoding="utf8", newline="\n").write(t + "\n")
    lt = ITEMS["loadouts"]["threads"]
    for f in sorted(os.listdir(lt)) if os.path.isdir(lt) else []:
        if f.endswith(".txt"):
            t = fill(read(os.path.join(lt, f)), zed_id, lo_id)
            open(os.path.join(OUT, "thread_loadouts_" + f), "w", encoding="utf8", newline="\n").write(t + "\n")
    if lo_id:   # Loadouts' own tool fills LOADOUTS_ID into its staged page once the first Upload gave the id
        subprocess.run([sys.executable, "-I", os.path.join(MODS, "ZeD-Loadouts", "tools", "stage_workshop.py"), zed_id], check=True)
    # the staged mod.info files link to their own new items (the repo's 42/mod.info named the beta's page)
    for k, sub, iid in (("zed", "ZeD-UI", zed_id), ("loadouts", "ZeD-Loadouts", lo_id)):
        mi = os.path.join(WS, ITEMS[k]["folder"], "Contents", "mods", sub, "42", "mod.info")
        if iid and os.path.isfile(mi):
            t = open(mi, encoding="utf8").read()
            t2 = re.sub(r"(?m)^url=.*$", "url=" + LINK + iid, t) if re.search(r"(?m)^url=", t) else t.rstrip("\n") + "\nurl=" + LINK + iid + "\n"
            open(mi, "w", encoding="utf8", newline="").write(t2)
            print("  %s staged mod.info links to %s" % (k, iid))
    # the staged workshop.txt files take the filled pages too (so a second Upload carries them)
    for k in ("zed",):   # (Loadouts' workshop.txt is its own tool's)
        it = ITEMS[k]
        if os.path.isfile(os.path.join(WS, it["folder"], "workshop.txt")):
            write_ws_txt(it["folder"], it["title"], fill(read(it["page"]), zed_id, lo_id), it["tags"], visibility_now(it["folder"]))
    if os.path.isdir(MS_REPO):
        subprocess.run([sys.executable, "-I", os.path.join(MS_REPO, "tools", "stage_workshop.py"), zed_id], check=True)
    json.dump({"zed": zed_id, "loadouts": lo_id, "multislot": MS_ID, "beta": BETA_ID},
              open(os.path.join(OUT, "ids.json"), "w"), indent=1)
    print("paste-ready pages and threads in", os.path.relpath(OUT, REPO))


# --------------------------------------------------------------------------------------------------------------- verify
def cmd_verify():
    ids = json.load(open(os.path.join(OUT, "ids.json")))
    body = {"itemcount": str(len(ids))}
    for i, (k, v) in enumerate(ids.items()):
        body["publishedfileids[%d]" % i] = v
    req = urllib.request.Request("https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/",
                                 data=urllib.parse.urlencode(body).encode())
    got = json.load(urllib.request.urlopen(req, timeout=30))["response"]["publishedfiledetails"]
    names = {v: k for k, v in ids.items()}
    for d in got:
        k = names.get(d.get("publishedfileid"), "?")
        if d.get("result") != 1:
            # (Dec 6 2026, Docs) the Unstable item is Unlisted on purpose (Hermit, Dec 4): Steam's public answer hides an
            # unlisted item the same way as a hidden one (result 9), so for it that is the expected answer, not a fault
            if k == "beta" and d.get("result") == 9:
                ok("%s %s: unlisted, as meant (Steam's public answer hides it; check it in the Steam app)" % (k, d.get("publishedfileid")))
                continue
            bad("%s %s: Steam answers result %s (hidden or missing)" % (k, d.get("publishedfileid"), d.get("result"))); continue
        tags = ";".join(t["tag"] for t in d.get("tags", []))
        line = "%s %s: %s, %.1f MB, visibility %s, tags %s" % (k, d["publishedfileid"], d["title"],
                                                                 int(d.get("file_size", 0)) / 1e6, d.get("visibility"), tags)
        if k in ("zed", "loadouts", "multislot"):
            # (Dec 6 2026, Docs) the page as it is now (ITEMS' page, filled with the ids), not the copy `ids` wrote on
            # release day: that one is the 1.0 page and has been replaced since (v4 went live Dec 4)
            want = fill(read(ITEMS[k]["page"]), ids.get("zed"), ids.get("loadouts"))   # (read() strips the ends)
            live = d.get("description", "").replace("\r\n", "\n")
            same = live.startswith(want) or want in live            # the game adds its own foot lines
            (ok if same and d.get("visibility") == 0 else bad)(line + (", page matches" if same else ", PAGE DIFFERS"))
        else:
            ok(line)
    print("\n%s" % ("ALL PUBLIC AND RIGHT" if not problems else "%d PROBLEMS" % len(problems)))


# ------------------------------------------------------------------------------------------------ SteamCMD: the two runs
# (Nov 30 2026, after the dress rehearsal; the director: "set up release day that way")
#   steam-final   while the items are still Hidden: the final files and covers of ZeD-GUI, Loadouts and Multi-Slot
#   steam-golive  release day: all three Public, and the beta retitled ZeD-GUI [UNSTABLE] with its own short page and the 1.0 build
# Each prints its plan and writes its SteamCMD item files; only `--go` runs SteamCMD. The page text of the three items
# is not sent: SteamCMD reads no escapes, so a double quote would cut it short (Nov 6 2026), and the pages are already
# pasted on Steam. The Unstable page is sent (it has no double quotes; vdf() refuses any).
STEAMCMD = r"C:\steamcmd\steamcmd.exe"
VDF_DIR = os.path.join(os.environ.get("TEMP", HERE), "zed_release_1_0")
GIF = os.path.join(WSD, "thumbnail", "year_1993_dark_animated.gif")


def steam_account():
    """The account SteamCMD keeps its login for (C:/steamcmd/config/config.vdf): never written into the repo."""
    env = os.environ.get("ZED_STEAM_USER")
    if env:
        return env
    p = os.path.join(os.path.dirname(STEAMCMD), "config", "config.vdf")
    t = open(p, encoding="utf8", errors="replace").read() if os.path.isfile(p) else ""
    m = re.search(r'"Accounts"\s*\{\s*"([^"]+)"', t)
    return m.group(1) if m else None


def vdf(name, rows):
    os.makedirs(VDF_DIR, exist_ok=True)
    for k, v in rows:
        if '"' in v:
            raise SystemExit("STOP: a double quote in %s's %s (SteamCMD would cut it there)" % (name, k))
    body = '"workshopitem"\n{\n' + "".join('\t"%s"\t\t"%s"\n' % (k, v) for k, v in rows) + "}\n"
    p = os.path.join(VDF_DIR, name + ".vdf")
    open(p, "w", encoding="utf8", newline="\n").write(body)
    return p


def fwd(p):
    return p.replace("\\", "/")


def run_steamcmd(files, go):
    acct = steam_account()
    print("\nSteamCMD as %s; item files in %s" % ("the kept login" if acct else "NO LOGIN FOUND", VDF_DIR))
    for f in files:
        print("  " + os.path.basename(f))
    if not go:
        print("\nPLAN ONLY. Run again with --go (the game and the Steam app closed: SteamCMD signs Steam out on this PC).")
        return
    if not acct:
        raise SystemExit("STOP: no SteamCMD login kept (log in once by hand: steamcmd +login <account>)")
    tl = subprocess.run(["tasklist"], capture_output=True, text=True).stdout.lower()
    if "projectzomboid64" in tl:
        raise SystemExit("STOP: the game is running")
    for f in files:
        print("\n== " + os.path.basename(f))
        r = subprocess.run([STEAMCMD, "+login", acct, "+workshop_build_item", f, "+quit"], capture_output=True, text=True)
        tail = [l for l in r.stdout.splitlines() if l.strip()][-6:]
        print("\n".join("  " + l for l in tail))
        if r.returncode or "ERROR" in r.stdout.upper() and "SUCCESS" not in r.stdout.upper():
            raise SystemExit("STOP after %s: SteamCMD did not report success" % os.path.basename(f))


def cmd_steam_final():
    zed_id, lo_id = ws_id("ZeD-GUI"), ws_id("ZeD-Loadouts")
    if not (zed_id and lo_id):
        raise SystemExit("STOP: ZeD-GUI or Loadouts has no id yet")
    files = []
    for key, iid, folder, cover in (("zed", zed_id, "ZeD-GUI", GIF), ("loadouts", lo_id, "ZeD-Loadouts", ITEMS["loadouts"]["preview"]),
                                    ("multislot", MS_ID, "ZeD-MultiSlot", ITEMS["multislot"]["preview"])):
        c = os.path.join(WS, folder, "Contents")
        if not os.path.isdir(c):
            raise SystemExit("STOP: %s is not staged" % c)
        if os.path.getsize(cover) >= 1_000_000:
            raise SystemExit("STOP: %s's cover is 1 MB or more" % key)
        # (release day, Nov 30: a vdf with no visibility row changed it, Hidden items went Public and the public beta
        # went Hidden; every run states it)
        rows = [("appid", "108600"), ("publishedfileid", iid), ("contentfolder", fwd(c)), ("previewfile", fwd(cover)),
                ("visibility", "0" if visibility_now(folder) == "public" else "2")]
        note = os.path.join(MS_REPO, "workshop", "changenote_1.0.0.txt") if key == "multislot" else None
        if note and os.path.isfile(note):
            rows.append(("changenote", read(note)))
        files.append(vdf("final_" + key, rows))
        print("%s %s: files from %s, cover %s%s" % (key, iid, os.path.relpath(c, ZOMBOID), os.path.basename(cover),
                                                   ", change note " + os.path.basename(note) if note and os.path.isfile(note) else ", no change note"))
    run_steamcmd(files, "--go" in sys.argv)


def cmd_steam_golive():
    zed_id, lo_id = ws_id("ZeD-GUI"), ws_id("ZeD-Loadouts")
    files = [vdf("golive_" + k, [("appid", "108600"), ("publishedfileid", iid), ("visibility", "0")])
             for k, iid in (("zed", zed_id), ("loadouts", lo_id), ("multislot", MS_ID))]
    # the beta item becomes the Unstable channel: a short page of its own and the same 1.0 build as the stable item
    # (Hermit, Nov 30: "We'll just put 1.0 there as well"; next week's beta goes there after)
    page = fill(read(os.path.join(WSD, "unstable_1.0.bbcode")), zed_id, lo_id)
    if placeholders(page):
        raise SystemExit("STOP: the Unstable page still waits for " + ", ".join(placeholders(page)))
    c = os.path.join(WS, "ZeD-GUI", "Contents")
    # (release day: the 1.0 build, title and cover went on first, before ZeD-GUI 1.0 existed; this adds the link)
    files.append(vdf("golive_beta", [("appid", "108600"), ("publishedfileid", BETA_ID),
                                     ("visibility", "0"), ("title", "ZeD-GUI [UNSTABLE]"), ("description", page)]))
    print("ZeD-GUI %s, Loadouts %s, Multi-Slot %s: Public. The beta %s: ZeD-GUI [UNSTABLE], the 1.0 build, page %d characters"
          % (zed_id, lo_id, MS_ID, BETA_ID, len(page)))
    run_steamcmd(files, "--go" in sys.argv)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "check"
    sys.exit({"check": cmd_check, "stage": cmd_stage, "ids": cmd_ids, "verify": cmd_verify,
              "steam-final": cmd_steam_final, "steam-golive": cmd_steam_golive}[cmd]() or 0)
