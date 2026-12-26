"""Shoes, hats, glasses, beards and tattoos of thread: everything that is modelled rather than draped."""
from wardrobe import *
import hair as H
PL = LAYER['plain']; SH, SH2, HT, HR = 6, 7, 8, 10 # shoe colour, shoe accent, hat colour, hair colour
def one(b, n): w = np.zeros((n, len(BN))); w[:, BN.index(b)] = 1; return w
def add(pt, V, f, W_, a, kind=0, ol=0.0, out=None):
    V = np.asarray(V, float); f = np.asarray(f, int); N = normals(V, f)
    if out is None: out = V - V.mean(0)
    if (N * out).sum() < 0: f = f[:, ::-1]
    pt.add(V, f, W_, np.zeros((len(V), 2)), a=a, b=a, c=a, kind=kind, lay=PL, ol=ol)
def tube(pt, P, r, bone, a, kind=0, m=6, closed=False, ol=0.0, flat=1.0, W_=None):
    P = np.array(P, float); n = len(P); r = np.broadcast_to(r, n); D = np.roll(P, -1, 0) - np.roll(P, 1, 0) if closed else np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); u = np.array([0, 1, 0.]) if abs(D[0][1]) < .9 else np.array([1., 0, 0]); V, c = [], []
    for i in range(n):
        x = np.cross(D[i], u); x /= max(np.linalg.norm(x), 1e-6); y = np.cross(x, D[i]); u = y
        for k in range(m): q = 2 * np.pi * k / m; V.append(P[i] + (x * np.cos(q) * flat + y * np.sin(q)) * r[i]); c.append(P[i])
    f = grid_faces(m, n, True)
    if closed: f += [t for k in range(m) for t in ((( n - 1) * m + k, (n - 1) * m + (k + 1) % m, (k + 1) % m), ((n - 1) * m + k, (k + 1) % m, k))]
    else: V += [P[0], P[-1]]; c += [P[1], P[-2]]; f += [(n * m, (k + 1) % m, k) for k in range(m)] + [(n * m + 1, (n - 1) * m + k, (n - 1) * m + (k + 1) % m) for k in range(m)]
    V = np.array(V); add(pt, V, f, one(bone, len(V)) if W_ is None else np.tile(W_, (len(V), 1)), a, kind, ol, V - np.array(c))
def shoe(n, sex, s):
    """Built round a last: sole outline -> collar outline. Game faces -Z, so toes point to -Z."""
    pt = Part(); k = 1 if s == 'r' else -1; hx = rest(sex)[13][0] if s == 'r' else rest(sex)[16][0]; g = 1.0 if sex == 'male' else .93; z0 = rest(sex)[13][2]; m = 36; A_ = np.arange(m) * 2 * np.pi / m
    heel, toe = .062 * g, -.196 * g; mid = (heel + toe) / 2; ln = (heel - toe) / 2
    def outline(gr=0.0):
        z = mid + (ln + gr) * np.cos(A_); t = (np.cos(A_) + 1) / 2; w = np.interp(t, [0, .12, .30, .55, .80, 1], [.034, .040, .0445, .037, .0335, .031]) * g + gr; x = np.sign(np.sin(A_)) * np.abs(np.sin(A_)) ** .72 * w; x = x + k * np.interp(t, [0, .3, .6, 1], [-.006, .003, .003, 0]) ; return np.c_[x, z]
    def Wt(V): w = np.zeros((len(V), len(BN))); t = np.clip((-.085 * g - V[:, 2]) / .05, 0, 1); a = np.clip((V[:, 1] - .11) / .08, 0, 1); w[:, BN.index('to_' + s)] = t * (1 - a); w[:, BN.index('ft_' + s)] = (1 - t) * (1 - a); w[:, BN.index('sh_' + s)] = a; return w
    def put(V, f, a, kind=0, ol=0.0, out=None): V = np.asarray(V, float); add(pt, V + [hx, 0, z0], f, Wt(V), a, kind, ol, out)
    def slab(y0, y1, gr, a, lift=0.0, gr2=None, heelh=0.0):
        O, O2 = outline(gr), outline(gr if gr2 is None else gr2); up = lambda z: lift * np.clip((-.11 * g - z) / (.085 * g), 0, 1) ** 2; hh = lambda z: heelh * np.clip((z + .01) / .02, 0, 1); V = []
        for y, o, d in ((y0, O2, -.004), (y0 + .004, O2, 0), (y1 - .004, O, 0), (y1, O, -.004)): V += [(x * (1 + d * 12), y + up(z), z) for x, z in o]
        f = grid_faces(m, 4, True); V += [(0, y0 + lift * .3, mid), (0, y1, mid)]; f += [(4 * m, (i + 1) % m, i) for i in range(m)] + [(4 * m + 1, 3 * m + i, 3 * m + (i + 1) % m) for i in range(m)]; V = np.array(V); put(V, f, a, out=V - [0, (y0 + y1) / 2, mid])
    H_ = dict(trainers=(.030, .098, .042), hightops=(.026, .165, .040), boots=(.034, .205, .044), smart=(.022, .088, .038), sliders=(.028, .05, .04))[n]; y0, hc, rc = H_; lift = .012 if n != 'sliders' else .004
    if n == 'trainers': slab(0, .014, .004, SH2, lift); slab(.012, y0 + .004, .006, WHITE, lift)
    elif n == 'hightops': slab(0, y0 + .004, .005, WHITE, lift * .6); slab(.010, .015, .0062, SH2, lift * .6)
    elif n == 'boots': slab(0, y0, .007, DARK, lift * .7); slab(y0 - .004, y0 + .004, .005, METAL, lift * .7)
    elif n == 'smart': slab(0, y0 * .6, .002, DARK, lift * .7); slab(y0 * .5, y0 + .002, .003, DARK, lift * .7)
    else: slab(0, y0, .006, SH, .004); 
    if n == 'sliders':
        O = outline(.002); rows = []
        for t in np.linspace(0, 1, 6): z = -.055 * g - .075 * g * t; rows.append([(np.cos(q) * .048 * g + k * .001, y0 - .012 + np.sin(q) * (.066 - .020 * t), z) for q in np.linspace(0, np.pi, 11)])
        V = np.array(rows).reshape(-1, 3); f = grid_faces(11, 6); put(V, f, SH2, out=V - [0, .02, -.09]); V2 = V * [.96, 1, 1] - [0, .003, 0]; put(V2, f, SH2, ol=1, out=-(V2 - [0, .02, -.09])); return pt
    O = outline(-.001); L = 14; V = []; cz = .004; rx, rz = (.036 * g, .046 * g) if hc < .12 else (.042 * g, .050 * g); tt = np.linspace(0, 1, L)
    # (how far in from the sole edge, height) from sole to collar: along the toe, and round the side/heel
    toe_ = np.array([(0, y0), (-.02, y0 + .016), (.03, y0 + .030), (.12, y0 + .037), (.30, y0 + .040), (.55, .078), (.78, .098 if hc > .12 else .092), (1, .122 if hc > .12 else hc + .004), (1, max(hc, .1))]); side_ = np.array([(0, y0), (-.05, y0 + .014), (.02, y0 + .030), (.20, y0 + .045), (.42, .072), (.62, .086), (.82, .3 * .09 + .7 * hc if hc < .12 else .118), (.95, hc * .6 + .045 if hc > .12 else hc - .006), (1, hc - .008)])
    if n == 'smart': toe_[:, 1] = np.minimum(toe_[:, 1], hc + .004); toe_[2:5, 1] -= .008
    tk = np.linspace(0, 1, 9)
    for t in tt:
        for i in range(m):
            ox, oz = O[i]; K = (np.sin(A_[i]) * rx, cz + np.cos(A_[i]) * rz); d = np.clip((-.02 - oz) / (.15 * g), 0, 1); d = d * d * (3 - 2 * d); r_ = np.interp(t, tk, toe_[:, 0]) * d + np.interp(t, tk, side_[:, 0]) * (1 - d); y = np.interp(t, tk, toe_[:, 1]) * d + np.interp(t, tk, side_[:, 1]) * (1 - d); V.append((ox + (K[0] - ox) * r_, y + lift * d ** 2 * (1 - t), oz + (K[1] - oz) * r_))
    V = np.array(V).reshape(L, m, 3)
    for _ in range(2): V[1:-1] = V[1:-1] * .5 + (V[2:] + V[:-2]) * .25
    V = V.reshape(-1, 3)
    V = np.array(V); f = grid_faces(m, L, True); put(V, f, SH, out=V - [0, .03, -.05])
    top = V[-m:]; ring = np.r_[top, top * [.84, 1, .84] + [0, .003, cz * .16], top * [.80, 1, .80] - [0, .03, 0]]; put(ring, grid_faces(m, 3, True), SH2 if n != 'boots' else DARK, ol=.6, out=np.tile([0, 1, 0], (3 * m, 1)))
    tree = BVHTree.FromPolygons([Vector(v) for v in V], [tuple(t) for t in f])
    def on(x, z, off=.003, side=0):
        h = tree.ray_cast(Vector((x, .4, z)), Vector((0, -1, 0))) if not side else tree.ray_cast(Vector((side * .2, x, z)), Vector((-side, 0, 0)))
        if h[0] is None: h = tree.find_nearest(Vector((x, .1, z)) if not side else Vector((side * .05, x, z)))
        q, nn = np.array(h[0]), np.array(h[1]); nn = nn if (nn[1] > 0 if not side else nn[0] * side > 0) else -nn; return q + nn * off
    def strap(P, w, a, off=.004, side=0, ol=.3): # ribbon through surface points
        rows = []
        for i, (u, z) in enumerate(P):
            d = np.array(P[min(i + 1, len(P) - 1)]) - np.array(P[max(i - 1, 0)]); d = d / max(np.linalg.norm(d), 1e-6); q = np.array([-d[1], d[0]]); ww = w if np.isscalar(w) else w[i]; rows.append([on(*(np.array([u, z]) + q * ww * s_), off if abs(s_) < 1 else 0, side) for s_ in (-1, -.6, .6, 1)])
        V_ = np.array(rows).reshape(-1, 3); put(V_, grid_faces(4, len(P)), a, ol=ol, out=np.tile([side, 0 if side else 1, 0], (len(V_), 1)))
    if n in ('trainers', 'hightops', 'boots'):
        zs = np.linspace(-.095, -.055 if hc < .12 else -.048, 4 if hc < .12 else 5) * g
        for j, z in enumerate(zs): strap([(x, z + .002 * np.cos(x * 90)) for x in np.linspace(-.020, .020, 6) * g], .0032, WHITE if n != 'boots' else METAL, .0055)
        for q in (1, -1): strap([(q * .026 * g, z) for z in np.linspace(-.105, -.045, 5) * g], .0042, SH2 if n != 'boots' else DARK, .0035)
    for sd in (1, -1):
        if n == 'trainers': strap([(.044, -.075 * g), (.052, -.045 * g), (.066, -.012 * g), (.080, .018 * g)], [.0035, .008, .0075, .0035], SH2, .003, sd); strap([(.036, .052 * g), (.060, .046 * g), (.084, .040 * g)], .010, SH2, .003, sd)
        if n == 'hightops': c = (.112, .012); [strap([(c[0] + np.sin(q) * .017, c[1] + np.cos(q) * .017) for q in np.linspace(0, 2 * np.pi, 13)], .0022, WHITE, .003, sd)]; strap([(c[0] - .011, c[1]), (c[0] + .011, c[1])], .004, SH2, .003, sd)
        if n == 'boots': strap([(.120, .034 * g), (.150, .034 * g), (.180, .034 * g)], .006, SH2, .003, sd)
    if n == 'smart': strap([(x, -.112 * g + .30 * abs(x) ** 1.3 * 1.0) for x in np.linspace(-.034, .034, 9) * g], .0016, DARK, .002); [strap([(x, z) for x in np.linspace(-.013, .013, 4)], .002, DARK, .003) for z in (-.078 * g, -.066 * g)]
    return pt
EYE_ = np.array([0, 1.668, 0])
def cap_shell(pt, h, line, a, n=40, m=12, vol=None, ol=0.0, back_in=True):
    V = []
    for j in range(m + 1):
        for i in range(n): az = 360 * i / n; az = az - 360 if az > 180 else az; lo = line(az); el = lo + (90 - lo) * j / m; V.append(H.on(az, el, h + (vol(az, el, j / m) if vol else 0)))
    V = np.array(V) + EYE_; add(pt, V, grid_faces(n, m + 1, True), one('head', len(V)), a, ol=ol, out=V - EYE_ - H.C); return V.reshape(m + 1, n, 3)
def band(pt, line, h0, h1, y, a, th=.006, n=44, kind=0): # ring round the head between two heights above a line
    V = []
    for (dh, dy) in ((h0, 0), (h0 + th, .002), (h1 + th, y - .002), (h1, y)):
        for i in range(n): az = 360 * i / n; az = az - 360 if az > 180 else az; V.append(H.on(az, line(az), dh) + [0, dy, 0])
    V = np.array(V) + EYE_; add(pt, V, grid_faces(n, 4, True), one('head', len(V)), a, kind, out=(V - EYE_ - H.C) * [1, 0, 1])
def brim(pt, line, h, L, a, spread=62, drop=.02, curve=.016, th=.004, n=15):
    V = []; m = 5
    for s in (0, 1):
        for j in range(m):
            for i in range(n):
                q = -1 + 2 * i / (n - 1); az = q * spread; p = H.on(az, line(az), h - .003); t = j / (m - 1); d = np.array([np.sin(np.radians(az)) * .35, 0, -1.0]); d /= np.linalg.norm(d); l = L * np.sqrt(max(0, 1 - abs(q) ** 2.6)); V.append(p + d * l * t + [0, -drop * t - curve * q * q * t * 0 - curve * (q * q) * .9 * t + (.0 if s == 0 else -th), 0])
    V = np.array(V) + EYE_; f = grid_faces(n, m) + [(a_ + n * m, c_ + n * m, b_ + n * m) for a_, b_, c_ in grid_faces(n, m)]; o = (m - 1) * n; f += [t for i in range(n - 1) for t in ((o + i, o + i + 1, o + i + 1 + n * m), (o + i, o + i + 1 + n * m, o + i + n * m))]; f = np.array(f); N = normals(V, f)
    if N[:n * m, 1].sum() < 0: f = f[:, ::-1]
    pt.add(V, f, one('head', len(V)), np.zeros((len(V), 2)), a=a, b=a, c=a, lay=PL)
def knit(pt, L, col, h=.036, th=.0065, n=120): # turned-up ribbed cuff that follows the head
    pr = [(.0, .0135), (-.05, .0165), (.06, .0165 + th), (.5, .0175 + th), (.94, .0165 + th), (1.05, .0165), (1.0, .0130)]; V = []
    for f, d in pr:
        for i_ in range(n): a = (360 * i_ / n + 180) % 360 - 180; e0 = L(a) - 3; q = H.on(a, e0 + np.degrees(h / .118) * f, d + (.0011 if i_ % 2 else -.0004) * (0 < f < 1)); V.append(q)
    V = np.array(V) + EYE_; add(pt, V, grid_faces(n, len(pr), True), one('head', len(V)), col, out=V - EYE_ - [0, .05, .01])
def hat(i, sex):
    pt = Part(); lvl = lambda f, b: (lambda az: f + (b - f) * (.5 - .5 * np.cos(np.radians(az))))
    if i == 1: # beanie
        L = lvl(30, 1); cap_shell(pt, .0165, L, HT, vol=lambda a, e, t: .020 * t ** 1.6 + .0012 * np.sin(np.radians(a) * 30) * (1 - t)); knit(pt, L, HT); V = pt.V[-1]; b = Part(); s = H.Style(1); s.ball(np.array([0, .175, .012]), .024, 14, 9); f = np.array(s.T); add(pt, np.array(s.V) + EYE_, f, one('head', len(s.V)), SH2 if False else WHITE)
    if i == 2: # flat cap
        L = lvl(37, 2); cap_shell(pt, .018, L, HT, vol=lambda a, e, t: .020 * np.sin(np.pi * min(1, t * 1.6)) * (.5 + .5 * np.cos(np.radians(a))) - .018 * t ** 3); brim(pt, L, .019, .042, HT, spread=58, drop=.022)
    if i == 3: # baseball cap
        L = lvl(38, 2); cap_shell(pt, .020, L, HT, vol=lambda a, e, t: .006 * np.sin(np.pi * t)); brim(pt, L, .019, .074, HT, spread=60, drop=.020, curve=.022); s = H.Style(1); s.ball(H.on(0, 90, .021), (.007, .004, .007), 10, 5); add(pt, np.array(s.V) + EYE_, np.array(s.T), one('head', len(s.V)), HT); V = [H.on(x, y, .0275 if 0 < abs(x) < 15 or x == 0 else .021) for y in (46, 52, 60, 66) for x in (-16, -9, 0, 9, 16)]; V = np.array(V) + EYE_; add(pt, V, grid_faces(5, 4), one('head', 20), WHITE, ol=.6, out=np.tile([0, 0, -1.], (20, 1)))
    if i == 4: # bucket hat
        L = lvl(38, 12); r = cap_shell(pt, .019, L, HT, vol=lambda a, e, t: .012 * (t > .5) * np.sin(np.pi * t) ); V = []; n = 40
        for s_, (dh, dy) in enumerate(((.018, .010), (.024, .006), (.054, -.030), (.054, -.034), (.016, -.004))): V += [H.on(q, L(q), dh) + [0, dy, 0] for q in [(360 * i_ / n + 180) % 360 - 180 for i_ in range(n)]]
        V = np.array(V) + EYE_; add(pt, V, grid_faces(n, 5, True), one('head', len(V)), HT, out=np.repeat([[0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 0, 0], [0, -1, 0]], n, 0)); band(pt, L, .0195, .0205, .008, WHITE, th=.003)
    if i == 5: # headphones
        P = [H.on(90, e, .020 + .012 * np.sin(np.radians(e))) for e in np.linspace(5, 90, 9)] + [H.on(-90, e, .020 + .012 * np.sin(np.radians(e))) for e in np.linspace(90, 5, 9)[1:]]; tube(pt, np.array(P) + EYE_ + [0, 0, .010], .0065, 'head', DARK, m=8, flat=2.0); tube(pt, np.array(P[4:-4]) + EYE_ + [0, .003, .010], .0070, 'head', HT, m=8, flat=2.2)
        for q in (1, -1):
            c = np.array([q * .083, -.014, .018]) + EYE_
            for r_, x0, x1, col in ((.036, -.014, .006, DARK), (.034, .004, .018, HT), (.020, .016, .0215, WHITE)): n = 20; V = [c + [q * x, np.cos(t) * rr * 1.08, np.sin(t) * rr] for x, rr in ((x0, r_ * .9), (x0 + .003, r_), (x1 - .004, r_), (x1, r_ * .84)) for t in np.arange(n) * 2 * np.pi / n] + [c + [q * x1, 0, 0]]; f = grid_faces(n, 4, True) + [(4 * n, 3 * n + i_, 3 * n + (i_ + 1) % n) for i_ in range(n)]; V = np.array(V); add(pt, V, f, one('head', len(V)), col, out=np.r_[(V[:-1] - c) * [0, 1, 1], [[q, 0, 0]]] if False else V - c + [0, 0, 0])
    if i == 6: # hood up
        n, m = 30, 22; V, out = [], []
        for j in range(m):
            v = j / (m - 1); az0 = 52 + 0 * v
            for i_ in range(n):
                u = i_ / (n - 1); # u: over the head from the right temple to the left; v: from the face edge to the back
                th = -1.22 + 2.44 * u; ph = np.radians(np.interp(v, [0, .15, 1], [-20, 0, 100])); r_ = .112 + .012 * np.sin(np.pi * v); x = np.sin(th) * r_ * (1.0 - .18 * (v ** 3)) * 1.02; y = .010 + np.cos(th) * (.150 - .02 * v); z = -.080 + .20 * np.sin(ph * .9) ; back = v ** 2.2; y = y * (1 - .55 * back) - .03 * back; x *= 1 - .75 * back ** 3; V.append((x, y - .0, z + .02 * np.cos(th) * (1 - v)))
        # drape the sides down to the shoulders
        V = np.array(V).reshape(m, n, 3); low = []; 
        for col, s_ in ((0, 1), (n - 1, -1)): pass
        rows = []
        for j in range(m):
            v = j / (m - 1); a_ = V[j, 0]; b_ = V[j, -1]; rows.append(np.r_[[a_ * [.72, 0, .9] + [0, -.205, .016 + .01 * v], a_ * [.90, 0, .97] + [0, -.13, .010], a_ * [1.0, 0, 1] + [0, -.05, 0]], V[j], [b_ * [1.0, 0, 1] + [0, -.05, 0], b_ * [.90, 0, .97] + [0, -.13, .010], b_ * [.72, 0, .9] + [0, -.205, .016 + .01 * v]]])
        V = np.array(rows).reshape(-1, 3) + EYE_; w = one('head', len(V)); dn = np.clip((-.06 - (V[:, 1] - EYE_[1])) / .13, 0, 1); w[:, BN.index('head')] = 1 - dn; w[:, BN.index('chest')] = dn; f = np.array(grid_faces(n + 6, m)); c = EYE_ + [0, 0, .02]; add(pt, V, f, w, A, out=V - c); add(pt, V * [.965, 1, 1] - [0, .004, -.002], f, w, B2, ol=1, out=-(V - c)); e = V.reshape(m, n + 6, 3)[0]; tube(pt, e, .0062, 'head', A, m=6); pt.W[-1] = np.repeat(np.r_[w[:n + 6], w[:1] * 0], 6, 0)[:len(pt.W[-1]) - 2].tolist() and np.r_[np.repeat(w[:n + 6], 6, 0), w[:1], w[n + 5:n + 6]]
    if i == 7: # peaked police cap with a chequered band
        L = lvl(37, 6); band(pt, L, .014, .016, .036, DARK, th=.004); n = 40; V = []
        for dh, dy in ((.019, .034), (.052, .058), (.055, .064), (.046, .072), (0, .070)): V += [(H.on(q, L(q), dh) + [0, dy + .012 * np.cos(np.radians(q)), 0]) * ([1, 1, 1] if dh else [.0, 1, .0]) + ([0, 0, 0] if dh else [0, 0, .004]) for q in [(360 * i_ / n + 180) % 360 - 180 for i_ in range(n)]]
        V = np.array(V) + EYE_; add(pt, V, grid_faces(n, 5, True), one('head', len(V)), HT, out=V - EYE_ - [0, .04, 0]); brim(pt, L, .017, .046, DARK, spread=56, drop=.026, curve=.02)
        for r_ in range(3):
            for q in range(36):
                if (q + r_) % 2: continue
                az = (q * 10 + 180) % 360 - 180; V = [H.on(az + d, L(az + d), .0195) + [0, .004 + .010 * (r_ + e), 0] for e in (0, 1) for d in (-5, 5)]; add(pt, np.array(V) + EYE_, grid_faces(2, 2), one('head', 4), WHITE, ol=1, out=np.array(V) * [1, 0, 1])
        s = H.Style(1); s.ball(H.on(0, L(0), .025) + [0, .034, 0], (.010, .013, .004), 10, 6); add(pt, np.array(s.V) + EYE_, np.array(s.T), one('head', len(s.V)), METAL, kind=3)
    return pt
def glasses(i, sex):
    pt = Part(); fz = -.103; E = EYE_ + [0, -.0010 if sex == 'male' else -.0078, 0]; col = DARK
    def rim(P, a=DARK, r=.0021): tube(pt, np.array(P) + E, r, 'head', a, closed=True)
    def lens(P, a, kind): P = np.array(P) + E; V = np.r_[P, [P.mean(0)]]; n = len(P); add(pt, V, [(n, k, (k + 1) % n) for k in range(n)], one('head', n + 1), a, kind, ol=1, out=np.tile([0, 0, -1.], (n + 1, 1))); q = V - V[-1]; pt.UV[-1] = np.c_[q[:, 0] / np.abs(q[:, 0]).max(), q[:, 1] / np.abs(q[:, 1]).max()]
    wrap = lambda x: fz + 3.2 * x * x
    if i in (1, 2, 3):
        for s in (1, -1):
            t = np.arange(24) * 2 * np.pi / 24; sq = {1: 1.0, 2: .45, 3: .60}[i]; w, h = {1: (.0265, .0255), 2: (.0290, .0205), 3: (.0315, .0225)}[i]; c, q = np.cos(t), np.sin(t); x = s * .0362 + np.sign(c) * np.abs(c) ** sq * w; y = np.sign(q) * np.abs(q) ** sq * h - .001; y -= (q < 0) * np.abs(x - s * .03) * .10 if i == 3 else 0; P = np.c_[x, y, wrap(x)]; rim(P, r=.0026 if i > 1 else .0018); lens(P, DARK if i == 3 else 11, 3 if i == 3 else 4)
            hx = np.abs(x).max(); tube(pt, np.array([[s * hx, .006, wrap(hx)], [s * .0745, .007, -.060], [s * .0765, .006, .0], [s * .0765, -.004, .026]]) + E, .0022, 'head', DARK)
        tube(pt, np.array([[-.0085, .004, fz - .001], [0, .0075, fz - .004], [.0085, .004, fz - .001]]) + E, .0020, 'head', DARK)
    if i == 4:
        n = 17; X = np.linspace(-1, 1, n); az = X * 82; z = lambda q: np.array([np.sin(q) * .080, 0, -np.cos(q) * .104 + .000]); V = [z(np.radians(a)) + [0, y - .002 * abs(a) / 82, 0] for y in (.019, .010, -.008, -.018 ) for a in az]; V = np.array(V) + E; add(pt, V, grid_faces(n, 4), one('head', len(V)), B2, 3, out=V - E); tube(pt, V[:n], .0025, 'head', DARK); tube(pt, V[-n:], .0018, 'head', DARK)
        for s in (1, -1): tube(pt, np.array([[s * .079, 0, -.014], [s * .078, .002, .030]]) + E, .005, 'head', DARK)
    return pt
def beard(i, sex): # clumps on the jaw; stubble is painted by the face shader
    pt = Part(); d = np.load(f'{OUT}/folk_{sex}.npz'); tree = BVHTree.FromPolygons([Vector(v) for v in d['V']], [tuple(t) for t in d['T'] if d['P'][t[0]] < 3]); s = H.Style(50 + i); s.r = np.random.default_rng(3)
    def P(az, y, off): y -= .0125; c = np.array([0, y, .012]); v = np.array([np.sin(np.radians(az)), 0, -np.cos(np.radians(az))]); h = tree.ray_cast(Vector(c + v * .3), Vector(-v)); q = np.array(h[0]) if h[0] is not None else c + v * .02; return q + v * off
    if i in (2, 3): # chin
        w = 24 if i == 2 else 92
        for r, (y0, y1, o) in enumerate(((-.070, -.108, .006), (-.082, -.122, .009), (-.094, -.128, .012)) if i == 2 else ((-.052, -.098, .005), (-.068, -.112, .008), (-.084, -.126, .011))):
            n = 5 if i == 2 else 13
            for k in range(n):
                a = -w + 2 * w * k / (n - 1); up = .040 * (abs(a) / 92) ** 1.6 if i == 3 else 0; cy = y0 + up - (0 if i == 2 or abs(a) > 22 else .014) * (r == 0); s.lock([P(a, cy, .001), P(a * .97, cy - .014, o), P(a * .9, max(-.112, y1 + up + .008), o), P(a * .8, max(-.112, y1 + up + .010), o * .8) + [0, -.010 + .004 * abs(a) / 92, 0]], .0125 if i == 2 else .0150, side=(np.sin(np.radians(a)), 0, -np.cos(np.radians(a))), seg=6, sph=.0, tip=.15)
    if i in (2, 3, 4):
        for q in (1, -1): s.lock([P(q * 1, -.0445, .004), P(q * 10, -.045, .0055), P(q * 19, -.0495, .005), P(q * (25 if i != 4 else 29), -.058 if i != 4 else -.050, .004)], .0042 if i != 4 else .0058, side=(0, 0, -1), seg=7, sph=0, tip=.1, root=.7)
    if s.n: V = np.array(s.V) + EYE_; pt.add(V, np.array(s.T)[:, [0, 1, 2]], one('head', s.n), np.zeros((s.n, 2)), a=HR, b=HR, c=HR, kind=2, lay=PL); f = pt.F[-1]; N = normals(V, f); pt.F[-1] = f if (N * np.array(s.N)).sum() > 0 else f[:, ::-1]
    return pt
def merge(ps):
    o = Part()
    for p in ps:
        for i in range(len(p.V)): o.add(p.V[i], p.F[i] - sum(len(v) for v in p.V[:i]), p.W[i], p.UV[i], a=p.a[i], b=p.b[i], c=p.c[i], kind=p.kind[i], lay=p.lay[i], ol=p.ol[i])
    return o
if __name__ == '__main__':
    reset()
    for sex in ('male', 'female'):
        def w(n, pt):
            if pt.n: np.savez(f'{OUT}/w_{n}_{sex}.npz', **pack(pt, sex, True)); print('OK', n, sex, pt.n)
        for n in ('trainers', 'hightops', 'boots', 'smart', 'sliders'): w(n, merge([shoe(n, sex, 'r'), shoe(n, sex, 'l')]))
        for i in range(1, 8): w(f'hat{i}', hat(i, sex))
        for i in range(1, 5): w(f'glasses{i}', glasses(i, sex))
        pass # beards: whisker.py
