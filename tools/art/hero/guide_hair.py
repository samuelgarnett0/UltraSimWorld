"""Aethel's hair from the four-view hair guide: one smooth mass from the crown to the points on his neck, and on it only the locks the guide draws -
the fringe, the side locks, a few soft flicks and the tuft. Everything else (the arcs, the zigzag of shade, the torn highlights) is drawn on by guide_paint.py.
Points are read straight off the guide: f(px, py) front view, b(px, py) back view, d(px, py) side view, in pixels of /home/user/art/out/guide4.jpg shown 1833 wide.
For the shader: U = (degrees round / 90, degrees up / 90); C = depth, lock id, along the lock, across the lock (.55 is its middle)."""
import numpy as np; from sheet_hair import *
RG = [(20, 7, 150, 30, 12), (12, 5, 84, 18, 9), (8, 3, 52, 11, 6), (5, 3, 34, 7, 5)] # near to far: rows and points of a lock, columns and rows of the mass, points round a flick
M = .000352; EYE = .1055 # metres to a pixel of the guide, and how high his eyes are
xs = lambda p: (lambda q: np.sign(q) * np.interp(abs(q), [0, 143, 255, 330, 420], [0, .0465, .0830, .1120, .146]))(455 - p) # the guide's face is wider than his: features line up in the middle, outlines at the outside
class Guide(Sheet):
    def __init__(s, cut): super().__init__(cut); s.W = dirv(-135, 71)
    def vol(s, D): D = np.asarray(D, float); q = np.degrees(np.arccos(np.clip((D * s.W).sum(-1), -1, 1))); return s.c.vol(D) - .0065 * np.exp(-(q / 11) ** 2) # it dips where the tuft grows
    def nrm(s, D): D = np.asarray(D, float); z = np.where(D[..., 2] < 0, .150, .118); return un(D / np.stack(np.broadcast_arrays(.128**2, .131**2, z**2), -1))
    def add(s, V, N, C, T, S, g, z, mid=None):
        n0 = s.n; super().add(V, N, C, T, S, g, z, mid); u = s.U[-1]; s.U[-1] = np.c_[u[:, 0] * 60 / 90, u[:, 1] - 4]
    def on(s, ax, u, y, sg, off=None): # the direction in which the round shape shows at this place of a flat view: ax 2 from front or back, 0 from the side
        C = s.c.C; du, dy = u - (C[0] if ax == 2 else C[2]), y - C[1]; q = np.array([.5, .5, .5]); r = .135
        for _ in range(24):
            h = sg * np.sqrt(max(r * r - du * du - dy * dy, 1e-5)); q = un(np.array([du, dy, h]) if ax == 2 else np.array([h, dy, du])); r = r * .5 + .5 * np.linalg.norm((s.env(q) if off is None else s.c.at(q, np.float64(off))) - C)
        return q
    def f(s, px, py): return s.on(2, (455 - px) * M, EYE + (575 - py) * M, -1)
    def b(s, px, py): return s.on(2, (px - 1370) * M, EYE + (1590 - py) * M, 1)
    def d(s, px, py, off=None): return s.on(0, np.interp(px, [15, 85, 110, 510, 605, 840, 900], [-.168, -.145, -.137, -.020, .006, .116, .137]), EYE + (1590 - py) * M, -1, off) # his ear sits further forward than the guide's
    def mass(s, hem, neck):
        """hem: (degrees round, degrees up) where it stops at the front and over the ears. neck: (degrees round, height) of every point and gap along the bottom at the back.
        The surface itself is smooth all over; the points are only where it is cut off, so nothing ripples above them"""
        n, m = RG[s.lv][2:4]; Q = 84.; hx, hy = np.array(hem).T; nx, ny = np.array(neck).T; A = np.unique(np.round(np.r_[np.linspace(-180, 180, n + 1), Q, -Q, Q + .6, -Q - .6, nx, -nx, hx, -hx], 2)); A = A[(A >= -180) & (A <= 180)]; keep = np.r_[True, np.diff(A) > .5]; A = A[keep]; A[-1] = 180.; low = min(ny) - .004
        def line(a): # the full length of the hair at this place round the head, far finer than the mesh
            g = abs(a); e1 = np.interp(g, [84, 118, 150, 180], [5, 4, -1, -4]); up = s.env(np.array([dirv(a, e) for e in 90 + (e1 - 90) * np.linspace(0, 1, 60)]), -.0012); ye = np.interp(g, [84, 92, 104, 125, 180], [.112, .078, min(.040, low + .045), low + .012, low]); an = np.radians(np.interp(g, [Q, 118, 180], [76, 108, 180])); r = .0655 + .0015 * ss(150, 180, g) + .022 * ss(.050, .105, ye); P2 = R(np.sin(an) * r * np.sign(a), ye, .020 - np.cos(an) * r)
            p1 = up[-1]; L = np.linalg.norm(P2 - p1); t1 = un(up[-1] - up[-3]) * L * .95; t2 = R(np.sin(an) * .10 * np.sign(a), -1, -np.cos(an) * .10) * L * .75; u = np.linspace(0, 1, 60)[1:, None]; return np.r_[up, (2 * u**3 - 3 * u**2 + 1) * p1 + (u**3 - 2 * u**2 + u) * t1 + (3 * u**2 - 2 * u**3) * P2 + (u**3 - u**2) * t2]
        fA = np.linspace(-180, 180, 181); fine = np.array([line(a if abs(a) > Q else np.sign(a + 1e-9) * Q) for a in fA]); H = np.concatenate([fine[-5:-1], fine, fine[1:5]])
        for _ in range(3): H[1:-1] = (H[:-2] + H[1:-1] * 2 + H[2:]) / 4
        FN = np.cross(np.gradient(H, axis=0), np.gradient(H, axis=1))[4:-4]; FN = un(FN + 1e-12); FN *= np.sign((FN * (fine - s.c.C)).sum(-1, keepdims=True)); G, NN = [], []
        for a in A:
            g = abs(a)
            if g <= Q:
                el = np.interp(g, hx, hy); f = np.linspace(0, 1, m + 1); D = np.array([dirv(a, 90 + (el - 90) * x ** .94) for x in f]); G.append(s.env(D, -.0012 - .014 * ss(.86, 1, f))); NN.append(s.nrm(D))
            else:
                P = line(a); y = P[:, 1]; yb = np.interp(g, nx, ny); k = np.arange(len(P)); e = np.interp(-yb, -y[30:], k[30:]); x = e * np.linspace(0, 1, m + 1) ** .97; q = np.stack([np.interp(x, k, P[:, c]) for c in range(3)], -1); G.append(q); u = (a + 180) / 2; i0 = min(int(u), 179); w = u - i0; fn = FN[i0] * (1 - w) + FN[i0 + 1] * w; n1 = un(np.stack([np.interp(x, k, fn[:, c]) for c in range(3)], -1)); b = ss(56, 72, x)[:, None]; NN.append(un(s.nrm(un(q - s.c.C)) * (1 - b) + n1 * b))
        G, N = np.array(G), np.array(NN); w = len(A); i = (np.arange(w - 1)[:, None] * (m + 1) + np.arange(m)[None]).ravel(); T = np.r_[np.c_[i, i + 1, i + m + 2], np.c_[i, i + m + 2, i + m + 1]]; V = G.reshape(-1, 3); C = np.c_[np.ones(len(V)), np.full(len(V), .37), np.full(len(V), .2), np.full(len(V), .55)]; s.add(V, N.reshape(-1, 3), C, T, V.copy(), -1, 0, np.repeat(A, m + 1))
    def flick(s, path, r, flat=.72, tone=1., up=(0, 1, 0), g=0, blend=.55):
        """A soft horn growing out of the mass. path: points in head metres; r: half-width at each of them; flat: how thick it is for its width"""
        seg, _, _, _, m = RG[s.lv]; s.id += 1; k = 1.; p = np.array(path, float); p[0] = s.c.C + (p[0] - s.c.C) * .84; t = np.linspace(0, 1, seg); u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; u /= u[-1]; P = CubicSpline(u, p)(t); w = PchipInterpolator(u, np.array(r, float) * k)(t); w = np.where(t > .5, np.maximum(w, 0), w); tan = un(np.gradient(P, axis=0)); out = un(P - s.c.C); a = un(np.cross(tan, out)); b = np.cross(a, tan)
        th = np.linspace(0, 2 * np.pi, m + 1); V = P[:, None] + a[:, None] * (np.cos(th)[None] * w[:, None])[..., None] + b[:, None] * (np.sin(th)[None] * w[:, None] * flat)[..., None]; own = un(a[:, None] * (np.cos(th) * flat)[None, :, None] + b[:, None] * np.sin(th)[None, :, None]); near = s.nrm(out); q = blend * (1 - .55 * ss(.35, 1, t))[:, None, None]; N = un(own * (1 - q) + near[:, None] * q); i = (np.arange(seg - 1)[:, None] * (m + 1) + np.arange(m)[None]).ravel(); T = np.r_[np.c_[i, i + 1, i + m + 2], np.c_[i, i + m + 2, i + m + 1]]
        V = V.reshape(-1, 3); z = np.degrees(np.arctan2(out[seg // 2][0], -out[seg // 2][2])); s.add(V, N.reshape(-1, 3), np.c_[np.full(len(V), tone), np.full(len(V), (s.id * .618) % 1), np.repeat(t, m + 1), np.full(len(V), .55)], T, np.repeat(P, m + 1, 0), g, z, z)
def whole(o, l, Cut):
    c = Cut(41, dict(ax=.1255, ay=.1243, zf=.147, zb=.110, mn=.010, nape=.0155, f0=.10, f1=-.66)); s = Guide(c); s.RES = RG; keep = o['C'][:, 3] < .01; T_ = o['T'][keep[o['T'][:, 0]]]; low = (o['V'][:, 1] < .124) & (np.abs(np.degrees(np.arctan2(o['V'][:, 0], -(o['V'][:, 2] - .006)))) > 55); T_ = T_[~low[T_].any(1)]; u_ = np.unique(T_); r_ = np.zeros(len(keep), int); r_[u_] = np.arange(len(u_)); o = {q: (v[u_] if q != 'T' else r_[T_]) for q, v in o.items()}; o['U'] = o['U'] * 0; F = c.face; sh = [1, 0, -1][l]
    dy = [.016, 0, -.014][l]; lo = lambda px, py, k=0., h=None: s.on(2, xs(px), EYE + (575 - py) * M + dy * k, -1, h); W = s.W
    import sheet_hair as SH; was = list(SH.RES); SH.RES[:] = [(a, b, 0, 0, 0, 0) for a, b, *_ in RG]
    ny = [.020, 0, -.030][l]
    for s.lv in range(len(RG)):
        s.id = 0
        s.mass([(0, 12), (7, 15), (14, 11), (22, 14), (30, 10), (38, 10), (46, 5), (54, 3), (62, -3), (68, -6), (76, -8), (84, -8)], [(84, .122), (88, .100), (92, .086 + ny * .2), (96, .076 + ny * .4), (100, .062 + ny * .7), (104, .050 + ny), (109, .058 + ny), (114, .030 + ny), (120, .042 + ny), (127, .018 + ny), (133, .033 + ny), (141, .006 + ny), (148, .024 + ny), (156, .000 + ny), (163, .016 + ny), (171, -.004 + ny), (175, .010 + ny), (180, -.014 + ny)])
        def lk(pts, wd, up, first=None, **k): D_ = [lo(*p) for p in pts[:-1]] + [lo(*pts[-1], 1, k.get('skin', .0095 + up))]; k = {**dict(full=.55, root=.30, sharp=.92, tone=1., dome=.30, soft=.86, skin=.0095 + up, hold=.50), **k}; s.lock([(un(slerp(W, D_[0], .74)), -.016), (D_[0], up * .5)] + [(q, up) for q in D_[1:]], wd, **k)
        # ---- fringe, his right to his left: strands beside each window first, the great middle lock last and on top
        for (a, b, c_), wd, cu in ((((505, 310), (494, 430), (474, 536)), .0100, .03), (((400, 305), (380, 420), (394, 512)), .0095, .03), (((330, 310), (296, 420), (290, 492)), .0095, .02), (((625, 305), (648, 420), (644, 500)), .0100, -.03), (((262, 310), (214, 430), (214, 580)), .0120, .02), (((708, 310), (744, 430), (726, 580)), .0120, -.02)): lk([a, b, c_], wd, .0014, curl=cu) # behind: short, fills in between the points
        for (a, b, c_), wd, up, cu in ( # in front, as on the guide: strands beside each eye, then the side locks in three feathered points, then the great swept lock to between the eyes
            (((345, 300), (318, 415), (304, 512)), .0088, .0028, .02), (((322, 296), (284, 425), (268, 542)), .0105, .0036, .03), (((586, 300), (606, 415), (620, 520)), .0100, .0036, -.02), (((606, 300), (646, 425), (662, 540)), .0105, .0028, .02),
            (((262, 285), (182, 430), (208, 652)), .0140, .0030, -.03), (((330, 262), (222, 410), (228, 606)), .0125, .0052, .03), (((300, 268), (200, 415), (244, 684)), .0150, .0042, -.03), (((652, 285), (732, 430), (690, 650)), .0140, .0030, .03), (((590, 262), (690, 410), (674, 606)), .0125, .0052, -.03), (((622, 268), (712, 415), (655, 686)), .0150, .0042, .03),
            (((398, 300), (366, 420), (373, 540)), .0100, .0040, -.02), (((522, 300), (504, 430), (450, 572)), .0125, .0044, .03), (((505, 255), (458, 410), (402, 598)), .0205, .0066, .03)): lk([a, b, c_], wd, up, curl=cu, full=.56, root=.34, sharp=.90, dome=.26)
        for (a, b, c_), wd, up in ((((372, 330), (344, 430), (352, 528)), .0050, .0034), (((548, 330), (530, 440), (490, 552)), .0055, .0036), (((470, 330), (428, 440), (426, 566)), .0050, .0072), (((632, 330), (672, 440), (684, 560)), .0052, .0036), (((296, 330), (250, 440), (252, 570)), .0052, .0040), (((240, 330), (168, 440), (184, 622)), .0055, .0040), (((676, 330), (752, 440), (712, 622)), .0055, .0040)): lk([a, b, c_], wd, up, full=.40, sharp=.8, dome=.30) # single strands between them
        # ---- the side locks: a wide one falling in front of the ear to the jaw, a smaller one behind it
        for g in (1, -1):
            for P, wd, up, k in ((((505, 1290), (512, 1470), (488, 1652)), .0135, .0016, dict(curl=.03)), (((372, 1290), (384, 1450), (362, 1642)), .0150, .0024, dict(curl=-.03)), (((330, 1300), (338, 1440), (322, 1566)), .0110, .0016, {}), (((442, 1250), (455, 1430), (440, 1590), (400, 1704)), .0225, .0042, dict(full=.62, root=.40, curl=-.02, dome=.24))):
                D_ = [s.d(*p) for p in P[:-1]] + [s.d(P[-1][0], P[-1][1] - dy / M * (1 if l else .8), .0110)]; D_ = [q * R(-g, 1, 1) for q in D_]; s.lock([(un(slerp(W, D_[0], .74)), -.016), (D_[0], up * .5)] + [(q, up) for q in D_[1:]], wd, **{**dict(full=.56, root=.30, sharp=.92, tone=1., dome=.28, soft=.88, skin=.0110, hold=.52), **k, 'curl': k.get('curl', 0) * g})
        # ---- over the ear, and behind it
        for g in (1, -1):
            for a0, a, e, wd, up, cu, sk in ((76, 82, -10, .0165, .0014, -.03, .0235),): s.lock([(un(slerp(W, dirv(g * a0, 30), .7)), -.016), (g * a0, 34, up * .5), (g * a, 8, up), (g * a, e + 8 * sh, up)], wd, full=.55, root=.35, bend=g * .03, curl=g * cu, tone=1., skin=sk, hold=.62, dome=.26, soft=.88)
        # ---- flicks: high on each side, half way down each side, by the ears, and low at the back
        q = [.80, 1, 1.15][l]; t_ = lambda *p: [tuple(v) for v in (np.array(p[:-1] + (np.array(p[-2]) + (np.array(p[-1]) - np.array(p[-2])) * q,)))]
        s.flick(t_((.036, .254, .010), (.076, .2440, .002), (.106, .2285, -.008), (.1245, .2255, -.020), (.1420, .2285, -.036)), (.014, .0175, .0120, .0062, 0)); s.flick(t_((.092, .224, -.016), (.1075, .198, -.022), (.1160, .171, -.028), (.1270, .148, -.035), (.1380, .1235, -.044)), (.012, .0165, .0150, .0085, 0), flat=.5); s.flick(t_((.110, .188, .004), (.1190, .160, .010), (.1205, .135, .015), (.1210, .114, .018), (.1300, .0915, .022)), (.012, .0155, .0140, .0082, 0), flat=.5)
        s.flick(t_((-.062, .232, .034), (-.092, .2170, .042), (-.1150, .2030, .054), (-.1420, .2035, .078)), (.018, .0165, .0090, 0)); s.flick(t_((-.098, .216, .002), (-.1130, .189, .008), (-.1200, .167, .014), (-.1290, .1485, .018), (-.1485, .1370, .024)), (.012, .0165, .0150, .0088, 0), flat=.5); s.flick(t_((-.110, .188, .008), (-.1190, .160, .013), (-.1195, .135, .018), (-.1165, .112, .022), (-.1200, .0890, .026)), (.012, .0155, .0140, .0082, 0), flat=.5)
        s.flick(t_((.034, .222, .082), (.035, .194, .1000), (.032, .1740, .1085), (.027, .1550, .1215)), (.015, .0140, .0085, 0), flat=.45); s.flick(t_((-.032, .198, .094), (-.029, .164, .1050), (-.022, .1430, .1065), (-.013, .1245, .1140)), (.015, .0135, .0080, 0), flat=.45)
        # ---- loose ones over the fringe: from the parting across the middle lock, and one that lifts off the front
        D3 = [s.f(545, 232), s.f(530, 318), s.f(470, 388), s.f(392, 436)]; s.lock([(un(slerp(W, D3[0], .7)), -.014), (D3[0], .0020), (D3[1], .0075), (D3[2], .0108), (D3[3], .0112)], .0080, full=.55, root=.25, sharp=.9, tone=1., dome=.34, soft=.84)
        s.flick(t_((.012, .249, -.050), (.028, .2370, -.086), (.043, .2200, -.1150), (.053, .2110, -.133), (.061, .2095, -.155)), (.012, .0150, .0110, .0060, 0), flat=.6)
        # ---- the tuft: the long blade curls forward to his right, the short one falls away behind to his left
        s.flick(((-.029, .244, .036), (-.0345, .268, .034), (-.0240, .2865, .021), (.0130, .2955, -.004)), (.0090, .0088, .0070, 0), flat=.62, blend=.25); s.flick(((-.031, .246, .040), (-.0440, .2635, .048), (-.0610, .2670, .060), (-.0850, .2560, .080)), (.0080, .0080, .0062, 0), flat=.62, blend=.25)
    SH.RES[:] = was; return s.done(o)
