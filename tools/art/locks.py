"""The town's hair, cut the way Aethel's is: slim pointed strands laid over the skull in layers, never helmets.  python locks.py [style numbers] -> assets/people/hair.bin
Head space: metres, origin between the eyes, face to -Z."""
import sys, os, json, struct, zlib, numpy as np, hair as H; from hair import dirv, rad, cat, C as C0, OUT; from scipy.spatial import cKDTree
R = lambda *v: np.array(v, float); ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
NAMES = 24
on = lambda a, e, h=0.: H.on(a, e, h * (1 - .52 * np.exp(-((min(e, 180 - e) - 52) / 20) ** 2)) + ROUND * max(0., np.sin(rad(e))) ** 5 * (h > .0065)) # hair stands a little higher at the crown, so the outline is round
ROUND = .010
_kd = None
def fz(x, y): # how far forward the face is at this point, the further forward of the two heads
    global _kd
    if _kd is None: _kd = [(cKDTree(q[:, :2]), q) for q in (h['V'][(h['V'][:, 2] < -.01) & (h['P'] < 3)] for h in (np.load(f'{OUT}/folk_{s}.npz') for s in ('male', 'female')))]
    o = []
    for kd, q in _kd: d, i = kd.query([x, max(y, -.028)], k=8); w = 1 / (d + .003); o.append((q[i][:, 2] * w).sum() / w.sum())
    return min(o)
def slerp(a, b, t): o = np.arccos(np.clip(a @ b, -1, 1)); return a if o < 1e-4 else (np.sin((1 - t) * o) * a + np.sin(t * o) * b) / np.sin(o)
def azel(d): return np.degrees(np.arctan2(d[0], -d[2])), np.degrees(np.arcsin(np.clip(d[1], -1, 1)))
class Cut:
    def __init__(s, seed, lod=0, hat=None): s.V, s.N, s.UV, s.C, s.T, s.n = [], [], [], [], [], 0; s.rg = np.random.default_rng(seed); s.u = s.rg.uniform; s.lod = lod; s.hat = hat
    def q(s, n): return n if not s.lod else max(4, int(round(n * .62))) # how many of them there are far away
    def tuck(s, P): # squash whatever a hat would cover
        if s.hat is None: return P
        P = P.copy()
        for i in range(len(P)):
            y = P[i][1] - s.hat - .22 * P[i][2]
            if y > -.004: d = P[i] - C0; a, e = azel(d / np.linalg.norm(d)); k = np.clip((y + .004) / .012, 0, 1); P[i] = P[i] * (1 - k) + on(a, e, .0015) * k
        return P
    def blade(s, P, w, th=.38, bulge=.42, root=.5, ao=1., seg=11, twist=0., out=None, tip=.0, tint=None):
        """One strand: a thick wedge that swells, then runs out to a point."""
        seg = max(6, int(seg * .8))
        if s.lod: seg = max(4, int(seg * .62)); w = w * 1.45
        P = s.tuck(cat(P, seg)); t = np.linspace(0, 1, seg)
        W = w * np.where(t < bulge, root + (1 - root) * np.sin(t / bulge * np.pi / 2), np.clip((1 - (t - bulge) / (1 - bulge)) * (1 + .75 * (t - bulge) / (1 - bulge)), 0, 1) ** 1.05); W = np.maximum(W, max(.0004, tip * w)); W[-2] = max(W[-2], .0021 if not s.lod else .0034); W[-3] = max(W[-3], .0026) # a point, not a frayed thread
        D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9; prof = [(-1, 0), (-.46, .84), (.46, .84), (1, 0)] if not s.lod else [(-1, 0), (0, 1), (1, 0)]; m = len(prof); prev = None; tint = s.u() if tint is None else tint
        g0 = (P - C0) / H.R_ ** 2; g0 /= np.linalg.norm(g0, axis=1, keepdims=True); n0 = s.n
        for i in range(seg):
            n = g0[i] if out is None else np.asarray(out, float); n = n - D[i] * (n @ D[i]); n /= np.linalg.norm(n) + 1e-9
            if prev is not None: n = n * .45 + prev * .55; n -= D[i] * (n @ D[i]); n /= np.linalg.norm(n) + 1e-9
            prev = n; x = np.cross(D[i], n); a = twist * t[i]; n2 = n * np.cos(a) + x * np.sin(a); x2 = x * np.cos(a) - n * np.sin(a)
            for a_, b_ in prof: s.V.append(P[i] + x2 * a_ * W[i] + n2 * b_ * W[i] * th * (1.25 - .5 * t[i])); q = x2 * a_ * .85 + n2 * (max(b_, -.2) * .9 + .15); q /= np.linalg.norm(q); q = q * .70 + g0[i] * .30; s.N.append(q / np.linalg.norm(q)); s.UV.append((a_ * .5 + .5, t[i])); s.C.append((tint, ao * (.74 + .26 * ss(0, .45, t[i]))))
        for i in range(seg - 1):
            for j in range(m - 1): a, b, c, d = n0 + i * m + j, n0 + i * m + (j + 1) % m, n0 + (i + 1) * m + (j + 1) % m, n0 + (i + 1) * m + j; s.T += [(a, b, c), (a, c, d)]
        s.n += seg * m
    def lock(s, P, w, k=3, fan=.9, end=.16, curl=.5, th=.40, **q):
        """A lock of hair: k pointed strands side by side that part company towards the ends."""
        if s.lod or k < 2: return s.blade(P, w, th, **q)
        Q = cat(P, 9); D = np.gradient(Q, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9; g = (Q - C0) / H.R_ ** 2 if q.get('out') is None else np.tile(np.asarray(q['out'], float), (9, 1)); g = g / np.linalg.norm(g, axis=1, keepdims=True); x = np.cross(D, g); x /= np.linalg.norm(x, axis=1, keepdims=True) + 1e-9; t = np.linspace(0, 1, 9)[:, None]; L = np.linalg.norm(np.diff(Q, axis=0), axis=1).sum(); base = s.u()
        for o in (np.linspace(-1, 1, k) if k > 1 else [0]):
            o = o * .62; side = o * w * (1 + fan * t ** 2) + s.u(-1, 1) * curl * w * .5 * np.sin(np.pi * t) + s.u(-1, 1) * curl * w * .8 * t ** 3; p = Q + x * side + g * w * (.10 - .28 * o * o + s.u(-.10, .22)) * (.4 + .6 * t); p[-1] = p[-2] + (p[-1] - p[-2]) * (1 + s.u(-end, end) * L / max(np.linalg.norm(p[-1] - p[-2]), 1e-4) * .5) if end else p[-1]
            s.blade(p, w * 1.62 / k ** .62 * s.u(.85, 1.12), th * 1.1, twist=s.u(-.3, .3), tint=np.clip(base + s.u(-.16, .16), 0, 1), **q)
    def flow(s, r, t, h0, lift, h1, w, b=.08, c=.10, k=3, n=7, end=0., drop=0., **q): # over the skull from one place to another, up, down, turning at the end
        a, d_ = dirv(*r), dirv(*t); ax = np.cross(a, d_); ax /= max(np.linalg.norm(ax), 1e-6); b = s.u(-b, b); c = c * (1 if s.u() < .5 else -1) * s.u(.4, 1.); ph = s.u(-.5, .8); o = []
        for v in np.linspace(0, 1, n): d = slerp(a, d_, v) + ax * (b * np.sin(np.pi * v) + c * v ** 1.5 * np.sin(5 * v + ph)); d /= np.linalg.norm(d); o.append(on(*azel(d), h0 * (1 - v) + lift * np.sin(np.pi * v ** .75) + h1 * v ** 2.2) - [0, drop * v ** 3, 0])
        s.lock(np.array(o), w, k, **q)
    def bang(s, x, y, rx, w, lift=.010, bow=0., curl=0., k=2, re=82, **q): # fringe: from the top of the head, over the brow, tip at x, y in front of the face
        if s.hat is not None and abs(x) < .050: return
        ax = np.degrees(np.arctan2(x, .080)); r = on(rx, re, .012); m1 = on(rx * .72 + ax * .28, 66, .018 + lift); m2 = on(rx * .3 + ax * .7 + bow * 18, 46, .014 + lift * .9); xm = (m2[0] + x) / 2 + bow * .016; ym = (m2[1] + y) / 2; side = ss(.056, .074, abs(x)); z = lambda x_, y_: fz(x_, y_) * (1 - side) + on(ax, np.degrees(np.arctan2(y_ - .02, .1)), 0)[2] * side
        o = R(ax and np.sign(x) * side * .004, 0, 0); m3 = R(xm, ym, min(fz(xm, ym) - .013 - lift * .55, (m2[2] + fz(x, y)) / 2 - .004)) + o; m4 = R(x - curl * .010, y + .014, z(x, y) - .012 - lift * .4) + o; tip = R(x + curl * .006, y, z(x, y) - .0085 - lift * .3) + o; s.lock([r, m1, m2, m3, m4, tip], w * 1.12, k, seg=q.pop('seg', 14), end=0., curl=q.pop('curl_', .5), fan=.6, **q)
    def fall(s, a, e0, y1, w, h=.012, k=3, wave=0., ph=0., out=.4, back=0., inx=0., fwd=0., flip=0., bell=0., **q):
        """From the crown, over the skull and straight down: y1 is where it ends."""
        P = [on(a, min(e0, 89), .006), on(a, e0 * .5 + 17, h), on(a, 8, h)]; b = P[-1].copy(); d = R(b[0], 0, b[2]); d /= np.linalg.norm(d); tn = np.cross([0, 1, 0], d); n = max(3, int((b[1] - y1) / .035))
        for i in range(1, n + 1): t = i / n; p = b + d * (.012 * out * np.sin(t * np.pi * .6) + bell * np.sin(np.pi * t) + flip * t ** 4) + tn * wave * np.sin(ph + t * 8) + d * wave * .7 * np.cos(ph + t * 8) + [-inx * np.sign(b[0]) * t * t, 0, back * t - fwd * t * t]; p[1] = b[1] + (y1 - b[1]) * t; P.append(p)
        s.lock(P, w * 1.32, k, seg=q.pop('seg', 9 + n), th=.23, **q)
    def under(s, h, line, shade=.62, vol=None): # shell beneath so no scalp shows
        n, m = (40, 14) if not s.lod else (24, 8); n0 = s.n; keep = H.Style(1); keep.lod = s.lod; keep.hat = s.hat; keep.cap(h, line, shade, n, m, vol); s.V += keep.V; s.N += keep.N; s.UV += [(.5, 0.) for _ in keep.UV]; s.C += [(.5, c[1]) for c in keep.C]; s.T += [tuple(i + n0 for i in t) for t in keep.T]; s.n += keep.n
    def ball(s, c, r, nu=10, nv=7, shade=1.): k = H.Style(int(s.u(0, 9999))); k.lod = s.lod; k.ball(c, r, nu, nv, shade); n0 = s.n; s.V += k.V; s.N += k.N; s.UV += [(.5, 0.) for _ in k.UV]; s.C += k.C; s.T += [tuple(i + n0 for i in t) for t in k.T]; s.n += k.n
    def layers(s, rows, az=(66, 294), k=3, b=.08, c=.10, swirl=.35, shade=1., **q):
        """Rows from the nape up: (root height, tip height, how many, lift, tip off the head, half width). Each row covers the roots of the one below."""
        for i, (e0, e1, n, l, h1, w) in enumerate(rows):
            n = s.q(n)
            for a in np.linspace(az[0], az[1], n) + s.rg.uniform(-3, 3, n): s.flow((a + (180 - a) * swirl, e0 + s.u(-3, 3)), (a + s.u(-5, 5), e1 + s.u(-6, 6)), .006 + .004 * i, l, h1 + s.u(0, .006), w * s.u(.88, 1.14), b, c, k, ao=shade * (.80 + .20 * i / max(1, len(rows) - 1)), **q)
    def top(s, spec, k=3, **q): # the crown: (root az, el, tip az, el, lift, tip height, width)
        for a0, e0, a1, e1, l, h, w in spec: s.flow((a0, e0), (a1 + s.u(-7, 7), e1 + s.u(-6, 6)), .023, l * .85, h, w, .12, .18, k, **q)
    def ears(s, y, w=.0115, k=2, lift=.012, z=-.050): # locks in front of the ears
        for g in (1, -1): s.lock([on(g * 50, 66, .010), on(g * 63, 40, .010 + lift), on(g * 70, 14, .008 + lift), R(g * .0795, -.008, z - .006), R(g * .0775, (y - .008) / 2, z - .004), R(g * .0745, y, z)], w, k, seg=13, curl=.4)
line = H.hl
CROWN = [(14, 78, 58, 34, .022, .024, .017), (-18, 78, -60, 32, .022, .026, .017), (40, 82, 86, 36, .023, .026, .018), (-44, 82, -90, 38, .023, .026, .018), (120, 80, 104, 32, .024, .026, .018), (-124, 80, -106, 32, .024, .026, .018), (160, 78, 150, 26, .024, .026, .019), (-160, 78, -150, 26, .024, .026, .019), (180, 82, 182, 30, .026, .028, .019), (90, 84, 126, 34, .024, .026, .018), (-90, 84, -128, 34, .024, .026, .018)]
def fringe(s, xs, ys, w=.0118, lift=.010, bow=.25, curl=.8, root=.8, k=2):
    for i, (x, y) in enumerate(zip(xs, ys)): s.bang(x, y + s.u(-.003, .003), np.degrees(np.arctan2(x, .080)) * root + s.u(-4, 4), w * s.u(.9, 1.12), lift * s.u(.7, 1.5), s.u(-bow, bow), curl * (1 if s.u() < .5 else -1) * s.u(.4, 1.), k, curl_=.35)
def make(i, lod=0, hat=None):
    s = Cut(500 + i, lod, hat); L = line(); u = s.u; q = s.q; X = lambda n, a=.070: np.linspace(-a, a, n)
    if i == 1: s.under(.0035, line(31, 25, -8), .9)
    elif i == 2: # messy crop, worn forward
        s.under(.007, L, vol=H.DOME); s.layers([(16, -42, 11, .010, .006, .0130), (44, -28, 13, .017, .014, .0165), (62, -8, 13, .022, .020, .0180), (76, 12, 12, .026, .026, .0185)], c=.16, b=.12); s.top(CROWN)
        fringe(s, X(9), [-.016, .010, .026, .014, .030, .018, .028, .008, -.018], .0125, .014, .5, 1.2); s.ears(-.024, .0095)
    elif i == 3: # quiff over short sides
        s.under(.0045, line(31, 26, -10), .74); s.layers([(12, -40, 13, .006, .003, .0100), (34, -20, 15, .008, .004, .0115), (54, 0, 15, .010, .006, .0125), (72, 20, 13, .013, .010, .0140)], c=.05, b=.05, k=2)
        for r in range(3):
            for x in np.linspace(-1, 1, q(8 - r)):
                a = x * 42 + u(-3, 3); h = (.034 - .005 * r) * (1 - .12 * x * x); s.lock([on(a, 31 + r * 15, .003), on(a * .97, 40 + r * 13, h * .66) - [0, 0, .008], on(a * .82 + 5, 60 + r * 10, h) + [0, .004, 0], on(a * .55 + 8, 90, h * .80), on(180 - a * .8 + 6, 74 - r * 4, .016), on(180 - a * .9 + 8, 52 - r * 6, .008 + u(0, .008))], .0165, 3, curl=.7, seg=13, th=.46)
    elif i == 4: # curtains
        s.under(.007, L, vol=H.DOME); s.layers([(16, -44, 11, .010, .006, .0130), (44, -32, 13, .017, .010, .0165), (64, -14, 13, .022, .014, .0180), (78, 6, 12, .025, .018, .0185)], az=(80, 280), c=.10)
        for g in (1, -1):
            for k in range(q(7)): a = g * (4 + k * 12); t = k / 6; s.lock([on(g * 2 + a * .15, 87 - k * 2, .012), on(g * 9 + a * .7, 66, .026), on(g * 17 + a * .75, 46, .028), R(g * (.052 + t * .022), .034 - t * .020, -.104 + t * .034), R(g * (.075 + t * .008), -.010 - t * .010, -.088 + t * .034), R(g * (.076 + t * .006), -.044 - t * .004 + u(-.006, .006), -.088 + t * .036)], .0150, 3, seg=15, curl=.5)
        s.top(CROWN[4:])
    elif i == 7: # long and straight, cut in layers
        s.under(.007, L)
        for e0, n, y, h, w in ((22, 15, -.290, .008, .0165), (46, 15, -.262, .013, .0170), (68, 14, -.205, .018, .0165), (84, 11, -.120, .023, .0160)):
            for a in np.linspace(80, 280, q(n)) + u(-2, 2): s.fall(a, e0, y + u(-.024, .024), w, h, wave=.0025, ph=u(0, 6), back=.016, out=.5, curl=.5, bulge=.55, ao=.80 + h * 9)
        fringe(s, X(10), [-.018, .004, .014, .010, .018, .012, .020, .010, .006, -.016], .0125, .011, .2, .5)
        for g in (1, -1):
            for k in range(3): s.lock([on(g * (30 + k * 10), 78, .012), on(g * (52 + k * 8), 46, .021), on(g * (64 + k * 7), 16, .018), R(g * (.081 + k * .003), -.030, -.060 + k * .012), R(g * (.084 + k * .003), -.090, -.062 + k * .013), R(g * (.078 + k * .003), [-.135, -.185, -.225][k] + u(-.012, .012), -.066 + k * .014)], .0125, 3, seg=16, curl=.5)
    elif i == 8: # bob, ends turned under
        s.under(.009, L, vol=H.DOME)
        for e0, n, y, h, w in ((20, 15, -.094, .012, .0160), (46, 15, -.090, .017, .0175), (68, 14, -.074, .022, .0180), (84, 12, -.040, .026, .0175)):
            for a in np.linspace(72, 288, q(n)) + u(-2, 2): s.fall(a, e0, y + u(-.009, .009), w, h, out=.6, bell=.010, flip=-.018, curl=.35, bulge=.58, ao=.80 + h * 7)
        fringe(s, X(10), [-.006, .010, .017, .013, .019, .015, .020, .013, .009, -.004], .0125, .012, .15, .4)
        for g in (1, -1):
            for k in range(2): s.lock([on(g * (34 + k * 10), 76, .012), on(g * (54 + k * 8), 44, .023), on(g * (65 + k * 7), 14, .020), R(g * .083, -.030, -.062 + k * .014), R(g * .081, -.070, -.064 + k * .014), R(g * .070, -.096 + u(-.006, .006), -.072 + k * .012)], .0125, 3, seg=14, curl=.3)
    elif i in (9, 10, 22 + 100): # tied back
        s.under(.006, L, .8, vol=H.DOME); tie = R(0, .052, .110) if i == 9 else R(0, .108, .076)
        n = q(26)
        for a in np.linspace(56, 304, n): lo = L(a if a <= 180 else a - 360); s.lock([on(a, lo + 2, .002), on(a + (180 - a) * .28, lo + (45 - lo) * .45, .009), on(a + (180 - a) * .70, 40 if i == 9 else 52, .012), tie], .0125, 2, root=.8, th=.24, end=0, curl=.3, tip=.3, seg=9)
        for a in np.linspace(-50, 50, q(11)): s.lock([on(a, 31, .003), on(a * .95, 46, .012), on(a * .90, 64, .016), on(a * .5, 88, .016), on(180 - a * .3, 60, .012), tie], .0130, 2, root=.8, th=.28, end=0, curl=.4, tip=.3, seg=11)
        if i == 9:
            s.ball(tie, (.0145, .0145, .011), 10, 6, .5)
            for k in range(q(18)): x = u(-.024, .024); z = u(-.008, .012); s.lock([tie, tie + [x * .5, .020 + u(-.006, .006), .026 + z * .5], tie + [x * 1.2, -.030, .054 + z], tie + [x * 1.5, -.110, .048 + z], tie + [x * 1.4 + u(-.01, .01), -.200 + u(-.035, .035), .026 + z]], .0125, 3, seg=15, out=(x * 14, .2, 1), curl=1., bulge=.5)
        else:
            c = tie + [0, .014, .006]; s.ball(c, .028, 12, 8, .6)
            for k in range(q(18)): a, b_ = u(0, 360), u(-50, 60); ax = dirv(a, b_); p, r_ = np.cross(ax, [0, 1, 0]), 0; p /= np.linalg.norm(p); r2 = np.cross(ax, p); ph = u(0, 360); f = lambda t: c + (p * np.cos(rad(ph + t)) + r2 * np.sin(rad(ph + t))) * (.031 + .004 * t / 160); s.lock([f(0), f(50), f(105), f(160)], .0115, 2, out=None if k % 3 else ax, th=.5, seg=9, curl=.6)
            for k in range(q(5)): a = u(0, 360); d = dirv(a, 30); s.blade([c + d * .026, c + d * .044 + [0, .004, 0], c + d * .056 + [0, -.006, 0]], .0045, seg=7)
        fringe(s, *zip(*([(-.068, -.022), (-.058, .004), (-.044, .020), (-.028, .012), (-.012, .024), (.032, .026), (.048, .014), (.062, -.008)] if i == 9 else [(-.066, -.030), (-.054, -.004), (-.040, .020), (.042, .022), (.056, -.002), (.068, -.034)])), .0112, .013, .4, .8)
        s.ears(-.080, .0070, 2, .006)
        for a in np.linspace(140, 220, q(6)): s.blade([on(a, -26, .002), on(a, -36, .006), on(a, -46, .007) - [0, .008, 0]], .0045, seg=6) # wisps at the nape
    elif i == 15: # combed back
        s.under(.006, line(32, 27, -10), .8); s.layers([(14, -42, 13, .006, .003, .0110), (36, -30, 14, .009, .004, .0125), (54, -14, 14, .010, .006, .0130)], c=.05, b=.05, k=2, az=(72, 288), swirl=0.)
        for a in np.linspace(-62, 62, q(17)): s.lock([on(a, 31 + 4 * np.exp(-((abs(a) - 38) / 14) ** 2) - max(abs(a) - 48, 0) * .3, .002), on(a * 1.02, 44, .015), on(a * 1.06, 62, .019), on(a * 1.5 if abs(a) > 20 else a * 2.6, 84, .017), on(180 - a * .85, 52, .012), on(180 - a * .85, 14, .008), on(180 - a * .9, -4 + u(-5, 5), .008)], .0118, 2, root=.8, seg=15, th=.34, curl=.35)
    elif i == 16: # mullet
        s.under(.007, L, vol=H.DOME); s.layers([(40, -10, 13, .012, .010, .0155), (60, 0, 13, .018, .016, .0170), (76, 14, 12, .024, .022, .0180)], c=.14); s.top(CROWN)
        for e0, n, y in ((10, 10, -.165), (34, 10, -.140)):
            for a in np.linspace(116, 244, q(n)): s.fall(a, e0, y + u(-.02, .02), .0150, .012, wave=.005, ph=u(0, 6), back=.022, curl=.9, ao=.88)
        fringe(s, X(8, .062), [.010, .028, .018, .034, .024, .032, .020, .012], .0125, .014, .5, 1.); s.ears(-.006, .0085)
    elif i == 17: # long on one side, shaved on the other
        s.under(.004, line(31, 25, -12), .8)
        for e0, n, y, h in ((26, 10, -.275, .008), (52, 10, -.250, .014), (76, 9, -.190, .020)):
            for a in np.linspace(168, 286, q(n)): s.fall(a, e0, y + u(-.022, .022), .0165, h, wave=.003, ph=u(0, 6), back=.012, curl=.5, bulge=.55, ao=.84 + h * 6)
        for k in range(q(9)): a = 28 - k * 13; s.lock([on(40 - k * 4, 84 - k, .010), on(a - 14, 62, .029), on(a - 38, 38, .032), R(-.074 + k * .004, -.02 - k * .004, -.080 + k * .012), R(-.083 - k * .001, -.10 - k * .010, -.057 + k * .012), R(-.078, -.160 - k * .009 + u(-.012, .012), -.048 + k * .013)], .0140, 3, seg=17, curl=.6)
        s.layers([(26, -28, 7, .003, .002, .0085), (42, -6, 7, .004, .003, .0090)], az=(76, 158), k=2, c=.03, b=.03, swirl=0.)
        for a in (150, 170, 190): s.flow((40, 84), (a, 24), .016, .024, .018, .0165)
    elif i == 13: # mohawk
        s.under(.0025, line(31, 26, -8), .5); n = q(16)
        for k in range(n):
            t = k / (n - 1); e = 33 + t * 189; az, el = (0, e) if e <= 90 else (180, 180 - e)
            if el < -28: continue
            for g in (-1, 0, 1): b = on(az, el, 0.); m = H.nrm(b); h = .088 * np.sin(np.pi * (.18 + .72 * t)) + .012; s.lock([b + [g * .010, 0, 0], b + m * h * .45 + [g * .012, 0, .002], b + m * h * .85 + [g * .007 + u(-.004, .004), 0, .010], b + m * h + [g * .002 + u(-.006, .006), 0, .022]], .0125, 2, out=(g or .3, 0, 0), root=.8, curl=.8, seg=9)
    elif i == 18: # side parting, neat
        s.under(.006, L, .8, vol=H.DOME); s.layers([(14, -42, 13, .007, .004, .0115), (36, -28, 14, .011, .006, .0135), (56, -12, 14, .015, .009, .0145), (72, 6, 13, .019, .012, .0155)], c=.05, b=.05, k=2, swirl=.2)
        for r, (e, h) in enumerate(((44, .016), (56, .024), (70, .028))):
            for a in np.linspace(26, -58, q(7)): s.lock([on(30 - r * 4, e + 14 + r * 4, .008), on(a * .6 + 12, e + 12, h), on(a - 6, e + 2, h), on(a - 26, e - 10, h * .8), on(min(a - 48, -52) - 14, 18 + r * 8, .012)], .0135, 2, seg=13, curl=.4, th=.36)
        for a in np.linspace(34, 74, q(4)): s.flow((34, 74), (a + 8, 14), .008, .014, .008, .0125, k=2)
        s.top([(60, 80, 104, 30, .020, .016, .016), (-160, 80, -118, 30, .022, .018, .017), (150, 80, 150, 24, .022, .018, .017), (-150, 80, 184, 24, .022, .018, .017)], 2); s.ears(-.018, .0075, 1, .004)
    elif i == 19: # long loose waves
        s.under(.009, L, vol=H.DOME)
        for e0, n, y, h, w in ((22, 14, -.255, .010, .0165), (46, 14, -.232, .017, .0175), (68, 13, -.185, .023, .0175), (84, 11, -.110, .027, .0170)):
            for j, a in enumerate(np.linspace(78, 282, q(n)) + u(-2, 2)): s.fall(a, e0, y + u(-.024, .024), w, h, wave=.0125, ph=j * .9 + h * 90, back=.014, out=1.2, curl=.9, bulge=.6, ao=.80 + h * 7)
        for g in (1, -1): # a parting off centre, swept away from the face
            for k in range(q(8)): t = k / (q(8) - 1); s.lock([on(12 + g * (1 + k * 2), 40 + k * 9, .006), on(12 + g * (15 + k * 6), 44 + k * 4, .024), on(g * (36 + k * 7), 34 + k * 2, .027), R(g * (.071 + t * .012), .020, -.094 + t * .042), R(g * (.089 + t * .004), -.036, -.074 + t * .036), R(g * (.076 + t * .006), -.090, -.078 + t * .034), R(g * (.090 + t * .004), -.140 - t * .02, -.066 + t * .034), R(g * .078, -.180 - t * .03 + u(-.01, .01), -.062 + t * .034)], .0145, 3, seg=20, curl=.8, bulge=.6)
    elif i == 20: # pixie
        s.under(.006, L, vol=H.DOME); s.layers([(12, -46, 13, .006, .005, .0105), (36, -32, 14, .011, .010, .0130), (56, -12, 14, .017, .015, .0145), (72, 8, 13, .022, .020, .0155)], c=.18, b=.10); s.top(CROWN)
        for k in range(q(9)): t = k / 8; x = .058 - t * .128; s.bang(x, .024 - .034 * t + u(-.003, .003), 34 - t * 40, .0115, .012 + .006 * np.sin(np.pi * t), -.5, -.9)
        s.ears(-.038, .0080, 2, .006)
    elif i == 21: # wolf cut
        s.under(.008, L, vol=H.DOME); s.layers([(48, -14, 13, .020, .022, .0160), (66, 4, 13, .027, .028, .0170), (80, 20, 11, .031, .032, .0170)], c=.22, b=.14); s.top([(a0, e0, a1, e1, l + .006, h + .010, w) for a0, e0, a1, e1, l, h, w in CROWN])
        for e0, n, y in ((12, 13, -.200), (32, 13, -.160), (50, 12, -.105)):
            for a in np.linspace(76, 284, q(n)): s.fall(a, e0, y + u(-.024, .024), .0140, .014, wave=.007, ph=u(0, 6), back=.014, out=.8, curl=1.1, ao=.86, flip=.016 if u() < .5 else 0)
        fringe(s, X(10), [-.028, -.004, .012, .006, .018, .004, .016, .010, -.006, -.030], .0122, .015, .5, 1.1); s.ears(-.095, .0095, 3)
    elif i == 22: # mostly gone on top
        f = lambda a: float(np.interp(abs(a), [0, 60, 68, 74, 84, 90, 112, 122, 140, 180], [60, 40, 10, -12, -12, 12, 12, -14, -34, -34])); s.under(.0015, lambda a: f(a) if abs(a) > 64 else 84, .8)
        for e0, e1, n, h, w in ((4, -42, 14, .004, .0105), (18, -26, 15, .006, .0115), (32, -8, 15, .008, .0115), (42, 10, 14, .008, .0110)):
            for a in np.linspace(68, 292, q(n)): s.flow((a + u(-2, 2), e0), (a + (12 if a < 180 else -12), max(e1, f(a if a <= 180 else a - 360) - 4)), .001, h, .004 + u(0, .003), w, .04, .04, 2)
        for a in np.linspace(-46, 46, q(7)): s.blade([on(a, 58, .001), on(a * .8, 74, .002), on(a * .3, 88, .0025), on(180 - a, 70, .0025), on(180 - a, 48, .002)], .0036, seg=11, th=.3)
    elif i in (12, 14, 23): # curls: big and loose, a clipped mop, a set perm
        s.under(.016 if i == 12 else .003 if i == 14 else .014, L if i != 14 else line(33, 27, -8), .62, vol=(lambda a, e: .004 + .012 * max(0, np.sin(rad(e))) ** 4) if i != 14 else None)
        def curl(a, e, h, y, r, w, n, turns): # a coil that hangs from (a, e) down to y
            b = on(a, e, h); ph = u(0, 6); P = [on(a, e, .003)]
            if y is not None: q_ = on(a, 6, h); Q = cat(([b, on(a, e * .5 + 8, h), q_] if e > 22 else [b]) + [R(q_[0] * 1.03, (q_[1] + y) / 2, q_[2] * 1.03 if q_[2] > 0 else q_[2] * .96), R(q_[0] * 1.02, y, q_[2] * 1.02 if q_[2] > 0 else q_[2] * .9)], n)
            for i_, t in enumerate(np.linspace(0, 1, n)):
                c = Q[i_] if y is not None else b; d = H.nrm(c) if y is None or c[1] > .03 else R(c[0], 0, c[2]) / np.hypot(c[0], c[2]); tn = np.cross([0, 1, 0], d); tn /= np.linalg.norm(tn) + 1e-6; up = np.cross(d, tn); z = ph + t * turns * 6.283
                P.append(c + d * (.006 + r * np.cos(z)) + (tn * r * np.sin(z) if y is not None else (tn * np.cos(z * .3) + up * np.sin(z * .3)) * r * np.sin(z) + (tn * np.sin(ph) + up * np.cos(ph)) * r * 1.3 * t))
            s.lock(np.array(P), w, 1 if y is None else 2, seg=(n * 2 + 2) if not lod else n + 2, th=.55, curl=.5, end=0., bulge=.55)
        if i == 12:
            for e0, n, y, h in ((10, 15, -.130, .014), (30, 15, -.118, .020), (50, 14, -.092, .025), (68, 13, -.056, .028), (84, 11, -.014, .030)):
                for a in np.linspace(66, 294, q(n)) + u(-3, 3): curl(a, e0 + u(-3, 3), h * .7, y + u(-.016, .016), .0095, .0120, 14, 2.6)
            for x in X(q(9), .066): curl(np.degrees(np.arctan2(x, .08)) * .9, 72 + u(-6, 6), .022, .032 - 9 * x * x + u(-.008, .008), .0080, .0110, 10, 1.5)
            for e0, n in ((80, 8), (90, 3)):
                for a in np.arange(q(n)) * 360 / q(n) + u(-8, 8): curl(a, e0 + u(-3, 3), .024, None, .0095, .0125, 7, .9)
        else:
            for e0, n in (((34, 13), (47, 17), (58, 15), (70, 13), (84, 8)) if i == 14 else ((-16, 13), (0, 15), (16, 17), (32, 19), (34, 11), (48, 19), (62, 16), (76, 11), (88, 5))):
                for a in (np.linspace(-46, 46, q(n)) if e0 == 34 and (i == 14 or i == 23) else np.linspace(-104, 104, q(n)) if e0 == 47 and i == 14 else np.linspace(70, 290, q(n)) if e0 < 40 else np.arange(q(n)) * 360 / q(n)) + u(-5, 5): curl(a, e0 + u(-3, 3), .014 + (.006 if i == 14 else .008) * (e0 > 40), None, .0080 if i == 14 else .0075, .0105 if i == 14 else .0100, 7, .8)
            if i == 14: s.layers([(16, -40, 13, .003, .002, .0085), (34, -16, 14, .004, .003, .0090)], k=2, c=.02, b=.02, swirl=0.)
    if i in (5, 6, 11): # afro, locs and braids keep their own builders, with a feathered front where it has one
        k = H.make(i, lod, hat); s.V, s.N, s.UV, s.C, s.T, s.n = list(k.V), list(k.N), list(k.UV), list(k.C), list(k.T), k.n
        if i == 6: # locs from a middle parting, falling forward of the ears
            for g in (1, -1):
                for r_ in range(3):
                    for k in range(q(6)): t = k / (q(6) - 1); s.blade([on(g * (2 + 2 * r_), 33 + k * 9, .005), on(g * (17 + 4 * r_), 38 + k * 8, .018 + .004 * r_), on(g * (36 + 7 * r_), 33 + k * 7, .021 + .004 * r_), on(g * (58 + 8 * r_), 22 + k * 5, .019 + .003 * r_), R(g * (.082 + .004 * r_), -.008, -.062 + .030 * t + .010 * r_), R(g * (.082 + .003 * r_) + u(-.003, .003), -.060, -.060 + .030 * t + .010 * r_), R(g * .080 + u(-.004, .004), -.092 + u(-.02, .02), -.056 + .030 * t + .010 * r_)], .0072, .55, tip=.7, root=.9, seg=15)
    return s
def depth(s): # how far each point lies beneath the hair above it: the dark between the layers
    V = np.array(s.V).reshape(-1, 3); C = np.array(s.C).reshape(-1, 2)
    if len(V) < 200: return V, C
    q = V - C0; r = np.linalg.norm(q, axis=1); d = q / r[:, None]; kt = cKDTree(d); top = np.array([np.percentile(r[i], 88) for i in kt.query_ball_point(d, .085, workers=2)]); C[:, 1] *= 1 - .55 * ss(.003, .024, top - r); return V, C
def one(a):
    i, suf, l = a; s = make(i, l, .046 if suf else None); V, C = depth(s); return a, V, np.array(s.N), np.array(s.UV), C, np.array(s.T, int)
if __name__ == '__main__':
    import pack as K; from multiprocessing import Pool
    todo = [int(x) for x in sys.argv[1:]] or list(range(1, NAMES)); cache = f'{OUT}/locks.npz.pkl'; import pickle; had = pickle.load(open(cache, 'rb')) if os.path.exists(cache) else {}
    with Pool(4) as p: had.update({r[0]: r[1:] for r in p.imap_unordered(one, [(i, f, l) for i in todo for f in ('', 'h') for l in (0, 1)])})
    pickle.dump(had, open(cache, 'wb')); blobs, idx, off = [], {}, 0
    for (i, suf, l), (V_, N, UV, C, T) in sorted(had.items()):
        V = V_ + K.EYE_; n = len(V); W = K.one('head', n); k = np.clip((-.085 - V_[:, 1]) / .10, 0, 1) * .85; W[:, K.BN.index('head')] = 1 - k; W[:, K.BN.index('chest')] = k; fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); T = np.where((fn * N[T].sum(1)).sum(1)[:, None] < 0, T[:, ::-1], T); o, w = K.bones4(W); q = K.q_
        A = dict(V=(q(K.anime(V, 'male', W), 8192), '<f4'), N=(q(N, 256), '<f4'), UV=(q(UV, 256), '<f4'), UV2=(np.c_[np.full(n, K.LAYER['hair'] + 128.), np.zeros(n)], '<f4'), C=(np.c_[np.full(n, K.HR / 255), q(C, 256), np.full(n, K.HR / 255)], '<f4'), B=(o, '<i4'), W=(q(w, 1024), '<f4'), I=(T[:, ::-1], '<i4')); raw = b''; a = {}
        for nm, (x, ty) in A.items(): b = np.ascontiguousarray(np.asarray(x).astype(ty)).tobytes(); a[nm] = [len(raw), len(b)]; raw += b
        z = zlib.compress(raw, 9); idx[f'hair{i}{suf}{l}'] = dict(o=off, z=len(z), n=len(raw), a=a); blobs.append(z); off += len(z)
    j = json.dumps(dict(parts=idx), separators=(',', ':')).encode()
    with open(os.path.dirname(os.path.abspath(__file__)) + '/../../assets/people/hair.bin', 'wb') as f: f.write(struct.pack('<I', len(j)) + j); [f.write(b) for b in blobs]
    print('OK hair', round((off + len(j)) / 1e6, 2), 'MB', {i: [len(had[(i, '', l)][4]) for l in (0, 1)] for i in range(1, NAMES) if (i, '', 0) in had})
