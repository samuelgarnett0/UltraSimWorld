"""Aethel's hair as the reference painting has it: one wide smooth mass, a fringe of broad points, a zigzag over a darker nape, a few big curved flicks down each side and hardly a line.
Everything takes its shading from the smooth outer shape, not from each lock, which is what keeps it soft and full instead of stringy.
U tells the shader what it is: U.y (height round the head) has 4 added for moulded hair and 8 for a pen stroke, and U.x of moulded hair is the direction round the head, degrees / 60."""
RES = [(20, 7, 72, 20, 44, 14), (13, 5, 44, 12, 28, 9), (8, 3, 28, 8, 16, 6), (5, 3, 18, 6, 10, 4)] # four thicknesses of the same thing, near to far: rows and points across a lock, then round and down the mass, then the nape
import numpy as np; from geo import ss; from hair3 import un, R; from hairdo import dirv, slerp
class Mould:
    def __init__(s, cut): s.c = cut; s.V, s.N, s.U, s.D, s.T, s.S, s.G, s.Z = [[] for _ in range(8)]; s.n = 0; s.id = 0; s.lv = 0; s.L = []
    def vol(s, D): return s.c.vol(D)
    def env(s, D, h=0.): return s.c.at(D, s.vol(D) + h)
    def nrm(s, D): # which way the smooth outer shape faces
        a = un(np.cross(D, R(.13, .97, .21))); b = np.cross(D, a); e = .03; P = lambda q: s.env(un(q)); n = np.cross(P(D + a * e) - P(D - a * e), P(D + b * e) - P(D - b * e)); n = un(n); return n * np.sign((n * D).sum(-1, keepdims=True))
    def add(s, V, N, D, T, S, g, z, x=None, mid=None):
        q = V - s.c.C; q = un(q); az = np.degrees(np.arctan2(q[:, 0], q[:, 2])); az = az if mid is None else mid + (az - mid + 180) % 360 - 180; el = np.degrees(np.arcsin(np.clip(q[:, 1], -1, 1))) # az here is 0 at the back of the head
        s.V.append(V); s.N.append(un(N)); s.U.append(np.c_[az / 60 if x is None else np.zeros(len(V)), el / 90 + (4 if x is None else 8)]); s.D.append(D); s.T.append(np.asarray(T, int) + s.n); s.S.append(S); s.G.append(np.full(len(V), g)); s.Z.append(np.full(len(V), float(z))); s.L.append(np.full(len(V), s.lv)); s.n += len(V)
    def shell(s, low=lambda a: -10., lip=.010): # the mass itself, from the crown down to a rolled-under edge
        n, m = RES[s.lv][2:4]
        A = np.linspace(-180, 180, n + 1); V, N, D = [], [], []; top = un(R(0, .97, .10))
        for j in range(m + 1):
            f = j / m; g_ = min(f / .90, 1.); r = max(0., (f - .90) / .10)
            for a in A: e = low(a); d = un(slerp(top, dirv(180 - a, e - 5 * r), g_ ** .92)); V.append(s.env(d, -.0012 - lip * r ** 1.5)); N.append(s.nrm(d) * (1 - .6 * r) + R(0, -.6 * r, 0)); D.append((.95 - .10 * ss(.70, .90, f) - .30 * r, .37, .2, 1.))
        i = (np.arange(m)[:, None] * (n + 1) + np.arange(n)[None]).ravel(); T = np.r_[np.c_[i, i + 1, i + n + 2], np.c_[i, i + n + 2, i + n + 1]]; V = np.array(V); s.add(V, np.array(N), np.array(D), T, V.copy(), -1, 0, mid=np.tile(A, m + 1))
    def nape(s, tips): # the short hair below, drawn in to the neck and going down inside the collar
        n, m = RES[s.lv][4:6]; k = s.c.k; A = np.linspace(-1, 1, n + 1); V, N, D = [], [], []
        for j in range(m + 1):
            f = j / m
            for x in A:
                a = x * (86 - 26 * ss(.35, 1., f)); d = dirv(180 - a, 4 - 34 * min(f / .5, 1)); up_ = s.c.at(d, .0125 - .004 * f); yb = np.interp(abs(x), [0, .35, .62, .80, .92, 1.], tips) * k; y = .062 * k + (yb - .062 * k) * max(0, (f - .5) / .5); an = np.radians(a); lo = R(np.sin(an) * .0610 * k, y, .020 * k + np.cos(an) * .0665 * k)
                w = ss(.34, .66, f); p = up_ * (1 - w) + lo * w; groove = np.cos(x * 9.5 + .4) * .0009 * ss(.45, .9, f); q = un(R(np.sin(an), -.12 * w, np.cos(an))); V.append(p + q * groove); N.append(un(d * (1 - w) + q * w)); D.append((.60 - .05 * f, .52, .1, 1.))
        i = (np.arange(m)[:, None] * (n + 1) + np.arange(n)[None]).ravel(); T = np.r_[np.c_[i, i + 1, i + n + 2], np.c_[i, i + n + 2, i + n + 1]]; V = np.array(V); s.add(V, np.array(N), np.array(D), T, V.copy(), -1, 0)
    def chunk(s, a0, e0, a1, e1, w, bow=0., curl=0., up=.003, out=.0, lift=.0, root=.40, full=.50, sharp=.85, dome=.32, lay=.95, smooth=.72, flick=.58, land=0., from_=.45, tip=None, hang=.30):
        """One broad lock lying on the mass. a: degrees from the back of the head, + his right. bow, curl: sideways bend, whole length and tip. out, lift: how far the tip kicks away and up. land: 1 brings the tip down onto the short hair below. tip: how far off the skin the point ends, for the fringe; a1 may be a direction instead of an angle."""
        seg, m = RES[s.lv][:2]; s.id += 1; k = s.c.k; t = np.linspace(0, 1, seg) ** (1. if seg > 9 else .92); d0, d1 = (dirv(180 - a0, e0) if e0 is not None else a0), (dirv(180 - a1, e1) if e1 is not None else a1); ang = lambda d: np.degrees(np.arctan2(d[0], d[2])); ax = un(np.cross(d0, d1)); D = un(np.array([slerp(d0, d1, q) for q in t]) + ax * (bow * np.sin(np.pi * t) + curl * np.clip((t - .45) / .55, 0, 1) ** 2)[:, None]); f = np.clip((t - flick) / (1 - flick), 0, 1) ** 1.7
        h = -.0045 + (.0045 + up) * ss(.0, .42, t); h = h + land * (np.minimum(.0165 - s.vol(D), 0)) * ss(from_, 1., t); h = h if tip is None else h + (tip - s.vol(D) - h) * ss(hang, 1., t); P = s.env(D, h) + (D * R(1, .35, 1)) * (out * f * k)[:, None] + R(0, 1, 0) * (lift * f * k)[:, None]; tan = un(np.gradient(P, axis=0)); face = s.nrm(D); face = un(face - tan * (face * tan).sum(1, keepdims=True)); side = np.cross(tan, face)
        wd = w * k * (root + (1 - root) * ss(0, full, t)) * np.clip((1 - t) / (1 - full), 0, 1) ** sharp; wd = np.where(t < full, w * k * (root + (1 - root) * ss(0, full, t)), wd); V, N, C, S = [], [], [], []; X = np.linspace(-1, 1, m); id_ = (s.id * .618) % 1
        for i in range(seg):
            free = ss(.45, .75, t[i]); th = wd[i] * dome
            for x in X:
                bend = (wd[i] * x) ** 2 / (2 * .118 * k) * (1 - .7 * free); p = P[i] + side[i] * wd[i] * x - face[i] * (bend + th * abs(x) ** 2.4 * (1 - .15 * free) + .0016 * (1 - free) * x ** 4); g = un(face[i] * 1. + side[i] * (x * abs(x) ** .8) * dome * 2.6); b = smooth * (1 - .45 * free); nn = s.nrm(un(p - s.c.C)[None])[0]; V.append(p); N.append(un(g * (1 - b) + nn * b)); C.append((lay * (1 - .16 * abs(x) ** 5 * free) * (.90 + .10 * ss(0, .3, t[i])), id_, t[i], 1.)); S.append(P[i])
            V.append(P[i] - face[i] * th * (1.15 + .25 * free)); N.append(-face[i]); C.append((lay * .62, id_, t[i], 1.)); S.append(P[i])
        r = m + 1; T = []
        for i in range(seg - 1):
            for j in range(r): a, b, c, d = i * r + j, i * r + (j + 1) % r, (i + 1) * r + (j + 1) % r, (i + 1) * r + j; T += [(a, b, c), (a, c, d)]
        z = ang(D[int(seg * .6)]); s.add(np.array(V), np.array(N), np.array(C), T, np.array(S), 0, (180 - z + 180) % 360 - 180, mid=z)
    def pen(s, pts, w=.0027, h=.0032): # a drawn line lying on the hair
        from scipy.interpolate import CubicSpline
        q = np.array(pts, float); t = np.linspace(0, 1, [22, 14, 8, 5][s.lv]); D = un(CubicSpline(np.linspace(0, 1, len(q)), np.array([dirv(180 - a, e) for a, e in q]))(t)); P = s.env(D, h); tan = un(np.gradient(P, axis=0)); sd = un(np.cross(tan, D)); ww = w * s.c.k * np.sin(np.pi * np.clip(t * .94 + .03, 0, 1)) ** .7; n = len(t); V = np.r_[P + sd * ww[:, None] * .5, P - sd * ww[:, None] * .5]; i = np.arange(n - 1); s.add(V, np.r_[D, D], np.tile([.9, .5, .3, 1.], (2 * n, 1)), np.r_[np.c_[i, i + 1, i + n + 1], np.c_[i, i + n + 1, i + n]], V.copy(), -1, 0, 0.)
    def done(s, o):
        V, T = np.concatenate(s.V), np.concatenate(s.T); N = np.concatenate(s.N); fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); bad = (fn * N[T].sum(1)).sum(1) < 0; T[bad] = T[bad][:, [0, 2, 1]]; V = V * R(.985, 1, 1); k = len(o['V'])
        e = dict(V=V, N=N, U=np.concatenate(s.U), C=np.concatenate(s.D), T=T + k, S=np.concatenate(s.S) * R(.985, 1, 1), G=np.concatenate(s.G), Z=np.concatenate(s.Z), L=np.concatenate(s.L)); o = dict(o, L=np.full(k, -1)); return {q: np.concatenate([o[q], e[q]]) for q in o}
def clear_back(o, az=80, keep=.268): # takes off the loose locks further round than az, all but the tuft on top
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    V, T, C = o['V'], o['T'], o['C']; n = len(V); _, I = connected_components(coo_matrix((np.ones(len(T) * 2), (np.r_[T[:, 0], T[:, 1]], np.r_[T[:, 1], T[:, 2]])), (n, n)), False); m = I.max() + 1; cap = np.zeros(m, bool); cap[I[C[:, 3] < .01]] = True
    cnt = np.bincount(I); cz = np.bincount(I, V[:, 2]) / cnt; cx = np.bincount(I, V[:, 0]) / cnt; hi = np.full(m, -9.); np.maximum.at(hi, I, V[:, 1]); a = np.degrees(np.abs(np.arctan2(cx, -(cz - .008)))); gone = (a >= az) & ~cap; tuft = [i for i in np.argsort(-hi)[:12] if hi[i] > hi[~cap].max() - .010 and not cap[i]]; gone[tuft] = False; f = ~gone[I[T[:, 0]]]; T = T[f]; u = np.unique(T); r = np.zeros(n, int); r[u] = np.arange(len(u)); print('taken off', int(gone.sum()), 'of', m, 'tuft', len(tuft)); return {q: (v[u] if q != 'T' else r[T]) for q, v in o.items()}
def whole(o, l, Cut): # l 0 short, 1 medium
    c = Cut(41, dict(ax=.129, ay=.143, zf=.150, zb=.131, mn=.010, nape=.0150, f0=-.06, f1=-.66)); s = Mould(c); o = clear_back(o, 0); L = [6, 0][l]; F = c.face
    for s.lv in range(len(RES)):
        s.id = 0
        s.shell(low=lambda a: 1 + L * .6 + 3 * ss(60, 95, abs(a)) + 40 * ss(95, 150, abs(a)), lip=.006)
        s.nape([[.004, -.002, -.010, .006, -.006, .040], [-.012, -.018, -.022, -.004, -.018, .034]][l])
        for a0, a1, e1, w, b, cu, ly in ((9, 14, -38, .0215, .04, -.12, .80), (-11, -13, -35, .0205, -.05, .14, .80), (27, 41, -37, .0205, .05, .12, .80), (-28, -39, -40, .0210, -.05, -.12, .80), (46, 64, -33, .0190, .06, -.10, .80), (-47, -64, -35, .0190, -.06, .10, .80)): s.chunk(a0, 30, a1, e1 + L, w, b, cu, -.001, lay=ly, dome=.30, land=1., from_=.52, sharp=.95) # the points underneath
        for a0, a1, e1, w, b, cu, up in ((1, -2, -30, .0330, .04, .16, .0030), (21, 28, -21, .0310, .06, -.16, .0036), (-19, -28, -25, .0310, -.06, .16, .0034), (40, 54, -28, .0300, .07, .12, .0038), (-38, -54, -21, .0305, -.07, -.12, .0038)): s.chunk(a0, 66, a1, e1 + L, w, b, cu, up, dome=.26, land=.80, from_=.72, sharp=.95, root=.5, full=.56) # the zigzag
        for g, q in ((1, 0), (-1, 1)): # the flicks down each side, few and thick: right of the picture first
            for a0, e0, a1, e1, w, b, cu, out, lift, fl in (((34, 78, 74, 55, .0230, -.14, .20, .011, .012, .40), (52, 70, 83, 30, .0290, -.12, .16, .019, .010, .50), (66, 54, 87, 1, .0300, -.08, .12, .022, .004, .55), (74, 32, 84, -25, .0270, -.04, .10, .014, -.003, .55)), ((30, 78, 70, 58, .0220, -.14, .20, .010, .012, .40), (48, 72, 85, 36, .0290, -.12, .18, .021, .008, .50), (64, 56, 84, 6, .0305, -.08, .12, .023, .002, .55), (74, 34, 86, -23, .0275, -.04, .10, .015, -.004, .55)))[q]: s.chunk(g * a0, e0, g * a1, e1 + L * .5, w, g * b, g * cu, .0050, out, lift, sharp=.92, dome=.36, full=.42, root=.55, flick=fl, lay=1.)
            for a, e, out, w in (((40, 22, .010, .0250),), ((24, 34, .010, .0240), (50, 4, .010, .0250)))[q]: s.chunk(g * a * .5, 72, g * a, e, w, g * .08, -g * .14, .0042, out, .004, sharp=.92, dome=.30, full=.42, flick=.5, lay=1.)
            s.chunk(g * 56, -6, g * 72, -50 + L, .0150, g * .03, g * .10, .0, .004, -.004, lay=.68, dome=.4, land=.5) # the small point behind each ear
        # the fringe. x to his right and y from the eyes give where each point ends
        dy = [.024, 0][l]; root = lambda x, e=60: un(slerp(un(R(.02, .97, .06)), dirv(x * 620, e), .55))
        for x, y, w, b, cu in ((.0640, -.002, .0190, .06, .08), (.0440, .010, .0190, .05, -.08), (.0230, .015, .0185, .03, .08), (.0010, .012, .0185, .0, -.08), (-.0210, .015, .0185, -.03, .08), (-.0420, .010, .0190, -.05, -.08), (-.0620, -.002, .0190, -.06, -.08)): s.chunk(root(x, 46), None, F(x, y + dy), None, w, b, cu, -.0015, lay=.82, tip=.0075, dome=.26, sharp=.90, root=.5)
        for x, y, w, b, cu, up, tp in ((.0560, -.022, .0225, .12, -.14, .0030, .0115), (.0345, -.004, .0225, .10, .16, .0042, .0110), (-.0330, -.002, .0225, -.10, -.14, .0040, .0110), (-.0550, -.020, .0225, -.12, .12, .0030, .0115), (-.0135, -.013, .0215, -.08, .16, .0036, .0120), (.0090, -.032 if l else -.018, .0230, .07, -.18, .0050, .0135)): s.chunk(root(x), None, F(x, y + dy), None, w, b, cu, up, lay=.96, tip=tp, dome=.32, sharp=.92, root=.5, full=.52)
        for g in (1, -1): # in front of the ears, down to the cheek; the first three close the temple
            for a, e, w, b, cu, up, tp, ly in ((134, -6, .0260, .02, .04, -.0010, .0085, .80), (143, 0, .0260, .02, -.04, -.0012, .0080, .80), (151, 6, .0240, .02, .06, -.0012, .0080, .80), (147, -2 if g > 0 else 2, .0250, .07, .10, .0016, .0105, .93), (126, -10, .0240, .02, .04, -.0008, .0090, .80), (139, -10 if g > 0 else -6, .0240, .08, -.10, .0030, .0118, .95), (106, -20, .0220, .03, .06, .0, .0110, .80), (120, -18, .0215, .04, -.08, .0, .0095, .80), (113, -34 if g > 0 else -30, .0230, .06, .12, .0034, .0135, .95), (127, -22 if g > 0 else -25, .0215, .07, -.12, .0036, .0125, .95), (98, -12, .0240, .04, .08, .0030, .0160, .93)): s.chunk(g * a * .72, 58, g * a, e + [14, 0][l], w, g * b, g * cu, up, lay=ly, tip=tp, dome=.30, sharp=.92, root=.5, full=.5)
        for a0, a1, e1, w, b, cu, out in ((150, 150, 33, .0250, .10, -.16, .008), (-146, -142, 36, .0245, -.10, .16, .008), (172, 176, 44, .0230, .06, .16, .006)): s.chunk(a0, 82, a1, e1, w, b, cu, .0052, out, .003, lay=1., dome=.30, sharp=.92, full=.45, flick=.55) # loose ones over the top
        s.pen(((168, 76), (160, 60), (158, 46)), .0022); s.pen(((-160, 74), (-150, 56), (-152, 40)), .0022)
        s.pen(((10, 78), (31, 56), (34, 28), (20, 4))); s.pen(((-8, 78), (-30, 58), (-36, 30), (-28, 6))); s.pen(((-20, 12), (-13, -2), (-10, -14)), .0018); s.pen(((13, 8), (9, -4), (11, -15)), .0018)
    return s.done(o)
