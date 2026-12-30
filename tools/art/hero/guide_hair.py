"""Aethel's hair from the four-view hair guide: one smooth mass from the crown to the points on his neck, and on it only the locks the guide draws -
the fringe, the side locks, a few soft flicks and the tuft. Everything else (the arcs, the zigzag of shade, the torn highlights) is drawn on by guide_paint.py.
Every edge is read straight off the user's four-view picture, in its pixels, and thrown on to the head from the very camera it was drawn for (target.py).
For the shader: U = (degrees round / 90, degrees up / 90); C = depth, lock id, along the lock, across the lock (.55 is its middle)."""
import numpy as np; from sheet_hair import *; import target as TG
RG = [(20, 7, 150, 30, 12), (12, 5, 84, 18, 9), (8, 3, 52, 11, 6), (5, 3, 34, 7, 5)] # near to far: rows and points of a lock, columns and rows of the mass, points round a flick
class Guide(Sheet):
    def __init__(s, cut): super().__init__(cut); s.W = dirv(-135, 71)
    def vol(s, D): D = np.asarray(D, float); q = np.degrees(np.arccos(np.clip((D * s.W).sum(-1), -1, 1))); return s.c.vol(D) - (.0065 if not getattr(s, 'her', 0) else .0) * np.exp(-(q / 11) ** 2) # it dips where the tuft grows
    def nrm(s, D): D = np.asarray(D, float); z = np.where(D[..., 2] < 0, .150, .118); return un(D / np.stack(np.broadcast_arrays(.128**2, .131**2, z**2), -1))
    def add(s, V, N, C, T, S, g, z, mid=None):
        n0 = s.n; super().add(V, N, C, T, S, g, z, mid); u = s.U[-1]; s.U[-1] = np.c_[u[:, 0] * 60 / 90, u[:, 1] - 4]
    # ---- everything below is read off the user's four-view picture (target.py): panel 0 front, 1 three quarters, 2 his left side, 3 the back
    def cast(s, i, px, py, hh): # where the line of sight through these pixels meets the shape standing hh(direction) off the skull
        px, py = np.broadcast_arrays(np.asarray(px, float), np.asarray(py, float)); sh = px.shape; O = np.array([TG.ray(i, x, y) for x, y in zip(px.ravel(), py.ravel())]); o, d = O[:, 0] / R(.985, 1, 1), O[:, 1] / R(.985, 1, 1); d = un(d); q = o - s.c.C; b = (q * d).sum(1); m2 = (q * q).sum(1) - b * b; r = np.full(len(b), .135)
        for _ in range(30): D = un(q + d * (-b - np.sqrt(np.maximum(r * r - m2, 0)))[:, None]); P = s.c.at(D, hh(D)); r = r * .4 + .6 * np.linalg.norm(P - s.c.C, axis=1)
        return D.reshape(sh + (3,)), P.reshape(sh + (3,))
    def on(s, i, px, py, h=.002): return s.cast(i, px, py, lambda D: s.vol(D) + h)[0]
    def deep(s, i, px, py, sx=None, z=None): # the point under a pixel of one panel at the depth another gives: sx a column of the side view, or z itself
        o, d = TG.ray(i, px, py)
        if z is None: o2, d2 = TG.ray(2, sx, py); z = o2[2] + d2[2] * (-o2[0] / d2[0]) # good enough: the side view is all but flat
        p = o + d * (z - o[2]) / d[2]; return p / R(.985, 1, 1)
    def smooth(s, full=False): # the round surface from crown to collar: a point and a facing for any direction and any height
        Q = 96.; low = -.030
        def line(a):
            g = abs(a); e1 = np.interp(g, [0, 60, Q, 118, 150, 180], [-14, -14, 0, 4, -1, -4]); up = s.env(np.array([dirv(a, e) for e in 90 + (e1 - 90) * np.linspace(0, 1, 60)]), -.0012)
            if g < Q: lo = s.env(np.array([dirv(a, e1 - 14 * x) for x in np.linspace(0, 1, 60)[1:]]), -.0012); return np.r_[up, lo]
            ye = np.interp(g, [Q, 104, 125, 180], [.060, .030, low, low]); an = np.radians(np.interp(g, [Q, 118, 180], [92, 112, 180])); r = .0655 + .0015 * ss(150, 180, g) + .020 * ss(.030, .085, ye); P2 = R(np.sin(an) * r * np.sign(a), ye, .020 - np.cos(an) * r); p1 = up[-1]; L = np.linalg.norm(P2 - p1); t1 = un(up[-1] - up[-3]) * L * .95; t2 = R(np.sin(an) * .10 * np.sign(a), -1, -np.cos(an) * .10) * L * .75; u = np.linspace(0, 1, 60)[1:, None]; return np.r_[up, (2 * u**3 - 3 * u**2 + 1) * p1 + (u**3 - 2 * u**2 + u) * t1 + (3 * u**2 - 2 * u**3) * P2 + (u**3 - u**2) * t2]
        fA = np.linspace(-180, 180, 241); G = np.array([line(a) for a in fA]); H = np.concatenate([G[-9:-1], G, G[1:9]])
        for _ in range(10): H[1:-1] = (H[:-2] + H[1:-1] * 2 + H[2:]) / 4
        H = H[8:-8]; k = ss(40, 62, np.arange(119))[None, :, None]; G = G * (1 - k) + H * k; W = np.concatenate([G[-5:-1], G, G[1:5]]); N = np.cross(np.gradient(W, axis=0), np.gradient(W, axis=1))[4:-4]; N = un(N + 1e-12); N *= np.sign((N * (G - s.c.C)).sum(-1, keepdims=True)); b = ss(52, 74, np.arange(119))[None, :, None]; N = un(s.nrm(un(G - s.c.C)) * (1 - b) + N * b); return fA, G, N
    def hits(s, i, px, py): # degrees round and height where a pixel falls on that surface
        import trimesh; fA, G, _ = s.sf; n, m = G.shape[:2]
        if not hasattr(s, 'tm'): j = (np.arange(n - 1)[:, None] * m + np.arange(m - 1)[None]).ravel(); s.tm = trimesh.Trimesh(G.reshape(-1, 3) * R(.985, 1, 1), np.r_[np.c_[j, j + 1, j + m + 1], np.c_[j, j + m + 1, j + m]], process=False)
        O = np.array([TG.ray(i, x, y) for x, y in zip(np.ravel(px), np.ravel(py))]); k = s.tm.ray.intersects_first(O[:, 0], O[:, 1]); P = np.full((len(k), 3), np.nan); h = k >= 0
        if h.any(): a = s.tm.triangles[k[h]]; nn = s.tm.face_normals[k[h]]; tt = ((a[:, 0] - O[h, 0]) * nn).sum(1) / (O[h, 1] * nn).sum(1); P[h] = O[h, 0] + O[h, 1] * tt[:, None]
        a_ = np.full(len(k), np.nan)
        if h.any(): B = trimesh.triangles.points_to_barycentric(a, P[h]); F_ = s.tm.faces[k[h]] // m; a_[h] = (fA[F_] * B).sum(1)
        P = P / R(.985, 1, 1); return a_, P[:, 1], P
    def mass(s, hem):
        """hem: (degrees round, height) all the way round, where the big smooth shape is cut off. The shape itself is smooth all over; the points are only its edge"""
        n, m = RG[s.lv][2:4]; hx, hy = np.array(hem).T; A = np.unique(np.round(np.r_[np.linspace(-180, 180, n + 1), hx], 2)); A = A[(A >= -180) & (A <= 180)]; A = A[np.r_[True, np.diff(A) > (.5 if s.lv < 2 else 2.5)]]; A[-1] = 180.; fA, G0, N0 = s.sf; up = max(3, int(m * .55)); G, NN = [], []
        for a in A:
            u = (a + 180) / 1.5; i0 = min(int(u), len(fA) - 2); w = u - i0; P, F = G0[i0] * (1 - w) + G0[i0 + 1] * w, N0[i0] * (1 - w) + N0[i0 + 1] * w; k = np.arange(len(P)); y = P[:, 1]; yb = np.interp(a, hx, hy); e = np.interp(-yb, -y[20:], k[20:]); top = np.linspace(0, 1, up + 1) ** .92 * 30.; x = np.r_[top, 30. + (e - 30.) * np.linspace(0, 1, m - up)[1:], e, e]; q = np.stack([np.interp(x, k, P[:, c]) for c in range(3)], -1); f = un(np.stack([np.interp(x, k, F[:, c]) for c in range(3)], -1)); lip = np.interp(abs(a), [0, 40, 60, 100, 112], [.010, .010, .014, .014, .0035]); q[-2] -= f[-2] * lip * .45 - R(0, .0010, 0); q[-1] -= f[-1] * lip - R(0, .0045, 0); G.append(q); NN.append(f) # the last two rows turn in under the edge
        G, N = np.array(G), np.array(NN); w = len(A); m2 = G.shape[1] - 1; i = (np.arange(w - 1)[:, None] * (m2 + 1) + np.arange(m2)[None]).ravel(); T = np.r_[np.c_[i, i + 1, i + m2 + 2], np.c_[i, i + m2 + 2, i + m2 + 1]]; V = G.reshape(-1, 3); C = np.c_[np.ones(len(V)), np.full(len(V), .37), np.full(len(V), .2), np.full(len(V), .55)]; s.add(V, N.reshape(-1, 3), C, T, V.copy(), -1, 0, np.repeat(A, m2 + 1))
    def band(s, i, L, Q, up=(.001, .003), skin=None, hold=.50, dome=.28, soft=.86, tone=1., bury=.012, flip=False, drop=0., lift=0., land=1., plain=False):
        """A lock given by its two drawn edges in panel i, both running to its point. up: how far it stands off the round shape near its root and at its point; skin: its point ends this far off the skin instead; drop: how much of the round shape's thickness it loses at the point; flip: the same on his other side"""
        seg, m = RG[s.lv][:2]; s.id += 1; t = np.linspace(0, 1, seg) ** .96
        def edge(p): p = np.array(p, float); p[:, 1] = s.yy(p[:, 1]); u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; return CubicSpline(u / u[-1], p, bc_type='natural')(t)
        a, b = edge(L), edge(Q); X = np.linspace(-1, 1, m); E = a[:, None] * ((1 - X) / 2)[None, :, None] + b[:, None] * ((1 + X) / 2)[None, :, None]; wd = np.linalg.norm(a - b, axis=1) / 2 * .000955; w = ss(hold, land, t); uu = PchipInterpolator([0, .16, .5, 1], [-bury, up[0], (up[0] + up[1]) / 2, up[1]])(t) + lift * np.clip((t - .55) / .45, 0, 1) ** 2
        def cast(E, ww, uu, dm): f = lambda D: (lambda v: (v * (1 - drop * ww) + uu if skin is None else (v + uu) * (1 - ww) + skin * ww) - dm)(s.vol(D)); return s.cast(i, E[..., 0].ravel(), E[..., 1].ravel(), f)
        D, V = cast(E, np.repeat(w, m), np.repeat(uu, m), (np.minimum(wd * dome, .0030)[:, None] * np.abs(X) ** 2.2).ravel()); D0, P = cast((a + b) / 2, w, uu, 0.)
        if flip: V, P, D0 = V * R(-1, 1, 1), P * R(-1, 1, 1), D0 * R(-1, 1, 1); X = -X
        tan = un(np.gradient(P, axis=0) + 1e-9); face = s.nrm(D0); face = un(face - tan * (face * tan).sum(1, keepdims=True)); side = np.cross(tan, face); sg = np.sign(((V.reshape(seg, m, 3)[seg // 2, -1] - V.reshape(seg, m, 3)[seg // 2, 0]) * side[seg // 2]).sum()) or 1.; free = ss(.40, .80, t); XX = np.linspace(-1, 1, m); ny = s.nrm(un(V - s.c.C)); own = un(face[:, None] + side[:, None] * (sg * XX * np.abs(XX) ** .6 * .75)[None, :, None]).reshape(-1, 3); bb = (soft * (1 - .22 * np.repeat(free, m)))[:, None]; id_ = (s.id * .618) % 1
        N = un(ny * bb + own * (1 - bb)); C = np.stack(np.broadcast_arrays(tone * (1 - .10 * free[:, None] * np.abs(XX) ** 4), id_, t[:, None], .55 + .45 * XX), -1).reshape(-1, 4); bk = P - face * (np.minimum(wd * dome, .0030) * 1.15 + .0004)[:, None]; V = np.r_[V, bk]; N = np.r_[N, -face]; C = np.r_[C, np.c_[np.full(seg, tone * .55), np.full(seg, id_), t, np.full(seg, .55)]]; S = np.r_[np.repeat(P, m, 0), P]; T = []
        for r in range(seg - 1):
            for j in range(m - 1): q = r * m + j; T += [(q, q + 1, q + m + 1), (q, q + m + 1, q + m)]
            u0 = seg * m + r; q, q2 = r * m, r * m + m - 1; T += [(q2, u0, u0 + 1), (q2, u0 + 1, q2 + m), (u0, q, q + m), (u0, q + m, u0 + 1)]
        z = D0[int(seg * .6)]; z = np.degrees(np.arctan2(z[0], -z[2])); s.add(V, N, C, T, S, 0, z, z)
        if plain: s.U[-1] = np.tile([0., -.28], (len(V), 1)) # nothing drawn on it but its own edge
    def gap(s): # how far the real skin stands from the round skull the hair is measured from, ears left out
        import trimesh, hairpatch as H; sk = open(H.S_, 'rb').read(); J, _ = H.read(); nv, ni = J['skull']; f = lambda a, w: np.frombuffer(sk[nv * a:nv * a + nv * w * 4], '<f4').reshape(-1, w).astype(float); V = f(0, 3) - H.at_; C = f(40, 4); F = np.frombuffer(sk[nv * 88:nv * 88 + ni * 4], '<i4').reshape(-1, 3); ear = (np.abs(V[:, 0]) > .0815) & (V[:, 2] > -.026) & (V[:, 2] < .022) & (V[:, 1] > .062) & (V[:, 1] < .166); F = F[(C[F, 0] < 1.5).all(1) & ~ear[F].any(1)]; m = trimesh.Trimesh(V, F, process=False)
        az = np.arange(-180, 181, 3.); el = np.arange(-66, 45, 3.); D = np.array([[dirv(a, e) for a in az] for e in el]); q = D.reshape(-1, 3); o = np.tile(s.c.C, (len(q), 1)); P, r, _ = m.ray.intersects_location(o, q, multiple_hits=True); g = np.full(len(q), np.nan)
        for p, k in zip(P, r): v = np.linalg.norm(p - s.c.C); g[k] = np.nanmax([g[k], v])
        g = g - np.linalg.norm(s.c.at(q, np.zeros(len(q))) - s.c.C, axis=1); g[np.abs(g) > .022] = np.nan; g = g.reshape(len(el), len(az)); g[:, -1] = g[:, 0]; from scipy.ndimage import gaussian_filter, distance_transform_edt; bad = np.isnan(g); i_ = distance_transform_edt(bad, return_distances=False, return_indices=True); g = g[tuple(i_)]; g = gaussian_filter(g, (.8, .8), mode=('nearest', 'wrap')); from scipy.interpolate import RegularGridInterpolator; I = RegularGridInterpolator((el, az), g, bounds_error=False, fill_value=None); return lambda D: I(np.stack([np.degrees(np.arcsin(np.clip(D[..., 1], -1, 1))), np.degrees(np.arctan2(D[..., 0], -D[..., 2]))], -1))
    def close(s, low, top, tone, h=.0011, rise=.0050, rows=5): # short hair lying on the skin, from its drawn edge in the side view up to a line hidden under the longer hair; both sides of the head
        E = np.array(low, float); T0 = np.array(top, float); f = np.linspace(0, 1, rows)[None, :, None]; q = E[:, None] * (1 - f) + T0[:, None] * f; k = np.broadcast_to(ss(.0, .7, f[..., 0]), q.shape[:2]).ravel(); D, V = s.cast(2, q[..., 0].ravel(), q[..., 1].ravel(), lambda D: s.skin(D) * (1 - k * .5) + h + rise * k); n, m = q.shape[:2]; i = (np.arange(n - 1)[:, None] * m + np.arange(m - 1)[None]).ravel(); T = np.r_[np.c_[i, i + 1, i + m + 1], np.c_[i, i + m + 1, i + m]]
        for g in (1, -1): U = V * R(g, 1, 1); s.add(U, s.nrm(un(U - s.c.C)), np.c_[np.full(len(U), tone), np.full(len(U), .37), np.full(len(U), .2), np.full(len(U), .55)], T, U.copy(), -1, 0); s.U[-1] = np.tile([0., -.28], (len(U), 1))
    def flick(s, path, r, flat=.72, tone=1., up=(0, 1, 0), g=0, blend=.55, pull=.84):
        """A soft horn growing out of the mass. path: points in head metres; r: half-width at each of them; flat: how thick it is for its width"""
        seg, _, _, _, m = RG[s.lv]; s.id += 1; k = 1.; p = np.array(path, float); p[0] = s.c.C + (p[0] - s.c.C) * pull; t = np.linspace(0, 1, seg); u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; u /= u[-1]; P = CubicSpline(u, p)(t); w = PchipInterpolator(u, np.array(r, float) * k)(t); w = np.where(t > .5, np.maximum(w, 0), w); tan = un(np.gradient(P, axis=0)); out = un(P - s.c.C); a = un(np.cross(tan, out)); b = np.cross(a, tan)
        th = np.linspace(0, 2 * np.pi, m + 1); V = P[:, None] + a[:, None] * (np.cos(th)[None] * w[:, None])[..., None] + b[:, None] * (np.sin(th)[None] * w[:, None] * flat)[..., None]; own = un(a[:, None] * (np.cos(th) * flat)[None, :, None] + b[:, None] * np.sin(th)[None, :, None]); near = s.nrm(out); q = blend * (1 - .55 * ss(.35, 1, t))[:, None, None]; N = un(own * (1 - q) + near[:, None] * q); i = (np.arange(seg - 1)[:, None] * (m + 1) + np.arange(m)[None]).ravel(); T = np.r_[np.c_[i, i + 1, i + m + 2], np.c_[i, i + m + 2, i + m + 1]]
        V = V.reshape(-1, 3); z = np.degrees(np.arctan2(out[seg // 2][0], -out[seg // 2][2])); s.add(V, N.reshape(-1, 3), np.c_[np.full(len(V), tone), np.full(len(V), (s.id * .618) % 1), np.repeat(t, m + 1), np.full(len(V), .55)], T, np.repeat(P, m + 1, 0), g, z, z)
BIG = dict(ax=.1255, ay=.1243, zf=.147, zb=.110, mn=.010, nape=.0155, f0=.10, f1=-.66)
FRONT = [(150, 214), (172, 214), (188, 226), (199, 219), (206, 210), (211.5, 200), (214, 208), (228, 215), (262, 215), (288, 202), (302, 193), (312, 200), (326, 214), (350, 212)] # the edge of the big shape under the fringe, panel 0
SIDE = [(118, 209), (130, 215), (145, 219), (160, 220.5), (185, 221), (205, 222), (211, 229), (216, 244), (222, 258), (229, 273), (232, 262), (235, 266), (239, 287), (244, 312), (248, 301), (253, 323), (260, 314), (268, 330), (277, 318), (287, 334), (296, 322), (305, 336)] # and on over the ear and down his neck, panel 2
HAIRLINE = [(112, 203), (125, 212.5), (140, 221), (134, 223), (150, 230), (144, 232), (156, 241), (161, 252), (164, 264), (166, 275), (171, 264), (174, 252), (178, 247), (184, 242.5), (192, 241.5), (199, 246), (203, 255), (202, 268), (198, 281), (194, 294), (209, 299), (228, 286), (238, 281), (250, 292)]
TOPS = {178: 190, 184: 193, 192: 198, 199: 203, 203: 207, 202: 212, 198: 217, 194: 221, 209: 230, 228: 240, 238: 247, 250: 256}
def plumes(s, kind, l, Cut):
    """Her long hair: broad moulded locks, each one plate with a rounded back that narrows to a point. They leave from inside the big shape, so no root shows, and hang clear of collar and shoulders."""
    import cuts; from scipy.ndimage import maximum_filter1d, gaussian_filter1d; rg = np.random.default_rng(5 + l); u = rg.uniform; fA, G, NN = s.sf; NC = cuts.NC; J = []
    def shell(a, y): # how far from the neck's middle the big shape stands at this height and direction
        i = int(np.clip(round((a + 180) / 1.5), 0, len(fA) - 1)); P = G[i]; k = 20 + np.argmin(np.abs(P[20:, 1][:, None] - y), 0); return np.hypot(P[k, 0], P[k, 2] - NC)
    def lock(P, face, w, tone, g=0, dome=.34, blend=.62, z=None, cut=.62): # P: the middle line; w: half-width
        seg, m = RG[s.lv][:2]; m = max(3, m); s.id += 1; t = np.linspace(0, 1, len(P)); q = np.linspace(0, 1, seg); P = np.stack([np.interp(q, t, P[:, c]) for c in range(3)], -1); face = un(np.stack([np.interp(q, t, face[:, c]) for c in range(3)], -1)); tan = un(np.gradient(P, axis=0)); face = un(face - tan * (face * tan).sum(1, keepdims=True)); side = np.cross(tan, face)
        W = w * PchipInterpolator([0, .18, cut, .86, 1], [.62, .92, 1., .58, 0.])(q); X = np.linspace(-1, 1, m); th = W * dome; V = P[:, None] + side[:, None] * (W[:, None] * X)[..., None] + face[:, None] * (th[:, None] * (1 - np.abs(X) ** 2.2) - th[:, None] * .5)[..., None]; own = un(face[:, None] + side[:, None] * (X * np.abs(X) ** .5 * .85)[None, :, None]); N = un(own * (1 - blend) + un(P - R(0, 0, NC) * 1. - R(0, 1, 0) * P[:, 1:2] + face * .02)[:, None] * blend); id_ = (s.id * .618) % 1
        C = np.stack(np.broadcast_arrays(tone * (1 - .12 * np.abs(X) ** 4)[None] * (1 - .10 * q[:, None]), id_, q[:, None], .55 + .45 * X), -1).reshape(-1, 4); bk = P - face * (th * .75 + .0006)[:, None]; V = np.r_[V.reshape(-1, 3), bk]; N = np.r_[N.reshape(-1, 3), -face]; C = np.r_[C, np.c_[np.full(seg, tone * .50), np.full(seg, id_), q, np.full(seg, .55)]]; S = np.r_[np.repeat(P, m, 0), P]; T = []
        for r in range(seg - 1):
            for j in range(m - 1): k = r * m + j; T += [(k, k + 1, k + m + 1), (k, k + m + 1, k + m)]
            u0 = seg * m + r; k, k2 = r * m, r * m + m - 1; T += [(k2, u0, u0 + 1), (k2, u0 + 1, k2 + m), (u0, k, k + m), (u0, k + m, u0 + 1)]
        T = np.array(T); fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); T = T[:, [0, 2, 1]] if ((fn * N[T].sum(1)).sum(1) < 0).mean() > .5 else T
        s.add(V, N, C, T, S, g, z, z); s.U[-1] = np.tile([0., -.28], (len(V), 1))
    n = 48; y1 = [-.010, -.165, -.235][l]; k0 = [.45, 1., 1.][l]
    def hang(a, y0, ye, w, tone, off, flip=0., a1=None, dome=.34, inn=0.):
        t = np.linspace(0, 1, n); y = y0 + (ye - y0) * t; a_ = a + ((a if a1 is None else a1) - a) * ss(.10, .75, t); r = np.array([shell(x, np.array([max(v, .095)]))[0] for x, v in zip(a_, y)]); r = r * (1 - .13 * ss(.10, -.08, y)); Q = np.c_[np.sin(np.radians(a_)) * r, y, NC - np.cos(np.radians(a_)) * r]; need = np.maximum(cuts.clear(Q) + .007, 0); r = np.maximum(r, need); r = gaussian_filter1d(np.maximum(maximum_filter1d(r, 7), 0), 3.5, mode='nearest'); sink = -.013 * ss(.20, 0, t); r = r + off + sink + flip * np.clip((t - .72) / .28, 0, 1) ** 2 - inn * np.sin(np.pi * t)
        o = np.c_[np.sin(np.radians(a_)), np.zeros(n), -np.cos(np.radians(a_))]; P = np.c_[o[:, 0] * r, y, NC + o[:, 2] * r]; lock(P, o + R(0, .12, 0) * (1 - t)[:, None], w, tone, z=a if a1 is None else a1, dome=dome)
    def bang(g, e): hang(g * 74, .172, e, .0150, .84, .0010, a1=g * [70, 52, 50][l], dome=.42, flip=[-.012, .003, .004][l], inn=.017); hang(g * 64, .185, e + .034 + .008 * g, .0128, 1., .0046, a1=g * [62, 47, 44][l], dome=.44, flip=[-.012, -.004, -.004][l], inn=.012); hang(g * 60, .190, max(e + .100, .018), .0085, .95, .0060, a1=g * 50, dome=.44, flip=-.010)
    if kind == 'tail':
        root = s.c.at(dirv(180, 46), s.vol(dirv(180, 46))); tie = root + R(0, .004, .016); n = 44; t = np.linspace(0, 1, n); L_ = [.22, .37, .50][l]
        way = np.c_[np.zeros(n), tie[1] + .030 * np.sin(np.pi * np.clip(t * 3.2, 0, 1)) * (t < .32) - L_ * t ** 1.22, tie[2] + .046 * ss(0, .24, t) + .016 * np.sin(t * 5.2) * ss(.2, .5, t)]; way[:, 2] = np.maximum(way[:, 2], (.098 + .012 * ss(.3, .7, t)) * ss(.0, .3, t)); way = np.c_[way[:, 0], gaussian_filter1d(way[:, 1], 1.5, mode='nearest'), gaussian_filter1d(way[:, 2], 2.5, mode='nearest')] # up and over, then straight down behind her
        fat = PchipInterpolator([0, .07, .24, .55, .82, 1], [.013, .028, .047, .050, .038, .018])(t); tw = np.gradient(way, axis=0); tw = un(tw); sd = np.tile(R(1, 0, 0), (n, 1)); ou = un(np.cross(sd, tw)); ou *= np.sign((ou * R(0, .3, 1)).sum(1, keepdims=True))
        for r, (m, sp, w, tone, ln) in enumerate(((6, .50, .0270, .72, .93), (9, .84, .0245, .90, 1.), (8, 1.04, .0190, 1., .82))):
            for i in range(m):
                an = (i + .5 * (r % 2)) / m * 2 * np.pi + .2 * r; f_ = ln * u(.90, 1.04); q = np.clip(t * f_, 0, 1); P = np.stack([np.interp(q, t, way[:, c]) for c in range(3)], -1); sp_ = fat * sp * np.interp(q, t, np.ones(n)); wv = .010 * np.sin(q * 6 + i * 1.7) * q; P = P + sd * (np.sin(an) * sp_ + wv)[:, None] + ou * (np.cos(an) * sp_ * .72)[:, None]; F_ = sd * np.sin(an) + ou * (np.cos(an) + .12); lock(P, un(F_), w, tone, g=1, z=180., dome=.40, cut=.66)
        for k_, (h_, w_) in enumerate(((.0, .0150), (.0075, .0155))): c_ = root + un(tie - root) * (.010 + h_); o1, o2 = R(1, 0, 0), un(np.cross(un(tie - root), R(1, 0, 0))); th = np.linspace(0, 2 * np.pi, 9); s.flick([c_ + o1 * np.cos(x) * w_ + o2 * np.sin(x) * w_ for x in th], (.0046,) * 9, flat=1., tone=.42, pull=1., g=1) # the band, twice round
        for g in (1, -1): # long bangs: down past the jaw in front of the ears, and a lighter one inside
            e = [.020, -.055, -.115][l]; bang(g, e)
        return
    arc = lambda a: .070 * k0 * (abs(180 - abs(a)) / 84) ** 2 # shorter towards the front
    for (m, y0, up, w, tone, off) in ((9, .115, 0., .0290, .78, -.006), (8, .150, .045 * k0, .0275, .90, .0), (7, .185, .095 * k0, .0255, 1., .0055)):
        for a in np.linspace(98 + 6 * (m % 2), 262 - 6 * (m % 2), m): a = a - 360 if a > 180 else a; hang(a + u(-2, 2), y0, y1 + up + arc(a) + u(-.014, .014), w * u(.94, 1.08), tone, off, a1=np.sign(a) * max(abs(a), (0, 134, 138)[l]) if l else None, flip=(.018 if l else -.020) * u(.4, 1.2))
    for g in (1, -1): bang(g, [.030, -.085, -.130][l]) # in front of the shoulders, either side of her face
def whole(o, l, Cut, kind=None):
    l_ = l; l = 1 if kind else l; c = Cut(41, BIG if not kind else dict(BIG, ax=.1215 if kind == 'tail' else .1235, ay=.1210 if kind == 'tail' else .1225, zf=.1445, zb=.1015 if kind == 'tail' else .108)); s = Guide(c); s.her = bool(kind); s.RES = RG; keep = o['C'][:, 3] < .01; T_ = o['T'][keep[o['T'][:, 0]]]; low = (o['V'][:, 1] < .124) & (np.abs(np.degrees(np.arctan2(o['V'][:, 0], -(o['V'][:, 2] - .006)))) > 55); T_ = T_[~low[T_].any(1)]; u_ = np.unique(T_); r_ = np.zeros(len(keep), int); r_[u_] = np.arange(len(u_)); o = {q: (v[u_] if q != 'T' else r_[T_]) for q, v in o.items()}; o['U'] = o['U'] * 0
    f = [.78, 1., 1.20][l]; s.yy = lambda y, f=f: np.where(np.asarray(y) > 190, 190 + (np.asarray(y) - 190) * f, y); s.sf = s.smooth(); s.skin = s.gap()
    P0 = np.array(FRONT, float); a0, y0, _ = s.hits(0, P0[:, 0], s.yy(P0[:, 1])); P2 = np.array(SIDE, float); a2, y2, _ = s.hits(2, P2[:, 0], s.yy(P2[:, 1])); k = np.isfinite(a2); a2, y2 = np.abs(a2[k]), y2[k]; a2 = np.maximum.accumulate(a2 + np.arange(len(a2)) * 1e-3); side = list(zip(a2, y2)); back = [(172, y2[-2]), (180, y2[-1])]; hem = [(-a, y) for a, y in (side + back)[::-1]] + sorted((a, y) for a, y in zip(a0, y0) if np.isfinite(a)) + side + back
    if kind == 'long': hem = [(a, y if abs(a) < 92 else max(y, .070)) for a, y in hem]
    if kind == 'tail': hem = [(a, y if abs(a) < 84 else float(np.interp(abs(a), [84, 96, 112, 140, 180], [y if abs(a) < 90 else .118, .112, .082, .060, .052]))) for a, y in hem] # drawn up off the neck
    lip = .0100
    for s.lv in range(len(RG)):
        s.id = 0; s.mass(hem); b = s.band
        # ---- the short dark hair round the ears, and the shadow of stubble at the back of the neck
        g = 1 + (f - 1) * .5; hl = ([(112, 203), (125, 212.5), (140, 221), (150, 229), (158, 239), (165, 247), (171, 247), (178, 245), (184, 242), (192, 241), (199, 245), (203, 254), (203, 262), (209, 272), (218, 278), (228, 281), (238, 280), (250, 286)] if kind else HAIRLINE) if s.lv < 2 or kind else HAIRLINE[:2] + HAIRLINE[6:]; s.close([(x, s.yy(y, g)) for x, y in hl], [(TOPS.get(x, max(x + 16, 128)), 206) for x, y in hl], .45, rows=6 if s.lv < 2 else 4)
        if s.lv < 2: s.close([(x, s.yy(y, g)) for x, y in ((222, 291), (227, 296), (229, 294.5), (233, 301), (235, 299.5), (239, 306), (247, 309))], [(x, s.yy(y, g)) for x, y in ((228, 285), (231, 283), (233, 282), (236, 280.5), (238, 280), (242, 282), (247, 285))], .20, h=.0007, rise=0., rows=2)
        # ---- the side locks, the same on both sides: one with a second point behind it, then the strands beside his right eye
        for flip in (True, False): b(1, [(282, 196), (284, 225), (284, 255), (282, 280), (284, 301)], [(300, 176), (304, 212), (302, 243), (293, 277), (284, 301)], (.0002, .0006), skin=.0128, hold=.06, land=.46, flip=flip); b(1, [(234, 176), (246, 208), (257, 240), (262, 278), (265, 314)], [(301, 172), (306, 212), (302, 246), (286, 280), (265, 314)], (.0014, .0030), skin=.0146, hold=.08, land=.50, flip=flip)
        if kind: # hers: parted a little to one side and swept out over the brows, light in the middle
            M = lambda p: [(546 - x, y) for x, y in p]
            for m_, L, Q, up_ in ((0, [(230, 138), (203, 186), (187, 236), (184, 284)], [(272, 122), (250, 178), (216, 234), (184, 284)], (.0014, .0040)), (0, [(248, 140), (230, 186), (217, 222), (205, 250)], [(284, 124), (264, 184), (238, 226), (205, 250)], (.0010, .0026)), (0, [(262, 150), (252, 196), (244, 232), (240, 262)], [(286, 140), (277, 196), (260, 236), (240, 262)], (.0008, .0020)),
                                  (1, [(238, 134), (206, 184), (189, 232), (185, 280)], [(266, 120), (248, 178), (217, 232), (185, 280)], (.0014, .0040)), (1, [(246, 146), (232, 188), (221, 220), (211, 246)], [(272, 134), (260, 184), (241, 224), (211, 246)], (.0010, .0026))): b(0, M(L) if m_ else L, M(Q) if m_ else Q, up_, skin=lip + up_[0], bury=.008)
            b(0, [(268, 150), (264, 200), (265, 232), (271, 256)], [(286, 146), (284, 200), (279, 234), (271, 256)], (.0008, .0016), skin=lip); b(0, [(282, 150), (284, 198), (286, 228), (293, 250)], [(300, 146), (302, 196), (299, 228), (293, 250)], (.0006, .0014), skin=lip)
        else:
            b(0, [(211, 180), (211, 210), (212, 238), (213, 260)], [(230, 180), (229, 210), (223, 243), (213, 260)], (.0010, .0014), skin=lip - .001); b(0, [(232, 178), (232, 212), (235, 241), (238, 264)], [(252, 178), (250, 212), (244, 246), (238, 264)], (.0010, .0018), skin=lip - .001); b(0, [(219, 184), (220, 215), (224, 242)], [(234, 180), (233, 218), (224, 242)], (.0012, .0026), skin=lip + .0006)
            # ---- his left: the strand beside the parting, a short one behind it
            b(0, [(318, 184), (326, 228), (331, 240), (338, 254)], [(344, 184), (346, 222), (344, 240), (338, 254)], (.0006, .0008), skin=lip - .0015); b(0, [(299, 172), (304, 198), (312, 224), (326, 259)], [(326, 176), (327, 205), (328, 232), (326, 259)], (.0010, .0022), skin=lip)
            # ---- the middle: the great lock down between his eyes, its second point, and the loose one lying across it
            b(0, [(275, 180), (277, 225), (275, 255), (273, 279)], [(303, 172), (301, 208), (289, 247), (273, 279)], (.0010, .0022), skin=lip); b(0, [(244, 172), (244, 212), (244.5, 252), (245, 290)], [(294, 172), (293, 214), (277, 254), (245, 290)], (.0014, .0034), skin=lip + .0014)
            b(0, [(300, 138), (293, 166), (268, 199), (238, 226)], [(304, 138), (304, 184), (276, 216), (238, 226)], (.0030, .0070), bury=.006, dome=.34); b(0, [(249, 116), (225, 141), (207, 162), (188, 173)], [(258, 136), (240, 155), (217, 168), (188, 173)], (.0012, .0040), bury=.004, lift=.010, dome=.34); b(0, [(197, 150), (178, 178), (163, 212), (152, 231)], [(203, 158), (190, 190), (174, 219), (152, 231)], (.0010, .0030), bury=.004)
        # ---- over the ears: points of the big shape
        for flip in (False, True) if kind != 'tail' else (): b(2, [(136, 184), (149, 205), (162, 226), (170, 246)], [(178, 184), (180, 206), (178, 227), (170, 246)], (.0014, .0018), flip=flip, drop=.32, hold=.64, plain=True); b(2, [(183, 190), (197, 215), (209, 239)], [(213, 190), (216, 216), (209, 239)], (.0014, .0018), flip=flip, drop=.26, hold=.64, plain=True)
        # ---- soft horns: two high, two half way down and two by the ears, one low at the back; then the tuft
        d = s.deep; Y = lambda y: float(s.yy(y))
        if not kind: s.flick([d(0, 343, 121, 188), d(0, 361, 133, 200), d(0, 383, 146, 221), d(0, 403, 149, 246), d(0, 420, 143, 269)], (.0130, .0135, .0094, .0046, 0), pull=.94); s.flick([d(0, 383, 168, 206), d(0, 391, 188, 212), d(0, 400, Y(204), 220), d(0, 411, Y(215.5), 231), d(0, 425, Y(219), 245)], (.0110, .0118, .0078, .0038, 0), flat=.75, pull=.94)
        if kind: plumes(s, kind, l_, Cut)
        if not kind: s.flick([d(0, 382, 194, 219), d(0, 390, Y(222), 222), d(0, 392, Y(246), 226), d(0, 393, Y(269), 229)], (.0150, .0125, .0076, 0), flat=.8)
        if not kind: s.flick([d(0, 197, 121, z=.004), d(0, 178, 131, z=.002), d(0, 157, 141, z=-.003), d(0, 138, 141.5, z=-.0075), d(0, 120, 135, z=-.0116)], (.0130, .0135, .0092, .0046, 0), pull=.94)
        if not kind: s.flick([d(0, 150, 186, z=-.026), d(0, 140, Y(209), z=-.030), d(0, 133, Y(229), z=-.033), d(0, 125, Y(246), z=-.0346)], (.0140, .0105, .0062, 0), flat=.8); s.flick([d(0, 156, 200, z=.034), d(0, 149, Y(230), z=.038), d(0, 146, Y(253), z=.041), d(0, 137, Y(274), z=.0428)], (.0150, .0120, .0076, 0), flat=.8)
        z3 = lambda sx, y: (lambda o_, d_: o_[2] - d_[2] * o_[0] / d_[0])(*TG.ray(2, sx, y))
        if not kind: s.flick([d(3, 206, 176, z=z3(306, 178)), d(3, 210, 191, z=z3(317, 191)), d(3, 215, Y(202), z=z3(326, 201)), d(3, 221, Y(212), z=z3(336, 208))], (.0110, .0085, .0044, 0), flat=.45)
        if not kind: s.flick(((-.029, .244, .036), (-.0345, .268, .034), (-.0240, .2865, .021), (.0130, .2955, -.004)), (.0090, .0088, .0070, 0), flat=.62, blend=.25); s.flick(((-.031, .246, .040), (-.0440, .2635, .048), (-.0610, .2670, .060), (-.0850, .2560, .080)), (.0080, .0080, .0062, 0), flat=.62, blend=.25)
    return s.done(o)
