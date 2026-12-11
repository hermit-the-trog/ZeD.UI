"""Collections survey, step 4: fetch the mods that are not on disk yet with SteamCMD, anonymous only.

  python download.py <need.txt> [batch]     one Workshop id per line; batch = ids per steamcmd call (default 40)

Downloads land in C:/steamcmd/steamapps/workshop/content/108600/<id> and are left there. A batch that leaves ids
missing is retried once in smaller pieces; what is still missing is written to need.txt.left.
"""
import os
import subprocess
import sys

STEAMCMD = r"C:\steamcmd\steamcmd.exe"
CONTENT = r"C:\steamcmd\steamapps\workshop\content\108600"


def have(i):
    d = os.path.join(CONTENT, i)
    return os.path.isdir(d) and any(os.scandir(d))


def run(ids):
    args = [STEAMCMD, "+login", "anonymous"]
    for i in ids:
        args += ["+workshop_download_item", "108600", i]
    args += ["+quit"]
    subprocess.run(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3600)


def main(path, batch=40):
    ids = [x.strip() for x in open(path) if x.strip()]
    todo = [i for i in ids if not have(i)]
    print("to fetch", len(todo), flush=True)
    for k in range(0, len(todo), batch):
        chunk = todo[k:k + batch]
        try:
            run(chunk)
        except subprocess.TimeoutExpired:
            pass
        miss = [i for i in chunk if not have(i)]
        print("batch", k // batch + 1, "fetched", len(chunk) - len(miss), "missing", len(miss), flush=True)
        if miss:
            for j in range(0, len(miss), 5):
                try:
                    run(miss[j:j + 5])
                except subprocess.TimeoutExpired:
                    pass
    left = [i for i in ids if not have(i)]
    open(path + ".left", "w").write("\n".join(left))
    print("done; left", len(left), flush=True)


if __name__ == "__main__":
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 40)
