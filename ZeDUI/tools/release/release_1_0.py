"""What the send tools share (send_stable.py, send_unstable.py, send_page.py, retitle_stable.py), and the look at Steam's
own record of our items:

    py ZeDUI/tools/release/release_1_0.py verify            every item, as Steam shows it to everyone
    py ZeDUI/tools/release/release_1_0.py verify stable     one of them (the names: ITEM, below)

It ends with 0 when all is right, with 1 when not. release_test.py beside this file tries all of it without Steam.

What no send gets past: a staged copy that is another item's, another version's, not whole or not committed; a checkout on
another branch than the item ships from; a page over Steam's limit, with a double quote or a word left to fill; words
Hermit put on the live page that would be lost (he edits the pages on Steam himself, Dec 17 2026).
(Dec 22 2026: the steps of the 1.0 day are gone, git has them at v1.0.0. The file keeps its name, the tools import it.)
"""
import difflib
import json
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))           # the ZeD-UI mod folder
ZOMBOID = os.path.join(os.path.expanduser("~"), "Zomboid")                # (not from REPO: a worktree sits elsewhere)
WS = os.path.join(ZOMBOID, "Workshop")
WSD = os.path.join(REPO, "ZeDUI", "workshop")
COVERS = os.path.join(WSD, "thumbnail", "double_window")                 # (Hermit's pick, Dec 22 2026)
STEAM_MAX = 8000                                                         # Steam's limit for a text, in BYTES (Dec 4 2026)
LIMIT = STEAM_MAX - 60                                                   # ... less the foot lines the game's own upload adds
LINK = "https://steamcommunity.com/sharedfiles/filedetails/?id="


def addon(item_id, *folder):
    return dict(id=item_id, page=os.path.join(ZOMBOID, *folder, "workshop", "description.bbcode"))


# Every item of ours, in one place: its id, its saved page, and for the two ZeD-GUI items the folder in Workshop, the
# branch it ships from and its cover. All are Public; one that is not gets vis="3" (Unlisted) or "2" (Hidden) here.
# When 1.2 is the stable line, the branches change here and nowhere else.
ITEM = {
    "stable": dict(id="3848838351", folder="ZeD-GUI", branch="main", page=os.path.join(WSD, "description_1.0_v4.bbcode"),
                   gif=os.path.join(COVERS, "double_window_light_animated.gif")),
    "unstable": dict(id="3824968485", folder="ZeD-GUI-Unstable", branch="bridges-12", page=os.path.join(WSD, "unstable_1.0.bbcode"),
                     gif=os.path.join(COVERS, "double_window_light_unstable_animated.gif"), title="ZeD-GUI [UNSTABLE] [v%s]"),
    "loadouts": addon("3848812318", "mods", "ZeD-Loadouts"),
    "multislot": addon("3841153250", "ZeD-MultiSlot"),
    "quickloot": addon("3852772195", "mods", "ZeD-QuickLoot"),
    "casualties": addon("3853741437", "mods", "ZeD-Casualties"),
    "dishes": addon("3841270009", "Dishes"),
    "lc93": dict(id="3839217454", page=os.path.join(REPO, "products", "LuaConsole93", "workshop_description.bbcode")),
}
WORDS = {"ZEDGUI_LINK": LINK + ITEM["stable"]["id"], "ZEDGUI_ID": ITEM["stable"]["id"],      # what a saved page leaves to fill
         "LOADOUTS_LINK": LINK + ITEM["loadouts"]["id"], "LOADOUTS_ID": ITEM["loadouts"]["id"],
         "QUICKLOOT_ID": ITEM["quickloot"]["id"]}
VERSION_ROW = r"Version: \[b\]([^\[]*)\[/b\]"


def stop(*lines):
    raise SystemExit("STOP: " + "\n  ".join(lines))


def nbytes(text):
    return len(text.encode("utf-8"))


def read(p):
    with open(p, encoding="utf8") as f:
        return f.read().replace("\r\n", "\n").strip()


def fwd(p):
    return p.replace("\\", "/")


def git(*args):
    """git in this checkout: (exit code, its answer)."""
    r = subprocess.run(["git", "-C", REPO] + list(args), capture_output=True, text=True, encoding="utf-8")
    return r.returncode, r.stdout.strip()


# ------------------------------------------------------------------------------------------ the staged copy and the note
def require_branch(key):
    code, now = git("rev-parse", "--abbrev-ref", "HEAD")
    if code or now != ITEM[key]["branch"]:
        stop("this checkout is on %s, and %s ships from %s" % (now or "no branch git can name", key, ITEM[key]["branch"]))


def require_stage(key, version):
    """The staged Contents folder and its stamp, or a stop with everything that is wrong with it."""
    it = ITEM[key]
    content, stamp = (os.path.join(WS, it["folder"], n) for n in ("Contents", "stage.json"))
    again = "stage it: pwsh -File ZeDUI/tools/release/stage_workshop.ps1 -ItemFolder %s -Version %s" % (it["folder"], version)
    if not os.path.isdir(content) or not os.path.isfile(stamp):
        stop("nothing staged at %s" % content, again)
    with open(stamp, encoding="utf-8-sig") as f:
        s = json.load(f)
    have = [fwd(os.path.relpath(os.path.join(d, f), content)) for d, _, fs in os.walk(content) for f in fs]
    why = []
    if s.get("branch") != it["branch"]:
        why.append("it was staged from %s, not %s" % (s.get("branch"), it["branch"]))
    if s.get("version") != version:
        why.append("it is version %s, not %s" % (s.get("version"), version))
    if s.get("dirty"):
        why.append("it holds changes that are in no commit (%s files)" % s["dirty"])
    if s.get("files") != len(have):
        why.append("it holds %d files, and the stage script wrote %s" % (len(have), s.get("files")))
    why += ["it holds %s" % f for f in have if os.path.basename(f) in ("QABridge.lua", "TestInventory.lua")
            or os.path.splitext(f)[1].lower() in (".py", ".ps1", ".md", ".bat", ".java", ".class", ".jar")][:8]
    infos = ("mods/ZeD-UI/42/mod.info", "mods/ZeD_Picks/42/mod.info")
    why += ["%s is missing" % f for f in infos + ("mods/ZeD-UI/42/media/LICENSE.txt",) if f not in have]
    why += ["%s does not link to this item's page" % f for f in infos if f in have
            and not re.search(r"(?m)^url=.*id=%s$" % it["id"], read(os.path.join(content, f)))]
    if why:
        stop("the staged copy at %s can't go up:" % content, *(why + [again]))
    print("staged copy: %s from %s, commit %s, %d files" % (version, s["branch"], s.get("commit"), len(have)))
    return content, s


def require_note(name, version):
    p = os.path.join(WSD, name)
    if not name or not os.path.isfile(p):
        stop("no change note %r in ZeDUI/workshop" % name)
    note = read(p)
    if not note.startswith(version + ":"):
        stop("the change note should start with '%s:'" % version)
    if nbytes(note) > STEAM_MAX:
        stop("the change note is %d bytes (Steam's limit: %d)" % (nbytes(note), STEAM_MAX))
    return note


# -------------------------------------------------------------------------------------------------------------- the page
def with_version(page, version):
    if len(re.findall(VERSION_ROW, page)) != 1:
        stop("the page should hold one Version row, 'Version: [b]...[/b]'")
    return re.sub(VERSION_ROW, "Version: [b]%s[/b]" % version, page)


def fill(page):
    for word, value in WORDS.items():
        page = page.replace(word, value)
    return page


def saved_page(path):
    """A saved page, filled: inside Steam's limit, its pictures on GitHub."""
    page = fill(read(path))
    if nbytes(page) > LIMIT:
        stop("the page is %d bytes (limit %d: Steam's %d less the game's foot lines)" % (nbytes(page), LIMIT, STEAM_MAX))
    gone = [m for m in re.findall(r"\[img\][^\[]*?/ZeD\.UI/main/([^\[]+)\[/img\]", page) if git("cat-file", "-e", "origin/main:" + m)[0]]
    if gone:
        stop("these pictures of the page are not on GitHub's main:", *gone)
    return page


def details(ids):
    """Steam's public record of the items, by id: what everyone sees, no login."""
    body = {"itemcount": str(len(ids))}
    body.update(("publishedfileids[%d]" % i, v) for i, v in enumerate(ids))
    req = urllib.request.Request("https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/",
                                 data=urllib.parse.urlencode(body).encode())
    with urllib.request.urlopen(req, timeout=30) as answer:
        got = json.load(answer)["response"]["publishedfiledetails"]
    return {d.get("publishedfileid"): d for d in got}


def live_page(key):
    d = details([ITEM[key]["id"]]).get(ITEM[key]["id"]) or {}
    if d.get("result") != 1:
        stop("Steam does not show %s (result %s), so its live page can't be read" % (key, d.get("result")))
    return d.get("description", "").replace("\r\n", "\n").strip()


def lines_of(page):
    """A page's lines, to compare: whatever the version, and without the two lines the game's own upload adds."""
    lines = (l.strip() for l in re.sub(VERSION_ROW, "Version: [b][/b]", page).split("\n"))
    return [l for l in lines if l and not re.match(r"(Workshop ID: \d+|Mod ID: [\w-]+)$", l)]


def require_nothing_lost(live, page, reviewed):
    ours = lines_of(page)
    lost = [l for l in lines_of(live) if l not in ours]
    if lost and not reviewed:
        say = []
        for l in lost:
            near = difflib.get_close_matches(l, ours, 1, 0.6)
            say += ["on Steam:  " + l, "we'd send: " + (near[0] if near else "nothing in its place")]
        stop("%d lines of the live page would be lost. Bring Hermit's words into the saved page first," % len(lost),
             "or say --page-reviewed when every change below is meant.", *say)
    print("the live page: %s" % ("%d lines change, reviewed" % len(lost) if lost else "nothing on it is lost"))


# -------------------------------------------------------------------------------------------------------------- SteamCMD
STEAMCMD = r"C:\steamcmd\steamcmd.exe"
VDF_DIR = os.path.join(os.environ.get("TEMP", HERE), "zed_release_1_0")


def steam_account():
    """The account SteamCMD keeps its login for (C:/steamcmd/config/config.vdf): never written into the repo."""
    p = os.path.join(os.path.dirname(STEAMCMD), "config", "config.vdf")
    m = re.search(r'"Accounts"\s*\{\s*"([^"]+)"', open(p, encoding="utf8", errors="replace").read()) if os.path.isfile(p) else None
    return os.environ.get("ZED_STEAM_USER") or (m and m.group(1))


def vdf(name, key, rows):
    """SteamCMD's item file. Who sees the item is always stated: without that row Steam changes it (Nov 30 2026)."""
    rows = [("appid", "108600"), ("publishedfileid", ITEM[key]["id"]), ("visibility", ITEM[key].get("vis", "0"))] + rows
    for k, v in rows:
        left = sorted(set(re.findall(r"\b[A-Z][A-Z_]*_(?:LINK|ID|VERSION)\b|\[KEY\]|\bTODO\b|\bTBD\b", v)))
        if left:
            stop("the %s still holds %s" % (k, ", ".join(left)))
        if '"' in v:
            stop("a double quote in the %s: SteamCMD would cut it there" % k + (" (--keep-page sends a build without its page)" if k == "description" else ""))
    os.makedirs(VDF_DIR, exist_ok=True)
    p = os.path.join(VDF_DIR, name + ".vdf")
    with open(p, "w", encoding="utf8", newline="\n") as f:
        f.write('"workshopitem"\n{\n' + "".join('\t"%s"\t\t"%s"\n' % r for r in rows) + "}\n")
    return p


def sent_ok(code, out):
    """'Success.' at the head of a line or right after a step's three dots ('Committing update...Success.Unloading Steam
    API...OK', Dec 22 2026), and no ERROR at either place. (The word alone proves nothing: every run says 'loaded
    successfully', the two of Dec 1 2026 that ended in 'ERROR! Failed to update workshop item' too.)"""
    head = r"(?m)(?:^\s*(?:\[[^\]]*\]\s*)?|\.\.\.\s*)"
    return code == 0 and re.search(head + r"Success\.", out) is not None and re.search(head + r"ERROR", out) is None


def run_steamcmd(item_file, go):
    """True when it was sent. Without --go it only says so."""
    print("item file: %s" % item_file)
    if not go:
        print("PLAN ONLY. Again with --go to send (the game and the Steam app closed: SteamCMD signs Steam out on this PC).")
        return False
    acct = steam_account()
    if not acct:
        stop("no SteamCMD login kept (log in once by hand: steamcmd +login <account>)")
    running = subprocess.run(["tasklist"], capture_output=True, text=True).stdout.lower()
    for exe, what in (("projectzomboid64.exe", "the game"), ("steam.exe", "the Steam app")):
        if re.search(r"(?m)^" + re.escape(exe), running):
            stop("%s is running" % what)
    try:
        # (SteamCMD brings itself up to date first, in a run of its own: it starts anew after an update and what it says
        # then is not heard here. The stable page of Dec 22 2026 went up so, and this said it had not.)
        subprocess.run([STEAMCMD, "+quit"], capture_output=True, stdin=subprocess.DEVNULL, timeout=600)
        r = subprocess.run([STEAMCMD, "+login", acct, "+workshop_build_item", item_file, "+quit"], capture_output=True, text=True,
                           stdin=subprocess.DEVNULL, timeout=1800)
    except subprocess.TimeoutExpired:
        stop("SteamCMD did not end in half an hour (it may ask for a password). Look at the item on Steam before another try")
    print("\n".join("  " + l for l in [l for l in r.stdout.splitlines() if l.strip()][-6:]))
    if not sent_ok(r.returncode, r.stdout):
        stop("SteamCMD did not report success (exit code %d). Look at the item on Steam and at the end of C:/steamcmd/logs/workshop_log.txt before another try" % r.returncode)
    return True


# --------------------------------------------------------------------------------------------------------------- the send
def send_build(key, args):
    """send_stable.py and send_unstable.py. The page stays as it is on Steam, only its Version row says the new version;
    --send-page sends the saved one, --keep-page sends none (the live one holds a double quote, say)."""
    it = ITEM[key]
    name, version = (args + ["", ""])[:2]
    if not re.match(r"[0-9]+(\.[0-9]+)+$", version):
        stop("say the change note's file and the version, numbers and dots, e.g. changenote_1.1.8.txt 1.1.8")
    require_branch(key)
    content, stamp = require_stage(key, version)
    note = require_note(name, version)
    rows, says = [("contentfolder", fwd(content)), ("previewfile", fwd(it["gif"])), ("changenote", note)], "left alone"
    if "title" in it:
        rows.append(("title", it["title"] % version))      # (stable's is Hermit's: retitle_stable.py)
    if "--keep-page" not in args:
        page, says = live_page(key), "as it is on Steam, with the new version"
        if "--send-page" in args:
            saved, says = saved_page(it["page"]), "the saved one"
            require_nothing_lost(page, saved, "--page-reviewed" in args)
            page = saved
        page = with_version(page, version)
        if nbytes(page) > STEAM_MAX:
            stop("the page would be %d bytes (Steam's limit: %d)" % (nbytes(page), STEAM_MAX))
        rows.append(("description", page))
    f = vdf(key + "_build", key, rows)
    print("%s %s: item %s, change note %s, its page %s" % (key, version, it["id"], name, says))
    if run_steamcmd(f, "--go" in args):
        shutil.rmtree(content)                              # (left behind, it hides the working copy from the game)
        os.remove(os.path.join(WS, it["folder"], "stage.json"))
        print('now the tag: git tag -a v%s%s %s -m "%s, sent"' % (version, "-unstable" if key == "unstable" else "", stamp.get("commit"), version))
        sys.exit(verify([key], version, 9))


# --------------------------------------------------------------------------------------------------------------- verify
def verify(keys=None, version=None, tries=1):
    """0 when each item stands on Steam as it should: seen by everyone, its page the saved one, the version just sent on
    it. After a send Steam can take a minute or two (tries, 20 seconds apart)."""
    keys = keys or list(ITEM)
    for left in range(tries - 1, -1, -1):
        got, say, wrong = details([ITEM[k]["id"] for k in keys]), [], 0
        for k in keys:
            it, d, why = ITEM[k], got.get(ITEM[k]["id"]) or {}, []
            live = d.get("description", "")
            if d.get("result") != 1:
                why.append("Steam shows it to no one (result %s): hidden, unlisted or gone" % d.get("result"))
            else:
                if str(d.get("visibility")) != it.get("vis", "0"):
                    why.append("visibility %s, not %s" % (d.get("visibility"), it.get("vis", "0")))
                if "branch" in it:                          # (the page as its own branch has it, whatever this checkout is on)
                    code, saved = git("show", "%s:%s" % (it["branch"], fwd(os.path.relpath(it["page"], REPO))))
                else:
                    code, saved = (0, read(it["page"])) if os.path.isfile(it["page"]) else (1, "")
                if code:
                    why.append("no saved page to compare with")
                elif sorted(lines_of(live)) != sorted(lines_of(fill(saved))):
                    why.append("its page is not the saved one")
                if version and version not in re.findall(VERSION_ROW, live) and ("title" not in it or d.get("title") != it["title"] % version):
                    why.append("nothing on it says %s yet" % version)
            wrong += 1 if why else 0
            say.append("  %-8s %-10s %s  %s" % ("PROBLEM" if why else "ok", k, it["id"], "; ".join(why) or d.get("title")))
        if not wrong or not left:
            break
        time.sleep(20)
    print("\n".join(say + ["ALL PUBLIC AND RIGHT" if not wrong else "%d of %d not right" % (wrong, len(keys))]))
    return 1 if wrong else 0


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] != "verify" or any(k not in ITEM for k in sys.argv[2:]):
        stop("say: verify, or verify and one of %s" % ", ".join(ITEM))
    sys.exit(verify(sys.argv[2:]))
