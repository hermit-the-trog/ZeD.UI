"""Sends only the page of one of our items with SteamCMD: no files, cover, title or change note.

    py ZeDUI/tools/release/send_page.py stable          the plan, nothing sent (the names: release_1_0.py, ITEM)
    py ZeDUI/tools/release/send_page.py stable --go     send (on Hermit's go; the game and the Steam app closed)

It stops when words on the live page would be lost: Hermit edits the pages on Steam himself, so bring them into the saved
page first. --page-reviewed says that every change it lists is meant. The Version row stays what it is on Steam.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release_1_0 as R  # noqa: E402


def main(args):
    key = args[0] if args else ""
    if key not in R.ITEM:
        R.stop("say which page: " + ", ".join(R.ITEM))
    it = R.ITEM[key]
    if "branch" in it:
        R.require_branch(key)
    page, live = R.saved_page(it["page"]), R.live_page(key)
    if re.search(R.VERSION_ROW, page):
        on = re.findall(R.VERSION_ROW, live)
        if len(on) != 1:
            R.stop("the live page should hold one Version row: the version to keep can't be read")
        page = R.with_version(page, on[0])
    R.require_nothing_lost(live, page, "--page-reviewed" in args)
    f = R.vdf(key + "_page", key, [("description", page)])
    print("%s, its page only: item %s, %d bytes" % (key, it["id"], R.nbytes(page)))
    if R.run_steamcmd(f, "--go" in args):
        sys.exit(R.verify([key], None, 9))


if __name__ == "__main__":
    main(sys.argv[1:])
