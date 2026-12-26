"""Aethel's hair, after the design sheet: a smooth full shape that parts from a whorl at the crown, broad flat locks laid over one another and ending in a few points,
a fringe that meets between the eyes, locks in front of the ears, ends that turn out at the sides, layers down the back and a feathered nape.
Every lock is laid out by direction from the middle of the head and a height above the skin, so none of it can sink in."""
from geo import *; from hairdo import Scalp, dirv, slerp, azel
from scipy.spatial import cKDTree; from scipy.ndimage import map_coordinates
R = lambda *v: np.array(v, float); un = lambda q: q / np.maximum(np.linalg.norm(q, axis=-1, keepdims=True), 1e-9)
def line(a): # where the hair starts, by direction round the head
    return float(np.interp(abs((a + 180) % 360 - 180), [0, 30, 52, 64, 76, 84, 94, 100, 108, 120, 150, 180], [40, 37, 27, 12, 4, 6, 4, -16, -34, -42, -47, -50]))
class Hair3:
    def __init__(s, skin, eye, seed=5):
        s.sc = Scalp(skin, skin[:, 1].max()); s.k = s.sc.k; s.C = s.sc.C; s.V, s.N, s.U, s.D, s.T, s.n = [], [], [], [], [], 0; s.rg = np.random.default_rng(seed); s.id = 0; s.eye = eye; fr = skin[skin[:, 2] < -.02]; s.fr = fr; s.kd = cKDTree(fr[:, :2])
    def rad(s, D): az = np.degrees(np.arctan2(D[..., 0], -D[..., 2])); el = np.degrees(np.arcsin(np.clip(D[..., 1], -1, 1))); return map_coordinates(s.sc.T, [np.clip((el + 60) / 5, 0, 30).ravel(), ((az + 180) % 360 / 5).ravel()], order=1, mode='nearest').reshape(D.shape[:-1])
    def vol(s, D): # how full the hair is: the gap between the head and a smooth round outer shape, closing down to nothing much at the nape
        D = np.asarray(D, float); y = D[..., 1]; zr = .134 + .017 * -np.sin(np.clip(D[..., 2] * 1.6, -np.pi / 2, np.pi / 2)); p = 2.25; r = ((np.abs(D[..., 0]) / .1215) ** p + (np.abs(y) / .1400) ** p + (np.abs(D[..., 2]) / zr) ** p) ** (-1 / p); v = np.maximum(r - s.rad(D) / s.k, .010); low = ss(-.12, -.72, y); return v * (1 - low) + .0095 * low
    def at(s, D, h): return s.C + D * (s.rad(D) + np.asarray(h) * s.k)[..., None]
    def face(s, x, y): # direction of a point on the face, x to his right, y from the eyes
        x, y = x * s.k, s.eye[1] + y * s.k; d, i = s.kd.query([x, y], k=8); return un(R(x, y, s.fr[i][:, 2].mean()) - s.C)
    def lock(s, P, D0, w, th=.15, bulge=.5, root=.5, layer=.8, tint=None, roll=0., m=7, end=.0):
        """P path, D0 outward direction along it"""
        n_ = len(P); k = s.k; L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; t = L / L[-1]; f = np.clip((t - bulge) / (1 - bulge), 0, 1); W = np.maximum(w * k * np.where(t < bulge, root + (1 - root) * np.sin(np.clip(t / bulge, 0, 1) * np.pi / 2), (1 - f) ** .62 * (1 + .20 * np.sin(f * np.pi)) + end * f * (1 - f)), .0002)
        T = un(np.gradient(P, axis=0)); n = un(D0 - T * (D0 * T).sum(1, keepdims=True)); x = np.cross(T, n); a = roll * t ** 1.5; ca, sa = np.cos(a)[:, None], np.sin(a)[:, None]; n2 = n * ca + x * sa; x2 = x * ca - n * sa; q = np.linspace(-1, 1, m); q = np.sign(q) * np.abs(q) ** .85; h = 1 - np.abs(q) ** 2.4; tint = s.rg.uniform() if tint is None else tint; b0 = s.n; Rr = np.linalg.norm(P - s.C, axis=1)
        X = q[None] * W[:, None]; sag = X ** 2 / (2 * Rr[:, None]) * (1 - .4 * t[:, None]); V = P[:, None] + x2[:, None] * X[..., None] + n2[:, None] * (h[None] * W[:, None] * th * 2 - sag - .0010 * np.abs(q)[None] ** 3 * np.minimum(1, W / .005)[:, None])[..., None]
        N = un(un(n2[:, None] + x2[:, None] * (q * .60)[None, :, None]) * .45 + D0[:, None] * .55); U = np.stack([np.broadcast_to(q[None], X.shape), np.broadcast_to(t[:, None], X.shape)], -1); C = np.stack([np.full(X.shape, layer), np.full(X.shape, tint), np.broadcast_to(t[:, None], X.shape), np.broadcast_to((.25 + .75 * np.clip((1 - t) * 5, 0, 1))[:, None], X.shape)], -1)
        s.V += [V.reshape(-1, 3), P - n2 * (W * th * .4)[:, None]]; s.N += [N.reshape(-1, 3), un(-n2 * .5 + D0 * .5)]; s.U += [U.reshape(-1, 2), np.c_[np.zeros(n_), t]]; s.D += [C.reshape(-1, 4), np.c_[np.full(n_, layer * .55), np.full(n_, tint), t, np.full(n_, .3)]]
        i, j = np.meshgrid(np.arange(n_ - 1), np.arange(m - 1), indexing='ij'); a_ = b0 + i * m + j; u0 = b0 + n_ * m; e = np.arange(n_ - 1); s.T += [np.c_[a_.ravel(), a_.ravel() + 1, a_.ravel() + m + 1], np.c_[a_.ravel(), a_.ravel() + m + 1, a_.ravel() + m], np.c_[b0 + e * m, b0 + (e + 1) * m, u0 + e + 1], np.c_[b0 + e * m, u0 + e + 1, u0 + e], np.c_[b0 + e * m + m - 1, u0 + e, u0 + e + 1], np.c_[b0 + e * m + m - 1, u0 + e + 1, b0 + (e + 1) * m + m - 1]]; s.n += n_ * (m + 1); s.id += 1
    def lay(s, d1, w, d0=None, bow=0., curl=0., up=.0, tip=.012, rise=1., points=2, spread=1., seg=20, cut=None, frm=.50, flick=0., **k):
        """From the whorl (or d0) over the head to d1, following the shape of the hair, its end coming to `points` points. bow: sideways arc, curl: hook at the end, up: height over the hair below, tip: height of the end above the skin, flick: end turning away from the head"""
        d1 = un(np.asarray(d1, float)); az = azel(d1)[0]; d0 = un(slerp(dirv(192, 78), dirv(az, 44), .10)) if d0 is None else d0; ax = un(np.cross(d0, d1)); t = np.linspace(0, 1, 40); u = s.rg.uniform; tint = k.pop('tint', u())
        def path(t, off=0., ext=1.):
            q = t * ext; g_ = np.clip(q, 0, 1); D = un(np.array([slerp(d0, d1, v) for v in g_]) + ax * (bow * np.sin(np.pi * g_) + curl * g_ ** 3 + off)[:, None]); v = s.vol(D) * rise; e = ss(.42, 1., g_); h = v * (1 - e) + tip * e + flick * ss(.62, 1.05, g_) + up * (1 - e * .6); return s.at(D, h), D
        ts = np.linspace(0, 1, seg); P, D = path(ts); ang = np.arccos(np.clip(d0 @ d1, -1, 1)); s.lock(P, D, w, tint=tint, **k); sg = 1 if u() < .5 else -1
        for j in range(points - 1):
            g_ = sg * (1 if j % 2 == 0 else -1); e = u(.72, .96) if cut is None else cut; f0 = frm - .12; t2 = np.linspace(f0, e, int(seg * .65)); f = np.clip((t2 - f0) / (e - f0), 0, 1); P, D = path(t2, off=g_ * w / .12 * (.32 + spread * (.55 + .25 * j) * f ** 1.5)); s.lock(P + D * .0008 * (j + 1) * f[:, None] ** .5, D, w * u(.56, .70), tint=(tint + .10 * (j + 1)) % 1, **{**k, 'bulge': .28, 'root': .55})
    def cap(s, n=72, m=26): # the shape under the locks: nothing shows through, and gaps read as shade
        az = np.arange(n) * 360 / n - 180; f = (np.arange(m + 1) / m); D = np.array([[dirv(a, line(a) + (90 - line(a)) * v) for a in az] for v in f]); h = np.maximum(s.vol(D) - .0090, .002) * (.25 + .75 * ss(-.45, .55, D[..., 1])) * np.clip(.10 + f[:, None] * 4, 0, 1) ** .7; V = s.at(D, h); b0 = s.n; s.V.append(V.reshape(-1, 3)); s.N.append(D.reshape(-1, 3)); s.U.append(np.tile([0., .3], (n * (m + 1), 1))); s.D.append(np.tile([.50, .5, .2, 0.], (n * (m + 1), 1))); i, j = np.meshgrid(np.arange(m), np.arange(n), indexing='ij'); a, b = b0 + i * n + j, b0 + i * n + (j + 1) % n; s.T += [np.c_[a.ravel(), b.ravel(), b.ravel() + n], np.c_[a.ravel(), b.ravel() + n, a.ravel() + n]]; s.n += n * (m + 1)
    def arrays(s): V = np.concatenate(s.V); N = un(np.concatenate(s.N)); U = np.concatenate(s.U); D = np.concatenate(s.D); T = np.concatenate(s.T); f = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); bad = (f * N[T].sum(1)).sum(1) < 0; T[bad] = T[bad][:, [0, 2, 1]]; T = T[np.linalg.norm(f, axis=1) > 1e-12]; return V, N, U, D, T
def nape(H):
    u = H.rg.uniform; k = H.k
    # ---- nape: down the back of the neck, inside the collar
    neck = lambda a, y, h: R(np.sin(np.radians(a)) * (.0555 + h) * k, y * k, .024 * k - np.cos(np.radians(a)) * (.0590 + h) * k)
    for as_, yb, h, w, l in ((np.linspace(124, 236, 8), .012, .0035, .0135, .45), (np.linspace(131, 229, 6), .032, .0070, .0140, .60)):
        for a in as_:
            a2 = a + u(-4, 4); y1 = yb + u(-.006, .008) + .030 * (abs(a - 180) / 56) ** 2; P = cat(np.array([H.at(dirv(a, 4), .010 + h), H.at(dirv(a, -16), .009 + h), H.at(dirv(a * .98 + 3.6, -30), .0055 + h), neck(a2, .058, .0055 + h), neck(a2, (.058 + y1) / 2, .003 + h), neck(a2 + u(-5, 5), y1, .003 + h)]), 18); D = un(np.c_[P[:, 0] - 0, np.clip(P[:, 1] - H.C[1], -.02, 1), P[:, 2] - .010 * k]); H.lock(P, D, w, layer=l, bulge=.45, root=.8); x = np.cross(un(np.gradient(P, axis=0)), D); sg = 1 if u() < .5 else -1; Q = P[7:16] + x[7:16] * (np.linspace(.2, 1.1, 9)[:, None] * w * k * sg) + D[7:16] * .001; H.lock(Q, D[7:16], w * .62, layer=l, bulge=.3, root=.5)
def finish(H, C0=None): # shade by how deep each point lies under what is above it
    V, N, U, D, T = H.arrays(); V = V * R(.975, 1, 1); return depth(H.C, V, N, U, D, T)
def depth(c, V, N, U, D, T):
    q = V - c; rr = np.linalg.norm(q, axis=1); dn = q / rr[:, None]; kt = cKDTree(dn); tp = np.array([np.percentile(rr[i], 88) for i in kt.query_ball_point(dn, .07, workers=4)]); D[:, 0] = (.55 + .45 * D[:, 0]) * (1 - .55 * ss(.004, .022, tp - rr)); U = np.c_[U[:, 0], np.degrees(np.arcsin(np.clip(dn[:, 1], -1, 1))) / 90]; return V, N, U, D, T
def build(skin, eye):
    H = Hair3(skin, eye); u = H.rg.uniform; k = H.k; F = H.face; H.cap()
    nape(H)
    # ---- behind the ears
    for sg in (1, -1):
        for a, e, w, l in ((92, -30, .0125, .66), (97, -34, .0125, .66), (94, -18, .0140, .70), (101, -24, .0110, .6), (108, -33, .0130, .62), (118, -38, .0145, .65), (130, -42, .0150, .65)): H.lay(dirv(sg * a, e + u(-2, 2)), w, dirv(sg * (a + 12), 30), curl=sg * u(.02, .08), tip=.009, points=2, layer=l, flick=.004)
    # ---- the back in three lengths, each lying on the one below, ends standing off
    for as_, e0, w, l, up, tip, fl in ((np.linspace(126, 234, 8), -36, .0195, .72, -.003, .017, .003), (np.linspace(112, 248, 8), -20, .0215, .86, .0005, .026, .005), (np.linspace(104, 256, 8), 3, .0215, .97, .0045, .034, .007)):
        for i, a in enumerate(as_): H.lay(dirv(a + u(-5, 5), e0 + u(-9, 8)), w * u(.85, 1.2), bow=u(-.10, .10), curl=u(-.20, .20), up=up + u(0, .0025), tip=tip, flick=fl * u(.4, 1.5), points=3, layer=l, frm=.60, spread=1.3)
    for a, e, w, b, c in ((150, -4, .0150, .16, -.22), (-158, 0, .0150, -.16, .22), (182, -12, .0145, .14, .20), (128, 8, .0160, .12, .18), (-130, 6, .0160, -.12, -.18)): H.lay(dirv(a, e), w, bow=b, curl=c, up=.0085, tip=.036, flick=.006, points=2, layer=1., bulge=.6, root=.35, frm=.66)
    # ---- sides: broad locks over the top of the ear, ends turning out
    for sg in (1, -1):
        for a, e, w, l, up, tp, fl, c in ((106, -10, .0190, .80, .0, .020, .006, .10), (92, -14, .0180, .82, .0014, .019, .005, .06), (112, 0, .0200, .92, .0036, .028, .010, .16), (97, 3, .0195, .97, .0052, .029, .009, .12), (84, -8, .0170, .97, .0048, .022, .006, .04)): H.lay(dirv(sg * a + u(-3, 3), e + u(-4, 4)), w * u(.9, 1.1), bow=sg * u(.02, .12), curl=sg * c, up=up, tip=tp, flick=fl, points=3, layer=l, frm=.60, spread=1.3)
        # the temple, and in front of the ear down to the cheek
        for a, e, w, l, up, cu, tip in ((80, -30, .0135, .74, -.002, -.02, .010), (69, -37, .0140, .80, .0, -.10, .010), (59, -31, .0140, .84, -.001, -.10, .010), (49, -27, .0140, .82, -.001, -.10, .010), (41, -23, .0135, .80, -.0015, -.08, .009), (37, -14, .0135, .80, -.002, -.02, .009), (54, -20, .0150, .82, -.002, -.02, .010), (73, -24, .0165, .94, .0040, .06, .016), (58, -27, .0155, .96, .0052, -.10, .013), (46, -18, .0145, .92, .0024, -.12, .011)): H.lay(dirv(sg * a, e + u(-3, 3)), w * u(.9, 1.1), bow=sg * u(.08, .16), curl=sg * cu, up=up, tip=tip, points=3 if l > .9 else 2, layer=l, frm=.62)
    # ---- fringe, from the layer against the forehead to the one in front. +x is his right, the left of the picture. They bow outwards from the parting and hook back in at the ends
    for x, y in ((.056, .002), (.041, .012), (.026, .016), (.011, .014), (-.005, .018), (-.021, .020), (-.038, .016), (-.053, .006)): H.lay(F(x, y), .0135, bow=x * 2.4, curl=-x * 1.2, up=-.0035, tip=.0065, points=2, layer=.72, frm=.66)
    for x, y, w, b, c, up in ((.0610, -.010, .0150, .22, -.16, .0030), (.0485, .009, .0140, .16, -.12, .0050), (.0345, .012, .0155, .14, -.14, .0022), (.0150, -.002, .0130, .02, -.16, .0060), (-.0270, .015, .0130, -.10, .18, .0040), (-.0400, .010, .0155, -.18, .14, .0060), (-.0545, -.006, .0150, -.24, .14, .0026)): H.lay(F(x, y), w, bow=b, curl=c, up=up, tip=.0095, points=3, layer=.92, frm=.64, spread=1.15)
    for x, y, w, b, c, up in ((.0085, -.029, .0140, -.14, .14, .0078), (-.0010, -.015, .0125, -.22, .20, .0094), (-.0145, .002, .0125, -.24, .28, .0070)): H.lay(F(x, y), w, bow=b, curl=c, up=up, tip=.0130, points=2, layer=1., frm=.62)
    # ---- long curved locks laid across the others
    for a, e, w, b, c, up in ((36, 2, .0135, .20, -.26, .0088), (-37, 6, .0135, -.20, .26, .0088), (64, 0, .0150, .20, -.10, .0092), (-66, -4, .0150, -.20, .10, .0092), (17, 10, .0110, .16, -.30, .0100), (-19, 24, .0100, -.30, .34, .0104), (118, 14, .0150, .20, .16, .0082), (-120, 16, .0150, -.20, -.16, .0082)): d = dirv(a, e); H.lay(d, w, bow=b, curl=c, up=up, tip=float(H.vol(d)) + .003, points=1 if abs(a) < 20 else 2, layer=1., bulge=.55, root=.28, seg=24, frm=.68)
    # ---- ends that break the outline
    for sg in (1, -1):
        for a, e, w, fl, up in ((95, 20, .0125, .018, .0070), (99, -2, .0150, .024, .0070), (106, -17, .0140, .024, .0050), (88, -20, .0110, .014, .0040), (148, -22, .0130, .012, .0030)): d = dirv(sg * (a + u(-4, 4)), e + u(-5, 5) + (3 if sg > 0 else -3)); H.lay(d, w, up=up, tip=float(H.vol(d)) * .85, flick=fl, bow=sg * u(.02, .12), curl=sg * u(-.05, .14), points=2, layer=1., bulge=.62, seg=24, frm=.7)
    # ---- the tuft at the whorl
    d = dirv(192, 78); w0 = H.at(d, H.vol(d) + .004)
    for P, w in (([(0, -.008, 0), (.004, .009, -.003), (.013, .020, -.006), (.026, .024, -.009), (.041, .018, -.011)], .0062), ([(.001, -.008, 0), (.001, .006, .002), (.007, .015, .002), (.018, .018, .000)], .0046)): P = cat(w0 + np.array(P) * k, 16); H.lock(P, np.tile(un(R(.1, .5, -.85)), (16, 1)), w, layer=1., bulge=.35, root=.7, th=.28)
    V, N, U, D, T = finish(H)
    print('hair', H.id, 'locks', len(V), 'verts', len(T), 'tris'); return V, N, U, D, T
