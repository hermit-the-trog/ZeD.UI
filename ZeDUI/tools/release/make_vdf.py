"""The SteamCMD upload file for a build (Nov 5 2026, QA): page text and change note from ZeDUI/workshop, quotes and backslashes
escaped. usage: py make_vdf.py 0.3.0-beta5   Writes %TEMP%/zed_upload_3824968485.vdf; the director runs SteamCMD with it."""
import os
import sys

v = sys.argv[1]
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
w = os.path.join(root, "workshop")
BS, Q = chr(92), chr(34)


def read(name):
    return open(os.path.join(w, name), encoding="utf8").read().replace("\r\n", "\n").strip()


# (Nov 6 2026: SteamCMD reads no escapes in an item file: a backslash and quote ended beta 6's change note at its first quote mark.
# Double quotes become single ones.)
def esc(s):
    return s.replace(Q, "'")


d = read("tester_description_%s.bbcode" % v)
c = read("tester_changenote_%s.txt" % v)
rows = [("appid", "108600"), ("publishedfileid", "3824968485"),
        ("contentfolder", os.path.join(os.path.expanduser("~"), "Zomboid", "Workshop", "ZeD-UI", "Contents").replace(chr(92), "/")),
        ("previewfile", os.path.join(w, "thumbnail", "year_1993_dark_animated.gif").replace(chr(92), "/")),
        ("description", esc(d)), ("changenote", esc(c)),
        ("visibility", "0")]   # (Nov 30 2026: a vdf with no visibility row flipped the public beta Hidden; it stays Public)
if len(sys.argv) > 2 and sys.argv[2] == "--note-only":   # (Nov 6 2026: Steam accepted this and posted no entry. A note only lands with a content upload.)
    rows = [r for r in rows if r[0] in ("appid", "publishedfileid", "changenote", "visibility")]
out = Q + "workshopitem" + Q + "\n{\n" + "".join("\t%s%s%s\t\t%s%s%s\n" % (Q, k, Q, Q, val, Q) for k, val in rows) + "}\n"
p = os.path.join(os.environ["TEMP"], "zed_note_3824968485.vdf" if len(sys.argv) > 2 else "zed_upload_3824968485.vdf")
open(p, "w", encoding="utf8", newline="\n").write(out)
print("description", len(d), "escaped", len(esc(d)), "changenote", len(c), "->", p)
