"""GIF writer: every frame stores only its changed pixels, in a 255-colour palette of its own, so nothing drains."""
import io, struct
import numpy as np
from PIL import Image, GifImagePlugin
def palette(px, k=255):
    c = (px >> 2).astype(np.int64); code = (c[:,0] << 12) | (c[:,1] << 6) | c[:,2]
    u, inv, cnt = np.unique(code, return_inverse=True, return_counts=True)
    m = np.zeros((len(u), 3)); np.add.at(m, inv.ravel(), px); m /= cnt[:, None]
    if len(u) <= k: return m
    w = np.sqrt(cnt)
    rep = np.maximum(1, np.round(w)).astype(int)
    a = np.repeat(m.round().astype(np.uint8), rep, axis=0); W = 512
    a = np.concatenate([a, np.repeat(a[-1:], (-len(a)) % W, axis=0)]).reshape(-1, W, 3)
    cen = np.array(Image.fromarray(np.ascontiguousarray(a)).quantize(k, method=Image.Quantize.MEDIANCUT).getpalette()[:3*k], float).reshape(-1, 3)
    for _ in range(10):
        l = near(m, cen); s = np.zeros_like(cen); n = np.zeros(len(cen))
        np.add.at(s, l, m * w[:, None]); np.add.at(n, l, w); ok = n > 0; cen[ok] = s[ok] / n[ok, None]
    return cen
def near(p, cen):
    out = np.empty(len(p), int); c2 = (cen ** 2).sum(1)
    for i in range(0, len(p), 20000):
        q = p[i:i+20000].astype(float); out[i:i+20000] = (c2 - 2 * q @ cen.T).argmin(1)
    return out
def write(frames, durs, path, tol=4):
    """frames: RGB uint8 arrays; repeats merge"""
    H, W = frames[0].shape[:2]; body = []; shown = None; keep = []
    for f, d in zip(frames, durs):
        if shown is None: m = np.ones((H, W), bool)
        else:
            m = np.abs(f.astype(int) - shown).max(2) > tol
            if not m.any(): keep[-1][1] += d; continue
        ys, xs = np.where(m); y0, y1, x0, x1 = ys.min(), ys.max()+1, xs.min(), xs.max()+1
        keep.append([(f, m, x0, y0, x1, y1), d]); shown = f.astype(int) if shown is None else np.where(m[..., None], f, shown).astype(int)
    out = [b"GIF89a" + struct.pack("<HHBBB", W, H, 0x70, 0, 0), b"!\xff\x0bNETSCAPE2.0\x03\x01\x00\x00\x00"]
    for (f, m, x0, y0, x1, y1), d in keep:
        r = f[y0:y1, x0:x1]; mm = m[y0:y1, x0:x1]; px = r[mm]
        cen = palette(px).round().clip(0, 255); idx = np.full(mm.shape, 255, np.uint8)
        uq, inv = np.unique(px, axis=0, return_inverse=True)
        idx[mm] = near(uq, cen)[inv.ravel()]
        im = Image.fromarray(idx, "P"); pl = cen.astype(np.uint8).ravel().tolist(); im.putpalette(pl + [0] * (768 - len(pl)))
        fp = io.BytesIO(); im.save(fp, "GIF", optimize=False); g = fp.getvalue()
        n = 2 << (g[10] & 7); tab = g[13:13+3*n]; p = 13 + 3*n
        while g[p] == 0x21:
            p += 2
            while g[p]: p += g[p] + 1
            p += 1
        assert g[p] == 0x2c and n == 256, n
        desc = struct.pack("<BHHHHB", 0x2c, x0, y0, x1-x0, y1-y0, 0x80 | 7 | (g[p+9] & 0x40))
        out += [b"!\xf9\x04" + struct.pack("<BHBB", 0x05, d // 10, 255, 0), desc, tab, g[p+10:-1]]
    open(path, "wb").write(b"".join(out) + b";")
    return len(keep)
