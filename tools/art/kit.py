"""Town kit: windows, doors, shopfronts, roof bits, street furniture and trees, modelled once and placed by the thousand.
Local space: metres, Y up, the street side is -Z. python kit.py -> assets/town/kit.bin
AFTERWARDS run: python thinner.py kit  (puts back the lighter far-away versions; without it the phone draws four times as much)
Vertex colour alpha 0 = takes the colour given to that copy. UV2.x kind: 0 matte 3 gloss 4 lamp 5 neon 6 room behind glass 7 leaves 8 wood 9 stone 10 painted foliage"""
import sys, json, zlib, struct, numpy as np
import bpy; from mathutils import Vector; from mathutils.bvhtree import BVHTree
rng = np.random.default_rng(5)
lin = lambda h: np.array([((int(h[i:i + 2], 16) / 255 + .055) / 1.055) ** 2.4 if int(h[i:i + 2], 16) > 10 else int(h[i:i + 2], 16) / 255 / 12.92 for i in (0, 2, 4)])
T = '*' # tint slot
WHITE, CREAM, INK, STONE, IRON, WOODC, GLASS = 'f3efe4', 'e9e1cd', '1b1c28', 'c9c0ae', '252a3a', '8a5a3a', '20304a'
class M:
    def __init__(s): s.V, s.N, s.C, s.U, s.K, s.F = [], [], [], [], [], []; s.n = 0; s.kind = 0; s.x = np.eye(4)
    def col(s, c, k=1.0): return np.r_[np.ones(3) * k, 0.] if c[0] == '*' else np.r_[lin(c) * k, 1.]
    def add(s, V, F, c, N=None, U=None, k=1.0):
        V = np.asarray(V, float); F = np.asarray(F, int).reshape(-1, 3)
        if N is None: # split by face for crisp edges
            V = V[F].reshape(-1, 3); U = np.asarray(U)[F].reshape(-1, 2) if U is not None else None; F = np.arange(len(V)).reshape(-1, 3); n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12); N = np.repeat(n, 3, 0)
        V = V @ s.x[:3, :3].T + s.x[:3, 3]; N = N @ s.x[:3, :3].T; N = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
        if np.linalg.det(s.x[:3, :3]) < 0: F = F[:, ::-1]
        s.V.append(V); s.N.append(N); s.C.append(np.tile(s.col(c, k), (len(V), 1))); s.U.append(np.zeros((len(V), 2)) if U is None else np.asarray(U, float)); s.K.append(np.full(len(V), float(s.kind))); s.F.append(F + s.n); s.n += len(V)
    def at(s, x=0, y=0, z=0, ry=0, sc=1.0, rx=0, rz=0):
        a, b, c = np.radians([rx, ry, rz]); X = np.array([[1, 0, 0], [0, np.cos(a), -np.sin(a)], [0, np.sin(a), np.cos(a)]]); Y = np.array([[np.cos(b), 0, np.sin(b)], [0, 1, 0], [-np.sin(b), 0, np.cos(b)]]); Z = np.array([[np.cos(c), -np.sin(c), 0], [np.sin(c), np.cos(c), 0], [0, 0, 1]]); s.x = np.eye(4); s.x[:3, :3] = Y @ X @ Z * sc; s.x[:3, 3] = (x, y, z); return s
    def box(s, c, d, col, b=.012, k=1.0, taper=(1, 1), skip=''):
        """Bevelled box; b = bevel, 0 for plain."""
        c, h = np.array(c, float), np.array(d, float) / 2; b = min(b, h.min() * .8); P = []
        if b <= 0:
            q = np.array([(x, y, z) for y in (-1, 1) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], float) * h; q[4:, 0] *= taper[0]; q[4:, 2] *= taper[1]; f = [(0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (4, 5, 6, 7), (3, 2, 1, 0)]; F = [t for a, b_, c_, d_ in f for t in ((a, c_, b_), (a, d_, c_))]; s.add(q + c, F, col, k=k); return
        V, F, N = [], [], [];  # chamfer with smooth-ish normals: 24 verts, faces keep flat normals, bevels blend
        ax = [(0, 1, 2), (1, 2, 0), (2, 0, 1)]; idx = {}
        for a, u, v in ax:
            for sg in (-1, 1):
                q = []
                for su, sv in ((-1, -1), (1, -1), (1, 1), (-1, 1)): p = np.zeros(3); p[a] = sg * h[a]; p[u] = su * (h[u] - b); p[v] = sv * (h[v] - b); idx[(a, sg, tuple(np.sign([p[0], p[1], p[2]]).astype(int)))] = len(V); q.append(len(V)); n = np.zeros(3); n[a] = sg; V.append(p); N.append(n)
                q = q if sg > 0 else q[::-1]; F += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]
        for a, u, v in ax: # edges along a
            for su in (-1, 1):
                for sv in (-1, 1):
                    e = []
                    for sa in (-1, 1): g = np.zeros(3, int); g[a], g[u], g[v] = sa, su, sv; e.append((idx[(u, su, tuple(g))], idx[(v, sv, tuple(g))]))
                    (i, j), (k_, l) = e; t = [(i, k_, l), (i, l, j)]; n = np.cross(V[k_] - V[i], V[l] - V[i]); out = np.zeros(3); out[u], out[v] = su, sv; F += t if n @ out > 0 else [x[::-1] for x in t]
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1): g = (sx, sy, sz); t = (idx[(0, sx, g)], idx[(1, sy, g)], idx[(2, sz, g)]); n = np.cross(V[t[1]] - V[t[0]], V[t[2]] - V[t[0]]); F.append(t if n @ np.array(g) > 0 else t[::-1])
        V = np.array(V); f = (V[:, 1] / h[1] + 1) / 2; V[:, 0] *= 1 + (taper[0] - 1) * f; V[:, 2] *= 1 + (taper[1] - 1) * f; s.add(V + c, F, col, np.array(N), k=k)
    def lathe(s, P, col, n=12, c=(0, 0, 0), smooth=True, k=1.0, arc=1.0): # P: [(r, y), ...] bottom to top
        P = np.array(P, float); m = len(P); full = arc >= 1; nn = n if full else n + 1; a = np.arange(nn) * 2 * np.pi * arc / n; V = np.array([[r * np.cos(t), y, r * np.sin(t)] for r, y in P for t in a]) + c; d = np.gradient(P, axis=0); pn = np.c_[d[:, 1], -d[:, 0]]; pn /= np.maximum(np.linalg.norm(pn, axis=1, keepdims=True), 1e-9); N = np.array([[p[0] * np.cos(t), p[1], p[0] * np.sin(t)] for p in pn for t in a]); F = []
        for j in range(m - 1):
            for i in range(n): x, y = j * nn + i, j * nn + (i + 1) % nn; F += [(x, x + nn, y + nn), (x, y + nn, y)]
        s.add(V, F, col, N if smooth else None, k=k)
    def tube(s, P, r, col, n=6, k=1.0, closed=False):
        P = np.array(P, float); D = (np.roll(P, -1, 0) - np.roll(P, 1, 0)) if closed else np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); m = len(P); r = np.broadcast_to(r, m); u = np.array([0, 1., 0]) if abs(D[0][1]) < .9 else np.array([1., 0, 0]); V, N, F = [], [], []
        for i in range(m):
            x = np.cross(D[i], u); x /= max(np.linalg.norm(x), 1e-9); u = np.cross(x, D[i])
            for j in range(n): q = np.cos(2 * np.pi * j / n) * x + np.sin(2 * np.pi * j / n) * u; V.append(P[i] + q * r[i]); N.append(q)
        for i in range(m if closed else m - 1):
            for j in range(n): a, b, c, d = i * n + j, i * n + (j + 1) % n, (i + 1) % m * n + (j + 1) % n, (i + 1) % m * n + j; F += [(a, b, c), (a, c, d)]
        if not closed: F += [(0, j + 1, j) for j in range(1, n - 1)] + [((m - 1) * n, (m - 1) * n + j, (m - 1) * n + j + 1) for j in range(1, n - 1)]
        s.add(V, F, col, np.array(N), k=k)
    def prism(s, P, z0, z1, col, k=1.0): # polygon in XY (counter-clockwise from the street) pushed from z0 to z1
        P = np.array(P, float); n = len(P); V = np.r_[np.c_[P, np.full(n, z0)], np.c_[P, np.full(n, z1)]]; F = [(0, i, i + 1) for i in range(1, n - 1)] + [(n, n + i + 1, n + i) for i in range(1, n - 1)] + [t for i in range(n) for t in ((i, n + (i + 1) % n, (i + 1) % n), (i, n + i, n + (i + 1) % n))]; V = np.array(V); nrm = np.cross(V[F[0][1]] - V[F[0][0]], V[F[0][2]] - V[F[0][0]]); F = F if (nrm[2] < 0) == (z0 < z1) else [f[::-1] for f in F]; s.add(V, F, col, k=k)
    def ball(s, c, r, col, n=10, m=7, k=1.0): r = np.broadcast_to(r, 3); a = np.pi * np.arange(m + 1) / m; s_ = s.x.copy(); s.x = s.x @ np.array([[r[0], 0, 0, c[0]], [0, r[1], 0, c[1]], [0, 0, r[2], c[2]], [0, 0, 0, 1]]); s.lathe([(np.sin(t), -np.cos(t)) for t in a], col, n, k=k); s.x = s_
    def glass(s, x0, x1, y0, y1, z, room=(3.0, 2.7, 3.2), kind=6): # window pane; UV = metres from the room's centre
        k = s.kind; s.kind = kind; V = [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)]; s.add(V, [(0, 2, 1), (0, 3, 2)], '*', np.tile([0, 0, -1.], (4, 1)), [(v[0], v[1]) for v in V]); s.kind = k
def frame(m, w, h, t, d, col, z=0.0, y=0.0, sill=True): # rectangular surround, centred
    m.box((0, y + h / 2 + t / 2, z), (w + 2 * t, t, d), col); m.box((0, y - h / 2 - t / 2, z), (w + 2 * t, t, d), col); [m.box((s * (w / 2 + t / 2), y, z), (t, h, d), col) for s in (-1, 1)]
def curtain(m, w, h, y, z, col, open_=.55, tie=True):
    for s in (-1, 1):
        n = 7; V = []; 
        for j, f in enumerate((0, .45, 1)):
            for i in range(n): u = i / (n - 1); e = w / 2 - (w / 2 * open_) * u * (1 - .35 * f * (1 if tie else 0) * (1 if j == 1 else .6)); V.append((s * e, y - h / 2 + h * (1 - f if False else 1 - f), z + .018 * np.cos(i * np.pi)))
        F = [t for j in range(2) for i in range(n - 1) for t in ((j * n + i, j * n + i + 1, (j + 1) * n + i + 1), (j * n + i, (j + 1) * n + i + 1, (j + 1) * n + i))]; F = F if s > 0 else [f[::-1] for f in F]; m.add(V, F, col, np.tile([0, 0, -1.], (len(V), 1)))
K = {}
def part(f): m = M(); f(m); K[f.__name__] = m; return f
# ------------------------------------------------------------------ windows (centre at origin, wall plane z = 0)
def sash(m, w, h, head='lintel', bars=(1, 1), fc=WHITE):
    m.glass(-w / 2, w / 2, -h / 2, h / 2, .015); frame(m, w, h, .075, .13, fc, -.015); m.box((0, 0, -.030), (w, .060, .075), fc); 
    for i in range(1, bars[0] + 1): x = -w / 2 + w * i / (bars[0] + 1); m.box((x, h / 4, -.026), (.026, h / 2, .040), fc, .006); m.box((x, -h / 4, -.010), (.026, h / 2, .035), fc, .006)
    if bars[1] > 1: [m.box((0, y, -.018), (w, .026, .036), fc, .006) for y in (h / 4, -h / 4)]
    m.kind = 9; m.box((0, -h / 2 - .115, -.095), (w + .38, .085, .24), T, .015, 1.18)
    if head == 'lintel': m.box((0, h / 2 + .155, -.03), (w + .42, .17, .10), T, .014, 1.18); m.prism([(-.075, h / 2 + .060), (.075, h / 2 + .060), (.115, h / 2 + .275), (-.115, h / 2 + .275)], -.115, .0, T, 1.30)
    m.kind = 0
@part
def win_sash(m): sash(m, 1.04, 1.56)
@part
def win_geo(m):
    sash(m, 1.0, 1.90, None, (1, 2)); m.kind = 9; frame(m, 1.0, 1.90, .16, .10, T, .0); h = .95
    m.box((0, h + .22, -.05), (1.42, .10, .20), T, .012, 1.2); m.box((0, h + .30, -.09), (1.56, .07, .30), T, .012, 1.25); m.prism([(-.76, h + .335), (.76, h + .335), (0, h + .60)], -.20, 0, T, 1.15); [m.box((s * .60, -h - .22, -.07), (.10, .16, .14), T, .012, 1.1) for s in (-1, 1)]; [m.box((s * .60, h + .13, -.07), (.10, .13, .13), T, .012, 1.1) for s in (-1, 1)]
@part
def win_geo2(m): sash(m, 1.0, 1.24, None, (1, 2)); m.kind = 9; frame(m, 1.0, 1.24, .13, .08, T, .0); m.box((0, .84, -.06), (1.40, .09, .22), T, .012, 1.2)
@part
def win_upvc(m):
    w, h = 2.10, 1.24; m.glass(-w / 2, w / 2, -h / 2, h / 2, .015, (4.2, 2.6, 3.6)); frame(m, w, h, .085, .12, WHITE, -.012); m.box((.35, 0, -.02), (.075, h, .09), WHITE); m.box((-.35, .24, -.02), (1.32, .06, .08), WHITE); m.box((-.35, 0, -.018), (.05, h, .07), WHITE)
    m.box((.70, 0, -.035), (.62, .05, .05), WHITE, .006); [m.box((x, y, -.040), (a, b, .05), WHITE, .01) for x, y, a, b in ((.70, h / 2 - .04, .64, .07), (.70, -h / 2 + .04, .64, .07), (.42, 0, .06, h), (1.0, 0, .06, h))]; m.kind = 3; m.box((.46, -.06, -.075), (.020, .13, .03), 'b8bdc9', .005); m.kind = 9; m.box((0, -h / 2 - .13, -.085), (w + .34, .08, .22), T, .015, 1.15); m.box((0, h / 2 + .16, -.02), (w + .34, .14, .07), T, .012, .9); m.kind = 0
@part
def win_cott(m):
    w, h = .92, 1.10; m.glass(-w / 2, w / 2, -h / 2, h / 2, .015); frame(m, w, h, .065, .11, WHITE, -.01); m.box((0, 0, -.018), (.05, h, .06), WHITE); [m.box((x, y, -.012), (w / 2, .022, .04), WHITE, .005) for x in (-w / 4, w / 4) for y in (-h / 6, h / 6)]; [m.box((s * w / 4, 0, -.012), (.020, h, .036), WHITE, .005) for s in (-1, 1)]
    m.kind = 9; m.box((0, -h / 2 - .11, -.08), (w + .30, .08, .20), T, .015, 1.2); m.kind = 8; m.box((0, h / 2 + .15, -.03), (w + .44, .17, .11), '4a3626', .02)
    m.kind = 8; m.box((0, -h / 2 - .18, -.22), (w + .10, .20, .22), '6b4a34', .015); m.kind = 7
    for i in range(16): x = rng.uniform(-.5, .5) * w; m.ball((x, -h / 2 - .02 + rng.uniform(-.03, .05), -.22 + rng.uniform(-.09, .07)), rng.uniform(.055, .10), '3f7d43' if i % 3 else '5c9a4a', 6, 4)
    for i in range(15): x = rng.uniform(-.5, .5) * w; m.ball((x, -h / 2 + rng.uniform(.0, .10), -.27 + rng.uniform(-.07, .08)), .034, ['ff4f5e', 'ffd23f', 'ff9ecb', 'f4f1ea', 'c94f9a'][i % 5], 5, 3)
    m.kind = 0
    for s in (-1, 1): # shutters
        m.box((s * (w / 2 + .30), 0, -.03), (.40, h + .10, .045), T, .01); [m.box((s * (w / 2 + .30), -h / 2 + .09 + j * (h - .12) / 8, -.058), (.29, .055, .02), T, .008, .82) for j in range(9)]
@part
def win_wall(m): # curtain walling, 1 m wide unit, stretched to fit
    m.glass(-.5, .5, -1.25, 1.25, .0, (4, 3, 5)); m.box((.5, 0, -.045), (.055, 2.62, .13), '2b3145', .008); m.box((-.5, 0, -.045), (.055, 2.62, .13), '2b3145', .008); m.box((0, 1.28, -.03), (1.0, .07, .10), '2b3145', .008); m.box((0, -1.28, -.03), (1.0, .07, .10), '2b3145', .008); m.box((0, .5, -.02), (1.0, .045, .07), '2b3145', .008); m.kind = 0; m.box((0, 1.5, .0), (1.02, .36, .05), T, .01, .9)
@part
def win_unit(m): m.glass(-.5, .5, -.35, .35, .0, (4, 3, 5)); frame(m, 1.0, .70, .05, .09, '39405a', -.01); m.box((0, 0, -.01), (.05, .7, .06), '39405a')
# ------------------------------------------------------------------ doors (origin at the foot of the threshold)
def leaf(m, w=.92, h=2.05, z=-.02, c=T):
    m.box((0, h / 2 + .02, z), (w, h, .06), c, .008)
    for x in (-w * .235, w * .235):
        for y, q in ((.42, .52), (1.08, .52)): m.box((x, y, z - .032), (w * .34, q, .018), c, .009, .78); m.box((x, y, z - .040), (w * .26, q - .08, .018), c, .009, 1.08)
@part
def door_house(m):
    m.kind = 9; m.box((0, .07, -.32), (1.50, .14, .62), T if False else 'b7b0a4', .02); m.box((0, .035, -.62), (1.62, .07, .34), 'a49d92', .02); m.kind = 0
    leaf(m); m.glass(-.30, .30, 1.46, 1.90, -.056); frame(m, .60, .44, .035, .03, T, -.055, 1.68); m.box((0, 1.68, -.06), (.02, .44, .02), T, .004)
    frame_ = [m.box((s * .53, 1.09, -.05), (.10, 2.18, .16), WHITE) for s in (-1, 1)]; m.box((0, 2.13, -.05), (1.16, .09, .16), WHITE); m.glass(-.46, .46, 2.18, 2.44, -.03); m.box((0, 2.49, -.05), (1.16, .10, .16), WHITE); m.box((0, 2.31, -.04), (.03, .26, .04), WHITE, .005)
    m.kind = 9; m.box((0, 2.62, -.11), (1.50, .12, .34), 'd9d2c4', .02); m.box((0, 2.70, -.13), (1.62, .06, .40), 'e4ddcf', .02); [m.box((s * .66, 2.46, -.09), (.11, .24, .20), 'd9d2c4', .02) for s in (-1, 1)]
    m.kind = 3; m.box((0, 1.02, -.062), (.27, .065, .02), 'd6a53a', .008); m.ball((.36, 1.04, -.085), .032, 'd6a53a', 8, 5); m.lathe([(.0, -.0), (.045, .0), (.045, .012), (0, .012)], 'd6a53a', 8, (0, 1.34, -.07)); m.tube([(-.04, 1.33, -.075), (0, 1.27, -.085), (.04, 1.33, -.075)], .009, 'd6a53a', 5); m.kind = 0
@part
def door_flat(m): m.box((0, .03, -.25), (1.1, .06, .5), 'a49d92', .01); leaf(m); m.glass(-.12, .12, 1.25, 1.85, -.056); frame(m, .24, .60, .03, .03, T, -.055, 1.55); [m.box((s * .52, 1.06, -.04), (.09, 2.14, .13), WHITE) for s in (-1, 1)]; m.box((0, 2.14, -.04), (1.13, .09, .13), WHITE); m.kind = 3; m.box((.36, 1.02, -.07), (.10, .022, .03), 'c3c8d4', .006); m.box((0, .92, -.06), (.24, .055, .018), 'c3c8d4', .006); m.kind = 0
@part
def door_shop(m):
    m.kind = 9; m.box((0, .035, -.22), (1.3, .07, .44), 'a49d92', .01); m.kind = 0; m.glass(-.40, .40, .42, 2.0, -.03, (3, 2.7, 4), 6); m.box((0, .23, -.03), (.98, .40, .06), T, .01); m.box((0, 2.05, -.03), (.98, .10, .06), T, .01); [m.box((s * .44, 1.05, -.03), (.10, 2.0, .06), T, .01) for s in (-1, 1)]; m.box((0, .23, -.064), (.70, .22, .02), T, .01, .8); [m.box((s * .56, 1.15, -.04), (.10, 2.3, .14), T, .012, .72) for s in (-1, 1)]; m.box((0, 2.33, -.04), (1.22, .10, .14), T, .012, .72); m.glass(-.5, .5, 2.12, 2.28, -.03); m.kind = 3; m.tube([(.33, .85, -.07), (.33, .85, -.115), (.33, 1.35, -.115), (.33, 1.35, -.07)], .014, 'd6a53a', 6); m.kind = 5; m.box((-.13, 1.55, -.05), (.34, .15, .012), 'f4f1ea', .004); m.kind = 0; m.box((-.13, 1.55, -.058), (.30, .11, .006), 'b3202f', 0)
@part
def door_big(m):
    m.kind = 9; m.box((0, .03, -.45), (3.2, .06, .9), 'a49d92', .01); m.kind = 0
    for s in (-1, 1): m.glass(min(0, s * 1.22), max(0, s * 1.22), .10, 2.30, -.03, (5, 3, 5)); m.box((s * .035, 1.2, -.05), (.06, 2.25, .08), '39405a', .01); m.box((s * 1.24, 1.2, -.05), (.10, 2.4, .12), '39405a', .01); m.kind = 3; m.tube([(s * .13, .8, -.06), (s * .13, .8, -.13), (s * .13, 1.5, -.13), (s * .13, 1.5, -.06)], .018, 'c3c8d4', 6); m.kind = 0
    m.box((0, 2.38, -.05), (2.58, .14, .14), '39405a', .01); m.box((0, .12, -.05), (2.4, .12, .08), '39405a', .01); m.box((0, 1.08, -.045), (2.4, .05, .04), T, .006)
# ------------------------------------------------------------------ shopfront bays, 1 m wide units stretched to fit; foot at origin
@part
def shop_bay(m):
    m.box((0, .22, -.05), (1.0, .44, .14), T, .012, .8); m.box((0, .22, -.13), (.82, .26, .025), T, .012, .95); m.kind = 9; m.box((0, .46, -.09), (1.0, .06, .24), 'd9d2c4', .012); m.kind = 0; m.glass(-.5, .5, .49, 2.50, -.03, (3, 2.7, 3.4), 6); [m.box((s * .49, 1.5, -.05), (.045, 2.05, .10), T, .01) for s in (-1, 1)]; m.box((0, 2.06, -.05), (1.0, .045, .09), T, .01); m.box((0, 2.54, -.05), (1.0, .09, .12), T, .01)
@part
def pilaster(m): m.box((0, .20, -.10), (.34, .40, .26), T, .015, .8); m.box((0, 1.45, -.08), (.26, 2.2, .20), T, .015, .95); m.box((0, 1.45, -.185), (.15, 1.95, .02), T, .008, .8); m.box((0, 2.66, -.10), (.34, .20, .28), T, .02); m.prism([(-.17, 2.76), (.17, 2.76), (.17, 3.45), (-.17, 3.45)], -.30, .0, T, 1.05); m.ball((0, 3.10, -.30), (.12, .22, .06), T, 10, 6, 1.2); m.box((0, 3.50, -.16), (.40, .10, .40), T, .02, 1.15)
@part
def cornice(m): m.box((0, 3.44, -.16), (1.0, .07, .42), T, 0, 1.2); m.box((0, 3.52, -.20), (1.0, .08, .52), T, 0, 1.32); [m.box((x, 3.375, -.24), (.10, .07, .22), T, 0, 1.0) for x in (-.375, -.125, .125, .375)]
@part
def awning(m): # 1 m unit
    n = 4; w = 1.0 / n
    for i in range(n):
        x = -.5 + w * (i + .5); c = T if i % 2 else 'f6f1e6'; V = [(x - w / 2, 2.92, -.18), (x + w / 2, 2.92, -.18), (x + w / 2, 2.42, -1.40), (x - w / 2, 2.42, -1.40)]; m.add(V, [(0, 1, 2), (0, 2, 3)], c); m.add([(v[0], v[1] - .02, v[2]) for v in V], [(0, 2, 1), (0, 3, 2)], c, k=.55)
        a = np.linspace(0, np.pi, 7); P = [(x - w / 2, 2.42)] + [(x - np.cos(t) * w / 2, 2.27 - np.sin(t) * .06) for t in a] + [(x + w / 2, 2.42)]; V = [(p[0], p[1], -1.40) for p in P]; F = [(0, i_ + 1, i_) for i_ in range(1, len(P) - 1)]; m.add(V, F, c, k=.92); m.add([(v[0], v[1], v[2] + .012) for v in V], [f[::-1] for f in F], c, k=.6)
    m.kind = 0; m.box((0, 2.95, -.16), (1.0, .10, .12), T, 0, .6)
# ------------------------------------------------------------------ building trim
@part
def gutter(m): m.lathe([(.075, -.5), (.075, .5)], '2b3044', 8) ; m.V[-1] = m.V[-1][:, [1, 0, 2]] * [1, -1, 1]; m.N[-1] = m.N[-1][:, [1, 0, 2]] * [1, -1, 1]; m.box((0, .02, .09), (1.0, .20, .04), WHITE, 0)
@part
def pipe(m): m.tube([(0, 0, -.09), (0, 1, -.09)], .048, '2b3044', 8); [m.box((0, y, -.06), (.15, .035, .13), '2b3044', .006) for y in (.02, .98)]
@part
def stack(m):
    m.kind = 9; m.box((0, 0, 0), (.62, 1.8, 1.15), T, .015); m.box((0, .82, 0), (.72, .10, 1.25), T, .015, .8); m.box((0, .96, 0), (.80, .10, 1.33), T, .015, .72); m.kind = 0
    for i, h in enumerate((.42, .34, .46)): m.lathe([(.105, 1.0), (.10, 1.05), (.085, 1.0 + h * .8), (.105, 1.0 + h * .85), (.10, 1.0 + h), (.07, 1.0 + h), (.07, .98 + h * .8)], ['b5684a', 'c98a5a', 'a4553e'][i], 9, (0, 0, -.36 + i * .36))
@part
def aerial(m): m.tube([(0, 0, 0), (0, 1.5, 0)], .015, '6d7080', 5); m.tube([(0, 1.4, -.55), (0, 1.4, .35)], .012, '6d7080', 4); [m.tube([(-.28 + .03 * i, 1.4, -.5 + i * .12), (.28 - .03 * i, 1.4, -.5 + i * .12)], .007, '6d7080', 4) for i in range(7)]
@part
def dish(m): m.at(0, 0, -.25, 0, 1, 25); m.lathe([(0, .0), (.12, .015), (.22, .055), (.28, .10)], 'c9ccd6', 14); m.lathe([(.28, .10), (.22, .045), (.12, .005), (0, -.01)], '9da2b0', 14); m.V = [v[:, [0, 2, 1]] * [1, 1, -1] for v in m.V]; m.N = [v[:, [0, 2, 1]] * [1, 1, -1] for v in m.N]; m.at(); m.tube([(0, 0, 0), (0, -.1, -.22)], .014, '6d7080', 5); m.tube([(0, -.2, -.25), (0, -.05, -.62)], .010, '6d7080', 5); m.box((0, -.04, -.62), (.06, .06, .08), '39405a')
@part
def alarm(m): m.box((0, 0, -.06), (.30, .34, .12), 'f2f0e8', .03); m.box((0, -.02, -.125), (.22, .15, .01), T, .003); m.kind = 5; m.ball((0, .14, -.12), .025, '5aa0ff', 6, 4)
@part
def acunit(m): m.box((0, 0, -.18), (.85, .62, .32), 'd9dbe2', .02); m.lathe([(.25, 0), (.25, .02), (.22, .025), (.03, .005)], '6d7080', 16); m.V[-1] = m.V[-1][:, [0, 2, 1]] * [1, 1, -1] + [-.12, 0, -.34]; m.N[-1] = m.N[-1][:, [0, 2, 1]] * [1, 1, -1]; [m.box((.29, y, -.342), (.18, .02, .01), '6d7080', 0) for y in np.linspace(-.2, .2, 7)]; [m.box((s * .32, -.36, -.10), (.04, .10, .24), '39405a', .005) for s in (-1, 1)]
@part
def quoins(m): m.kind = 9; [m.box((0, .20 + i * .5, -.02), (.42 if i % 2 else .28, .30, .10), T, .018, 1.2) for i in range(6)] # 3 m tall corner stones
@part
def band(m): m.kind = 9; m.box((0, 0, -.07), (1.0, .12, .18), T, 0, 1.22); m.box((0, -.09, -.04), (1.0, .07, .11), T, 0, 1.05)
@part
def parapet(m): m.kind = 9; m.box((0, 0, -.12), (1.0, .10, .34), T, 0, 1.28); m.box((0, -.09, -.08), (1.0, .10, .24), T, 0, 1.12); [m.box((x, -.20, -.07), (.13, .13, .18), T, 0, 1.18) for x in (-.33, 0, .33)]
@part
def balcony(m): # 1 m unit, floor at origin
    m.kind = 9; m.box((0, 0, -.42), (1.0, .10, .86), T, 0, 1.15); m.kind = 0; [m.box((0, y, -.80), (1.0, .035, .035), INK, 0) for y in (.14, .92)]
    for i in range(4): x = -.375 + i * .25; m.box((x, .52, -.80), (.018, .78, .018), INK, 0); m.tube([(x + .125 + .075 * np.sin(t), .53 + .17 * np.cos(t), -.80) for t in np.linspace(0, 2 * np.pi, 9)[:-1]], .008, INK, 4, closed=True)
@part
def rail(m): # 1 m unit of spearhead railings
    [m.box((0, y, 0), (1.0, .035, .030), INK, 0) for y in (.16, .92)]
    for i in range(7): x = -.43 + i * .143; m.box((x, .52, 0), (.020, 1.02, .020), INK, 0); m.lathe([(.0, .0), (.024, .035), (0, .12)], INK, 4, (x, 1.02, 0), False)
# ------------------------------------------------------------------ street furniture (foot at origin)
@part
def lamp(m): # modern LED street light, arm towards -Z
    m.lathe([(.14, 0), (.14, .06), (.095, .10), (.095, 1.1), (.075, 1.14), (.055, 5.3)], '39405a', 10); m.box((0, .62, -.092), (.11, .36, .02), '2b3145', .006); m.tube([(0, 5.25, 0), (0, 5.62, -.10), (0, 5.78, -.45), (0, 5.80, -1.05)], [.050, .045, .040, .036], '39405a', 8); m.box((0, 5.80, -1.32), (.26, .075, .66), '39405a', .025); m.kind = 4; m.box((0, 5.755, -1.34), (.20, .02, .52), 'ffd9a0', 0); m.kind = 0
@part
def lamp_vic(m): # seafront lamp with two lanterns and a banner arm
    c = '17495a'; m.lathe([(.24, 0), (.24, .10), (.18, .16), (.18, .60), (.21, .64), (.21, .70), (.12, .80), (.085, .95), (.085, 1.2), (.11, 1.25), (.075, 1.32), (.055, 4.7), (.09, 4.75), (.09, 4.82), (.045, 4.9), (.03, 5.35), (.06, 5.42), (0, 5.55)], c, 12)
    for s in (-1, 1):
        m.tube([(0, 4.80, 0), (s * .30, 5.02, 0), (s * .62, 5.02, 0), (s * .78, 4.88, 0), (s * .78, 4.76, 0)], .026, c, 6); m.tube([(s * .30, 5.0, 0), (s * .42, 4.88, 0), (s * .34, 4.80, 0), (s * .26, 4.86, 0)], .014, c, 5); m.lathe([(.02, 4.80), (.09, 4.76), (.17, 4.66), (.16, 4.63)], c, 10, (s * .78, 0, 0)); m.kind = 4; m.lathe([(.0, 4.36), (.08, 4.39), (.13, 4.48), (.145, 4.58), (.14, 4.64)], 'ffe2a8', 10, (s * .78, 0, 0)); m.kind = 0
@part
def banner(m): m.tube([(0, 3.95, 0), (0, 3.95, -.72)], .016, INK, 5); m.tube([(0, 2.62, 0), (0, 2.62, -.72)], .014, INK, 5); n = 6; V = [(.03 * np.sin(j * 1.3) * (i > 0), 3.93 - 1.30 * j / 5, -.09 - .58 * i) for j in range(n) for i in (0, 1)]; F = [t for j in range(5) for t in ((2 * j, 2 * j + 1, 2 * j + 3), (2 * j, 2 * j + 3, 2 * j + 2))]; m.add(V, F, T); m.add(V, [f[::-1] for f in F], T, k=.85); m.box((.0, 3.35, -.38), (.05, .30, .30), 'f6f1e6', .01)
@part
def bench(m):
    for s in (-1, 1): m.tube([(s * .72, 0, -.24), (s * .72, .40, -.26), (s * .72, .43, .0), (s * .72, .44, .20), (s * .72, .92, .32)], .026, INK, 6); m.tube([(s * .72, .42, .16), (s * .72, 0, .26)], .026, INK, 6); m.tube([(s * .72, .42, -.24), (s * .72, .62, -.22), (s * .72, .64, .0), (s * .72, .63, .24)], .020, INK, 6)
    m.kind = 8; [m.box((0, .46, -.23 + i * .115), (1.75, .035, .095), '9a6440', .008) for i in range(4)]; [m.at(0, .60 + i * .135, .245 + i * .035, rx=-14).box((0, 0, 0), (1.75, .10, .032), '9a6440', .008) for i in range(3)]; m.at(); m.kind = 3; m.box((0, .735, .235), (.16, .06, .012), 'd6a53a', .003)
@part
def bin_(m): m.lathe([(.27, 0), (.27, .05), (.25, .07), (.25, .88), (.285, .90), (.285, .97), (.25, 1.02), (.18, 1.14), (.0, 1.20)], '1e3b34', 14); [m.box((0, .96, s * .262), (.30, .16, .06), INK, .01) for s in (-1, 1)]; m.kind = 3; m.lathe([(.255, .62), (.262, .63), (.262, .67), (.255, .68)], 'd6a53a', 14)
@part
def wheelie(m): m.box((0, .52, 0), (.48, .84, .56), T, .03, 1, (1.18, 1.22)); m.box((0, .99, -.01), (.62, .07, .74), T, .025, 1.15); m.box((0, 1.0, .37), (.50, .05, .06), T, .015, .7); [m.at(s * .22, .10, .28, 0, 1, 0, 90).lathe([(0, -.03), (.10, -.03), (.10, .03), (0, .03)], INK, 12) for s in (-1, 1)]; m.at(); m.box((0, .72, -.325), (.16, .13, .01), 'f4f1ea', 0)
@part
def bags(m): 
    for x, z, r in ((-.3, 0, .27), (.18, .1, .30), (-.05, -.28, .22)): m.ball((x, r * .8, z), (r, r * .85, r * .95), '20222e', 10, 7); m.lathe([(.05, 0), (.03, .05), (.09, .12)], '20222e', 7, (x, r * 1.55, z))
@part
def postbox(m): m.lathe([(.29, 0), (.29, .14), (.25, .16), (.25, 1.32), (.29, 1.34), (.31, 1.38), (.31, 1.44), (.27, 1.50), (.15, 1.58), (0, 1.60)], 'c4202f', 18); m.lathe([(.292, 0), (.292, .12)], INK, 18); m.box((0, 1.20, -.245), (.28, .05, .04), INK, .008); m.box((0, 1.27, -.255), (.32, .035, .06), 'c4202f', .008, 1.2); m.box((0, .92, -.246), (.20, .26, .02), 'f4f1ea', .004); m.box((0, .62, -.25), (.02, .9, .01), '7d1420', 0) if False else None; m.kind = 3; m.ball((.17, .72, -.21), .022, 'd6a53a', 6, 4)
@part
def phonebox(m):
    R = 'c4202f'; m.box((0, .06, 0), (.96, .12, .96), INK, .01); m.box((0, 2.24, 0), (.94, .20, .94), R, .02); m.kind = 4; [m.at(0, 2.24, 0, a).box((0, 0, -.476), (.66, .12, .012), 'fff4dc', 0) for a in (0, 90, 180, 270)]; m.at(); m.kind = 0; m.box((0, 2.38, 0), (1.0, .08, 1.0), R, .02, 1.15); m.lathe([(.60, 2.42), (.56, 2.50), (.40, 2.60), (.18, 2.655), (0, 2.67)], R, 4, smooth=False); m.V[-1] = (m.V[-1]) @ np.array([[.7071, 0, .7071], [0, 1, 0], [-.7071, 0, .7071]]); m.N[-1] = m.N[-1] @ np.array([[.7071, 0, .7071], [0, 1, 0], [-.7071, 0, .7071]])
    for x in (-1, 1): [m.box((x * .43, 1.15, z * .43), (.10, 2.1, .10), R, .012) for z in (-1, 1)]
    for a in (0, 90, 180, 270):
        m.at(0, 0, 0, a); m.kind = 0; m.box((0, .22, -.44), (.78, .24, .05), R, .01); m.box((0, .22, -.467), (.56, .14, .012), R, .005, .8); m.glass(-.38, .38, .34, 2.12, -.425, (.8, 2.2, .8), 6)
        for i in range(9): m.box((0, .35 + i * .222, -.44), (.76, .028, .035), R, .004)
        for x in (-.25, .25, -.38, .38): m.box((x, 1.23, -.44), (.030, 1.78, .035), R, .004)
    m.at()
@part
def bollard(m): m.lathe([(.12, 0), (.12, .08), (.085, .12), (.075, .74), (.10, .77), (.10, .82), (.075, .85), (.085, .92), (.05, 1.0), (0, 1.02)], INK, 10); m.lathe([(.079, .60), (.079, .69)], 'f4f1ea', 10)
@part
def cone(m): m.box((0, .02, 0), (.36, .04, .36), 'e2562a', .01); m.lathe([(.135, .04), (.10, .20)], 'ff6a2f', 12); m.lathe([(.10, .20), (.078, .31)], 'f6f1e6', 12); m.lathe([(.078, .31), (.056, .42)], 'ff6a2f', 12); m.lathe([(.056, .42), (.045, .48)], 'f6f1e6', 12); m.lathe([(.045, .48), (.028, .56), (0, .57)], 'ff6a2f', 12)
@part
def aboard(m):
    for s in (-1, 1): m.at(0, 0, s * .17, 0, 1, s * 12); m.box((0, .50, 0), (.62, 1.0, .035), WOODC, .008); m.box((0, .52, s * .02), (.52, .82, .012), '1d2a26', 0); [m.box((rng.uniform(-.05, .05), .80 - i * .13, s * .028), (rng.uniform(.22, .42), .035, .004), ['f4f1ea', 'ffd23f', 'ff9ecb', 'f4f1ea', '8fdcd0'][i], 0) for i in range(5)]
    m.at()
@part
def cafeset(m):
    m.lathe([(.22, 0), (.20, .02), (.03, .05), (.03, .70), (.34, .72), (.34, .745), (0, .75)], 'd9dbe2', 14)
    for s in (-1, 1): [m.tube([(s * .62 + x, 0, z), (s * .62 + x * .9, .44, z * .9)], .012, INK, 5) for x in (-.17, .17) for z in (-.17, .17)]; m.kind = 8; m.box((s * .62, .45, 0), (.40, .03, .40), 'b87a4a', .01); [m.box((s * .81, .62 + i * .10, 0), (.025, .07, .38), 'b87a4a', .008) for i in range(3)]; m.kind = 0; [m.tube([(s * .80, .44, z), (s * .84, .90, z)], .012, INK, 5) for z in (-.17, .17)]
    m.lathe([(.035, .75), (.042, .84), (.035, .84), (.03, .76)], 'f4f1ea', 8, (.10, 0, .05)); m.lathe([(.035, .75), (.042, .84), (.035, .84), (.03, .76)], 'ff4f5e', 8, (-.14, 0, -.05))
@part
def parasol(m): 
    m.lathe([(.26, 0), (.24, .06), (.03, .08)], '6d7080', 12); m.tube([(0, .05, 0), (0, 2.55, 0)], .022, 'e9e1cd', 6); n = 8
    for i in range(n): a, b = 2 * np.pi * i / n, 2 * np.pi * (i + 1) / n; c = T if i % 2 else 'f6f1e6'; t, p, q = (0, 2.62, 0), (np.cos(a) * 1.35, 2.18, np.sin(a) * 1.35), (np.cos(b) * 1.35, 2.18, np.sin(b) * 1.35); md = (np.cos((a + b) / 2) * 1.22, 2.14, np.sin((a + b) / 2) * 1.22); m.add([t, p, q, md], [(0, 3, 1), (0, 2, 3)], c); m.add([t, p, q, md], [(0, 1, 3), (0, 3, 2)], c, k=.6); f = lambda v: (v[0] * 1.01, v[1] - .16, v[2] * 1.01); m.add([p, md, q, f(p), f(md), f(q)], [(0, 1, 4), (0, 4, 3), (1, 2, 5), (1, 5, 4)], c, k=.9); m.add([p, md, q, f(p), f(md), f(q)], [(0, 4, 1), (0, 3, 4), (1, 5, 2), (1, 4, 5)], c, k=.7)
@part
def shelter(m): # bus stop, 3.6 m, open to -Z
    for x in (-1.75, 1.75): [m.box((x, 1.2, z), (.07, 2.4, .07), '39405a', .01) for z in (-.55, .62)]
    m.box((0, 2.45, 0), (3.8, .10, 1.55), '39405a', .02); m.box((0, 2.52, 0), (3.7, .06, 1.45), 'd9dbe2', .02); m.kind = 3; [m.box((x, 1.25, .62), (1.12, 1.9, .015), '9fc4d6', 0) for x in (-1.16, 0, 1.16)]; m.box((-1.75, 1.25, .05), (.015, 1.9, 1.0), '9fc4d6', 0); m.kind = 0; [m.box((x, 1.2, .62), (.045, 2.3, .05), '39405a', .006) for x in (-.58, .58)]; m.kind = 8; m.box((-.3, .50, .40), (2.4, .05, .28), 'b3202f', .01); m.kind = 0; [m.box((x, .25, .40), (.05, .5, .05), '39405a', 0) for x in (-1.2, .6)]
    m.box((1.75, 1.25, .02), (.14, 1.95, 1.18), '39405a', .02); m.kind = 5; m.box((1.665, 1.28, .02), (.01, 1.7, 1.0), 'ff4f8e', 0); m.box((1.835, 1.28, .02), (.01, 1.7, 1.0), '19b3b8', 0); m.kind = 0; m.box((1.655, 1.55, .02), (.012, .5, .8), 'ffd23f', 0); m.box((1.655, .85, .02), (.012, .28, .8), '1b1c28', 0)
    m.tube([(2.15, 0, -.5), (2.15, 2.75, -.5)], .035, '39405a', 8); m.box((2.15, 2.62, -.5), (.06, .55, .48), 'b3202f', .01); m.box((2.15, 2.66, -.5), (.066, .20, .36), 'f6f1e6', 0)
@part
def bikes(m):
    for i in range(3):
        m.at(i * .85 - .85, 0, 0, 0); m.tube([(0, 0, -.38), (0, .78, -.34), (0, .78, .34), (0, 0, .38)], .026, '9da2b0', 6)
        if i == 1: continue
        c = ['ff4f5e', '', '19b3b8'][i]; m.at(i * .85 - .72, 0, .05, 4 * i, 1, 0, 6); m.kind = 0
        for z in (-.50, .52): m.tube([(0, .34 + np.sin(t) * .32, z + np.cos(t) * .32) for t in np.linspace(0, 2 * np.pi, 17)[:-1]], .018, INK, 5, closed=True); [m.tube([(0, .34, z), (0, .34 + np.sin(t) * .31, z + np.cos(t) * .31)], .003, 'b8bdc9', 3) for t in np.arange(8) * np.pi / 4]
        m.tube([(0, .34, .52), (0, .30, .06), (0, .78, -.30), (0, .82, .20), (0, .34, .52)], .018, c, 6); m.tube([(0, .30, .06), (0, .92, .24)], .017, c, 6); m.tube([(0, .34, -.50), (0, .86, -.34)], .016, c, 6); m.tube([(-.24, .94, -.24), (-.10, .92, -.34), (.10, .92, -.34), (.24, .94, -.24)], .013, INK, 5); m.box((0, .94, .26), (.11, .05, .24), INK, .02)
    m.at()
@part
def meter(m): m.lathe([(.05, 0), (.045, .9)], '39405a', 8); m.box((0, 1.2, 0), (.26, .62, .22), '39405a', .04); m.kind = 5; m.box((0, 1.32, -.115), (.16, .10, .01), '9fe8c0', 0); m.kind = 0; m.box((0, 1.60, 0), (.28, .22, .05), '2f6fb5', .02); m.box((0, 1.60, -.03), (.08, .13, .01), 'f6f1e6', 0)
@part
def cabinet(m): m.box((0, .60, 0), (.95, 1.2, .42), '3d5a4c', .02); m.box((0, 1.22, 0), (1.02, .06, .48), '3d5a4c', .02, 1.2); [m.box((x, .62, -.215), (.42, .98, .015), '3d5a4c', .006, .85) for x in (-.23, .23)]; m.box((.12, .80, -.23), (.34, .22, .008), 'ff4f8e', 0); m.box((.16, .78, -.236), (.16, .10, .006), 'ffd23f', 0)
@part
def signal(m): # traffic light
    m.lathe([(.08, 0), (.055, .1), (.055, 3.1)], '6d7080', 8); m.box((0, 2.75, -.12), (.30, .92, .20), INK, .03); m.box((0, 2.75, -.225), (.48, 1.12, .02), INK, .006)
    for i, c in enumerate(('ff3b3b', 'ffb03a', '3bff8a')): m.kind = 5 if i == 2 else 0; m.lathe([(.095, 0), (.08, .03), (0, .04)], c, 12, k=1 if i == 2 else .22); m.V[-1] = m.V[-1][:, [0, 2, 1]] * [1, 1, -1] + [0, 3.03 - i * .28, -.24]; m.N[-1] = m.N[-1][:, [0, 2, 1]] * [1, 1, -1]; m.F[-1] = m.F[-1]
    m.kind = 0; m.box((0, 1.05, -.09), (.12, .20, .08), 'ffd23f', .01)
def sign_pole(m): m.lathe([(.035, 0), (.035, 2.9)], '8d929f', 7)
def disc(m, y, r, c, z, n=20): m.lathe([(r, 0), (r, .012), (0, .012)], c, n); m.V[-1] = m.V[-1][:, [0, 2, 1]] * [1, 1, -1] + [0, y, z]; m.N[-1] = m.N[-1][:, [0, 2, 1]] * [1, 1, -1]
@part
def sign_no(m): sign_pole(m); disc(m, 2.55, .32, 'd3202f', -.04); disc(m, 2.55, .24, 'f6f1e6', -.05); m.box((0, 2.55, -.068), (.34, .10, .006), 'd3202f', 0)
@part
def sign_20(m): sign_pole(m); disc(m, 2.55, .32, 'd3202f', -.04); disc(m, 2.55, .24, 'f6f1e6', -.05); [m.box((x, y, -.066), (a, b, .006), INK, 0) for x, y, a, b in ((.075, 2.62, .11, .03), (.115, 2.59, .03, .08), (.075, 2.55, .11, .03), (.035, 2.51, .03, .08), (.075, 2.475, .11, .03), (-.03, 2.55, .03, .17), (-.12, 2.55, .03, .17), (-.075, 2.62, .11, .03), (-.075, 2.475, .11, .03))]
@part
def sign_way(m): 
    m.lathe([(.06, 0), (.05, 3.0), (.08, 3.03), (.05, 3.12), (0, 3.2)], '17495a', 10)
    for i, (a, c) in enumerate(((10, '17495a'), (100, '17495a'), (200, '17495a'), (290, '17495a'))): m.at(0, 2.85 - i * .17, 0, a); m.prism([(.06, -.065), (.98, -.065), (1.08, 0), (.98, .065), (.06, .065)], -.015, .015, c); m.prism([(.14, -.018), (.80, -.018), (.80, .018), (.14, .018)], -.020, .020, 'f6f1e6')
    m.at()
@part
def newsbox(m): m.box((0, .5, 0), (.55, 1.0, .45), T, .02); m.box((0, 1.04, .02), (.60, .08, .50), T, .02, .7); m.box((0, .72, -.228), (.44, .42, .01), 'f6f1e6', 0); m.box((0, .84, -.234), (.38, .12, .008), INK, 0); m.box((-.09, .66, -.234), (.18, .20, .008), 'b0b4c0', 0)
@part
def planter(m):
    m.kind = 8; m.box((0, .25, 0), (1.5, .5, .55), '8a5a3a', .02); [m.box((x, .25, -.28), (.05, .52, .03), '6b4228', .006) for x in (-.7, -.23, .23, .7)]; m.kind = 7
    for i in range(20): m.ball((rng.uniform(-.65, .65), .58 + rng.uniform(-.05, .12), rng.uniform(-.2, .2)), rng.uniform(.09, .17), ['3f7d43', '5c9a4a', '4f8c46'][i % 3], 7, 5)
    for i in range(22): m.ball((rng.uniform(-.68, .68), .66 + rng.uniform(.0, .14), rng.uniform(-.24, .24)), .045, ['ff4f5e', 'ffd23f', 'ff9ecb', 'f4f1ea', 'c94f9a'][i % 5], 5, 3)
@part
def basket(m): m.tube([(0, 0, 0), (0, .02, -.52)], .014, INK, 5); m.tube([(0, -.32, 0), (0, .0, -.36)], .010, INK, 5); m.tube([(0, 0, -.48), (0, -.34, -.48)], .006, INK, 4); m.kind = 7; [m.ball((np.cos(a) * r, -.48 + y, -.48 + np.sin(a) * r), s, c, 6, 4) for a, r, y, s, c in [(rng.uniform(0, 6.28), rng.uniform(.05, .2), rng.uniform(-.14, .1), rng.uniform(.08, .13), ['3f7d43', '5c9a4a'][i % 2]) for i in range(12)] + [(rng.uniform(0, 6.28), rng.uniform(.16, .27), rng.uniform(-.2, .14), .038, ['ff4f5e', 'ff9ecb', 'c94f9a', 'ffd23f'][i % 4]) for i in range(20)]]
# ------------------------------------------------------------------ plants: full, rounded foliage. Kind 10 paints leaves into the light and frays the outline
import ctypes as ct, meshoptimizer.simplifier as _ms; from skimage.measure import marching_cubes
_z, _f, _u = ct.c_size_t, ct.POINTER(ct.c_float), ct.POINTER(ct.c_uint); SIMP = _ms.lib.meshopt_simplifyWithAttributes; SIMP.restype = _z
SIMP.argtypes = [_u, _u, _z, _f, _z, _z, _f, _z, _f, _z, ct.POINTER(ct.c_ubyte), _z, ct.c_float, ct.c_uint, _f]
def lean(V, T, n):
    p = np.ascontiguousarray(V, 'f4'); a = np.zeros((len(V), 1), 'f4'); w = np.zeros(1, 'f4'); I = np.ascontiguousarray(T.ravel(), 'u4'); out = np.zeros(len(I), 'u4'); q = lambda x, t: x.ctypes.data_as(t)
    k = SIMP(q(out, _u), q(I, _u), len(I), q(p, _f), len(p), 12, q(a, _f), 4, q(w, _f), 1, None, int(n) * 3, .5, 0, None); return out[:k].reshape(-1, 3).astype(int)
def puff(m, blobs, cols, seed, tris, bump=.36, res=.085, flat=0., box=None): # lumpy canopy grown from clumps
    r = np.random.default_rng(seed); S = []
    for c, R in blobs:
        S.append((np.array(c, float), R * .80)); n = int(12 * (R / bump / 2.4) ** 1.6) + 6; g = np.arange(n) + .5; ph = np.arccos(1 - 2 * g / n); th = np.pi * (1 + 5 ** .5) * g + r.uniform(0, 6)
        for a, b in zip(ph, th): d = np.array([np.sin(a) * np.cos(b), np.cos(a), np.sin(a) * np.sin(b)]); q = R * bump * r.uniform(.72, 1.18); S.append((np.array(c) + d * (R * .86 - q * .25) * r.uniform(.92, 1.10), q * 1.15))
    P = np.array([x[0] for x in S]); Rr = np.array([x[1] for x in S]); lo = (P - Rr[:, None]).min(0) - res * 2; hi = (P + Rr[:, None]).max(0) + res * 2; N_ = np.ceil((hi - lo) / res).astype(int); G = np.stack(np.meshgrid(*[lo[i] + np.arange(N_[i]) * res for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
    def fld(X): D = np.linalg.norm(X[:, None] - P[None], axis=2) - Rr; mn = D.min(1); k = res * .55; return mn - k * np.log(np.exp(-(D - mn[:, None]) / k).sum(1))
    F = np.concatenate([fld(G[i:i + 40000]) for i in range(0, len(G), 40000)]).reshape(N_); V, T, _, _ = marching_cubes(F, 0.); V = V * res + lo; T = lean(V, T, tris); u = np.unique(T); q = np.zeros(len(V), int); q[u] = np.arange(len(u)); V = V[u]; T = q[T]; e = .02
    n = np.stack([fld(V + np.eye(3)[i] * e) - fld(V - np.eye(3)[i] * e) for i in range(3)], 1); n /= np.linalg.norm(n, axis=1, keepdims=True); cen = np.average([b[0] for b in blobs], axis=0, weights=[b[1] ** 2 for b in blobs]); big = V - cen; big /= np.linalg.norm(big, axis=1, keepdims=True); soft = n * .62 + big * .52; soft /= np.linalg.norm(soft, axis=1, keepdims=True)
    f = np.einsum('ij,ij->i', np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]), n[T].sum(1)) < 0; T[f] = T[f][:, ::-1]; own = (np.linalg.norm(V[:, None] - P[None], axis=2) - Rr).argmin(1); br = r.uniform(.90, 1.10, len(S))[own]; hh = (V[:, 1] - V[:, 1].min()) / np.ptp(V[:, 1]); deep = np.clip((np.linalg.norm(V - P[own], axis=1) - Rr[own] * .86) / (Rr[own] * .16), 0, 1)
    A, B, C_ = lin(cols[0]), lin(cols[1]), lin(cols[2]); t = np.clip(hh * .8 + n[:, 1] * .30, 0, 1)[:, None]; c = np.where(t < .5, A + (B - A) * t * 2, B + (C_ - B) * (t * 2 - 1)) * br[:, None]; m.kind = 10; m.add(V, T, cols[0], soft); m.C[-1] = np.c_[c, np.ones(len(V))]; m.U[-1] = np.c_[r.uniform(0, 1, len(S))[own], hh]; m.kind = 0
def leaves(m, blobs, n, sz, cols, seed): puff(m, blobs, cols, seed, 420, .42, .035)
LO = {}
def limb(m, P, r0, r1, col, n=7): P = np.array(P, float); m.tube(P, np.linspace(r0, r1, len(P)), col, n)
def tree(m, h, blobs, cols, seed, trunk='6b4a38', n=1500, sz=.33):
    LO[seed] = (h, blobs, cols, trunk); r = np.random.default_rng(seed + 40); m.kind = 8; top = np.array([.02, h * .95, 0]); fork = np.array([-.02, h * .50, -.02])
    P = [(0, -.02, 0), (0, .10, 0), (.01, .32, 0), (.015, h * .22, .01), (.02, h * .36, .01), fork, (0, h * .72, -.01), top]; m.tube(P, [.36, .235, .185, .165, .150, .135, .105, .070], trunk, 9)
    for c, R in blobs: # a limb to every clump
        c = np.array(c); d = c - fork
        if np.hypot(d[0], d[2]) > .25: mid = fork + d * .5 + np.array([0, -.16, 0]); q0 = fork + [0, r.uniform(-.25, .15), 0]; limb(m, [q0 - [0, .45, 0], q0 - [0, .12, 0] + d * [.05, 0, .05], q0 + d * .22 + [0, -.02, 0], fork + d * .55 + [0, -.06, 0], c - d / np.linalg.norm(d) * R * .3], .075, .03, trunk, 7)
    puff(m, blobs, cols, seed, n); m.kind = 0
@part
def tree_a(m): tree(m, 3.0, [((0, 4.25, 0), 1.35), ((1.05, 3.55, .35), .92), ((-1.05, 3.70, -.40), .98), ((.15, 3.45, -1.05), .82), ((-.20, 3.40, 1.10), .86), ((.35, 5.25, .1), .90), ((-.55, 4.95, .35), .72)], ['3f7d43', '5d9a47', '8cbf58'], 1)
@part
def tree_b(m): tree(m, 3.4, [((0, 4.6, 0), 1.0), ((.3, 5.6, .1), .80), ((-.5, 3.8, .2), .85), ((.6, 3.9, -.3), .80), ((0, 6.3, 0), .50)], ['2f6b4c', '43875a', '6fac68'], 2)
@part
def tree_c(m): tree(m, 2.4, [((0, 3.2, 0), 1.05), ((.75, 2.9, .2), .75), ((-.7, 3.0, .3), .78), ((.1, 2.9, -.7), .70), ((0, 3.9, 0), .70)], ['e58aa8', 'f3a9c0', 'fbd0dc'], 3, '4f3a3a') # blossom
@part
def tree_d(m): tree(m, 2.8, [((0, 3.8, 0), 1.15), ((.8, 3.2, .3), .80), ((-.75, 3.3, -.3), .85), ((0, 3.1, .85), .72), ((.1, 4.6, 0), .72)], ['7d9a3c', 'a5b84a', 'd3cf62'], 4) # autumn
@part
def shrub(m): leaves(m, [((0, .42, 0), .50), ((.45, .34, .1), .38), ((-.42, .36, -.05), .40)], 210, .13, ['3a7a45', '4f9a4c', '6db552'], 5)
@part
def hedge(m): # 1 m unit, clipped square, joins end to end
    r = np.random.default_rng(6); nx, ny, nz = 7, 7, 4; W_, H_, D_ = .5, 1.06, .25; V, N, F = [], [], []
    def side(o, a, b, n, i, j): # a x b grid with leafy bumps that fade at the joins
        q = len(V)
        for y in range(j + 1):
            for x in range(i + 1):
                u, v = x / i, y / j; p = o + a * u + b * v; edge = np.sin(np.pi * u) if abs(a[0]) > .5 else 1.; w = (r.uniform(-.022, .030)) * (edge > .01); V.append(p + n * w); N.append(n)
        for y in range(j):
            for x in range(i): k = q + y * (i + 1) + x; F.extend([(k, k + 1, k + i + 2), (k, k + i + 2, k + i + 1)])
    X = np.array
    side(X([-W_, 0, -D_]), X([1., 0, 0]), X([0, H_, 0]), X([0, .25, -1.]), nx, ny); side(X([W_, 0, D_]), X([-1., 0, 0]), X([0, H_, 0]), X([0, .25, 1.]), nx, ny); side(X([-W_, H_, -D_]), X([1., 0, 0]), X([0, 0, 2 * D_]), X([0, 1., 0]), nx, nz); side(X([W_, 0, -D_]), X([0, 0, 2 * D_]), X([0, H_, 0]), X([1., .2, 0]), nz, ny); side(X([-W_, 0, D_]), X([0, 0, -2 * D_]), X([0, H_, 0]), X([-1., .2, 0]), nz, ny)
    V, N, F = map(np.array, (V, N, F)); f = np.einsum('ij,ij->i', np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), N[F].sum(1)) < 0; F[f] = F[f][:, ::-1]; a, b = lin('3a7a45'), lin('5fa552'); t = np.clip(V[:, 1:2] / H_, 0, 1); m.kind = 10; m.add(V, F, '3a7a45', N / np.linalg.norm(N, axis=1, keepdims=True)); m.C[-1] = np.c_[a + (b - a) * t ** 1.5, np.ones(len(V))]; m.U[-1] = np.c_[np.zeros(len(V)), V[:, 1] / H_]; m.kind = 0
@part
def tuft(m): # grass tuft
    r = np.random.default_rng(7); V, N, F, C = [], [], [], []; m.kind = 7
    for i in range(16): a = r.uniform(0, 6.28); p = np.array([r.uniform(-.14, .14), 0, r.uniform(-.14, .14)]); h = r.uniform(.12, .30); o = np.array([np.cos(a), 0, np.sin(a)]); s = np.array([-o[2], 0, o[0]]) * .014; q = len(V); V += [p - s, p + s, p + o * h * .45 + [0, h, 0]]; N += [[0, 1, 0]] * 3; F.append((q, q + 1, q + 2)); c = lin(['5f9a4c', '7ab552', '4f8c46'][i % 3]); C += [np.r_[c * .6, 1.]] * 2 + [np.r_[c * 1.15, 1.]]
    V, N, F, C = map(np.array, (V, N, F, C)); m.add(V, F, '3a7a45', N); m.C[-1] = C
for i_, nm in ((1, 'tree_a'), (2, 'tree_b'), (3, 'tree_c'), (4, 'tree_d')):
    m = M(); h, bl, cols, tk = LO[i_]; m.kind = 8; m.tube([(0, 0, 0), (0, h, 0)], [.18, .09], tk, 5); m.kind = 0; puff(m, bl, cols, i_, 260, .40, .16); K[nm + '_lo'] = m
# ------------------------------------------------------------------ seaside
@part
def deckchair(m):
    m.kind = 8; [m.tube([(s * .30, .0, -.45), (s * .30, .98, .42)], .020, 'c99a5e', 5) for s in (-1, 1)]; [m.tube([(s * .27, .0, .48), (s * .27, .52, -.38)], .020, 'c99a5e', 5) for s in (-1, 1)]; m.kind = 0; n = 9; P = [(1 - t) ** 2 * np.array([.98, .42]) + 2 * t * (1 - t) * np.array([.14, .16]) + t * t * np.array([.50, -.36]) for t in np.linspace(0, 1, n)]
    for i in range(5): x0, x1 = -.27 + i * .108, -.27 + (i + 1) * .108; V = [(x, p[0], p[1]) for p in P for x in (x0, x1)]; F = [t for j in range(n - 1) for t in ((2 * j, 2 * j + 1, 2 * j + 3), (2 * j, 2 * j + 3, 2 * j + 2))]; c = T if i % 2 == 0 else 'f6f1e6'; m.add(V, F, c); m.add(V, [f[::-1] for f in F], c, k=.8)
@part
def hut(m): # beach hut
    m.kind = 8; m.box((0, .10, 0), (2.1, .20, 2.5), '8a7a66', .02)
    for i in range(12): m.box((-.935 + i * .17, 1.22, -1.05), (.158, 2.05, .05), T, .010); 
    m.box((0, 1.22, .05), (2.02, 2.05, 2.15), T, 0, .92); m.prism([(-1.03, 2.24), (1.03, 2.24), (0, 3.05)], -1.06, 1.12, T, .96); m.kind = 0
    for s in (-1, 1): L = np.hypot(1.22, .96); m.at(s * .58, 2.68, 0, rz=-s * 38.2); m.box((0, 0, .02), (1.56, .07, 2.62), 'f6f1e6', .015); m.box((0, .045, .02), (1.50, .03, 2.52), '4f5468', .01)
    m.at(); m.box((0, 1.12, -1.09), (1.05, 1.86, .05), 'f6f1e6', .012); [m.box((s * .24, 1.10, -1.125), (.44, 1.76, .03), T, .01, .75) for s in (-1, 1)]; [m.box((s * .24, .3 + j * .16, -1.143), (.40, .012, .01), T, 0, .5) for s in (-1, 1) for j in range(10)]; m.kind = 3; m.ball((.05, 1.1, -1.16), .025, 'd6a53a', 6, 4); m.kind = 0; m.box((0, .06, -1.42), (1.0, .12, .4), '8a7a66', .02)
@part
def boat(m): # small clinker boat
    n = 13; R = [];
    for i in range(n): t = i / (n - 1); z = -2.1 + 4.1 * t; w = .82 * np.sin(np.pi * min(1, .06 + t * .78)) ** .6; y = .62 + .34 * (1 - t) ** 3; R.append([(-w, y, z), (-w * .92, y * .62, z), (-w * .60, .14 + .3 * (1 - t) ** 5, z), (0, .02 + .45 * (1 - t) ** 6, z), (w * .60, .14 + .3 * (1 - t) ** 5, z), (w * .92, y * .62, z), (w, y, z)])
    V = np.array(R).reshape(-1, 3); F = [t for i in range(n - 1) for j in range(6) for t in ((i * 7 + j, i * 7 + j + 1, (i + 1) * 7 + j + 1), (i * 7 + j, (i + 1) * 7 + j + 1, (i + 1) * 7 + j))]; F = [f[::-1] for f in F] if np.cross(V[F[0][1]] - V[F[0][0]], V[F[0][2]] - V[F[0][0]])[0] > 0 else F; m.add(V, F, T); m.add(V * [.95, 1, .98] + [0, .02, 0], [f[::-1] for f in F], 'c99a5e'); m.kind = 8; [m.tube(np.array([r[k] for r in R]), .035, '6b4228', 5) for k in (0, 6)]; [m.box((0, .45, z), (1.45 * w_, .04, .24), 'b87a4a', .01) for z, w_ in ((-.6, .95), (.4, 1.04), (1.3, .95))]; m.box((0, .40, 2.0), (1.12, .52, .05), T, .01, .85); m.kind = 0
@part
def pots(m): # lobster pots and buoys
    m.kind = 8
    for x, y, z in ((0, 0, 0), (.75, 0, .08), (.36, .42, .04)): m.box((x, y + .03, z), (.62, .04, .44), '9a6440', .008); [m.tube([(x + d, y + .04, z - .20), (x + d, y + .30, z - .17), (x + d, y + .40, z), (x + d, y + .30, z + .17), (x + d, y + .04, z + .20)], .014, '9a6440', 4) for d in (-.29, 0, .29)]; m.kind = 0; [m.tube([(x - .29, y + a, z + b), (x + .29, y + a, z + b)], .007, '2d6f5a', 3) for a, b in ((.12, -.20), (.20, -.19), (.30, -.17), (.38, -.08), (.40, 0), (.38, .08), (.30, .17), (.20, .19), (.12, .20))]; m.kind = 8
    m.kind = 0; [m.ball((x, .17, z), .17, c, 10, 7) for x, z, c in ((-.55, .1, 'ff6a2f'), (-.62, -.28, 'ffd23f'))]
@part
def kiosk(m): # ice cream kiosk
    m.box((0, .55, 0), (2.6, 1.1, 2.0), T, .03); [m.box((-1.15 + i * .29, .55, -1.01), (.145, 1.08, .012), 'f6f1e6', 0) for i in range(9)]; m.box((0, 1.13, -1.08), (2.8, .06, .42), 'f6f1e6', .02); [m.box((x, 1.75, z), (.09, 1.25, .09), 'f6f1e6', .01) for x in (-1.24, 1.24) for z in (-.94, .94)]; m.box((0, 1.75, .95), (2.5, 1.2, .05), T, 0, .8); m.box((0, 2.44, 0), (3.0, .20, 2.5), T, .03); m.box((0, 2.56, 0), (2.8, .08, 2.3), 'f6f1e6', .02)
    m.lathe([(.05, 2.60), (.26, 3.25)], 'd99a4a', 10); m.ball((0, 3.42, 0), (.33, .30, .33), 'f7e9d6', 12, 8); m.ball((0, 3.72, 0), (.24, .22, .24), 'ff9ecb', 12, 8); m.kind = 8; m.box((.24, 3.85, 0), (.09, .55, .09), '6b4228', .01); m.kind = 0
    for i, c in enumerate(('ff9ecb', '9fe0c4', 'fff0b8', '7a4a2c', 'ff8a6a')): m.box((-.8 + i * .4, 1.20, -.86), (.30, .08, .34), 'd9dbe2', .01); m.ball((-.8 + i * .4, 1.24, -.86), (.13, .06, .15), c, 8, 5)
@part
def gull(m): m.ball((0, .16, 0), (.075, .075, .16), 'f6f4ee', 10, 7); m.ball((0, .26, -.13), .048, 'f6f4ee', 8, 6); m.lathe([(.016, 0), (0, .07)], 'ffb03a', 5); m.V[-1] = m.V[-1][:, [0, 2, 1]] * [1, 1, -1] + [0, .255, -.17]; m.N[-1] = m.N[-1][:, [0, 2, 1]] * [1, 1, -1]; [m.ball((s * .062, .18, .03), (.022, .05, .15), '9aa3b5', 7, 5) for s in (-1, 1)]; m.ball((0, .17, .17), (.03, .02, .07), '1b1c28', 6, 4); [m.tube([(s * .025, .10, 0), (s * .025, 0, 0)], .006, 'ffb03a', 4) for s in (-1, 1)]; [m.ball((s * .034, .27, -.155), .008, '1b1c28', 5, 3) for s in (-1, 1)]
@part
def lifeguard(m): 
    [m.tube([(x * 1.0, 0, z), (x * .7, 1.7, z * .7)], .05, 'f6f1e6', 6) for x in (-.8, .8) for z in (-.8, .8)]; m.kind = 8; m.box((0, 1.72, 0), (1.5, .10, 1.5), 'c99a5e', .02); m.kind = 0; m.box((0, 2.2, .55), (1.4, .9, .06), 'c4202f', .02); m.box((0, 2.05, .1), (.8, .08, .6), 'f6f1e6', .02); [m.box((x, 2.5, z), (.05, 1.5, .05), 'f6f1e6', 0) for x in (-.68, .68) for z in (-.6, .6)]; m.box((0, 3.28, 0), (1.8, .08, 1.7), 'ffd23f', .02); [m.box((0, .3 + i * .35, -.80 + i * .06), (.62, .05, .06), 'c99a5e', .01) for i in range(4)]
@part
def flag(m): # bunting span, 1 m unit hanging between posts
    m.tube([(-.5, 0, 0), (.5, 0, 0)], .008, 'f6f1e6', 3)
    for i, c in enumerate(('ff4f5e', 'ffd23f', '19b3b8', 'f6f1e6')): x = -.375 + i * .25; V = [(x - .10, 0, 0), (x + .10, 0, 0), (x, -.24, .02)]; m.add(V, [(0, 1, 2)], c); m.add(V, [(0, 2, 1)], c, k=.8)
def bake(m):
    V, N, C, U, K_, F = (np.concatenate(x) for x in (m.V, m.N, m.C, m.U, m.K, m.F)); lo, hi = V.min(0), V.max(0)
    # painted-in occlusion
    A = np.ones(len(V)); tr = BVHTree.FromPolygons([Vector(v) for v in V], [tuple(map(int, f)) for f in F]); rr = np.random.default_rng(2).normal(size=(18, 3)); rr /= np.linalg.norm(rr, axis=1, keepdims=True); R = min(.45, max(hi - lo) * .5); memo = {}
    for i in range(len(V)):
        if K_[i] in (6, 5, 4): continue
        k = tuple(np.round(np.r_[V[i], N[i]] * 200).astype(int))
        if k not in memo:
            h = 0
            for d in rr:
                q = d + N[i] * 1.05; hit = tr.ray_cast(Vector(V[i] + N[i] * .004), Vector(q / np.linalg.norm(q)), R)
                if hit[0] is not None: h += 1 - hit[3] / R
            memo[k] = 1 - .85 * h / len(rr)
        A[i] = memo[k]
    C[:, :3] = np.sqrt(np.clip(C[:, :3] * (A ** 1.1)[:, None] / 1.5, 0, 1)); return dict(V=V, N=N, C=C, U=U, K=np.c_[K_, np.zeros(len(V))], I=F[:, ::-1])
# ------------------------------------------------------------------ more plants (kept last, with dice of their own, so nothing above changes)
def palm(m, seed, fr, st, sides): # the hardy palm of every British seafront
    r = np.random.default_rng(seed); h = 3.5; m.kind = 8; m.tube([(0, -.02, 0), (.02, .3, 0), (.06, h * .35, .02), (.07, h * .7, .03), (.04, h, .02)], [.24, .17, .145, .135, .15], '7a6248', sides)
    if sides > 6:
        for i in range(13): y = .30 + i * .245; a = y / h; m.tube([(.06 * min(a * 2.6, 1), y, .02 * a), (.065 * min(a * 2.6, 1), y + .05, .02 * a)], [.185 - a * .03, .165 - a * .03], '5f4b38', sides)
    V, N, F, C = [], [], [], []; lo, mi, hi = lin('2c6a3f'), lin('4d944a'), lin('93c35c'); top = np.array([.04, h + .02, .02])
    for i in range(fr):
        q = (i + .5) / fr; el = np.pi * (.46 - .66 * q); a = i * 2.39996 + r.uniform(-.2, .2); o = np.array([np.cos(a), 0, np.sin(a)]); s = np.array([-o[2], 0, o[0]]); L = r.uniform(1.35, 1.65) * (1 - .15 * abs(q - .4)); dr = .75 + q * .35; P = [top + (o * np.cos(el) + [0, np.sin(el), 0]) * L * t - np.array([0, dr * L * t * t * .62, 0]) for t in np.linspace(0, 1, st + 1)]
        for j in range(st):
            t = (j + .5) / st; w = .46 * np.sin(np.pi * min(1, .16 + t * .86)) ** .7 + .03; d = P[j + 1] - P[j]; u = np.cross(s, d); u /= np.linalg.norm(u); u = u if u[1] > 0 else -u; c = (lo + (mi - lo) * min(1, t * 1.8)) if t < .55 else mi + (hi - mi) * (t - .55) * 2.0; c = c * r.uniform(.86, 1.1) * (.72 if q > .75 else 1)
            for sd in (-1, 1): k = len(V); V += [P[j] - d * .25, P[j + 1] + d * .12, P[j] + d * 1.25 + s * sd * w - u * w * .30]; n = u + s * sd * .3; n /= np.linalg.norm(n); N += [n] * 3; C += [c * .80, c, c * 1.12]; F += [(k, k + 1, k + 2), (k, k + 2, k + 1)]
    V, N, F, C = map(np.array, (V, N, F, C)); m.kind = 7; m.add(V, F, '4d944a', N); m.C[-1] = np.c_[np.clip(C, 0, 1), np.ones(len(C))]; m.kind = 0
@part
def tree_p(m): palm(m, 51, 30, 9, 9)
@part
def tree_p_lo(m): palm(m, 51, 15, 4, 5)
@part
def tree_e(m): # a pine, blown about by the wind off the sea
    tree(m, 4.2, [((.2, 5.3, 0), .95), ((1.15, 4.75, .2), .80), ((-.95, 4.5, -.3), .78), ((.4, 4.4, -1.0), .66), ((.75, 5.75, .2), .62)], ['1f4f45', '2f6b55', '558f68'], 52, '7a4a34', 1300)
@part
def tree_f(m): # a poplar: tall and narrow
    tree(m, 5.2, [((0, 2.5, 0), .62), ((.06, 3.6, .04), .74), ((-.05, 4.7, 0), .70), ((.04, 5.8, 0), .58), ((0, 6.7, 0), .38)], ['3a7a3f', '5f9c48', '9cc862'], 53, '6f5a48', 1200)
def _lo2(nm, i):
    m = M(); h, bl, cols, tk = LO[i]; m.kind = 8; m.tube([(0, 0, 0), (0, h, 0)], [.18, .09], tk, 5); m.kind = 0; puff(m, bl, cols, i, 260, .40, .16); K[nm + '_lo'] = m
_lo2('tree_e', 52); _lo2('tree_f', 53)
def _flowers(m, r, x0, x1, z0, z1, y, n, cols):
    for i in range(n): x, z = r.uniform(x0, x1), r.uniform(z0, z1); m.ball((x, y + r.uniform(.0, .10), z), r.uniform(.05, .075), cols[r.integers(len(cols))], 5, 3)
@part
def bed(m): # a seafront flower bed in a stone kerb, planted in bands, with room in the middle for a palm
    r = np.random.default_rng(54); m.kind = 0
    for z in (-.86, .86): m.box((0, .17, z), (4.6, .34, .16), 'd9d2c2', .03)
    for x in (-2.22, 2.22): m.box((x, .17, 0), (.16, .34, 1.60), 'd9d2c2', .03)
    m.box((0, .13, 0), (4.4, .22, 1.6), '4a362a', 0); m.kind = 7
    for i in range(40): x = r.uniform(-2.05, 2.05); m.ball((x, .29, r.uniform(-.68, .68)), r.uniform(.15, .23), ['3f7d43', '5c9a4a', '4f8c46', '7fae5a'][i % 4], 5, 4)
    for x0, x1, cs in ((-2.05, -1.35, ['ff4f5e', 'e8384a']), (-1.35, -.55, ['ffd23f', 'ffe27a']), (-.5, .5, ['f4f1ea', 'cfe3f4']), (.55, 1.35, ['ffd23f', 'ffe27a']), (1.35, 2.05, ['ff4f5e', 'e8384a'])): _flowers(m, r, x0, x1, -.66, .66, .45, 11, cs)
    m.kind = 0
@part
def lavender(m): # a clump of spikes
    r = np.random.default_rng(55); V, N, F, C = [], [], [], []; m.kind = 7; m.ball((0, .10, 0), (.24, .16, .24), '6b8a6a', 7, 4)
    for i in range(34):
        a, l = r.uniform(0, 6.28), r.uniform(.05, .26); o = np.array([np.cos(a), 0, np.sin(a)]); p = o * l * .5; q = o * l * 1.3 + [0, r.uniform(.38, .56), 0]; s = np.array([-o[2], 0, o[0]]) * .020; e = p + (q - p) * .52; k = len(V); V += [p - s * .3, p + s * .3, e, e - s, e + s, q]; N += [[0, 1, 0]] * 6; F += [(k, k + 1, k + 2), (k, k + 2, k + 1), (k + 3, k + 4, k + 5), (k + 3, k + 5, k + 4)]; g, v = lin('6f9a68'), lin(['8a6fd0', '7a5cc0', 'a48ae0'][i % 3]); C += [g * .7, g * .7, g, v * .8, v * .8, v]
    V, N, F, C = map(np.array, (V, N, F, C)); m.add(V, F, '7a5cc0', N); m.C[-1] = np.c_[C, np.ones(len(C))]; m.kind = 0
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    only = sys.argv[1:]; names = list(K); 
    with ProcessPoolExecutor(4) as ex: R = dict(zip(names, ex.map(bake, [K[n] for n in names], chunksize=4)))
    blobs, idx, off = [], {}, 0
    for n, d in R.items():
        raw, e = b'', {}
        for k, ty in (('V', '<f4'), ('N', '<f4'), ('C', '<f4'), ('U', '<f4'), ('K', '<f4'), ('I', '<i4')): a = d[k]; a = np.round(a * 4096) / 4096 if ty == '<f4' else a; b = np.ascontiguousarray(a).astype(ty).tobytes(); e[k] = [len(raw), len(b)]; raw += b
        z = zlib.compress(raw, 9); idx[n] = dict(o=off, z=len(z), n=len(raw), a=e); off += len(z); blobs.append(z)
    j = json.dumps(idx, separators=(',', ':')).encode(); f = open(__file__.rsplit('/', 1)[0] + '/../../assets/town/kit.bin', 'wb'); f.write(struct.pack('<I', len(j))); f.write(j); [f.write(b) for b in blobs]; f.close(); np.savez('/home/user/art/out/kit.npz', **{f'{n}_{k}': d[k] for n, d in R.items() for k in 'VNCKI'}); print('OK kit', len(names), round(off / 1e6, 2), 'MB', {n: len(d['I']) for n, d in R.items()})
