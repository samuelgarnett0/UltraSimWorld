"""One good hand for everybody: the CC0 base hand opened out straight, smoothed, given real joints (three to a finger) and clean nails.
Hand space is the game's: fingers down -Y, thumb forward -Z, right palm facing -X, wrist joint at the origin. python handkit.py writes out/hand.npz"""
import numpy as np, trimesh
from scipy.sparse import coo_matrix, diags
FN = ['h', 'i', 'm', 'n', 'p'] # thumb, index, middle, ring, little; joints 1..3
un = lambda q: q / np.maximum(np.linalg.norm(q, axis=-1, keepdims=True), 1e-9)
st = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((np.asarray(x, float) - a) / (b - a), 0, 1))
def turn(X, c, ax, an): ax = un(ax); q = X - c; an = np.broadcast_to(an, len(X)); co, si = np.cos(an)[:, None], np.sin(an)[:, None]; return c + q * co + np.cross(ax, q) * si + ax * (q @ ax)[:, None] * (1 - co)
def lap(n, T): i = T[:, [0, 1, 2, 1, 2, 0]].ravel(); j = T[:, [1, 2, 0, 0, 1, 2]].ravel(); A = coo_matrix((np.ones(len(i)), (i, j)), (n, n)).tocsr(); A.data[:] = 1; return diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A
def seg_near(P, J, last=5): # nearest finger, and how far along it, for every point
    best = np.full(len(P), 9.); who = np.zeros(len(P), int)
    for i in range(5):
        for a, b in zip(J[i][:-1], J[i][1:]): t = np.clip(((P - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); q = np.linalg.norm(P - a - (b - a) * t[:, None], axis=1); m = q < best; best[m] = q[m]; who[m] = i
    return who
def base(size=.100):
    import body as B
    V = B.shape('male'); s = 'l'; J = lambda n: B.joint(V, n); w = J(s + '-hand'); F = np.array([[J(f'{s}-finger-{i}-{k}') for k in (1, 2, 3, 4)] for i in (1, 2, 3, 4, 5)])
    d = un(F[2][0] - w); ids = B.GR['body']; keep = ids[((V[ids] - w) @ d > -.55) & (np.linalg.norm(V[ids] - w, axis=1) < 2.8)]; ks = set(keep); fs = [f for f, g_ in zip(B.F, B.G) if g_ == 'body' and all(v in ks for v in f)]
    ac = un((F[1][0] - F[4][0]) - d * ((F[1][0] - F[4][0]) @ d)); nr = np.cross(ac, d); M = np.stack([-nr, -d, -ac], 0) # rows: x (back of the hand positive), y, z
    L = lambda p: (p - w) @ M.T * size; P = L(V[keep]); jn = np.array([[L(q) for q in f] for f in F]); ix = {v: i for i, v in enumerate(keep)}; T = np.array([(ix[f[0]], ix[f[k]], ix[f[k + 1]]) for f in fs for k in range(1, len(f) - 1)])
    if (P[:, 0] @ np.sign(P[:, 0])) and jn[0][3][0] > 0: P[:, 0] *= -1; jn[:, :, 0] *= -1; T = T[:, [0, 2, 1]]
    return P, T, jn
DIRS = [None, (-.06, -1, -.050), (-.05, -1, .010), (-.06, -1, .060), (-.08, -1, .125)] # where the straightened fingers point
def build(size=.092, thin=.93):
    P, T, jn = base(size); who = seg_near(P, jn); r = lambda q: np.linalg.norm(q)
    for i in range(1, 5): # take the bend out joint by joint, knuckle first
        m = who == i; X = P[m]; f = jn[i].copy(); D0 = un(np.array(DIRS[i], float))
        for k in range(3):
            D = un(f[k + 1] - f[k]); ax = np.cross(D, D0); s = np.linalg.norm(ax)
            if s < 1e-4: continue
            an = np.arctan2(s, D @ D0); X = turn(X, f[k], ax, an * st(-.008, .008, (X - f[k]) @ un(D + D0))); f[k + 1:] = turn(f[k + 1:], f[k], ax, an)
        P[m] = X; jn[i] = f
    A = lap(len(P), T); wr = st(.020, .034, P[:, 1])[:, None] # smooth, without shrinking
    for _ in range(5):
        for k in (.52, -.54): P = P + (A @ P - P) * k * (1 - wr)
    # slimmer: palm a touch thinner, fingers drawn in round their own bones
    who = seg_near(P, jn); Q = P.copy()
    for i in range(5):
        m = who == i; X = P[m]; best = np.full(len(X), 9.); c = X.copy()
        for a, b in zip(jn[i][:-1], jn[i][1:]):
            t = ((X - a) @ (b - a)) / ((b - a) @ (b - a)); t = np.clip(t, 0, 1.25 if b is jn[i][-1] else 1); q = a + (b - a) * t[:, None]; d = np.linalg.norm(X - q, axis=1); n = d < best; best[n] = d[n]; c[n] = q[n]
        D = un(jn[i][1] - jn[i][0]); g = st(-.004, .016, (X - jn[i][0]) @ D)[:, None]; tip = st(.0, 1., ((X - jn[i][2]) @ un(jn[i][3] - jn[i][2])) / np.linalg.norm(jn[i][3] - jn[i][2]))[:, None]
        Q[m] = X + (c - X) * g * (1 - thin * (1 - .10 * tip) * (1.0 if i else 1.02))
    P = Q; P, T = trimesh.remesh.subdivide_loop(P, T, 1); P = np.asarray(P); T = np.asarray(T)
    # ---- weights: one column for the hand, then three for each of thumb, index, middle, ring, little
    who = seg_near(P, jn); W = np.zeros((len(P), 16)); half = [.010, .0075, .0065]
    for i in range(5):
        m = who == i; X = P[m]; j = jn[i]; D = [un(j[k + 1] - j[k]) for k in range(3)]; bis = [D[0] if i else un(j[1] - j[0]), un(D[0] + D[1]), un(D[1] + D[2])]
        a = [st(-half[k], half[k], (X - j[k]) @ bis[k]) for k in range(3)]
        if i == 0: a[0] = st(-.012, .030, (X - j[0]) @ bis[0]) * st(-.020, -.032, X[:, 2]) # the ball of the thumb goes some of the way with it
        W[m, 1 + i * 3] = a[0] * (1 - a[1]); W[m, 2 + i * 3] = a[0] * a[1] * (1 - a[2]); W[m, 3 + i * 3] = a[0] * a[1] * a[2]; W[m, 0] = 1 - a[0]
    A = lap(len(P), T); fr = np.clip(1 - np.abs(P[:, 1] + .098) / .030, 0, 1)[:, None]; th = (W[:, 1:4].sum(1) > 0).astype(float)[:, None]; k = np.maximum(st(0, .6, fr), th * .7)
    for _ in range(4): W = W * (1 - k * .8) + (A @ W) * k * .8
    W /= W.sum(1, keepdims=True)
    # ---- which way every joint bends: a turn about its axis closes the hand
    ax = np.zeros((15, 3)); pos = np.zeros((15, 3)); palm = np.array([-1., 0, 0])
    for i in range(5):
        for k in range(3):
            pos[i * 3 + k] = jn[i][k]
            ax[i * 3 + k] = un(np.cross(un(jn[i][k + 1] - jn[i][k]), palm))
    q = un(np.cross(jn[0][2] - jn[0][1], jn[0][3] - jn[0][2])); d = un(jn[0][2] - jn[0][1]); ax[0:3] = un(np.cross(d, un(np.array([-.55, .0, .85])))); ax[1:3] = ax[0]
    # ---- nails: u across, v from the tip, on the back of each last joint
    UV = np.full((len(P), 2), 9.); who = seg_near(P, jn)
    for i in range(5):
        a, b = jn[i][2], jn[i][3]; D = un(b - a); up = un(np.cross(D, ax[i * 3 + 2])); up = -up if (up @ palm > 0 and i) else up
        if i == 0: up = -un(np.cross(ax[2], D))
        side = np.cross(D, up); m = (who == i) & ((P - a) @ D > 0); X = P[m]; h = (X - a) @ up; c = np.median(h); s_ = (X - a) @ side; w = np.abs(s_ - np.median(s_)).max(); t = ((X - a) @ D); u = np.c_[(s_ - (s_.max() + s_.min()) / 2) / w, (t.max() - t) / .012]; u[h < c - .001] = 9.; UV[m] = u
    N = np.zeros_like(P); n = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); [np.add.at(N, T[:, k], n) for k in range(3)]; N = un(N)
    if (P[T].mean(1) * n).sum() < 0: T = T[:, [0, 2, 1]]; N = -N
    return dict(V=P, N=N, T=T, W=W, UV=UV, pos=pos, axis=ax, tip=np.array([j[3] for j in jn]))
def fewer(V, T, n, err=.02): # a lighter order of the same corners
    import ctypes as ct, meshoptimizer.simplifier as ms; z, f, u = ct.c_size_t, ct.POINTER(ct.c_float), ct.POINTER(ct.c_uint); S = ms.lib.meshopt_simplify; S.restype = z; S.argtypes = [u, u, z, f, z, z, z, ct.c_float, ct.c_uint, f]
    p = np.ascontiguousarray(V, 'f4'); I = np.ascontiguousarray(T.ravel(), 'u4'); o = np.zeros(len(I), 'u4'); q = lambda x, t: x.ctypes.data_as(t); k = S(q(o, u), q(I, u), len(I), q(p, f), len(p), p.strides[0], n * 3, err, 0, None); return o[:k].reshape(-1, 3).astype(int)
BONES = [f'{f}{k}_{s}' for s in 'rl' for f in FN for k in (1, 2, 3)]; PARS = [f'ha_{s}' if k == 1 else f'{f}{k - 1}_{s}' for s in 'rl' for f in FN for k in (1, 2, 3)]
_h = {}
def hand(): # as saved
    if not _h: z = np.load(__file__.rsplit('/', 1)[0] + '/hand.npz'); _h.update({k: z[k] for k in z.files})
    return _h
def side(s, k=1., light=False): # vertices, faces, normals, weights, nails and joints of one hand, k: size
    h = hand(); m = np.array([1. if s == 'r' else -1., 1, 1]); t = h['T1' if light else 'T']; return h['V'] * m * k, (t if s == 'r' else t[:, [0, 2, 1]]), h['N'] * m, h['W'], h['UV'], h['pos'] * m * k
def rests(ha, k=1.): return {f'{FN[i // 3]}{i % 3 + 1}_{s}': np.asarray(ha[s]) + side(s, k)[5][i] for s in 'rl' for i in range(15)}
if __name__ == '__main__':
    d = build(); print(len(d['V']), len(d['T']), d['V'].min(0).round(3), d['V'].max(0).round(3)); print(d['pos'].round(3)); print(d['axis'].round(2)); d['T1'] = fewer(d['V'], d['T'], 4200); print('light', len(d['T1'])); np.savez(__file__.rsplit('/', 1)[0] + '/hand.npz', **d)
