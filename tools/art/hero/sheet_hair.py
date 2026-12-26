"""Aethel's own hair, drawn lock by lock from his design sheet and the street painting.
One full round shape. Every lock lies on it and takes its shading from it, so locks only show where they part from one another: at their points, and as thin drawn lines.
Directions: a = degrees round the head, 0 the face, + his right (left of the picture when he faces us), 90 the ear, 180 the back; e = degrees up from the middle of the head.
For the shader: U.x = a / 60 and U.y = e / 90 + 4 (the 4 says "this kind of hair"); C = depth, lock id, along the lock, across the lock (.55 is its middle, .10 and 1.0 its edges)."""
import numpy as np; from geo import ss; from hair3 import un, R; from hairdo import dirv, slerp; from scipy.interpolate import PchipInterpolator, CubicSpline
RES = [(22, 7, 72, 22, 40, 14), (13, 5, 40, 12, 24, 8), (8, 3, 26, 8, 14, 6), (5, 3, 16, 6, 10, 4)] # near to far: rows and points across a lock, round and down the under-shape, then the nape
W0 = dirv(186, 74) # the whorl
class Sheet:
    def __init__(s, cut): s.c = cut; s.V, s.N, s.U, s.D, s.T, s.S, s.G, s.Z, s.L = [[] for _ in range(9)]; s.n = 0; s.id = 0; s.lv = 0
    def vol(s, D): return s.c.vol(D)
    def env(s, D, h=0.): return s.c.at(D, s.vol(D) + h)
    def nrm(s, D): # which way the smooth outer shape faces, read off it widely so nothing small shows
        a = un(np.cross(D, R(.13, .97, .21))); b = np.cross(D, a); e = .07; P = lambda q: s.env(un(q)); n = un(np.cross(P(D + a * e) - P(D - a * e), P(D + b * e) - P(D - b * e))); return n * np.sign((n * D).sum(-1, keepdims=True))
    def add(s, V, N, C, T, S, g, z, mid=None):
        q = un(V - s.c.C); az = np.degrees(np.arctan2(q[:, 0], -q[:, 2])); az = az if mid is None else mid + (az - mid + 180) % 360 - 180; el = np.degrees(np.arcsin(np.clip(q[:, 1], -1, 1))); k = len(V)
        s.V.append(V); s.N.append(un(N)); s.U.append(np.c_[az / 60, el / 90 + 4]); s.D.append(np.asarray(C, float)); s.T.append(np.asarray(T, int) + s.n); s.S.append(S); s.G.append(np.full(k, g)); s.Z.append(np.full(k, float(z))); s.L.append(np.full(k, s.lv)); s.n += k
    def grid(s, n, m): i = (np.arange(m)[:, None] * (n + 1) + np.arange(n)[None]).ravel(); return np.r_[np.c_[i, i + 1, i + n + 2], np.c_[i, i + n + 2, i + n + 1]]
    def shell(s, low, h=-.0035): # what lies under the locks, so no gap between two of them ever shows the head
        n, m = RES[s.lv][2:4]; A = np.linspace(-180, 180, n + 1); V, N, C = [], [], []
        for j in range(m + 1):
            f = j / m
            for a in A: d = un(slerp(R(0, 1, 0), dirv(a, low(a)), f ** .94)); V.append(s.env(d, h - .020 * ss(.72, 1, f))); N.append(s.nrm(d)); C.append((.80 - .22 * ss(.75, 1, f), .37, .2, .55))
        V = np.array(V); s.add(V, np.array(N), C, s.grid(n, m), V.copy(), -1, 0, np.tile(A, m + 1))
    def nape(s, tips): # the short dark hair at the back of the neck, drawn in to it and going down inside the collar
        n, m = RES[s.lv][4:6]; k = s.c.k; A = np.linspace(-1, 1, n + 1); V, N, C = [], [], []
        for j in range(m + 1):
            f = j / m
            for x in A:
                a = x * (82 - 11 * ss(.35, 1., f)); d = dirv(180 - a, 6 - 36 * min(f / .5, 1) * (1 - .62 * ss(.72, 1., abs(x)))); up = s.c.at(d, .0125 - .004 * f); yb = np.interp(abs(x), [0, .35, .62, .80, .92, 1.], tips) * k; y = .062 * k + (yb - .062 * k) * max(0, (f - .5) / .5); an = np.radians(a); lo = R(np.sin(an) * .0600 * k, y, .020 * k + np.cos(an) * .0655 * k); w = ss(.34, .66, f)
                V.append(up * (1 - w) + lo * w); q = un(R(np.sin(an), -.12 * w, np.cos(an))); N.append(un(d * (1 - w) + q * w)); C.append((.50 - .06 * f, .52, .1, .55))
        V = np.array(V); s.add(V, np.array(N), C, s.grid(n, m), V.copy(), -1, 0)
    def lock(s, pts, w, full=.52, root=.42, sharp=1.0, dome=.20, tone=.95, soft=.86, bend=0., curl=0., skin=None, kick=0., lift=0., kf=.72, roll=0., raw=None, hold=.45, wave=0., ph=0.):
        """pts: [(a, e, h)...] the way it runs and how far it stands off the round shape. w: half its width at its widest, `full` along. bend: sideways arc; curl: sideways hook of the point.
        skin: the point ends this far off the skin instead (fringe, temples). kick, lift: the last part, past kf, turns away from the head and up. roll: the lock turns on its own length near the point"""
        seg, m = RES[s.lv][:2]; s.id += 1; k = s.c.k; t = np.linspace(0, 1, seg) ** (.92 if seg < 10 else .97); 
        if raw is None:
            q = np.array([p[:3] if not isinstance(p[0], np.ndarray) else (0, 0, p[1]) for p in pts], float); dirs = np.array([dirv(p[0], p[1]) if not isinstance(p[0], np.ndarray) else un(p[0]) for p in pts])
            g = np.r_[0, np.cumsum(np.arccos(np.clip((dirs[1:] * dirs[:-1]).sum(1), -1, 1)))]; g /= g[-1]; D = un((CubicSpline(g, dirs) if len(pts) > 2 else PchipInterpolator(g, dirs))(t)) if len(pts) > 2 else un(np.array([slerp(dirs[0], dirs[1], x) for x in t])); h = PchipInterpolator(g, q[:, 2])(t)
            ax = un(np.cross(D, np.gradient(D, axis=0))); D = un(D + ax * (bend * np.sin(np.pi * t) + curl * np.clip((t - .5) / .5, 0, 1) ** 2.2 + wave * np.sin(6.283 * ((t - .30) / .70 + ph)) * ss(.30, .62, t))[:, None])
            if skin is not None: h = h + (skin - s.vol(D) - h) * ss(hold, 1., t)
            f = np.clip((t - kf) / (1 - kf), 0, 1) ** 1.6; P = s.env(D, h) + D * R(1, .25, 1) * (kick * f * k)[:, None] + R(0, 1, 0) * (lift * f * k)[:, None]
        else: r_ = np.array(raw, float) * k; P = CubicSpline(np.linspace(0, 1, len(r_)), r_)(t); D = np.tile(un(np.asarray(pts, float)), (seg, 1))
        tan = un(np.gradient(P, axis=0)); face = s.nrm(D) if raw is None else D; face = un(face - tan * (face * tan).sum(1, keepdims=True)); side = np.cross(tan, face)
        if roll: an = roll * ss(.5, 1, t); c_, s_ = np.cos(an)[:, None], np.sin(an)[:, None]; face, side = face * c_ + side * s_, side * c_ - face * s_
        u = np.clip((t - full) / (1 - full), 0, 1); wd = w * k * np.where(t < full, root + (1 - root) * np.sin(np.clip(t / full, 0, 1) * np.pi / 2), (1 - u) ** sharp * (1 + .30 * np.sin(u * np.pi))); X = np.linspace(-1, 1, m); id_ = (s.id * .618) % 1; free = ss(.40, .80, t)
        sag = (wd[:, None] * X) ** 2 / (2 * .118 * k) * (1 - .6 * free[:, None]); V = P[:, None] + side[:, None] * (wd[:, None] * X)[..., None] - face[:, None] * (sag + (wd * dome)[:, None] * np.abs(X) ** 2.2)[..., None]; V = V.reshape(-1, 3); ny = s.nrm(un(V - s.c.C)); own = un(face[:, None] + side[:, None] * (X * np.abs(X) ** .6 * .75)[None, :, None]).reshape(-1, 3); b = (soft * (1 - .22 * np.repeat(free, m)))[:, None]
        N = un(ny * b + own * (1 - b)); C = np.stack(np.broadcast_arrays(tone * (1 - .10 * free[:, None] * np.abs(X) ** 4), id_, t[:, None], .55 + .45 * X), -1).reshape(-1, 4); bk = P - face * (wd * dome * 1.15 + .0004)[:, None]
        V = np.r_[V, bk]; N = np.r_[N, -face]; C = np.r_[C, np.c_[np.full(seg, tone * .55), np.full(seg, id_), t, np.full(seg, .55)]]; S = np.r_[np.repeat(P, m, 0), P]; T = []
        for i in range(seg - 1):
            for j in range(m - 1): a = i * m + j; T += [(a, a + 1, a + m + 1), (a, a + m + 1, a + m)]
            u0 = seg * m + i; a, b_ = i * m, i * m + m - 1; T += [(b_, u0, u0 + 1), (b_, u0 + 1, b_ + m), (u0, a, a + m), (u0, a + m, u0 + 1)]
        z = D[int(seg * .6)]; z = np.degrees(np.arctan2(z[0], -z[2])); s.add(V, N, C, T, S, 0, z, z)
    def done(s, o):
        V, T = np.concatenate(s.V), np.concatenate(s.T); N = np.concatenate(s.N); fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); bad = (fn * N[T].sum(1)).sum(1) < 0; T[bad] = T[bad][:, [0, 2, 1]]; V = V * R(.985, 1, 1); k = len(o['V'])
        e = dict(V=V, N=N, U=np.concatenate(s.U), C=np.concatenate(s.D), T=T + k, S=np.concatenate(s.S) * R(.985, 1, 1), G=np.concatenate(s.G), Z=np.concatenate(s.Z), L=np.concatenate(s.L)); o = dict(o, L=np.full(k, -1)); return {q: np.concatenate([o[q], e[q]]) for q in o}
def whole(o, l, Cut): # l 0 short, 1 as on the sheet, 2 grown out
    c = Cut(41, dict(ax=.1265, ay=.1405, zf=.148, zb=.125, mn=.010, nape=.0155, f0=.10, f1=-.66)); s = Sheet(c); keep = o['C'][:, 3] < .01; T_ = o['T'][keep[o['T'][:, 0]]]; u_ = np.unique(T_); r_ = np.zeros(len(keep), int); r_[u_] = np.arange(len(u_)); o = {q: (v[u_] if q != 'T' else r_[T_]) for q, v in o.items()}; F = c.face; sh = [1, 0, -1][l]
    f = lambda x, y: F(x, y + (.020 if sh > 0 else .012) * sh) # ends of the fringe: x to his right, y up from the eyes
    w = lambda d, r=.0: un(slerp(W0, un(d), .10 + r)) # where a lock leaves the whorl
    for s.lv in range(len(RES)):
        s.id = 0
        s.shell(lambda a: np.interp(abs(a), [0, 40, 62, 80, 100, 130, 180], [34, 32, 12, 0, -4, -8, -8])); s.nape([[.004, -.002, -.010, .006, -.006, .040], [-.012, -.018, -.022, -.004, -.018, .034], [-.034, -.042, -.046, -.030, -.040, .020]][l])
        # ---- underneath: darker, fills between the points
        for x, y, wd, cu in ((.052, .004, .0165, .05), (.037, .026, .0160, -.05), (.020, .010, .0165, .05), (.002, .004, .0165, -.05), (-.014, .012, .0160, -.06), (-.026, .034, .0190, .04), (-.043, .020, .0160, .05), (-.052, .002, .0180, -.05), (.064, -.010, .0165, .04), (-.066, -.014, .0165, -.04)): d = f(x, y); s.lock([(w(d), -.004), (un(slerp(W0, d, .55) + R(x * 1.2, 0, 0)), -.003), (d, -.003)], wd, tone=.70, skin=.0065, curl=cu)
        for g in (1, -1):
            for a, e, wd, cu in ((56, -34, .0170, .03), (66, -36, .0170, .04), (76, -26, .0165, -.04), (88, -20, .0190, .04), (99, -26, .0190, .05), (110, -34, .0200, .04), (120, -40, .0200, -.04)): s.lock([(g * a * .85, 58, -.004), (g * a, 20, -.004), (g * a, e + 12 * sh, -.004)], wd, tone=.66, skin=.0095 if a < 85 else .0165, curl=g * cu)
        for a, e, wd, cu in ((126, -36, .018, .05), (141, -34, .018, -.05), (156, -36, .018, .05), (171, -33, .018, -.05), (187, -36, .018, .05), (202, -33, .018, -.05), (217, -36, .018, .05), (232, -36, .018, -.05)): s.lock([(a, 52, -.004), (a, 10, -.004), (a + 2, e + 8 * sh, -.003)], wd, tone=.68, skin=.0165, hold=.58, curl=cu)
        # ---- the back: broad locks from the whorl, ending in a zigzag over the nape
        for a, a2, e, wd, b, cu in ((112, 114, -26, .0215, .03, .08), (128, 132, -31, .0215, .03, -.08), (145, 150, -24, .0215, .03, .10), (161, 163, -30, .0215, .02, -.09), (178, 178, -23, .0220, .0, .09), (195, 193, -30, .0215, -.02, .09), (211, 208, -24, .0215, -.03, -.10), (229, 226, -31, .0215, -.03, .08), (247, 246, -26, .0215, -.03, -.08)): d = dirv(a2, e); s.lock([(w(dirv(a, 20)), -.001), (a, 34, .0005), (a2, 2, .0005), (a2, e + 8 * sh, -.001)], wd, full=.60, bend=b, curl=cu, tone=.93, skin=.0200, hold=.62, wave=.28 * cu, dome=.25, soft=.80)
        # ---- over the ears and in front of them
        for g in (1, -1):
            for a0, a, e, wd, b, cu, sk in ((58, 64, -50 if g > 0 else -47, .0190, .05, -.05, .0110), (70, 78, -36, .0195, .05, .06, .0125), (84, 89, -15, .0215, .05, -.08, .0205), (98, 101, -28, .0225, .04, .09, .0225), (112, 116, -34, .0215, .04, -.08, .0205)): s.lock([(w(dirv(g * a0, 30)), -.001), (g * a0, 42, .001), (g * a, 4, .0010), (g * a, e + 14 * sh, 0)], wd, full=.56, bend=g * b, curl=g * cu, tone=.95, skin=sk, wave=g * .55 * cu, dome=.32, soft=.68)
            for x, y, a, wd, b, cu in ((.0610, -.046 if g > 0 else -.040, 50, .0195, .05, .05), (.0640, -.026, 57, .0180, .05, -.04), (.0560, -.022 if g > 0 else -.030, 45, .0150, .05, .08)): d = f(g * x, y); s.lock([(w(dirv(g * a * .9, 34)), -.001), (g * a * .9, 44, .0015), (g * a, 8, .0015), (d, .001)], wd, full=.58, bend=g * b, curl=g * cu, tone=.96, skin=.0105, wave=g * .7 * cu, dome=.34, soft=.66)
        # ---- the fringe: one great lock to between the eyes with smaller points beside it, an open window over each eye, then the long side locks
        for pts, wd, up, wv, ph in (
            (((.026, .100), (.043, .062), (.0530, .006)), .0150, .0016, .030, .0), (((.018, .102), (.036, .064), (.0405, .019)), .0135, .0030, -.035, .1), (((.010, .104), (.028, .068), (.0330, .012)), .0150, .0014, .035, .0),
            (((.002, .106), (.020, .066), (.0245, .004)), .0160, .0040, -.034, .0), (((-.010, .108), (.000, .072), (.0010, .001)), .0165, .0024, .034, .1), (((-.014, .106), (-.010, .074), (-.0120, .021)), .0135, .0012, -.030, .0),
            (((-.022, .106), (-.032, .074), (-.0385, .020)), .0130, .0018, .034, .0), (((-.028, .102), (-.042, .066), (-.0455, .003)), .0155, .0034, -.034, .1), (((-.034, .098), (-.050, .058), (-.0560, -.010)), .0165, .0016, .030, .0),
            (((-.008, .112), (.006, .074), (.0125, -.021)), .0215, .0064, .040, .0)):
            D_ = [F(x, y) for x, y in pts[:-1]] + [f(*pts[-1])]; s.lock([(w(D_[0]), 0), (D_[0], up), (D_[1], up * 1.25), (D_[2], up)], wd, full=.60, root=.42, tone=.97, skin=.0105 + up, wave=wv, ph=ph, dome=.34, soft=.66, hold=.55)
        for pts, wd, up, wv in ((((-.016, .118), (.012, .088), (.0420, .046)), .0135, .0095, .050), (((.022, .116), (.042, .084), (.0600, .034)), .0130, .0078, -.045), (((-.012, .120), (-.036, .086), (-.0540, .038)), .0135, .0082, .050)):
            D_ = [F(x, y) for x, y in pts]; s.lock([(w(D_[0]), .001), (D_[0], up * .8), (D_[1], up), (D_[2], up * .95)], wd, full=.60, root=.35, tone=1., dome=.36, soft=.62, wave=wv) # loose ones sweeping across the fringe
        # ---- laid over the top: long arcs from the whorl, short points that break the round shape
        for a0, e0, a1, e1, wd, b, cu, up in ((24, 58, 34, 22, .0185, .10, .12, .0036), (-20, 58, -34, 24, .0190, -.10, -.12, .0038), (62, 56, 70, 14, .0200, .08, .10, .0034), (-60, 56, -70, 12, .0200, -.08, -.10, .0034), (118, 58, 124, 14, .0205, .06, .12, .0032), (-116, 58, -124, 12, .0205, -.06, -.12, .0032), (158, 50, 160, 10, .0200, .04, .10, .0030), (-160, 50, -164, 6, .0200, -.04, -.10, .0030)): s.lock([(w(dirv(a0, e0), .05), .001), (a0, e0, up), (a1, e1, up * .8)], wd, full=.50, bend=b * .7, curl=cu * 1.2, tone=1., dome=.26, soft=.70, wave=-.4 * cu)
        for a0, a1, e1, wd, cu, kick, lift, ro in ((-62, -82, 52, .0185, .16, .031, .013, -.95), (66, 85, 40, .0205, -.16, .034, .010, .95), (-86, -92, 26, .0215, .14, .034, .008, -.95), (94, 98, 11, .0215, -.14, .032, .006, .95), (-100, -103, -3, .0205, .12, .029, .004, -.95), (106, 107, -14, .0200, -.12, .026, .003, .95), (-109, -110, -24, .0190, .10, .022, .002, -.95),
            (148, 146, 30, .0200, .16, .017, .007, .5), (-146, -142, 22, .0205, -.16, .017, .006, -.5), (40, 58, 26, .0180, -.14, .018, .004, .6), (-44, -60, 20, .0180, .14, .018, .004, -.6)):
            s.lock([(w(dirv(a0, 60), .05), .001), (a0, min(66, e1 + 34), .002), (a1, e1 + 15, .001), (a1, e1, .001)], wd, full=.60, root=.5, curl=cu, tone=1., kick=kick, lift=lift, kf=.58, dome=.60, roll=ro, sharp=.95, soft=.60)
        # ---- the tuft at the whorl: two short curved blades, the second tucked behind the first. x to his right, z behind him
        s.lock((.25, .5, -.85), .0084, raw=[(-.003, .270, .026), (-.002, .290, .020), (.010, .3035, .014), (.034, .3070, .008)], full=.34, root=.80, sharp=.92, dome=.55, tone=1., soft=0.)
        s.lock((.1, .5, .85), .0058, raw=[(-.003, .268, .030), (.003, .281, .030), (.013, .2885, .029), (.025, .2880, .027)], full=.34, root=.80, sharp=.92, dome=.55, tone=.95, soft=0.)
    return s.done(o)
