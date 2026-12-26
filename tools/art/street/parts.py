"""Street modelling helpers. Local space: metres, Y up, the street is towards -Z; seen from the street, +X is on the LEFT.
Each vertex: position, normal, painted colour (sRGB), baked shade, uv, kind + aux.
kind: 0 paint 1 brick 2 render 3 slate 4 window (house) 6 sign sheet 7 leaves 8 wood 9 stone 10 metal 11 lamp 13 lead/flat roof; aux > 0 = lit from inside that much"""
import numpy as np, json, os, zlib, struct
H = os.path.dirname(os.path.abspath(__file__)); SG = json.load(open(H + '/signs.json')) if os.path.exists(H + '/signs.json') else {}
rgb = lambda c: np.array([int(c[i:i + 2], 16) / 255 for i in (0, 2, 4)]); hx = lambda v: ''.join('%02x' % int(np.clip(round(x * 255), 0, 255)) for x in v)
def sh(c, k): v = rgb(c) * k; return hx(v)                                     # lighter / darker
def mx(a, b, t): return hx(rgb(a) * (1 - t) + rgb(b) * t)
RX = lambda d: np.array([[1, 0, 0], [0, np.cos(np.radians(d)), -np.sin(np.radians(d))], [0, np.sin(np.radians(d)), np.cos(np.radians(d))]])
RY = lambda d: np.array([[np.cos(np.radians(d)), 0, np.sin(np.radians(d))], [0, 1, 0], [-np.sin(np.radians(d)), 0, np.cos(np.radians(d))]])
RZ = lambda d: np.array([[np.cos(np.radians(d)), -np.sin(np.radians(d)), 0], [np.sin(np.radians(d)), np.cos(np.radians(d)), 0], [0, 0, 1]])
def face(V, N, F): # turn every triangle to look the way its corners' normals do
    F = np.array(F); n = np.cross(V[F[:, 2]] - V[F[:, 0]], V[F[:, 1]] - V[F[:, 0]]); f = np.sum(n * N[F].sum(1), 1) < 0; F[f] = F[f][:, ::-1]; return F
class Mesh:
    def __init__(s, seed=1): s.V, s.N, s.C, s.U, s.K, s.F = [], [], [], [], [], []; s.n = 0; s.kind = 0; s.aux = 0.; s.A = np.eye(3); s.o = np.zeros(3); s.rng = np.random.default_rng(seed); s.st = []
    def push(s, x=0, y=0, z=0, ry=0, rx=0, rz=0, sc=1.): s.st.append((s.A.copy(), s.o.copy())); s.o = s.o + s.A @ np.array([x, y, z], float); s.A = s.A @ RY(ry) @ RX(rx) @ RZ(rz) * sc; return s
    def pop(s): s.A, s.o = s.st.pop(); return s
    def add(s, V, F, c, N=None, U=None):
        V = np.asarray(V, float); F = np.asarray(F, int).reshape(-1, 3); c = rgb(c) if isinstance(c, str) else np.asarray(c, float)
        if N is None:
            V = V[F].reshape(-1, 3); U = np.asarray(U, float)[F].reshape(-1, 2) if U is not None else None; F = np.arange(len(V)).reshape(-1, 3)
            n = np.cross(V[F[:, 2]] - V[F[:, 0]], V[F[:, 1]] - V[F[:, 0]]); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12); N = np.repeat(n, 3, 0)
        V = V @ s.A.T + s.o; N = np.asarray(N, float) @ s.A.T; N = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
        s.V.append(V); s.N.append(N); s.C.append(np.tile(c, (len(V), 1)) if c.ndim == 1 else c); s.U.append(np.zeros((len(V), 2)) if U is None else np.asarray(U, float)); s.K.append(np.tile([float(s.kind), s.aux], (len(V), 1))); s.F.append(F + s.n); s.n += len(V)
    # clockwise = front, seen from outside
    def quad(s, a, b, c, d, col, uv=None): # corners clockwise seen from the front
        s.add([a, b, c, d], [(0, 1, 2), (0, 2, 3)], col, None, uv)
    def box(s, c, d, col, b=0., skip='', kind=None):
        k = s.kind; s.kind = k if kind is None else kind; c = np.array(c, float); h = np.array(d, float) / 2; b = min(b, h.min() * .8)
        S = [(0, 1), (0, -1), (1, 1), (1, -1), (2, 1), (2, -1)]; nm = 'x X y Y z Z'.split(); nm = ['+x', '-x', '+y', '-y', '+z', '-z']; V, N, F, U = [], [], [], []; idx = {}
        for (a, sg), q in zip(S, nm):
            if q in skip.split(): continue
            u, v = (a + 1) % 3, (a + 2) % 3; P = []
            for su, sv in ((-1, -1), (1, -1), (1, 1), (-1, 1)): p = np.zeros(3); p[a] = sg * h[a]; p[u] = su * (h[u] - b); p[v] = sv * (h[v] - b); key = [0, 0, 0]; key[a] = sg; key[u] = su; key[v] = sv; idx[(a, tuple(key))] = len(V); P.append(len(V)); n = np.zeros(3); n[a] = sg; V.append(p); N.append(n); U.append((p[2] if a == 0 else p[0], p[2] if a == 1 else p[1]))
            F += [(P[0], P[2], P[1]), (P[0], P[3], P[2])] if sg > 0 else [(P[0], P[1], P[2]), (P[0], P[2], P[3])]
        if b > 0:
            for a in range(3):
                u, v = (a + 1) % 3, (a + 2) % 3
                for su in (-1, 1):
                    for sv in (-1, 1):
                        ks = []
                        for sa in (-1, 1): key = [0, 0, 0]; key[a] = sa; key[u] = su; key[v] = sv; ks.append((idx.get((u, tuple(key))), idx.get((v, tuple(key)))))
                        if None in ks[0] + ks[1]: continue
                        (i, j), (k_, l) = ks; t = [(i, k_, l), (i, l, j)]; F += t if (su * sv) < 0 else [x[::-1] for x in t]
            for sx in (-1, 1):
                for sy in (-1, 1):
                    for sz in (-1, 1):
                        g = (sx, sy, sz); t = tuple(idx.get((a, g)) for a in range(3))
                        if None not in t: F.append(t[::-1] if sx * sy * sz > 0 else t)
        V, N = np.array(V), np.array(N); s.add(V + c, face(V, N, F), col, N, np.array(U) + [c[0] + c[2], c[1]]); s.kind = k
    def lathe(s, P, col, n=10, c=(0, 0, 0), smooth=True, axis=1):
        P = np.array(P, float); m = len(P); a = np.arange(n) * 2 * np.pi / n; V = np.array([[r * np.cos(t), y, r * np.sin(t)] for r, y in P for t in a]); d = np.gradient(P, axis=0); pn = np.c_[d[:, 1], -d[:, 0]]; pn /= np.maximum(np.linalg.norm(pn, axis=1, keepdims=True), 1e-9); N = np.array([[pn[i, 0] * np.cos(t), pn[i, 1], pn[i, 0] * np.sin(t)] for i in range(m) for t in a]); F = []
        for j in range(m - 1):
            for i in range(n): x, y = j * n + i, j * n + (i + 1) % n; F += [(x, y + n, x + n), (x, y, y + n)]
        if axis == 2: V, N = V[:, [0, 2, 1]] * [1, 1, -1], N[:, [0, 2, 1]] * [1, 1, -1]
        if axis == 0: V, N = V[:, [1, 0, 2]] * [1, -1, 1], N[:, [1, 0, 2]] * [1, -1, 1]
        s.add(V + np.array(c, float), F, col, N if smooth else None)
    def ball(s, c, r, col, n=8, m=6): r = np.broadcast_to(np.array(r, float), 3); a = np.pi * np.arange(m + 1) / m; s.st.append((s.A.copy(), s.o.copy())); s.o = s.o + s.A @ np.array(c, float); s.A = s.A @ np.diag(r); s.lathe([(np.sin(t), -np.cos(t)) for t in a], col, n); s.pop()
    def tube(s, P, r, col, n=5, closed=False):
        P = np.array(P, float); m = len(P); D = (np.roll(P, -1, 0) - np.roll(P, 1, 0)) if closed else np.gradient(P, axis=0); D /= np.maximum(np.linalg.norm(D, axis=1, keepdims=True), 1e-9); r = np.broadcast_to(r, m); u = np.array([0, 1., 0]) if abs(D[0][1]) < .9 else np.array([1., 0, 0]); V, N, F = [], [], []
        for i in range(m):
            x = np.cross(D[i], u); x /= max(np.linalg.norm(x), 1e-9); u = np.cross(x, D[i])
            for j in range(n): q = np.cos(2 * np.pi * j / n) * x + np.sin(2 * np.pi * j / n) * u; V.append(P[i] + q * r[i]); N.append(q)
        for i in range(m if closed else m - 1):
            for j in range(n): a, b, c, d = i * n + j, i * n + (j + 1) % n, (i + 1) % m * n + (j + 1) % n, (i + 1) % m * n + j; F += [(a, c, b), (a, d, c)]
        if not closed: F += [(0, j, j + 1) for j in range(1, n - 1)] + [((m - 1) * n, (m - 1) * n + j + 1, (m - 1) * n + j) for j in range(1, n - 1)]
        V, N = np.array(V), np.array(N); s.add(V, face(V, N, F), col, N)
    def poly(s, P, z0, z1, col, side=True, back=False): # shape in XY pushed from z0 (street side) to z1
        P = np.array(P, float); n = len(P); ar = np.sum(P[:, 0] * np.roll(P[:, 1], -1) - np.roll(P[:, 0], -1) * P[:, 1]); P = P if ar > 0 else P[::-1]; V = np.r_[np.c_[P, np.full(n, z0)], np.c_[P, np.full(n, z1)]]; F = [(0, i, i + 1) for i in range(1, n - 1)]
        if side: F += [t for i in range(n) for t in ((i, n + i, n + (i + 1) % n), (i, n + (i + 1) % n, (i + 1) % n))]
        if back: F += [(n, n + i + 1, n + i) for i in range(1, n - 1)]
        s.add(V, F, col, None, V[:, :2])
    def prof(s, P, x0, x1, col, caps=True): # moulding: profile [(z, y)...] listed from the top round the street side to the bottom, run along X
        P = np.array(P, float); n = len(P)
        for i in range(n - 1):
            (z0, y0), (z1, y1) = P[i], P[i + 1]; s.quad((x0, y0, z0), (x0, y1, z1), (x1, y1, z1), (x1, y0, z0), col, [(x0, y0), (x0, y1), (x1, y1), (x1, y0)])
        if caps:
            for x, sg in ((x0, -1), (x1, 1)): F = [(0, i + 1, i) if sg < 0 else (0, i, i + 1) for i in range(1, n - 1)]; s.add([(x, y, z) for z, y in P], F, col); 
    def sign(s, n, x, y, w, z, ht=None, back=None, ry=0): # a board from the sheet, centred at x,y, facing the street
        a = SG[n]; ht = ht or w / a[4]; k = s.kind; s.kind = 6; s.push(x, y, z, ry); hw, hh = w / 2, ht / 2
        s.quad((-hw, -hh, 0), (hw, -hh, 0), (hw, hh, 0), (-hw, hh, 0), 'ffffff', [(a[2], a[3]), (a[0], a[3]), (a[0], a[1]), (a[2], a[1])])
        if back: s.kind = 0; s.box((0, 0, back / 2 + .001), (w, ht, back), '2a2c30', skip='-z')
        s.pop(); s.kind = k; return ht
    def wall(s, x0, x1, y0, y1, holes, col, kind, seed=0., step=.8, z=0.):
        xs = {x0, x1}; ys = {y0, y1}
        for a, b, c, d in holes: xs |= {max(a, x0), min(b, x1)}; ys |= {max(c, y0), min(d, y1)}
        def fill(v):
            v = sorted(v); o = [v[0]]
            for q in v[1:]:
                if q - o[-1] < 1e-4: continue
                n = max(1, int(np.ceil((q - o[-1]) / step))); o += list(np.linspace(o[-1], q, n + 1)[1:])
            return o
        X, Y = fill(xs), fill(ys); V = [(x, y, z) for y in Y for x in X]; W = len(X); F = []
        for j in range(len(Y) - 1):
            for i in range(W - 1):
                cx, cy = (X[i] + X[i + 1]) / 2, (Y[j] + Y[j + 1]) / 2
                if any(a < cx < b and c < cy < d for a, b, c, d in holes): continue
                p = j * W + i; F += [(p, p + 1, p + W + 1), (p, p + W + 1, p + W)]
        k = s.kind; s.kind = kind; s.add(V, F, col, np.tile([0, 0, -1.], (len(V), 1)), [(x + seed, y) for x, y, _ in V]); s.kind = k
    def arrays(s): return [np.concatenate(q) for q in (s.V, s.N, s.C, s.U, s.K, s.F)]
# ------------------------------------------------------------------ plants: pointed leaves and five-petalled flowers over a dark heart
def _un(v): v = np.asarray(v, float); return v / max(np.linalg.norm(v), 1e-9)
def leafb(m, p, d, n, L, W, col, both=True, drop=.25): # one folded leaf from p along d; n is the way it is lit
    p, d, n = np.asarray(p, float), _un(d), _un(n); s = np.cross(d, n); s = _un(s) if np.linalg.norm(s) > 1e-3 else np.array([1., 0, 0]); u = np.cross(s, d); mid = p + d * L * .46
    V = [p, mid - s * W * .5 + u * W * .20, p + d * L - np.array([0, drop * L, 0]), mid + s * W * .5 + u * W * .20, mid - np.array([0, drop * L * .2, 0])]; F = [(0, 1, 4), (4, 1, 2), (0, 4, 3), (4, 2, 3)]; F = F + [(a, c, b) for a, b, c in F] if both else F
    N = [_un(n - s * .0), _un(n - s * .45), _un(n + d * .3), _un(n + s * .45), n]; m.add(V, F, col, N)
def bloom(m, p, n, r, col, heart='f0c14a', k=5): # flower head looking along n
    p, n = np.asarray(p, float), _un(n); t = np.cross(n, [0, 1., .1]); t = _un(t); b = np.cross(n, t); V, F, C = [p + n * r * .02], [], []; o = m.rng.uniform(0, 6.283)
    for i in range(k):
        a = o + i * 2 * np.pi / k; q = len(V); [V.append(p + (t * np.cos(a + e) + b * np.sin(a + e)) * r * f + n * r * h) for e, f, h in ((-.46, .74, .10), (0, 1., .16), (.46, .74, .10))]; F += [(0, q, q + 1), (0, q + 1, q + 2)]
    F = F + [(a, c, b) for a, b, c in F]; nn = [n] + [_un(n + (np.asarray(v) - p) / r * .35) for v in V[1:]]; c0 = rgb(col); C = [c0 * .80] + [c0 * (1. if i % 3 == 1 else .93) for i in range(3 * k)]; m.add(V, F, np.array(C), nn)
    V = [p + n * r * .24] + [p + (t * np.cos(a) + b * np.sin(a)) * r * .24 + n * r * .08 for a in np.arange(5) * 2 * np.pi / 5]; F = [(0, i, i % 5 + 1) for i in range(1, 6)]; m.add(V, F + [(a, c, b) for a, b, c in F], heart, [n] * 6)
def plant(m, c, r, greens, seed, n=40, cols=(), nb=0, k=(1, 1, 1), size=.42, br=.045, trail=0., heart=True): # a mound of leaves, with nb flowers sat on it
    q = np.random.default_rng(seed); kd, ax = m.kind, m.aux; m.kind = 7; c = np.asarray(c, float); k = np.asarray(k, float); m.aux = 0.
    if heart: m.ball(c, r * k * .66, sh(greens[0], .58), 8, 5)
    m.aux = 1.; ga = np.pi * (3 - 5 ** .5)
    for i in range(n):
        y = 1 - 1.55 * (i + .5) / n; a = i * ga + q.uniform(-.25, .25); h = max(1 - y * y, 0) ** .5; o = np.array([np.cos(a) * h, y, np.sin(a) * h]); p = c + o * r * k * q.uniform(.52, .84); L = r * size * q.uniform(.8, 1.25); out = _un(o / k); d = _un(out * .55 + np.array([o[0], 0, o[2]]) * .7 + q.normal(0, .30, 3) + [0, .15 - trail * max(0, .5 - y), 0]); g = rgb(greens[q.integers(len(greens))]) * (.80 + .28 * (y + .55) / 1.55) * q.uniform(.94, 1.06); leafb(m, p, d, _un(out + [0, .5, 0]), L, L * .62, hx(np.clip(g, 0, 1)))
    for i in range(nb):
        y = 1 - 1.35 * (i + .5) / nb; a = i * ga * 1.7 + q.uniform(-.3, .3); h = max(1 - y * y, 0) ** .5; o = np.array([np.cos(a) * h, y, np.sin(a) * h]); out = _un(o / k + [0, .25, 0]); bloom(m, c + o * r * k * q.uniform(.98, 1.12), _un(out + q.normal(0, .22, 3)), br * q.uniform(.8, 1.2), cols[q.integers(len(cols))])
    m.kind, m.aux = kd, ax
def ivyleaf(m, W, z, greens, seed, n, L=.17): # W(q) gives a spot on the wall; leaves hang down over one another like tiles
    q = np.random.default_rng(seed); kd, ax = m.kind, m.aux; m.kind = 7; m.aux = 1.; P = sorted([W(q) for _ in range(n)], key=lambda p: p[1])
    for x, y in P: l = L * q.uniform(.7, 1.25); a = q.normal(0, .55); t = q.uniform(0, 1); leafb(m, (x, y, z - .015 - .05 * t), (np.sin(a), -np.cos(a), -.30), (np.sin(a) * .5, .35, -1), l, l * .95, hx(np.clip(rgb(greens[q.integers(len(greens))]) * (.72 + .36 * t), 0, 1)), False, .05)
    m.kind, m.aux = kd, ax
def shade(V, N, F, extra=None, rays=40, reach=1.6): # baked soft shade, ground included
    import trimesh; from trimesh.ray.ray_pyembree import RayMeshIntersector
    g = 60.; GV = np.array([(-g, 0, -g), (g, 0, -g), (g, 0, g), (-g, 0, g)]); VV = np.r_[V, GV + [0, -.004, 0]]; FF = np.r_[F, np.array([(0, 1, 2), (0, 2, 3)]) + len(V)]
    if extra is not None: FF = np.r_[FF, extra[1] + len(VV)]; VV = np.r_[VV, extra[0]]
    it = RayMeshIntersector(trimesh.Trimesh(VV, FF, process=False)); key = np.round(np.c_[V * 100, N * 8]).astype(int); _, i0, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); P, Q = V[i0], N[i0]; inv = inv.ravel()
    n = rays; k = np.arange(n) + .5; z = np.sqrt(1 - k / n); r = np.sqrt(k / n); th = np.pi * (3 - 5 ** .5) * k; L = np.stack([r * np.cos(th), r * np.sin(th), z], 1); up = np.where(np.abs(Q[:, 1:2]) < .9, [[0, 1., 0]], [[1., 0, 0]]); t = np.cross(up, Q); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9); b = np.cross(Q, t); out = np.ones(len(P))
    for s0 in range(0, len(P), 20000):
        q = slice(s0, s0 + 20000); D = (L[None, :, 0:1] * t[q][:, None] + L[None, :, 1:2] * b[q][:, None] + L[None, :, 2:3] * Q[q][:, None]).reshape(-1, 3); O = np.repeat(P[q] + Q[q] * .006, n, 0); loc, ri, _ = it.intersects_location(O, D, multiple_hits=False); d = np.full(len(O), 1e9); d[ri] = np.linalg.norm(loc - O[ri], axis=1); occ = np.clip(1 - d / reach, 0, 1).reshape(-1, n).mean(1); out[q] = 1 - occ
    return out[inv]
def pack(parts, path): # {name: {'a': Mesh surfaces...}}  each part: dict of surface -> (V,N,C,A,U,K,F)
    blobs, idx, off = [], {}, 0
    for n, d in parts.items():
        raw, e = b'', {}
        for sf, (V, N, C, A, U, K, F) in d.items():
            V, N, C, A, U, K, F = weld(V, N, C, A, U, K, F)
            for k, a in (('V', (np.round(V * 2048) / 2048).astype('<f4')), ('N', (np.round(N * 64) / 64).astype('<f4')), ('C', np.round(np.clip(np.c_[C, A], 0, 1) * 255).astype('u1')), ('U', (np.round(U * 4096) / 4096).astype('<f4')), ('K', np.round(np.c_[K[:, 0], K[:, 1] * 100, K[:, 0] * 0, K[:, 0] * 0]).astype('u1')), ('I', F.astype('<i4'))): b = np.ascontiguousarray(a).tobytes(); e[sf + k] = [len(raw), len(b)]; raw += b
        z = zlib.compress(raw, 9); idx[n] = dict(o=off, z=len(z), n=len(raw), a=e); off += len(z); blobs.append(z)
    j = json.dumps(idx, separators=(',', ':')).encode()
    with open(path, 'wb') as f: f.write(struct.pack('<I', len(j))); f.write(j); [f.write(b) for b in blobs]
    print(os.path.basename(path), len(parts), 'parts', round(off / 1e6, 2), 'MB')
def weld(V, N, C, A, U, K, F):
    k = np.round(np.c_[V * 2000, N * 60, C * 255, A * 40, U * 800, K * 50]).astype(np.int64); _, i, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); F = inv[F]; F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]; return V[i], N[i], C[i], A[i], U[i], K[i], F
