"""Visible skin only: neck, arms, hands, midriff and lower legs. The trunk is smoothed to a plain mannequin and anything clothes always hide is never exported."""
import sys; from wardrobe import *
def relax(V): # the scanned hand is stretched wide open: bring the fingers together and let them curl
    import body as B; V = V.copy(); un_ = lambda q: q / np.linalg.norm(q); st = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
    def turn(X, c, ax, an): ax = un_(ax); q = X - c; an = np.broadcast_to(an, len(X)); co, si = np.cos(an)[:, None], np.sin(an)[:, None]; return c + q * co + np.cross(ax, q) * si + ax * (q @ ax)[:, None] * (1 - co)
    for sd in 'lr':
        J = lambda n: B.joint(V, n); w = J(sd + '-hand'); f = np.array([[J(f'{sd}-finger-{i}-{k}') for k in (1, 2, 3, 4)] for i in (1, 2, 3, 4, 5)]); d = un_(f[2][3] - f[2][0]); palm = un_(np.cross(d, f[1][0] - f[4][0])) * (1 if sd == 'l' else -1); ids = np.where((np.linalg.norm(V - w, axis=1) < .24) & ((V - w) @ d > -.01))[0]; P = V[ids]
        best = np.full(len(P), 9.); who = np.zeros(len(P), int)
        for i in range(5):
            for a, b in zip(f[i][:-1], f[i][1:]): t = np.clip(((P - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); q = np.linalg.norm(P - a - (b - a) * t[:, None], axis=1); m = q < best; best[m] = q[m]; who[m] = i
        for i in range(1, 5):
            m = who == i; X = P[m]; g_ = f[i].copy(); e = g_[2] - g_[0]; e = un_(e - palm * (e @ palm)); d2 = un_(d - palm * (d @ palm)); an = np.arctan2(np.cross(e, d2) @ palm, e @ d2) * .86; k = st(-.012, .012, (X - g_[0]) @ e); X = turn(X, g_[0], palm, an * k); g_[1:] = turn(g_[1:], g_[0], palm, an)
            for j, am in enumerate((.75, 1.1, .8)): D = un_(g_[j + 1] - g_[j]); ax = np.cross(D, palm); c = (.10, .15, .20, .24)[i - 1] * am; X = turn(X, g_[j], ax, c * st(-.006, .006, (X - g_[j]) @ D)); g_[j + 1:] = turn(g_[j + 1:], g_[j], ax, c)
            P[m] = X
        m = who == 0; X = P[m]; e = un_(f[0][3] - f[0][1]); ax = np.cross(e, d); P[m] = turn(X, f[0][1], ax, .28 * st(-.008, .010, (X - f[0][1]) @ e)); V[ids] = P
    return V
def build(sex):
    V = relax(slim(sex)); bf = [f for f, g in zip(F, G) if g == 'body']; used = sorted({i for f in bf for i in f}); nb = {i: set() for i in used}
    for f in bf:
        for a, b in zip(f, f[1:] + f[:1]): nb[a].add(b); nb[b].add(a)
    arm = W[:, ARM['r'] + ARM['l']].sum(1); tor = [i for i in used if .60 < V[i, 1] < 1.37 and arm[i] < .3]; k = {i: list(nb[i]) for i in tor}
    allV = {}
    for key, X in (('base', V),): allV[key] = X.copy()
    def smooth(X):
        X = X.copy()
        for _ in range(60): Y = X.copy(); Y[tor] = [X[i] * .4 + X[k[i]].mean(0) * .6 for i in tor]; X = Y
        return X
    V = smooth(V); keep = []
    for f in bf:
        c = V[f].mean(0); hd = W[f, BN.index('head')].mean()
        if hd > .55 or c[1] > 1.535 and abs(c[0]) < .15: continue
        a = arm[f].mean() > .5
        if not a and .665 < c[1] < .985: continue # always under clothes
        if not a and c[1] < .035: continue
        keep.append(f)
    ids = sorted({i for f in keep for i in f}); r = {v: i for i, v in enumerate(ids)}; T = tris([[r[i] for i in f] for f in keep]); pt = Part()
    X = V[ids]; w_ = W[ids]; B_ = max((l for l in boundary([tuple(t) for t in T]) if X[l][:, 1].mean() > 1.45), key=len); p, w2 = resample(B_, 40, X, w_); up = [p]; n_ = len(X); e = np.zeros((40, len(BN))); e[:, BN.index('head')] = 1
    for h_, sc, k_ in ((1.565, .93, .55), (1.605, .62, 1.0)): c = p.mean(0); q = c + (p - c) * [sc, 0, sc]; q[:, 1] = h_; q[:, 2] += (h_ - 1.53) * .10; up.append(q)
    f = np.array(grid_faces(40, 3, True)); Vn = np.concatenate(up); f = f if (normals(Vn, f) * (Vn - Vn.mean(0)) * [1, 0, 1]).sum() > 0 else f[:, ::-1]; Wn = np.r_[w2, w2 * .45 + e * .55, e]
    pt.add(Vn, f, Wn, np.zeros((120, 2)), a=SK, b=SK, c=SK, kind=1, lay=LAYER['plain'])
    # finger creases and knuckles come from the source mesh; nails get their own tone
    pt.add(V[ids], T, W[ids], np.zeros((len(ids), 2)), a=SK, b=SK, c=SK, kind=1, lay=LAYER['plain']); return pt
if __name__ == '__main__':
    for sex in sys.argv[1:]: reset(); d = pack(build(sex), sex, True); np.savez(f'{OUT}/w_skin_{sex}.npz', **d); print('OK skin', sex, len(d['V']))
