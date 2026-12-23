"""The outside camera: pictures of the game taken from outside it, so a test run does not stop the game (Dec 22 2026, Build).

The game's own way (getCore():TakeFullScreenshot) reads the screen, turns it round and writes the PNG in the middle of a frame:
at 4K the game stands still for about 1.4 seconds, and the readout in the corner falls from 120 to 30 or 50 for that second.
Here Windows hands over the picture already on the screen (Desktop Duplication, what screen recorders use) and this program
writes the PNG on a thread of its own. The test scripts need no change:

  the game's side   CAMERA_LUA, put first in the run's mods, takes TakeFullScreenshot's place: it prints
                    "ZEDQA outcam <name>.png <the clock's last seven figures>" and holds the frame for HOLD_MS, so what is on
                    the screen is what the script asked a picture of, even when its next line changes it
  this side         Camera(console, folder).start() reads those lines from the game's console and writes <folder>/<name>.png

  py -3 outcam.py <picture.png>            one picture of the screen now, with its times (a try)

For another runner (zedqa_run.ps1, Dec 22 2026):
  py -3 outcam.py --lua                    the game's side on one line, to put before a script's own first line; safe to put
                                           before every script of a run (it takes the place once)
  py -3 outcam.py --serve <console.txt> <Screenshots folder> --until <process id>
                                           this side, until that process (the runner) is gone
"""
import ctypes
import os
import queue
import sys
import threading
import time
from ctypes import POINTER, Structure, byref, c_int, c_long, c_longlong, c_ubyte, c_uint, c_ulong, c_ushort, c_void_p

HOLD_MS = 45
GAME = "Project Zomboid"        # (the title of the game's window)
CAMERA_LUA = """-- put here by whole_run.py (outcam.py says what for)
pcall(function()
    if ZEDQA_OUTCAM_REAL then return end
    local idx = __classmetatables[Core.class].__index
    local real = idx.TakeFullScreenshot
    ZEDQA_OUTCAM_REAL = real
    idx.TakeFullScreenshot = function(core, name)
        local t = getTimestampMs()
        print("ZEDQA outcam " .. tostring(name) .. " " .. tostring(t - math.floor(t / 10000000) * 10000000))
        while getTimestampMs() - t < %d do end
    end
end)
""" % HOLD_MS


class GUID(Structure):
    _fields_ = [("a", c_ulong), ("b", c_ushort), ("c", c_ushort), ("d", c_ubyte * 8)]


def guid(s):
    p = s.split("-")
    return GUID(int(p[0], 16), int(p[1], 16), int(p[2], 16), (c_ubyte * 8)(*bytes.fromhex(p[3] + p[4])))


class TexDesc(Structure):
    _fields_ = [(n, c_uint) for n in ("Width", "Height", "MipLevels", "ArraySize", "Format", "Count", "Quality", "Usage", "Bind", "Cpu", "Misc")]


class FrameInfo(Structure):
    _fields_ = [("LastPresent", c_longlong), ("LastMouse", c_longlong), ("Frames", c_uint), ("Coalesced", c_int), ("Protected", c_int),
                ("px", c_long), ("py", c_long), ("pvis", c_int), ("Meta", c_uint), ("Shape", c_uint)]


class Mapped(Structure):
    _fields_ = [("p", c_void_p), ("row", c_uint), ("depth", c_uint)]


def com(obj, idx, types, *args):
    """Calls method idx of a COM object; its HRESULT."""
    vt = ctypes.cast(obj, POINTER(POINTER(c_void_p)))[0]
    return ctypes.WINFUNCTYPE(c_long, c_void_p, *types)(vt[idx])(obj, *args) & 0xFFFFFFFF


def release(obj):
    if obj:
        com(obj, 2, ())


TIMEOUT, LOST = 0x887A0027, 0x887A0026


class Screen:
    """The main screen as Windows has it. grab() -> (bytes BGRA, width, height, row bytes)"""

    def __init__(self):
        self.dev, self.ctx, self.dup, self.stage, self.last = c_void_p(), c_void_p(), None, None, None
        lvl = c_uint()
        d3d = ctypes.windll.d3d11
        hr = d3d.D3D11CreateDevice(None, 1, None, 0x20, None, 0, 7, byref(self.dev), byref(lvl), byref(self.ctx)) & 0xFFFFFFFF
        if hr:
            raise OSError("D3D11CreateDevice %08X" % hr)
        self.open()

    def open(self):
        release(self.dup)
        self.dup = None
        dx, ad, out, out1, dup = c_void_p(), c_void_p(), c_void_p(), c_void_p(), c_void_p()
        P, G = POINTER(c_void_p), POINTER(GUID)
        com(self.dev, 0, (G, P), byref(guid("54ec77fa-1377-44e6-8c32-88fd5f44c84c")), byref(dx))      # IDXGIDevice
        com(dx, 7, (P,), byref(ad))                                                                   # GetAdapter
        com(ad, 7, (c_uint, P), 0, byref(out))                                                        # EnumOutputs(0)
        com(out, 0, (G, P), byref(guid("00cddea8-939b-4b83-a340-a685226666cc")), byref(out1))         # IDXGIOutput1
        hr = com(out1, 22, (c_void_p, P), self.dev, byref(dup))                                       # DuplicateOutput
        for o in (out1, out, ad, dx):
            release(o)
        if hr:
            raise OSError("DuplicateOutput %08X" % hr)
        self.dup = dup

    def grab(self, wait=0):
        info, res, tex = FrameInfo(), c_void_p(), c_void_p()
        P, G = POINTER(c_void_p), POINTER(GUID)
        hr = com(self.dup, 8, (c_uint, POINTER(FrameInfo), P), wait, byref(info), byref(res)) if self.dup else LOST
        if hr == LOST:                       # (the game changed the screen's mode)
            self.open()
            hr = com(self.dup, 8, (c_uint, POINTER(FrameInfo), P), 200, byref(info), byref(res))
        if hr == TIMEOUT:                    # nothing new since the last picture: that one still stands
            return self.last
        if hr:
            raise OSError("AcquireNextFrame %08X" % hr)
        try:
            com(res, 0, (G, P), byref(guid("6f15aaf2-d208-4e89-9ab4-489535d34f9c")), byref(tex))      # ID3D11Texture2D
            d = TexDesc()
            vt = ctypes.cast(tex, POINTER(POINTER(c_void_p)))[0]
            ctypes.WINFUNCTYPE(None, c_void_p, POINTER(TexDesc))(vt[10])(tex, byref(d))               # GetDesc
            if self.stage is None or (d.Width, d.Height) != self.size:
                release(self.stage)
                s = TexDesc(d.Width, d.Height, 1, 1, d.Format, 1, 0, 3, 0, 0x20000, 0)                # (staging, read by the CPU)
                self.stage, self.size = c_void_p(), (d.Width, d.Height)
                hr = com(self.dev, 5, (POINTER(TexDesc), c_void_p, P), byref(s), None, byref(self.stage))
                if hr:
                    raise OSError("CreateTexture2D %08X" % hr)
            vc = ctypes.cast(self.ctx, POINTER(POINTER(c_void_p)))[0]
            ctypes.WINFUNCTYPE(None, c_void_p, c_void_p, c_void_p)(vc[47])(self.ctx, self.stage, tex)  # CopyResource
            m = Mapped()
            hr = com(self.ctx, 14, (c_void_p, c_uint, c_uint, c_uint, POINTER(Mapped)), self.stage, 0, 1, 0, byref(m))
            if hr:
                raise OSError("Map %08X" % hr)
            data = ctypes.string_at(m.p, m.row * d.Height)
            ctypes.WINFUNCTYPE(None, c_void_p, c_void_p, c_uint)(vc[15])(self.ctx, self.stage, 0)      # Unmap
            self.last = (data, d.Width, d.Height, m.row)
            return self.last
        finally:
            release(tex)
            release(res)
            com(self.dup, 14, ())                                                                     # ReleaseFrame


def save(shot, path, level=1):
    from PIL import Image
    data, w, h, row = shot
    im = Image.frombuffer("RGBX", (w, h), data, "raw", "BGRX", row, 1).convert("RGB")
    tmp = path + ".part"
    im.save(tmp, "PNG", compress_level=level)
    os.replace(tmp, path)


def front():
    """The title of the window in front ("" with none)."""
    u = ctypes.windll.user32
    u.GetForegroundWindow.restype = c_void_p
    h = c_void_p(u.GetForegroundWindow())
    t = ctypes.create_unicode_buffer(256)
    u.GetWindowTextW(h, t, 256)
    return t.value


class Camera(threading.Thread):
    """Reads the game's console as it is written and takes the pictures asked for."""

    def __init__(self, console, folder, say=print):
        super().__init__(daemon=True)
        self.console, self.folder, self.say = console, folder, say
        self.done, self.taken, self.late, self.jobs, self.behind = False, 0, [], queue.Queue(), 0
        self.writers = [threading.Thread(target=self.write, daemon=True) for _ in range(3)]

    def write(self):
        while True:
            j = self.jobs.get()
            try:
                save(*j)
            except Exception as e:           # noqa: BLE001 (a picture lost is said, the run goes on)
                self.say("outcam: %s not written: %s" % (os.path.basename(j[1]), e))
            self.jobs.task_done()

    def run(self):
        for t in self.writers:
            t.start()
        scr, f, buf = None, None, b""
        ctypes.windll.winmm.timeBeginPeriod(1)
        while not self.done:
            if f is None:
                if not os.path.isfile(self.console):
                    time.sleep(0.2)
                    continue
                f = open(self.console, "rb")
                f.seek(0, 2)
                try:
                    scr = scr or Screen()
                except OSError as e:
                    self.say("outcam: " + str(e))
            part = f.read()
            if not part:
                if os.path.getsize(self.console) < f.tell():      # (a new game: a new console)
                    f.close()
                    f = None
                time.sleep(0.001)
                continue
            buf += part
            while b"\n" in buf:
                line, buf = buf.split(b"\n", 1)
                i = line.find(b"ZEDQA outcam ")
                if i < 0:
                    continue
                w = line[i + 13:].decode("utf-8", "replace").split()
                name, asked = w[0], float(w[1]) if len(w) > 1 else 0
                # (what is on the screen is taken: with the game not in front that is the desktop or another program)
                if front() != GAME:
                    self.behind += 1
                    self.say("outcam: %s NOT TAKEN: the game is not the window in front" % name)
                    continue
                try:
                    scr = scr or Screen()
                    t0 = time.time() * 1000 % 1e7         # (the game's clock in its line, cut the same way)
                    shot = scr.grab()
                    t1 = time.time() * 1000 % 1e7
                    if shot is None:
                        shot = scr.grab(100)
                    if not name.lower().endswith(".png"):
                        name += ".png"
                    self.jobs.put((shot, os.path.join(self.folder, os.path.basename(name))))
                    self.taken += 1
                    self.late.append((t0 - asked, t1 - asked))
                except OSError as e:
                    self.say("outcam: %s: %s" % (name, e))
        self.jobs.join()

    def stop(self):
        self.done = True
        self.join(30)
        if self.late:
            s = sorted(b for _, b in self.late)
            self.say("outcam: %d pictures; in hand %.0f ms after they were asked for (the middle one), %.0f at most, %d later than the hold of %d ms"
                     % (self.taken, s[len(s) // 2], s[-1], sum(1 for x in s if x > HOLD_MS), HOLD_MS))
        if self.behind:
            self.say("outcam: %d pictures NOT TAKEN, the game was not the window in front" % self.behind)


def alive(pid):
    k = ctypes.windll.kernel32
    h = k.OpenProcess(0x00100000, False, pid)          # (SYNCHRONIZE: enough to ask whether it has ended)
    if not h:
        return False
    gone = k.WaitForSingleObject(h, 0) == 0
    k.CloseHandle(h)
    return not gone


if __name__ == "__main__":
    if "--lua" in sys.argv:
        print(" ".join(x.strip() for x in CAMERA_LUA.split("\n") if x.strip() and not x.startswith("--")) + " ", end="")
        sys.exit(0)
    if "--serve" in sys.argv:
        i = sys.argv.index("--serve")
        pid = int(sys.argv[sys.argv.index("--until") + 1])
        cam = Camera(sys.argv[i + 1], sys.argv[i + 2], lambda x: print(x, flush=True))
        cam.start()
        while alive(pid):
            time.sleep(0.5)
        cam.stop()
        sys.exit(0)
    t = [time.time()]
    s = Screen()
    t.append(time.time())
    a = s.grab(500)
    t.append(time.time())
    b = s.grab(50) or a
    t.append(time.time())
    save(b, sys.argv[1])
    t.append(time.time())
    print("open %.0f ms, the first %.0f, the next %.0f, written %.0f; %dx%d" % (*[(t[i + 1] - t[i]) * 1000 for i in range(4)], b[1], b[2]))
