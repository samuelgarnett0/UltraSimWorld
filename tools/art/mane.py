"""The town's hair, laid the way Aethel's is (hero/hair3.py): broad pointed locks set out by direction over a smooth full shape, never sinking into the head.
python mane.py [style numbers] -> assets/people/hair.bin.  Working space: chin at y 0, eyes at y .1055 k, face to -Z, x to their right. Files hold head space with the eyes at the origin."""
import sys, os, json, struct, zlib, pickle, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(1, HERE + '/hero')
from hair3 import Hair3, un, R; from hairdo import Scalp, dirv, slerp, azel; from geo import ss, cat; from scipy.spatial import cKDTree; import trimesh
OUT = '/home/user/art/out'; NAMES = 24
LINE = [[0, 30, 52, 64, 76, 84, 94, 100, 108, 120, 150, 180], [27, 25.5, 19, 7, -7, -15, -17, -19, -34, -42, -47, -50]]
BIG = (.1200, .1385, .149, .118, 2.25, .010, .0095, -.12, -.72) # the outer shape: half width, height, front, back, squareness, least thickness, thickness at the nape, where it closes down
_base = None
def base():
    global _base
    if _base is None:
        o = []
        for sex in ('male', 'female'): z = np.load(f'{OUT}/folk_{sex}.npz'); V = z['V'][z['P'] < 3].astype(float); f = z['V'][z['P'] == 0]; o.append((V, f[:, 1].min(), V[:, 1].max()))
        chin = np.mean([q[1] for q in o]); top = max(q[2] for q in o); sh = R(0, -chin, 0); S = [Scalp(q[0] + sh, top - chin) for q in o]; S[0].T = np.maximum(S[0].T, S[1].T); fr = np.concatenate([q[0][q[0][:, 2] < -.02] + sh for q in o]); _base = (S[0], fr, chin); print('head', round(top - chin, 4), 'k', round(S[0].k, 3), 'chin', round(chin, 4))
    return _base
class Mane(Hair3):
    def __init__(s, seed, lod=0, big={}, line={}):
        s.sc, s.fr, s.chin = base(); s.k = s.sc.k; s.C = s.sc.C; s.V, s.N, s.U, s.D, s.T, s.n = [], [], [], [], [], 0; s.rg = np.random.default_rng(seed); s.u = s.rg.uniform; s.id = 0; s.eye = R(0, -s.chin, 0); s.kd = cKDTree(s.fr[:, :2]); s.lod = lod
        s.big = list(BIG); nm = ('ax', 'ay', 'zf', 'zb', 'p', 'mn', 'nape', 'f0', 'f1'); [s.big.__setitem__(nm.index(q), v) for q, v in big.items()]; L = dict(zip(*LINE)); L.update(line); q = sorted(L); from scipy.interpolate import PchipInterpolator; pc = PchipInterpolator(q, [L[i] for i in q]); s.ln = lambda a: float(pc(abs((a + 180) % 360 - 180)))
    def vol(s, D): D = np.asarray(D, float); ax, ay, zf, zb, p, mn, nape, f0, f1 = s.big; y = D[..., 1]; zr = (zf + zb) / 2 - (zf - zb) / 2 * np.sin(np.clip(D[..., 2] * 1.6, -np.pi / 2, np.pi / 2)); r = ((np.abs(D[..., 0]) / ax) ** p + (np.abs(y) / ay) ** p + (np.abs(D[..., 2]) / zr) ** p) ** (-1 / p); v = np.maximum(r - s.rad(D) / s.k, mn); low = ss(f0, f1, y); return v * (1 - low) + nape * low
    def lock(s, P, D0, w, th=.15, bulge=.5, root=.5, layer=.8, tint=None, roll=0., m=None, end=.0):
        n_ = len(P); m = m or (3 if s.lod else 5); k = s.k; L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; t = L / max(L[-1], 1e-9); f = np.clip((t - bulge) / (1 - bulge), 0, 1); W = np.maximum(w * k * np.where(t < bulge, root + (1 - root) * np.sin(np.clip(t / bulge, 0, 1) * np.pi / 2), (1 - f) ** .62 * (1 + .20 * np.sin(f * np.pi)) * (1 - end) + end), .0002 if not end else .0012)
        if end > .5: W = W * np.sqrt(np.clip(1 - np.clip((t - .90) / .105, 0, 1) ** 2, .02, 1)) * (1 + .07 * np.sin(L / k * 190 + s.id * 1.7)) # a loc: rounded off at the end, and never quite even
        T = un(np.gradient(P, axis=0)); n = un(D0 - T * (D0 * T).sum(1, keepdims=True)); x = np.cross(T, n); a = roll * t ** 1.5; ca, sa = np.cos(a)[:, None], np.sin(a)[:, None]; n2 = n * ca + x * sa; x2 = x * ca - n * sa; q = np.linspace(-1, 1, m); h = 1 - np.abs(q) ** 2.4; tint = s.u() if tint is None else tint; b0 = s.n; Rr = np.linalg.norm(P - s.C, axis=1)
        X = q[None] * W[:, None]; sag = X ** 2 / (2 * Rr[:, None]) * (1 - .4 * t[:, None]); V = P[:, None] + x2[:, None] * X[..., None] + n2[:, None] * (h[None] * W[:, None] * th * 2 - sag - .0010 * np.abs(q)[None] ** 3 * np.minimum(1, W / .005)[:, None])[..., None]
        N = un(un(n2[:, None] + x2[:, None] * (q * .60)[None, :, None]) * .45 + D0[:, None] * .55); U = np.stack([np.broadcast_to(q[None], X.shape), np.broadcast_to(t[:, None], X.shape)], -1); C = np.stack([np.full(X.shape, layer), np.full(X.shape, tint), np.broadcast_to(t[:, None], X.shape), np.ones(X.shape)], -1)
        i, j = np.meshgrid(np.arange(n_ - 1), np.arange(m - 1), indexing='ij'); a_ = b0 + i * m + j; F = [np.c_[a_.ravel(), a_.ravel() + 1, a_.ravel() + m + 1], np.c_[a_.ravel(), a_.ravel() + m + 1, a_.ravel() + m]]; s.V.append(V.reshape(-1, 3)); s.N.append(N.reshape(-1, 3)); s.U.append(U.reshape(-1, 2)); s.D.append(C.reshape(-1, 4)); s.n += n_ * m
        if not s.lod: # the back of it
            u0 = s.n; e = np.arange(n_ - 1); s.V.append(P - n2 * (W * th * .4)[:, None]); s.N.append(un(-n2 * .5 + D0 * .5)); s.U.append(np.c_[np.zeros(n_), t]); s.D.append(np.c_[np.full(n_, layer * .55), np.full(n_, tint), t, np.ones(n_)]); s.n += n_
            F += [np.c_[b0 + e * m, b0 + (e + 1) * m, u0 + e + 1], np.c_[b0 + e * m, u0 + e + 1, u0 + e], np.c_[b0 + e * m + m - 1, u0 + e, u0 + e + 1], np.c_[b0 + e * m + m - 1, u0 + e + 1, b0 + (e + 1) * m + m - 1]]
        s.T += F; s.id += 1
    def strand(s, path, w, seg=13, points=2, spread=1., frm=.50, cut=None, tint=None, **k):
        """One lock along a path, its end coming to several points."""
        u = s.u; tint = u() if tint is None else tint; seg = seg if not s.lod else max(5, int(seg * .55)); P, D = path(np.linspace(0, 1, seg)); s.lock(P, D, w * (1.45 if s.lod else 1.), tint=tint, **k); sg = 1 if u() < .5 else -1
        for j in range(points - 1 if not s.lod else 0):
            g_ = sg * (1 if j % 2 == 0 else -1); e = u(.74, .97) if cut is None else cut; f0 = frm - .12; t2 = np.linspace(f0, e, max(6, int(seg * .62))); f = np.clip((t2 - f0) / (e - f0), 0, 1); P, D = path(t2, off=g_ * w / .12 * (.32 + spread * (.55 + .25 * j) * f ** 1.5)); s.lock(P + D * .0008 * (j + 1) * f[:, None] ** .5, D, w * u(.56, .70), tint=(tint + .10 * (j + 1)) % 1, **{**k, 'bulge': .28, 'root': .55})
    def lay(s, d1, w, d0=None, bow=0., curl=0., up=.0, tip=.012, rise=1., flick=0., rt=1., hump=0., close=.42, **k):
        """Over the head from the whorl (or d0) to d1. rt: how high it starts, as a share of the full height; hump: rise near the root"""
        d1 = un(np.asarray(d1, float)); d0 = un(slerp(dirv(192, 78), dirv(azel(d1)[0], 44), .10)) if d0 is None else un(np.asarray(d0, float)); ax = un(np.cross(d0, d1))
        def path(t, off=0.):
            g_ = np.clip(t, 0, 1); D = un(np.array([slerp(d0, d1, v) for v in g_]) + ax * (bow * np.sin(np.pi * g_) + curl * g_ ** 3 + off)[:, None]); v = s.vol(D) * rise; e = ss(close, 1., g_); h = v * (1 - e) + tip * e + flick * ss(.62, 1.05, g_) + up * (1 - e * .6) + hump * np.sin(np.pi * np.clip(g_, 0, 1) ** .62) ** 1.2; return s.at(D, h * (rt + (1 - rt) * ss(0, .24, g_))), D
        s.strand(path, w, **k)
    def drape(s, a, y1, w, d0=None, a1=None, el=-6, up=0., out=0., back=0., inx=0., wave=0., turns=1., ph=0., flip=0., share=.44, bow=0., rise=1., ride=0., **k):
        """Over the head to the side of it and then straight down to height y1 (chin 0)."""
        d1 = dirv(a, el); d0 = un(slerp(dirv(192, 78), dirv(a, 44), .10)) if d0 is None else un(np.asarray(d0, float)); ax = un(np.cross(d0, d1)); K_ = s.k
        def path(t, off=0.):
            t = np.asarray(t, float); g_ = np.clip(t / share, 0, 1); off = np.broadcast_to(off, t.shape); D = un(np.array([slerp(d0, d1, v) for v in g_]) + ax * (bow * np.sin(np.pi * g_) + off)[:, None]); P = s.at(D, s.vol(D) * rise + up); v = np.clip((t - share) / (1 - share), 0, 1); H_ = un(D * R(1, 0, 1)); tn = np.cross(R(0, 1, 0), H_); y0 = P[:, 1]; w_ = wave * ss(0, .25, v); an = ph + v * turns * 6.283
            Q = P + H_ * ((out * np.sin(np.pi * v * .62) + flip * v ** 3 + ride * ss(.012, -.115, (y0 * (1 - v) + y1 * K_ * v) / K_) + w_ * .75 * np.cos(an)) * K_)[:, None] + tn * (w_ * np.sin(an) * K_)[:, None] + np.c_[-inx * np.sign(P[:, 0]) * v * v * K_, (y1 * K_ - y0) * v, back * v * K_]; f = ss(0, .3, v)[:, None]; return Q, un(D * (1 - f) + (H_ + tn * (w_ * 28 * np.sin(an))[:, None] + R(0, .12, 0)) * f)
        s.strand(path, w, **k)
    def free(s, P, w, out=None, seg=13, **k): # a lock through given points; out: which way it faces
        def path(t, off=0.):
            Q = cat(P, 40); i = np.asarray(t) * 39; a = np.floor(i).astype(int).clip(0, 38); f = (i - a)[:, None]; q = Q[a] * (1 - f) + Q[a + 1] * f; D = un(q - s.C) if out is None else np.broadcast_to(un(np.asarray(out, float)), q.shape); T = un(np.gradient(Q, axis=0))[a]; x = un(np.cross(T, D)); return q + x * (np.broadcast_to(off, i.shape) * .12 * s.k)[:, None], D
        s.strand(path, w, seg, **k)
    def cap(s, n=120, m=16, h=None, shade=.50, top=90): # what lies beneath the locks
        if s.lod: n, m = 26, 8
        az = np.arange(n) * 360 / n - 180; f = np.arange(m + 1) / m; D = np.array([[dirv(a, min(s.ln(a), top) + (top - min(s.ln(a), top)) * v) for a in az] for v in f]); H = (np.maximum(s.vol(D) - .0090, .002) * (.25 + .75 * ss(-.45, .55, D[..., 1])) if h is None else h) * np.clip(.10 + f[:, None] * 4, 0, 1) ** .7; V = s.at(D, H); b0 = s.n; c = n * (m + 1); s.V.append(V.reshape(-1, 3)); s.N.append(D.reshape(-1, 3)); s.U.append(np.tile([0., .3], (c, 1))); s.D.append(np.tile([shade, .5, .2, 0.], (c, 1))); i, j = np.meshgrid(np.arange(m), np.arange(n), indexing='ij'); on = np.array([s.ln(q) < top - .5 for q in az]); w_ = on[j] & on[(j + 1) % n]; i, j = i[w_], j[w_]; a, b = b0 + i * n + j, b0 + i * n + (j + 1) % n; s.T += [np.c_[a.ravel(), b.ravel(), b.ravel() + n], np.c_[a.ravel(), b.ravel() + n, a.ravel() + n]]; s.n += c
    def cloud(s, size, amp, height, line=None, seed=1, lift=0., flat=.0): # curls: one soft mass with a scalloped edge and a drawn crease between the curls. height(D): how thick
        rg = np.random.default_rng(seed); ic = trimesh.creation.icosphere(3 if s.lod else 5); D = un(ic.vertices.astype(float)); T = ic.faces; g = np.pi * (3 - 5 ** .5); n = int(4 / (np.radians(size) ** 2) * .95); i = np.arange(n) + .5; y = 1 - 2 * i / n; r = np.sqrt(1 - y * y); c = un(np.c_[np.cos(g * i) * r, y, np.sin(g * i) * r] + rg.normal(0, np.radians(size) * .20, (n, 3)))
        ln = line or s.ln; az = np.degrees(np.arctan2(D[:, 0], -D[:, 2])); el = np.degrees(np.arcsin(np.clip(D[:, 1], -1, 1))); lo = np.array([ln(a) for a in az]); inside = np.sqrt(np.clip((el - lo + 4) / np.interp(np.abs(az), [0, 60, 100, 180], [26, 20, 14, 14]), 0, 1)) ** 1.1; q, ix = cKDTree(c).query(D, 2); rr = np.radians(size) * .92; bump = np.sqrt(np.clip(1 - (q[:, 0] / rr) ** 2 * (1 - flat), 0, 1)); crease = np.clip((q[:, 1] - q[:, 0]) / (rr * .55), 0, 1); hh = height(D) * inside + .001; V = s.at(D, hh + amp * (bump - .55) * inside + lift); keep = (el - lo > 0)[T].any(1); T = T[keep]; under_ = el < lo; D2 = np.array([dirv(a, l) for a, l in zip(az, lo)]); V = np.where(under_[:, None], s.at(D2, .0015 + 0 * lo), V)
        nn = np.zeros_like(V); fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); [np.add.at(nn, T[:, k], fn) for k in range(3)]; nn = un(nn); nn = np.where(((nn * D).sum(1) < 0)[:, None], -nn, nn); own = ix[:, 0]; tc = np.sort(own[T], 1)[:, 1]; key = np.c_[T.ravel(), np.repeat(tc, 3)]; uq2, inv = np.unique(key, axis=0, return_inverse=True); src = uq2[:, 0]; own = uq2[:, 1]; T = inv.reshape(-1, 3); V, nn, D, crease = V[src], nn[src], D[src], crease[src]; ix = np.c_[own, own]; rel = D - c[ix[:, 0]]; e1 = un(np.cross(c[ix[:, 0]], R(0, 1, 0)) + 1e-6); e2 = np.cross(c[ix[:, 0]], e1); x = (rel * e1).sum(1) / rr; y2 = (rel * e2).sum(1) / rr; tint = rg.uniform(0, 1, n)[ix[:, 0]]; uq = np.unique(T); rm = np.zeros(len(V), int); rm[uq] = np.arange(len(uq)); s.V.append(V[uq]); s.N.append(un(nn * .7 + D * .3)[uq]); s.U.append(np.c_[np.clip(x, -1.5, 1.5), np.clip(y2, -1.5, 1.5)][uq]); s.D.append(np.c_[.42 + .58 * crease ** .6, tint, np.full(len(V), .3), np.full(len(V), 2.)][uq]); s.T.append(rm[T] + s.n); s.n += len(uq); s.id += n
    def ball(s, c, r, shade=.8): ic = trimesh.creation.icosphere(1 if s.lod else 2); D = un(ic.vertices.astype(float)); n = len(D); s.V.append(R(*c) + D * np.asarray(r)); s.N.append(D); s.U.append(np.tile([0., .3], (n, 1))); s.D.append(np.tile([shade, .5, .2, 0.], (n, 1))); s.T.append(ic.faces + s.n); s.n += n
    # ---- pieces that several cuts share
    def q(s, n): return max(3, int(round(n * .62))) if s.lod else n
    def nape(s, y=.0, n=(8, 6)):
        k, u = s.k, s.u; neck = lambda a, y_, h: R(np.sin(np.radians(a)) * (.0545 + h) * k, y_ * k, .024 * k - np.cos(np.radians(a)) * (.0580 + h) * k)
        for as_, yb, h, w, l in ((np.linspace(124, 236, s.q(n[0])), .014, .0035, .0135, .45), (np.linspace(131, 229, s.q(n[1])), .034, .0070, .0140, .60)):
            for a in as_: a2 = a + u(-4, 4); y1 = yb + y + u(-.006, .008) + .030 * (abs(a - 180) / 56) ** 2; s.free(np.array([s.at(dirv(a, 4), .010 + h), s.at(dirv(a, -16), .009 + h), s.at(dirv(a * .98 + 3.6, -30), .0055 + h), neck(a2, .058, .0055 + h), neck(a2, (.058 + y1) / 2, .003 + h), neck(a2 + u(-5, 5), y1, .003 + h)]), w, layer=l, bulge=.45, root=.8, points=2)
    def back(s, rows, az=(108, 252)): # (how many, elevation of the ends, width, layer, lift, height of the ends, flick)
        for n, e0, w, l, up, tip, fl in rows:
            for a in np.linspace(*az, s.q(n)): s.lay(dirv(a + s.u(-5, 5), e0 + s.u(-8, 8)), w * s.u(.85, 1.2), bow=s.u(-.10, .10), curl=s.u(-.18, .18), up=up + s.u(0, .0025), tip=tip, flick=fl * s.u(.4, 1.5), points=3, layer=l, frm=.60, spread=1.3)
    def parted(s, a0, rows=((62, 60), (74, 84), (86, 110), (100, 136)), e1=2, up=.0052, w=.0170, wave=0.): # over the crown from a parting line, so the skin never shows along it
        for g in (1, -1):
            for e, a in rows: d0 = dirv(a0 + g * 1.0, e) if e <= 90 else dirv(180 + a0, 180 - e); s.lay(dirv(g * a, e1 + s.u(-4, 4)), w, d0, bow=g * .10, curl=g * wave, up=up, tip=float(s.vol(dirv(g * a, e1))) * .9, rt=.62, points=2, layer=1., frm=.68, root=.7)
    BACK = ((8, -36, .0195, .72, -.003, .016, .003), (8, -20, .0215, .86, .0005, .024, .005), (8, 3, .0215, .97, .0045, .032, .007))
    def sides(s, L, sg=(1, -1)): # (azimuth, elevation of the end, width, layer, lift, end height, flick, curl)
        for g in sg:
            for a, e, w, l, up, tp, fl, c in L: s.lay(dirv(g * a + s.u(-3, 3), e + s.u(-4, 4)), w * s.u(.9, 1.1), bow=g * s.u(.02, .12), curl=g * c, up=up, tip=tp, flick=fl, points=3, layer=l, frm=.60, spread=1.3)
    SIDES = ((106, -10, .0190, .80, .0, .019, .005, .10), (92, -14, .0180, .82, .0014, .018, .004, .06), (112, 0, .0200, .92, .0036, .026, .008, .16), (97, 3, .0195, .97, .0052, .027, .007, .12), (84, -8, .0170, .97, .0048, .021, .005, .04))
    def temple(s, d=0., sg=(1, -1), k=1.): # in front of the ear, d lower by that many degrees
        for g in sg:
            for a, e, w, l, up, cu, tip in ((80, -28, .0135, .74, -.002, -.02, .010), (69, -34, .0140, .80, .0, -.10, .010), (59, -28, .0140, .84, -.001, -.10, .010), (47, -22, .0140, .82, -.001, -.10, .010), (38, -14, .0135, .80, -.002, -.02, .009), (54, -18, .0150, .82, -.002, -.02, .010), (73, -22, .0165, .94, .0040, .06, .015), (57, -24, .0155, .96, .0050, -.10, .012)): s.lay(dirv(g * a, e + d + s.u(-3, 3)), w * s.u(.9, 1.1) * k, bow=g * s.u(.08, .16), curl=g * cu, up=up, tip=tip, points=3 if l > .9 else 2, layer=l, frm=.62)
    def fringe(s, L, tip=.0085, pts=3): # (x, y from the eyes, width, bow, curl, lift)
        for x, y, w, b, c, up in L: s.lay(s.face(x, y), w, bow=b, curl=c, up=up, tip=tip, points=pts if not s.lod else 1, layer=min(1., .74 + up * 32), frm=.64, spread=1.15)
    def crown(s, L): # loose locks over everything: (azimuth, elevation, width, bow, curl, lift, flick)
        for a, e, w, b, c, up, fl in L: d = dirv(a, e); s.lay(d, w, bow=b, curl=c, up=up, tip=float(s.vol(d)) + .003, flick=fl, points=2, layer=1., bulge=.55, root=.30, frm=.66)
    CROWN = ((36, 4, .0135, .20, -.26, .0070, .0), (-37, 8, .0135, -.20, .26, .0070, .0), (64, 0, .0150, .20, -.10, .0072, .002), (-66, -4, .0150, -.20, .10, .0072, .002), (118, 14, .0150, .20, .16, .0070, .004), (-120, 16, .0150, -.20, -.16, .0070, .004), (165, 6, .0150, .14, -.20, .0075, .005), (-168, 2, .0150, -.14, .20, .0075, .005))
    def spikes(s, k=1.):
        for g in (1, -1):
            for a, e, w, fl, up in ((95, 20, .0125, .016, .0060), (99, -2, .0150, .021, .0060), (106, -17, .0140, .021, .0045), (88, -20, .0110, .012, .0035), (148, -22, .0130, .012, .0030)): d = dirv(g * (a + s.u(-4, 4)), e + s.u(-5, 5) + 3 * g); s.lay(d, w, up=up, tip=float(s.vol(d)) * .85, flick=fl * k, bow=g * s.u(.02, .12), curl=g * s.u(-.05, .14), points=2, layer=1., bulge=.62, frm=.7)
    def done(s, hat=None):
        V, N, U, D, T = s.arrays(); q = V - s.C; rr = np.linalg.norm(q, axis=1); dn = q / rr[:, None]; e = np.degrees(np.arcsin(np.clip(dn[:, 1], -1, 1))); low = V[:, 1] < s.C[1] - .115 * s.k
        kt = cKDTree(dn); tp = np.array([np.percentile(rr[i], 88) for i in kt.query_ball_point(dn, .07, workers=2)]); D[:, 0] = np.where(low, D[:, 0], (.55 + .45 * D[:, 0]) * (1 - .55 * ss(.004, .022, tp - rr)))
        if hat is not None: # whatever the hat covers lies flat under it
            h = rr - s.rad(dn); lvl = V[:, 1] + s.chin - hat - .22 * V[:, 2]; k = ss(-.022, .004, lvl); lim = (.0135 - .0095 * ss(15, 42, e)) * s.k; rr2 = np.where(h > lim, h * (1 - k) + lim * k, h) + s.rad(dn); V = np.where((lvl > -.03)[:, None], s.C + dn * rr2[:, None], V)
        return V + R(0, s.chin, 0), N, np.where(D[:, 3:] > 1.5, U, np.c_[U[:, 0], e / 90]), D, T
exec(open(HERE + '/manes.py').read())
def one(a): i, suf, l = a; s = make(i, l); V, N, U, D, T = s.done(.046 if suf else None); return a, V, N, U, D, T, s.id
if __name__ == '__main__':
    todo = [int(x) for x in sys.argv[1:]] or list(range(1, NAMES)); cache = f'{OUT}/manes.pkl'; had = pickle.load(open(cache, 'rb')) if os.path.exists(cache) else {}; from multiprocessing import Pool
    with Pool(4) as p: had.update({r[0]: r[1:] for r in p.imap_unordered(one, [(i, f, l) for i in todo for f in ('', 'h') for l in (0, 1)])})
    pickle.dump(had, open(cache, 'wb')); import pack as K; blobs, idx, off = [], {}, 0
    for (i, suf, l), (V_, N, UV, D, T, _) in sorted(had.items()):
        V = V_ + K.EYE_; n = len(V); W = K.one('head', n); k = np.clip((-.105 - V_[:, 1]) / .10, 0, 1) * .85; W[:, K.BN.index('head')] = 1 - k; W[:, K.BN.index('chest')] = k; o, w = K.bones4(W); q = K.q_; al = np.where(D[:, 3] < .01, 0, np.where(D[:, 3] > 1.5, 16 / 255, .10 + .90 * np.clip(D[:, 2], 0, 1)))
        pv = np.array([0, 1.535, .010]); VH = pv + (V - pv) * 1.13 - [0, .030, 0] # grows with the head only: the body's narrower shoulders must not pinch it
        A = dict(V=(q(VH, 8192), '<f4'), N=(q(N, 256), '<f4'), UV=(q(UV, 512), '<f4'), UV2=(np.c_[np.full(n, K.LAYER['hair'] + 128.), np.zeros(n)], '<f4'), C=(np.c_[np.full(n, K.HR / 255), q(D[:, 1], 255), q(D[:, 0], 255), q(al, 255)], '<f4'), B=(o, '<i4'), W=(q(w, 1024), '<f4'), I=(T[:, ::-1], '<i4')); raw = b''; a = {}
        for nm, (x, ty) in A.items(): b = np.ascontiguousarray(np.asarray(x).astype(ty)).tobytes(); a[nm] = [len(raw), len(b)]; raw += b
        z = zlib.compress(raw, 9); idx[f'hair{i}{suf}{l}'] = dict(o=off, z=len(z), n=len(raw), a=a); blobs.append(z); off += len(z)
    j = json.dumps(dict(parts=idx), separators=(',', ':')).encode()
    with open(HERE + '/../../assets/people/hair.bin', 'wb') as f: f.write(struct.pack('<I', len(j)) + j); [f.write(b) for b in blobs]
    print('OK hair', round((off + len(j)) / 1e6, 2), 'MB', {i: [len(had[(i, '', l)][4]) for l in (0, 1)] for i in range(1, NAMES) if (i, '', 0) in had})
