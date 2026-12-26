"""Lays a townsperson's face onto Aethel's own: same skull width, eye line, cheekbones, jaw and chin, so everybody belongs in the same world.
The drawn lines, expressions and hairline ride along. Women get a softer, shorter jaw, a smaller nose and taller eyes."""
import os, json, struct, zlib, numpy as np, trimesh; from scipy.spatial import cKDTree; from mathutils import Vector; from mathutils.bvhtree import BVHTree
HERO = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/hero/hero.bin'; ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)); g1 = lambda v, c, s: np.exp(-((v - c) / s) ** 2)
K = 1.02 * 1.13; CHIN = -.0907
def local(p): # his height and depth in the game -> the space heads are modelled in (eyes near the origin, before the figure is drawn up)
    p = np.array(p, float); return np.c_[p[:, 0] / K, (1.5389 + (p[:, 1] - 1.4969) / 1.02 + .03 - 1.535) / 1.13 - .133, ((p[:, 2] + .01434) / 1.02 - .01034 - .010) / 1.13 + .010]
def hero():
    f = open(HERO, 'rb'); n = struct.unpack('<I', f.read(4))[0]; J = json.loads(f.read(n)); r = zlib.decompress(f.read()); p = 0
    for e in J['parts']:
        nv = e['nv']; V = np.frombuffer(r, '<f4', nv * 3, p).reshape(-1, 3); p += nv * 88; T = np.frombuffer(r, '<i4', e['ni'], p).reshape(-1, 3); p += e['ni'] * 4 + e['nm'] * nv * 12
        if e['name'] == 'skin': return V.astype(float), T.astype(int)
def loops(V, T): # edges of the holes, in order
    inv, rep = (lambda a: (np.asarray(a[1]), np.asarray(a[0])))(trimesh.grouping.unique_rows(np.round(V, 5))); E = {}; nb = {}; seen = set(); out = []
    for f in inv[T]:
        for a, b in zip(f, np.roll(f, -1)): k = (min(a, b), max(a, b)); E[k] = E.get(k, 0) + 1
    for (a, b), c in E.items(): c == 1 and (nb.setdefault(a, []).append(b), nb.setdefault(b, []).append(a))
    for a in nb:
        if a in seen: continue
        L, c = [a], a; seen.add(a)
        while True:
            q = [b for b in nb[c] if b not in seen]
            if not q: break
            c = q[0]; seen.add(c); L.append(c)
        out.append(rep[L])
    return out
def lids(P, n=11): # one eye's edge, evenly along the upper and then the lower lid, inner corner first
    g = np.sign(P[:, 0].mean()); x = P[:, 0] * g; m = len(P); a, b = x.argmin(), x.argmax(); c1 = np.arange(a, a + ((b - a) % m) + 1) % m; c2 = np.arange(a, a - ((a - b) % m) - 1, -1) % m; up, lo = (c1, c2) if P[c1][:, 1].mean() > P[c2][:, 1].mean() else (c2, c1); o = []
    for c in (up, lo): d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P[c], axis=0), axis=1))]; t = np.linspace(0, d[-1], n); o.append(np.stack([np.interp(t, d, P[c][:, k]) for k in range(3)], 1))
    return np.r_[o[0], o[1][1:-1]]
lift = lambda p: p + np.c_[np.zeros(len(p)), .019 * ss(-.030, -.100, p[:, 1]) * ss(.060, -.030, p[:, 2]), np.zeros(len(p))] # the underside of the jaw comes up with the chin
def woman(p):
    p = np.array(p, float); y = p[:, 1]; e = np.exp(-((np.abs(p[:, 0]) - .0379) / .024) ** 4 - ((y + .0027) / .017) ** 4) * ss(-.04, -.06, p[:, 2]); q = p.copy()
    q[:, 1] += e * (y + .0042) * .17; q[:, 0] *= 1 - .105 * ss(-.030, -.078, y) * ss(.03, -.03, p[:, 2]); lo = np.clip(-y - .045, 0, 1); q[:, 1] += lo * .085; q[:, 2] += (.0042 * g1(p[:, 0], 0, .011) * g1(y, -.034, .012) + .0012 * g1(p[:, 0], 0, .02) * g1(y, -.012, .02)) * (p[:, 2] < -.06); q[:, 0] *= .985; return q
def wrap(sex, V, D, F, rim, UV):
    """V every point of the head, D what each expression adds, F the face's triangles, rim its outer edge"""
    m = sex == 'male'; H, HT = hero(); H = local(H); top = H[:, 1] > local([[0, 1.500, 0]])[0, 1]; HT = HT[top[HT].all(1)]; hl = [H[q] for q in loops(H, HT)]; md = (lambda p: p) if m else woman; H2 = md(H)
    eye = lambda LL: {int(np.sign(q[:, 0].mean())): lids(q) for q in LL if len(q) > 12 and .012 < abs(q[:, 0].mean()) < .055 and -.030 < q[:, 1].mean() < .025 and q[:, 2].mean() < -.03}
    a, b = eye([V[q] for q in loops(V, F)]), eye([md(q) for q in hl]); src, dst = [a[1], a[-1]], [b[1], b[-1]]; print(sex, 'openings', *[(np.ptp(q[k], axis=0)[:2] * 1000 * K).round(1) for q in (a, b) for k in (1, -1)])
    u = np.unique(F); at = lambda x, y: (lambda d, i: (V[u][i] * (1 / (d + 1e-5))[:, None]).sum(0) / (1 / (d + 1e-5)).sum())(*cKDTree(UV[u]).query([x / 1024, y / 1024], 4)); my = 776 if m else 773; ny = 690 if m else 703; hw = 58 if m else 40
    mid = V[u][(np.abs(V[u][:, 0]) < .004) & (V[u][:, 2] < -.02)]; tip = at(512, ny - 26); near = mid[(mid[:, 1] < -.018) & (mid[:, 1] > -.050)]; tip = near[near[:, 2].argmin()] * [0, 1, 1]; low = mid[mid[:, 1].argmin()] * [0, 1, 1]; fr = lambda y: (lambda q: np.r_[0, y, np.interp(y, q[:, 1], q[:, 2])])(mid[np.argsort(mid[:, 1])][mid[np.argsort(mid[:, 1])][:, 2] < -.05])
    h = lambda *p: md(local([p]))[0]; mw = .0190 if m else .0160
    A = [(tip, h(0, 1.5771, -.1371)), (at(512, ny + 4) * [0, 1, 1], h(0, 1.5690, -.1285)), (fr(-.004 if m else -.008), h(0, 1.6128, -.1185)), (at(512 + hw, my + 1), h(-mw, 1.5499, -.1085)), (at(512 - hw, my + 1), h(mw, 1.5499, -.1085)), (at(512, my) * [0, 1, 1], h(0, 1.5499, -.1112)), (at(512, my + 28) * [0, 1, 1], h(0, 1.5449, -.1117)), (low, h(0, 1.5112, -.0950)), (fr(low[1] + .010), h(0, 1.5212, -.1040))]
    src += [np.array([p for p, _ in A])]; dst += [np.array([q for _, q in A])]; pick = rim[np.unique(np.linspace(0, len(rim) - 1, 90).astype(int))]; src += [V[pick]]; dst += [lift(V[pick])]; S, T_ = np.concatenate(src), np.concatenate(dst); keep = [i for i in range(len(S)) if i == 0 or np.linalg.norm(S[:i] - S[i], axis=1).min() > 6e-4]; S, T_ = S[keep], T_[keep]
    r = np.linalg.norm(S[:, None] - S[None], axis=2) - np.eye(len(S)) * 1e-7; Q = np.c_[np.ones(len(S)), S]; M = np.block([[r, Q], [Q.T, np.zeros((4, 4))]]); c = np.linalg.solve(M, np.r_[T_ - S, np.zeros((4, 3))]); go = lambda p: p + np.linalg.norm(p[:, None] - S[None], axis=2) @ c[:-4] + np.c_[np.ones(len(p)), p] @ c[-4:]
    lim = lambda p, q: q # the warp holds everywhere on the head; it is pinned round the edge
    W = go(V); print(sex, 'pins', len(S), 'worst mm', (np.linalg.norm(go(S) - T_, axis=1).max() * 1000).round(2))
    # then onto the surface itself
    tr = BVHTree.FromPolygons([Vector(v) for v in H2], [tuple(t) for t in HT]); C = md(local([[0, 1.578, -.030]]))[0]; dr, _ = cKDTree(V[rim]).query(V[u]); w = ss(.004, .034, dr); e = np.zeros((len(u), 3)); ok = np.zeros(len(u), bool)
    for k, i in enumerate(u):
        if w[k] <= 0: continue
        d = W[i] - C; L = np.linalg.norm(d); q = tr.ray_cast(Vector(C + d / L * .012), Vector(d / L), .2)
        if q[0] is not None and np.linalg.norm(np.array(q[0]) - W[i]) < .016: e[k] = np.array(q[0]) - W[i]; ok[k] = True
    t = cKDTree(W[u][ok]); d, i = t.query(W[u], 6); z = 1 / (d + 2e-4); z /= z.sum(1, keepdims=True); e = np.where(ok[:, None], e, (e[ok][i] * z[..., None]).sum(1)); t = cKDTree(W[u]); d, i = t.query(W[u], 14); z = np.exp(-(d / .0028) ** 2); z /= z.sum(1, keepdims=True); e = (e[i] * z[..., None]).sum(1) * w[:, None]; print(sex, 'onto him: mean mm', (np.linalg.norm(e, axis=1).mean() * 1000).round(2), 'most', (np.linalg.norm(e, axis=1).max() * 1000).round(1))
    d, i = t.query(W, 4); z = 1 / (d + 1e-5); z /= z.sum(1, keepdims=True); E = (e[i] * z[..., None]).sum(1); D2 = {k: go(V + x) - W for k, x in D.items()}; ys = [[tip[1], h(0, 1.5771, -.1371)[1]], [at(512, ny + 4)[1], h(0, 1.5690, -.1285)[1]], [at(512, my)[1], h(0, 1.5499, -.1112)[1]], [low[1], h(0, 1.5112, -.095)[1]], [a[1][:, 1].mean(), b[1][:, 1].mean()]]
    N = W + E; B = D2['blink'] # a shut eye must really be shut: the upper lid lands on the lower one
    for q in loops(V, F):
        if not (len(q) > 12 and .012 < abs(V[q][:, 0].mean()) < .055 and -.030 < V[q][:, 1].mean() < .025): continue
        o = lids(N[q], 25); up, lo = o[:25], np.r_[o[:1], o[25:], o[24:25]]; sh = lambda arc: (lambda d, i: (B[q][i] * (1 / (d + 1e-5))[..., None]).sum(1) / (1 / (d + 1e-5)).sum(1, keepdims=True))(*cKDTree(N[q]).query(arc, 2)); gap = (lo + sh(lo)) - (up + sh(up)); gap[:, 1] -= .0002; gap[[0, -1]] = 0; d, i = cKDTree(up).query(N); dl, _ = cKDTree(lo[2:-2]).query(N); k = ss(.0085, .0, d) * (d < dl); B += gap[i] * k[:, None]; print(sex, 'lid gap mm', (np.linalg.norm(gap, axis=1).max() * 1000).round(2))
    for q in loops(V, F): # at rest the lips touch all the way along
        c = N[q].mean(0)
        if abs(c[0]) > .006 or not -.075 < c[1] < -.045 or c[2] > -.06: continue
        P = N[q]; n = len(q); x0, x1 = P[:, 0].argmin(), P[:, 0].argmax(); c1 = np.arange(x0, x0 + ((x1 - x0) % n) + 1) % n; c2 = np.arange(x0, x0 - ((x0 - x1) % n) - 1, -1) % n; up, lo = (c1, c2) if P[c1][:, 1].mean() > P[c2][:, 1].mean() else (c2, c1); at_ = lambda c, x: np.stack([np.interp(x, P[c][:, 0], P[c][:, k]) for k in (1, 2)], 1); X = N[:, 0]; hi, lw = at_(up, X), at_(lo, X); mid_ = (hi + lw) / 2; mid_[:, 1] = np.minimum(hi[:, 1], lw[:, 1]); isup = np.linalg.norm(N[:, 1:] - hi, axis=1) < np.linalg.norm(N[:, 1:] - lw, axis=1); near = np.where(isup[:, None], hi, lw); k = ss(.006, .0, np.linalg.norm(N[:, 1:] - near, axis=1)) * (np.abs(X) < P[:, 0].max() + .001) * (N[:, 2] < -.05); isl = np.zeros(len(N), bool); isl[q[up]] = True; low_ = np.zeros(len(N), bool); low_[q[lo]] = True; near[isl] = hi[isl]; near[low_] = lw[low_]; k[isl | low_] = 1; print(sex, 'lips apart mm', (np.linalg.norm(hi - lw, axis=1)[q].max() * 1000).round(2)); N[:, 1:] += (mid_ - near) * k[:, None]
    return N, D2, np.array(sorted(ys))
