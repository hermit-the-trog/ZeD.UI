"""The send tools, tried without Steam: nothing here uploads, logs in or asks Steam anything.

    py ZeDUI/tools/release/release_test.py          0 when all of it passes

A Workshop folder of its own (in TEMP) and answers made up here stand in for the real ones.
"""
import contextlib
import io
import json
import os
import shutil
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import release_1_0 as R  # noqa: E402
import send_page  # noqa: E402

UNSTABLE, STABLE = R.ITEM["unstable"], R.ITEM["stable"]
PAGE = "[h1]ZeD-GUI[/h1]\nVersion: [b]1.2.3[/b] | Workshop ID: [b]%s[/b]\nHermit's own line." % UNSTABLE["id"]


def answer(key="unstable", page=PAGE, result=1, visibility=0):
    return {R.ITEM[key]["id"]: {"publishedfileid": R.ITEM[key]["id"], "result": result, "visibility": visibility,
                                "title": key, "description": page}}


class Tools(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="zed_release_test_")
        self.addCleanup(shutil.rmtree, self.dir)
        self.sent = []
        put = dict(WS=self.dir, VDF_DIR=os.path.join(self.dir, "vdf"), WSD=os.path.join(self.dir, "notes"),
                   git=self.git, details=lambda ids: self.steam, run_steamcmd=lambda f, go: self.sent.append(go) or False)
        for name, new in put.items():
            self.addCleanup(setattr, R, name, getattr(R, name))
            setattr(R, name, new)
        os.makedirs(R.WSD)
        self.branch, self.steam, self.saved = "bridges-12", answer(), PAGE
        self.write(os.path.join(R.WSD, "note.txt"), "1.2.4: Lists draw faster.")

    def git(self, *args):
        if args[0] == "rev-parse":
            return 0, self.branch
        if args[0] == "show":
            return 0, self.saved
        return (0 if "good.png" in args[-1] else 1), ""

    def write(self, p, text=""):
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w", encoding="utf8", newline="\n") as f:
            f.write(text)

    def stage(self, key="unstable", **over):
        """A staged copy as stage_workshop.ps1 leaves it: its few files, then the stamp."""
        d = os.path.join(R.WS, R.ITEM[key]["folder"])
        c = os.path.join(d, "Contents", "mods")
        self.write(os.path.join(c, "ZeD-UI", "42", "mod.info"), "name=ZeD\nurl=%s%s\nmodversion=1.2.4\n" % (R.LINK, R.ITEM[key]["id"]))
        self.write(os.path.join(c, "ZeD-UI", "42", "media", "LICENSE.txt"))
        self.write(os.path.join(c, "ZeD_Picks", "42", "mod.info"), "url=%s%s\n" % (R.LINK, R.ITEM[key]["id"]))
        stamp = dict(branch=R.ITEM[key]["branch"], commit="abc1234", version="1.2.4", dirty=0, files=3)
        stamp.update(over)
        self.write(os.path.join(d, "stage.json"), json.dumps(stamp))
        return c

    def run_it(self, fn, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            fn(*args)
        return out.getvalue()

    def stops(self, words, fn, *args):
        with self.assertRaises(SystemExit) as e:
            self.run_it(fn, *args)
        self.assertIn("STOP", str(e.exception))
        self.assertIn(words, str(e.exception))
        self.assertEqual(self.sent, [])

    def build(self, *more):
        return self.run_it(R.send_build, "unstable", ["note.txt", "1.2.4"] + list(more))

    def item_file(self, name):
        with open(os.path.join(R.VDF_DIR, name + ".vdf"), encoding="utf8") as f:
            return f.read()

    # ---- a build
    def test_a_good_plan(self):
        self.stage()
        self.build()
        f = self.item_file("unstable_build")
        self.assertIn('"visibility"\t\t"0"', f)
        self.assertIn("Version: [b]1.2.4[/b]", f)
        self.assertIn("Hermit's own line.", f)
        self.assertIn("[UNSTABLE] [v1.2.4]", f)
        self.assertEqual(self.sent, [False])

    def test_the_covers(self):
        """Each of the two goes up with a cover of its own: in this checkout, square, moving, inside Steam's 1 MB."""
        self.assertNotEqual(STABLE["gif"], UNSTABLE["gif"])
        for it in (STABLE, UNSTABLE):
            with open(it["gif"], "rb") as f:
                b = f.read()
            self.assertEqual((b[:6], b[6:8], b"NETSCAPE2.0" in b, len(b) < 1000000), (b"GIF89a", b[8:10], True, True), it["gif"])
        self.stage()
        self.build()
        self.assertIn('"previewfile"\t\t"%s"' % R.fwd(UNSTABLE["gif"]), self.item_file("unstable_build"))

    def test_a_live_page_with_a_double_quote(self):
        self.stage()
        self.steam = answer(page=PAGE.replace("Hermit's own line.", 'Hermit\'s "own" line.'))
        self.stops("--keep-page", R.send_build, "unstable", ["note.txt", "1.2.4"])
        self.build("--keep-page")
        self.assertNotIn("description", self.item_file("unstable_build"))

    def test_what_a_stage_can_have_wrong(self):
        go = (R.send_build, "unstable", ["note.txt", "1.2.4", "--go"])
        self.stops("nothing staged", *go)
        for over, words in ((dict(branch="main"), "staged from main"), (dict(version="1.2.3"), "version 1.2.3"),
                            (dict(dirty=2), "in no commit"), (dict(files=900), "holds 3 files")):
            self.stage(**over)
            self.stops(words, *go)
        c = self.stage()
        self.write(os.path.join(c, "ZeD-UI", "42", "media", "lua", "client", "ZeD", "QABridge.lua"))
        self.stops("QABridge.lua", *go)
        shutil.rmtree(os.path.dirname(c))
        c = self.stage(files=2)
        shutil.rmtree(os.path.join(c, "ZeD_Picks"))
        self.stops("mods/ZeD_Picks/42/mod.info is missing", *go)
        self.stage()
        self.write(os.path.join(c, "ZeD_Picks", "42", "mod.info"), "url=%s%s\n" % (R.LINK, STABLE["id"]))
        self.stops("mods/ZeD_Picks/42/mod.info does not link to this item's page", *go)
        self.write(os.path.join(c, "ZeD-UI", "42", "mod.info"), "url=%s%s\n" % (R.LINK, STABLE["id"]))
        self.stops("does not link to this item", *go)

    def test_another_branch(self):
        self.stage()
        self.branch = "main"
        self.stops("this checkout is on main", R.send_build, "unstable", ["note.txt", "1.2.4"])

    def test_version_and_note(self):
        self.stage()
        self.stops("numbers and dots", R.send_build, "unstable", ["note.txt", "v1.2.4"])
        self.stops("numbers and dots", R.send_build, "unstable", [])
        self.stops("no change note", R.send_build, "unstable", ["other.txt", "1.2.4"])
        self.write(os.path.join(R.WSD, "note.txt"), "1.2.3: The last one.")
        self.stops("should start with", R.send_build, "unstable", ["note.txt", "1.2.4"])
        self.write(os.path.join(R.WSD, "note.txt"), '1.2.4: A "quoted" word.')
        self.stops("double quote", R.send_build, "unstable", ["note.txt", "1.2.4"])

    # ---- a page
    def page(self, text):
        p = os.path.join(self.dir, "page.bbcode")
        self.write(p, text)
        self.addCleanup(UNSTABLE.__setitem__, "page", UNSTABLE["page"])
        UNSTABLE["page"] = p

    def test_a_live_line_is_not_lost_unseen(self):
        self.page(PAGE.replace("Hermit's own line.", "An older line.").replace("1.2.3", "1.0"))
        self.stops("Hermit's own line.", send_page.main, ["unstable"])
        self.run_it(send_page.main, ["unstable", "--page-reviewed"])
        self.assertIn("Version: [b]1.2.3[/b]", self.item_file("unstable_page"))       # (what is live, not the file's old one)
        self.stage()
        self.sent = []
        self.stops("Hermit's own line.", R.send_build, "unstable", ["note.txt", "1.2.4", "--send-page"])

    def test_a_page_with_more_goes(self):
        self.page(PAGE + "\nA new line.")
        self.run_it(send_page.main, ["unstable"])
        self.assertIn("A new line.", self.item_file("unstable_page"))

    def test_what_a_page_can_have_wrong(self):
        for text, words in ((PAGE + "x" * 8000, "bytes (limit"), (PAGE + "\nSee ZEDGUI_NEW_LINK", "still holds"),
                            (PAGE + '\nA "word".', "double quote"), (PAGE.replace("Version", "Build"), "would be lost"),
                            (PAGE + "\n[img]https://raw.githubusercontent.com/hermit-the-trog/ZeD.UI/main/img/bad.png[/img]", "img/bad.png")):
            self.page(text)
            self.stops(words, send_page.main, ["unstable"])
        self.page(PAGE + "\n[img]https://raw.githubusercontent.com/hermit-the-trog/ZeD.UI/main/img/good.png[/img]")
        self.run_it(send_page.main, ["unstable"])
        self.sent, self.steam = [], answer(result=9)
        self.stops("does not show", send_page.main, ["unstable"])

    # ---- SteamCMD's words, Steam's record
    def test_sent_ok(self):
        roaming = "[2026-12-01 17:43:10] roaming config store loaded successfully - 334 bytes.\n"
        good = roaming + "[2026-12-22 08:36:25] Uploading content...\n[2026-12-22 08:36:25] Success.\n"
        self.assertTrue(R.sent_ok(0, good))
        self.assertTrue(R.sent_ok(0, "Preparing content...\r\nUploading content...\r\nSuccess.\r\n"))
        self.assertFalse(R.sent_ok(1, good))
        self.assertFalse(R.sent_ok(0, ""))
        self.assertFalse(R.sent_ok(0, roaming))
        self.assertFalse(R.sent_ok(0, roaming + "[2026-12-01 17:43:16] ERROR! Failed to update workshop item (Timeout).\n"))
        self.assertFalse(R.sent_ok(0, "ERROR! Failed to update workshop item (Timeout).\nSuccess.\n"))

    def verdict(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = R.verify(*args)
        return code, out.getvalue()

    def test_verify(self):
        self.assertEqual(self.verdict(["unstable"])[0], 0)
        self.assertEqual(self.verdict(["unstable"], "1.2.3")[0], 0)
        for change, words in ((dict(result=9), "to no one"), (dict(visibility=3), "visibility 3"), (dict(page=PAGE + "\nMore."), "not the saved one")):
            self.steam = answer(**change)
            code, said = self.verdict(["unstable"])
            self.assertEqual((code, words in said, "1 of 1 not right" in said), (1, True, True), said)
        self.steam = answer()
        self.assertEqual(self.verdict(["unstable"], "1.2.4")[0], 1)

    def test_one_place_for_each_id(self):
        """No id of ours stands anywhere else in the tools (stage_workshop.ps1 has the two it stamps)."""
        for name in os.listdir(HERE):
            if name.endswith(".py") and name not in ("release_1_0.py", "stage_luaconsole93.py"):
                with open(os.path.join(HERE, name), encoding="utf8") as f:
                    code = f.read().split('"""', 2)[-1]
                for k, it in R.ITEM.items():
                    self.assertNotIn(it["id"], code, name)

    def test_steamcmd_says(self):
        """As SteamCMD wrote it: the word on a line of its own, or run on after its step (Dec 22 2026)."""
        for out in ("Uploading content...\nCommitting update...\nSuccess.\n", "  Committing update...Success.Unloading Steam API...OK\n",
                    "[2026-12-22 19:41:05] Success.\n"):
            self.assertTrue(R.sent_ok(0, out), out)
        for out in ("Loading Steam API...OK\nUpdate complete, loaded successfully\n", "Committing update...ERROR! Failed to update workshop item (Failure).\nSuccess.\n",
                    "ERROR! Failed to update workshop item (Failure).\n", ""):
            self.assertFalse(R.sent_ok(0, out), out)
        self.assertFalse(R.sent_ok(5, "Success.\n"))


if __name__ == "__main__":
    unittest.main(verbosity=1)
