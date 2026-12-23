"""Every check that needs no game, in one go.

  python static_checks.py               the game's own Lua compiler over every Lua file (KCheck.java: as the game runs it, and
                                        as it runs with -debug), kahlua_guard, locals_guard (where it is there), i18n_guard
  python static_checks.py --sims        and every sim after that (run_sims.py)
  python static_checks.py --root DIR    the Lua of another copy of the mod (a stage folder, a worktree), not this repo's own

(Dec 22 2026, QA's bug hunt, p2-S1: no run, stage or send called any of these, and three of them passed an empty folder.)
zedqa_run.ps1 calls it before a release test and does not start the game when it fails. Exit code 0 only when each check
ran, had something to look at and passed. The game is found where the runner has it, or at PZ_DIR; KCheck is built once with
the PC's own javac (a JDK), into the temp folder.
"""
import glob
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
GAME = os.environ.get("PZ_DIR") or r"E:\Project Zomboid\steamapps\common\ProjectZomboid"


def run(cmd, cwd=None, timeout=1800):
    try:
        p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout)
        return p.returncode, (p.stdout or "") + (p.stderr or "")
    except (OSError, subprocess.TimeoutExpired) as e:
        return 99, "%s: %s" % (type(e).__name__, e)


def lua_files(root):
    out = []
    for d, _, fs in os.walk(os.path.join(root, "42", "media", "lua")):
        out += [os.path.join(d, f) for f in fs if f.endswith(".lua")]
    return sorted(out)


def javac():
    env = os.environ.get("JAVA_HOME")
    if env and os.path.isfile(os.path.join(env, "bin", "javac.exe")):
        return os.path.join(env, "bin", "javac.exe")
    return shutil.which("javac") or (sorted(glob.glob(r"C:\Program Files\Java\jdk*\bin\javac.exe")) or [None])[-1]


def kcheck(files):
    java, jar = os.path.join(GAME, "jre64", "bin", "java.exe"), os.path.join(GAME, "projectzomboid.jar")
    for p in (java, jar):
        if not os.path.isfile(p):
            return 99, "no %s (set PZ_DIR to the game's folder)" % p
    src = os.path.join(HERE, "KCheck.java")
    with open(src, "rb") as f:
        out = os.path.join(tempfile.gettempdir(), "zed_kcheck_" + hashlib.sha1(f.read()).hexdigest()[:12])
    if not os.path.isfile(os.path.join(out, "KCheck.class")):
        jc = javac()
        if not jc:
            return 99, "no javac on this PC to build KCheck.java with (a JDK, JAVA_HOME)"
        os.makedirs(out, exist_ok=True)
        code, said = run([jc, "-d", out, src])
        if code != 0:
            return 99, "KCheck.java did not build: " + said
    fd, lst = tempfile.mkstemp(suffix=".txt", prefix="zed_kcheck_")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write("\n".join(files) + "\n")
    try:
        return run([java, "-cp", jar + ";" + out, "KCheck", "@" + lst])
    finally:
        os.remove(lst)


def main():
    a = sys.argv[1:]
    root = os.path.abspath(a[a.index("--root") + 1]) if "--root" in a else REPO
    own = os.path.normcase(os.path.realpath(root)) == os.path.normcase(os.path.realpath(REPO))
    t0, bad, done = time.time(), 0, 0

    def tell(name, code, said):
        nonlocal bad, done
        done += 1
        lines = [l for l in said.strip().splitlines() if l.strip()]
        if code == 0:
            last = [l for l in lines if l.startswith(("KCheck:", "RESULT", "locals_guard:", "kahlua_guard:")) or "sims," in l] or lines[-1:]
            print("ok    %s: %s" % (name, "; ".join(l.strip() for l in last)))
            return
        bad += 1
        print("FAIL  %s (exit %d)" % (name, code))
        wrong = [l for l in lines if any(w in l for w in ("FAIL", "KAHLUA", "TIMEOUT", "NO COUNT", "Error", "error", "no "))] or lines
        for l in wrong[:20]:
            print("        " + l.strip()[:240])

    files = lua_files(root)
    if own:                     # the release test's own scripts too: one the game can't read stops the run there
        with open(os.path.join(HERE, "release_test.txt"), encoding="utf-8") as f:
            files += [os.path.join(HERE, l.split("|")[0].strip()) for l in f if "|" in l and not l.lstrip().startswith("#")]
    tell("the game's own compiler", *kcheck(files))
    py = [sys.executable, "-I"]
    tell("kahlua_guard", *run(py + [os.path.join(HERE, "kahlua_guard.py"), "--path", os.path.join(root, "42", "media", "lua")]))
    g = os.path.join(HERE, "locals_guard.py")
    if os.path.isfile(g):       # (it reads 42/media/lua under the folder it is started from)
        tell("locals_guard", *run(py + [g], cwd=root))
    if own:                     # (it reads its own repo's words and Lua, no other copy's)
        tell("i18n_guard", *run(py + [os.path.join(HERE, "i18n_guard.py")]))
    if "--sims" in a:
        tell("the sims", *run(py + [os.path.join(HERE, "run_sims.py")], timeout=7200))
    print("static_checks: %d checks on %s, %d failed, %.0f s" % (done, "this repo" if own else root, bad, time.time() - t0))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
