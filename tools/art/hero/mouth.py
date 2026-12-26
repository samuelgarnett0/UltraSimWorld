"""Aethel's mouth. The jaw does the opening, the top lip hardly moves; inside: one clean band of teeth, a low tongue, a dark hollow, and drawn lip lines.
Run by hairpatch.py. Pieces in the 'eyes' surface, CUSTOM0 = (piece, u, v of the lip they hang from, side of the line); UV = (across -1..1, down 0..1). 5 hollow, 6 teeth, 7 tongue, 8 lip line, 9 line between clenched teeth."""
import numpy as np
R = lambda *a: np.array(a, float); at_ = R(0, 1.511, 0)
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
#          mouth down, jaw down (mm), teeth and tongue (shares of the gap), line heavier, line further forward (mm)
K = dict(A=(6.5, 11.0, .23, .44, .30, 0), I=(.4, 1.6, 1., 0, .05, 0), U=(1.2, 3.0, 0., .40, .10, 0), E=(1.6, 5.0, .42, .30, .15, 0), O=(5.5, 9.5, .13, .42, .30, 0), grin=(5.0, 8.0, .27, .46, .30, 0), grit=(2.4, 2.6, 1., 0, .20, 0), smile=(0, 0, 0, 0, 0, .3), smirk=(0, 0, 0, 0, 0, .3), sad=(0, 0, 0, 0, 0, .3))
def jaw(sk, nv, ni, nm, names):
    V = np.frombuffer(sk[:nv * 12], '<f4').reshape(-1, 3) - at_; C = np.frombuffer(sk[nv * 40:nv * 56], '<f4').reshape(-1, 4); a = nv * 88 + ni * 4; x, y, z = np.abs(V[:, 0]), V[:, 1], V[:, 2]
    lips = ss(.056, .041, y) * ss(.016, .037, y) * ss(.050, .025, x); rim = .0387 + np.clip(x - .024, 0, 1) * .5; hinge = np.clip((-z - .012) / .080, 0, 1); drop = ss(0, .024, rim - y) * hinge; f = C[:, 0] == 0; out = [sk[:a]]
    for i, k in enumerate(names):
        m = np.frombuffer(sk[a + i * nv * 12:a + (i + 1) * nv * 12], '<f4').reshape(-1, 3).copy()
        if k in K: m[f, 1] -= ((lips * K[k][0] + drop * K[k][1]) * .001)[f]
        out.append(m.astype('<f4').tobytes())
    r = b''.join(out); s, (A, _, Am), (B, _, Bm) = edge(r, nv, ni, nm) # shut mouths: the lips meet, they do not slide past each other
    for k in ('smile', 'smirk', 'sad'):
        i = list(names).index(k); g = A + Am[i] - B - Bm[i]; g[g[:, 1] > 0] = 0; m = np.frombuffer(r[a + i * nv * 12:a + (i + 1) * nv * 12], '<f4').reshape(-1, 3).copy(); w = np.where(f & (y < .03885) & (x < .022) & (z < -.09), ss(.026, .0375, y), 0)
        for c in (1, 2): m[:, c] += np.interp(V[:, 0], B[:, 0], g[:, c]) * w
        out[1 + i] = m.astype('<f4').tobytes()
    return b''.join(out)
def edge(sk, nv, ni, nm): # the lip loop: upper and lower, evenly spaced across, with where each spot goes for every shape
    V = np.frombuffer(sk[:nv * 12], '<f4').reshape(-1, 3) - at_; U = np.frombuffer(sk[nv * 24:nv * 32], '<f4').reshape(-1, 2); C = np.frombuffer(sk[nv * 40:nv * 56], '<f4').reshape(-1, 4); T = np.frombuffer(sk[nv * 88:nv * 88 + ni * 4], '<i4').reshape(-1, 3); M = np.frombuffer(sk[nv * 88 + ni * 4:], '<f4').reshape(nm, nv, 3)
    T = T[(C[T, 0] == 0).all(1)]; _, first, inv = np.unique(np.round(V * 20000).astype(int), axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); E = np.sort(inv[np.r_[T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]], 1); u, c = np.unique(E, axis=0, return_counts=True); b = first[np.unique(u[c == 1])]
    b = b[(V[b, 1] > .035) & (V[b, 1] < .042) & (np.abs(V[b, 0]) < .025) & (V[b, 2] < -.09)]; lo, hi = b[np.argmin(V[b, 0])], b[np.argmax(V[b, 0])]; mid = V[lo, 1]; rest = b[(b != lo) & (b != hi)]; out = []
    s = np.sin(np.linspace(-1, 1, 49) * np.pi / 2) # closer together at the corners
    for q in (rest[V[rest, 1] > mid], rest[V[rest, 1] < mid]):
        q = np.r_[lo, q[np.argsort(V[q, 0])], hi]; D = np.c_[V[q], U[q], M[:, q].transpose(1, 0, 2).reshape(len(q), -1)]; l = np.r_[0, np.cumsum(np.hypot(*np.diff(V[q][:, :2], axis=0).T))]; l = l / l[-1] * 2 - 1; X = np.stack([np.interp(s, l, D[:, j]) for j in range(D.shape[1])], 1)
        for _ in range(2): X[1:-1] = X[1:-1] * .5 + (X[:-2] + X[2:]) * .25 # the drawn line flows, however few corners the skin has
        out.append((X[:, :3], X[:, 3:5], X[:, 5:].reshape(len(s), nm, 3).transpose(1, 0, 2)))
    return s, out[0], out[1]
def pieces(sk, nv, ni, nm, names, old, eo):
    s, (A, Au, Am), (B, Bu, Bm) = edge(sk, nv, ni, nm); n = len(s); val = lambda j: np.array([K.get(k, (0,) * 6)[j] for k in names])[:, None]; up = R(0, 1, 0); bk = R(0, 0, 1); V, UV, C, M, T = [], [], [], [], []; at = 0; ones = np.ones(n)
    def sheet(rows, piece): # rows: (points, uv of the lip, moves, side, how far down)
        nonlocal at
        for P, u, m, w, t in rows: V.append(P); UV.append(np.c_[s, ones * t]); C.append(np.c_[ones * piece, u, ones * w]); M.append(m)
        g = np.arange(len(rows) * n).reshape(len(rows), n) + at; q = np.stack([g[:-1, :-1], g[1:, :-1], g[1:, 1:], g[:-1, 1:]], -1).reshape(-1, 4); T.append(np.r_[q[:, [0, 1, 2]], q[:, [0, 2, 3]]]); at += len(rows) * n
    sheet([(A * (1 - r) + B * r + up * (.0007 * (1 - 2 * r)) + bk * (.0003 + .0019 * np.sin(np.pi * r) ** .5), Au if r < .5 else Bu, Am * (1 - r) + Bm * r, 0, r) for r in np.linspace(0, 1, 11)], 5)
    # everything in there is shallow, so the pen passes (ink.gdshaderinc) find no steps to scratch at
    gap = Am - Bm; pt = np.sqrt(np.clip(1 - np.abs(s) ** 9, 0, 1))[:, None]; tk = A * R(.985, 1, 1) + bk * .0008; hang = lambda f: Am - val(2)[:, None] * f * pt[None] * gap
    sheet([(tk + up * .0016, Au, Am, 0, 0)] + [(tk, Au, hang(f), 0, f) for f in (.0, .3, .6, .85, 1.)], 6)
    pk = np.sqrt(np.clip(1 - np.abs(s) ** 2.2, 0, 1))[:, None]; at_s = lambda X: np.apply_along_axis(lambda q: np.interp(s * .80, s, q), -2, X); tg = at_s(B) + bk * .0007; tm = at_s(Bm); lift = lambda f: tm + val(3)[:, None] * at_s(gap) * pk[None] * f
    sheet([(tg - up * .0020, Bu, tm, 0, 1)] + [(tg - up * .0006, Bu, lift(f), 0, 1 - f) for f in (0, .35, .7, .9, 1.)], 7)
    # lip lines: pointed at the ends, a touch finer in the middle
    ext = np.maximum(np.abs(s) - .93, 0) / .07; f = ss(1.0, .80, np.abs(s)) * (.62 + .38 * ss(.12, .55, np.abs(s))); f = f[:, None]; tip = np.c_[np.sign(s) * ext * .0014, ext * .00015, ext * .0004]; h5 = val(4)[:, None] * .001 * f[None] * up; h6 = -val(5)[:, None] * .001 * bk
    P = A + tip - bk * .0006; over = up - bk * 3.3; h7 = val(4)[:, None] * .001 * f[None] * over # the top lip juts out over the edge, and the line lies along it
    sheet([(P + over * .00042 * f, Au, Am + h7 + h6, f[:, 0], 0), (P + (over * .00020 + up * .0) * f, Au, Am + h7 * .5 + h6, f[:, 0] * .5, .3), (P - up * .00022 * f, Au, Am + h6, -f[:, 0] * .5, 1)], 8)
    f2 = ss(1.0, .70, np.abs(s))[:, None]; P = B - bk * .00040; sheet([(P + up * .00020 * f2, Bu, Bm + h6, f2[:, 0] * .3, 0), (P - up * .00022 * f2, Bu, Bm - h5 * .35 + h6, -f2[:, 0] * .5, 1)], 8)
    gi = names.index('grit'); cm = Am.copy(); cm[gi] = (Am[gi] * .52 + Bm[gi] * .48) - bk * .0024; f3 = ss(1., .6, np.abs(s))[:, None]; P = tk * R(.97, 1, 1) + bk * .0008; sheet([(P + up * .00020 * f3, Au, cm, f3[:, 0] * .6, 0), (P - up * .00020 * f3, Au, cm, -f3[:, 0] * .6, 1)], 9)
    V, UV, C, T = (np.concatenate(q) for q in (V, UV, C, T)); M = np.concatenate(M, 1)
    # what is there already, without the mouth it had
    n0, i0 = eo['nv'], eo['ni']; o = 0; F = []
    for c, t in ((3, '<f4'), (3, '<f4'), (2, '<f4'), (2, '<f4'), (4, '<f4'), (4, '<i4'), (4, '<f4')): F.append(np.frombuffer(old, t, n0 * c, o).reshape(-1, c)); o += n0 * c * 4
    To = np.frombuffer(old, '<i4', i0, o).reshape(-1, 3); o += i0 * 4; Mo = np.frombuffer(old, '<f4', nm * n0 * 3, o).reshape(nm, n0, 3); keep = (F[4][:, 0] != 1) & (F[4][:, 0] < 5); new = np.cumsum(keep) - 1; To = new[To[keep[To].all(1)]]; m = keep.sum(); head = F[5][keep][0], F[6][keep][0]; k = len(V)
    N = np.tile(R(0, 0, -1), (k, 1)); G = [np.r_[F[0][keep], V + at_], np.r_[F[1][keep], N], np.r_[F[2][keep], UV], np.r_[F[3][keep], UV], np.r_[F[4][keep], C], np.r_[F[5][keep], np.tile(head[0], (k, 1))], np.r_[F[6][keep], np.tile(head[1], (k, 1))]]
    b = b''.join(a.astype(t).tobytes() for a, t in zip(G, ('<f4',) * 5 + ('<i4', '<f4'))) + np.r_[To, T + m].astype('<i4').tobytes() + b''.join(np.r_[Mo[i][keep], M[i]].astype('<f4').tobytes() for i in range(nm)); eo.update(nv=int(m + k), ni=int((len(To) + len(T)) * 3)); print('mouth', k, 'corners'); return b
