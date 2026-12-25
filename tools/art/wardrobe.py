"""Every garment in the game: how it is cut, how it hangs, and the bits sewn on. python wardrobe.py <sex> <name...> writes art/out/w_<name>_<sex>.npz"""
import sys, os, time
from cloth import *
OUT = os.environ.get('ART_OUT', '/home/user/art/out')
ss = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((x - a) / (b - a), 0, 1))
TOPS = ['tee', 'hoodie', 'track', 'shirt', 'bomber', 'tank', 'jumper', 'coat', 'polo', 'blazer', 'football', 'tabard', 'crop', 'puffer']
LEGS = ['jeans', 'joggers', 'cargo', 'shorts', 'suit', 'mini', 'long', 'ripped', 'leggings']
LAYER = {n: i for i, n in enumerate(TOPS + LEGS + ['trainers', 'hightops', 'boots', 'smart', 'sliders'] + ['hat', 'hair', 'plain'])}
A, B2, WHITE, DARK, METAL, LG, SK = 0, 1, 2, 3, 4, 5, 9 # palette slots: top, top2, white, dark, metal, legs, skin
SKIRTS = ('mini', 'long')
def simulate(n, sex):
    neckpin = lambda P: ss(1.40, 1.45, P[:, 1]) * ss(.13, .09, np.abs(P[:, 0])); hem = lambda y: (lambda P: (P[:, 1] < y) & (armt(P, sex) < .1))
    cuff = lambda L: (lambda P: ss(L - .045, L - .035, armt(P, sex))); ribs = lambda y, L: (lambda P: np.maximum(cuff(L)(P), hem(y)(P) * 1.0))
    base = lambda L, y, nk, **k: cut(sex, [c_sleeve(sex, L), c_torso_hem(sex, y), nk], **k); F_ = 14 * .001
    if n == 'tee': return drape(base(.20, .885, c_neck()), sex, .010, .075, neckpin, fat=F_)
    if n == 'football': return drape(base(.23, .88, c_neck(v=.045, vw=.05)), sex, .013, .11, neckpin, fat=F_, bend=.3)
    if n in ('polo', 'tabard'): return drape(base(.21, .88, c_neck(v=.06, vw=.022)), sex, .011, .085, neckpin, fat=F_, bend=1.0)
    if n == 'crop': return drape(base(.15, 1.105, c_neck(rx=.085, rz=.08)), sex, .009, .06, neckpin)
    if n == 'tank': return drape(cut(sex, [c_armhole(sex), c_torso_hem(sex, .89), c_neck(rx=.10, rz=.10, zc=-.012)]), sex, .007, .05, lambda P: ss(1.38, 1.41, P[:, 1]), fat=F_)
    if n == 'hoodie': return drape(base(.505, .90, c_neck(rx=.086, rz=.080)), sex, .018, .16, neckpin, ribs(.955, .505), bend=3, fat=F_)
    if n == 'jumper': return drape(base(.505, .905, c_neck()), sex, .016, .12, neckpin, ribs(.955, .505), bend=4, fat=F_)
    if n == 'track': return drape(base(.505, .90, c_neck(rx=.084, rz=.078, v=.05, vw=.03)), sex, .015, .15, neckpin, ribs(.945, .505), bend=1.0, fat=F_)
    if n == 'bomber': return drape(base(.50, .93, c_neck(rx=.086, rz=.080, v=.16, vw=.055)), sex, .022, .19, neckpin, ribs(.985, .50), bend=5, fat=F_)
    if n == 'puffer': return drape(base(.50, .90, c_neck(rx=.086, rz=.080, v=.03, vw=.03)), sex, .036, .16, neckpin, ribs(.93, .50), bend=9, stiff=20, fat=F_)
    if n == 'shirt': return drape(base(.505, .955, c_neck(rx=.072, rz=.068, v=.03, vw=.012)), sex, .011, .11, neckpin, ribs(.99, .505), bend=.8)
    if n == 'blazer': return drape(base(.49, .84, c_neck(rx=.088, rz=.078, v=.27, vw=.068), extend=None), sex, .021, .07, lambda P: np.maximum(neckpin(P), ss(1.38, 1.42, P[:, 1]) * .8), bend=8, stiff=22, fat=.018)
    if n == 'coat': return drape(base(.50, .90, c_neck(rx=.090, rz=.082, v=.24, vw=.068), extend=skirt(.50, lambda t: .20)), sex, .024, .06, lambda P: np.maximum(neckpin(P), ss(1.38, 1.42, P[:, 1]) * .8), bend=9, stiff=22, fat=.024, frames=30)
    wp = lambda P: ss(.965, .985, P[:, 1]); leg = lambda y: cut(sex, [c_top(1.0), c_hem(y)])
    if n in ('jeans', 'ripped'): return drape(leg(.075), sex, .006, .06, wp, bend=2.0)
    if n == 'joggers': return drape(leg(.095), sex, .012, .13, wp, lambda P: (P[:, 1] < .125) * 1.0, bend=1.2)
    if n == 'cargo': return drape(leg(.07), sex, .017, .13, wp, lambda P: (P[:, 1] < .09) * .6, bend=2.4)
    if n == 'shorts': return drape(leg(.505), sex, .018, .10, wp, bend=1.4)
    if n == 'suit': return drape(leg(.05), sex, .013, .055, wp, bend=5, stiff=20)
    if n == 'leggings': return drape(leg(.09), sex, .0025, .004, lambda P: np.ones(len(P)), frames=3)
    if n in SKIRTS:
        y = .62 if n == 'mini' else .27
        return drape(cut(sex, [c_top(1.0), c_hem(.90)], extend=skirt(y, (lambda t: .42) if n == 'mini' else (lambda t: .26))), sex, .007, .10 if n == 'mini' else .07, wp, bend=.8, gravity=1.0)
class Part:
    """Growing bag of triangles with everything the game needs per vertex."""
    def __init__(s): s.V, s.UV, s.W, s.a, s.b, s.c, s.kind, s.lay, s.ol, s.P, s.F = [], [], [], [], [], [], [], [], [], [], []; s.n = 0
    def add(s, V, F, W, uv, a=A, b=B2, c=WHITE, kind=0, lay=None, ol=0.0, P=None):
        n = len(V); f = lambda x: np.broadcast_to(np.asarray(x, float), (n,)).copy()
        s.V.append(np.asarray(V, float)); s.P.append(np.asarray(V if P is None else P, float)); s.UV.append(np.asarray(uv, float)); s.W.append(np.asarray(W, float))
        for l, x in ((s.a, a), (s.b, b), (s.c, c), (s.kind, kind), (s.lay, lay), (s.ol, ol)): l.append(f(x))
        s.F.append(np.asarray(F, int) + s.n); s.n += n
def tris(F):
    o = []
    for f in F:
        for k in range(1, len(f) - 1): o.append((f[0], f[k], f[k + 1]))
    return np.array(o, int)
def uv_top(P, sex): # torso chart: angle across, height up the lower 72 % ; sleeve chart above it
    x, y, z = P.T; u = .5 + np.arctan2(x, -(z - .01)) / (2 * np.pi); v = (1.52 - y) / 1.02 * .72; return np.c_[u, v]
def uv_arm(P, sex, s):
    t, r = arm_t(P, sex, s); R, T = bind(sex); q = R[BN.index('ua_' + s)]; k = 1 if s == 'r' else -1; a = np.arctan2((r @ q[:, 0]) * k, -(r @ q[:, 2])) / (2 * np.pi); return np.c_[(t + .06) / .60, .74 + .25 * (a % 1.0)]
def uv_leg(P, sex): # mirrored; u: 0 = inside seam, .25 front, .5 outside, .75 back
    x, y, z = P.T; hx = rest(sex)[11][0]; k = np.where(x >= 0, 1, -1); a = np.arctan2(-z, (hx - np.abs(x))) / (2 * np.pi); return np.c_[a % 1.0, (1.02 - y) / 1.0]
SEAM = .045
def slice_(V, F, W, P, C, f): # insert a clean edge where f(C) = 0
    T = tris(F); d = f(C); d[np.abs(d) < 5e-4] = 5e-4; cr = {}; A_ = [V, W, P, C]; ex = [[], [], [], []]; n = len(V); o = []
    def mid(i, j):
        k = (min(i, j), max(i, j))
        if k not in cr:
            t = d[k[0]] / (d[k[0]] - d[k[1]]); cr[k] = n + len(ex[0])
            for a, e in zip(A_, ex): e.append(a[k[0]] * (1 - t) + a[k[1]] * t)
        return cr[k]
    for t in T:
        s_ = d[t] > 0
        if s_.all() or not s_.any(): o.append(tuple(t)); continue
        i = int(np.nonzero(s_ == (s_.sum() == 1))[0][0]); a, b, c = t[i], t[(i + 1) % 3], t[(i + 2) % 3]
        if abs(d[a]) > 1 or abs(d[b]) > 1 or abs(d[c]) > 1: o.append(tuple(t)); continue
        x, y = mid(a, b), mid(a, c); o += [(a, x, y), (x, b, c), (x, c, y)]
    return [np.r_[a, np.array(e).reshape(-1, a.shape[1])] for a, e in zip(A_, ex)] + [o]
def charted(V, F, W, P, sex, legs, skirtlike=False):
    """Split vertices where the texture chart changes or wraps. Returns arrays with a source index."""
    T = tris(F); c = P[T].mean(1); chart = np.zeros(len(T), int)
    if not legs:
        for s, k in (('r', 1), ('l', -1)):
            t, r = arm_t(c, sex, s); aw = W[T].mean(1)[:, ARM[s]].sum(1); chart[(aw > .35) & (t > SEAM)] = 1 if s == 'r' else 2
    U = [uv_leg(P, sex) if legs and not skirtlike else uv_top(P, sex), uv_arm(P, sex, 'r'), uv_arm(P, sex, 'l')]; idx, uv, key, nt = [], [], {}, np.empty_like(T)
    for i, t in enumerate(T):
        q = U[chart[i]][t].copy(); ax = 1 if chart[i] else 0; per = .25 if chart[i] else 1.0
        if np.ptp(q[:, ax]) > per * .5: q[q[:, ax] < q[:, ax].max() - per * .5, ax] += per
        for j in range(3):
            kk = (t[j], chart[i], round(q[j, ax] * 200)); 
            if kk not in key: key[kk] = len(idx); idx.append(t[j]); uv.append(q[j])
            nt[i, j] = key[kk]
    return np.array(idx), np.array(uv), nt
def boundary(F):
    e = {}
    for f in F:
        for a, b in zip(f, list(f[1:]) + [f[0]]): e[(a, b)] = 1
    nx = {a: b for (a, b) in e if (b, a) not in e}; loops = []
    while nx:
        a = next(iter(nx)); l = [a]; b = nx.pop(a)
        while b != a and b in nx: l.append(b); b = nx.pop(b)
        if len(l) > 6: loops.append(l)
    return loops
def normals(V, T):
    n = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); N = np.zeros_like(V)
    for k in range(3): np.add.at(N, T[:, k], n)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
class Surf: # finished cloth, for sewing things onto
    def __init__(s, g): s.V, s.W, s.T = g['V'], g['W'], tris(g['F']); s.N = normals(s.V, s.T); s.b = BVHTree.FromPolygons([Vector(v) for v in s.V], [tuple(t) for t in s.T])
    def front(s, x, y, back=False):
        h = s.b.ray_cast(Vector((x, y, 1 if back else -1)), Vector((0, 0, -1 if back else 1))); 
        if h[0] is None: h = s.b.find_nearest(Vector((x, y, .1 if back else -.12)))
        p = np.array(h[0]); t = s.T[h[2]]; w = 1 / (np.linalg.norm(s.V[t] - p, axis=1) + 1e-4); w /= w.sum(); n = (s.N[t] * w[:, None]).sum(0); return p, n / np.linalg.norm(n), (s.W[t] * w[:, None]).sum(0)
def grid_faces(nu, nv, closed=False, flip=False):
    f = []
    for j in range(nv - 1):
        for i in range(nu if closed else nu - 1):
            a, b, c, d = j * nu + i, j * nu + (i + 1) % nu, (j + 1) * nu + (i + 1) % nu, (j + 1) * nu + i; f += [(a, b, c), (a, c, d)] if not flip else [(a, c, b), (a, d, c)]
    return f
def patch(pt, S, G, off, lay, back=False, uvb=(0, 0, .02, .02), **k):
    """Raised appliqué. G: [rows][cols] of (x, y). Edges fold down onto the cloth. off: height, or per-point array."""
    G = np.asarray(G, float); r, c = G.shape[:2]; off = np.broadcast_to(np.asarray(off, float), (r, c)); g2 = np.pad(G, ((1, 1), (1, 1), (0, 0)), 'edge'); o2 = np.pad(off, 1); V, Wt, uv = [], [], []
    for j in range(r + 2):
        for i in range(c + 2): p, n, w = S.front(*g2[j, i], back); V.append(p + n * (o2[j, i] if 0 < j < r + 1 and 0 < i < c + 1 else -.002)); Wt.append(w); uv.append((uvb[0] + (uvb[2] - uvb[0]) * i / (c + 1), uvb[1] + (uvb[3] - uvb[1]) * j / (r + 1)))
    f = np.array(grid_faces(c + 2, r + 2)); V = np.array(V); m = normals(V, f)[len(V) // 2]
    if (m[2] > 0) != back: f = f[:, ::-1]
    pt.add(V, f, Wt, uv, lay=lay, **k)
def sweep(pt, base, up, out, Wt, prof, lay, closed=True, uvv=(0, .02), uvu=(0, .02), **k):
    """Collars, ribs, hoods. prof(i) -> [(out, up), ...] for each point round the neckline."""
    n = len(base); P0 = [prof(i) for i in range(n)]; r = len(P0[0]); V = np.array([[base[i] + out[i] * P0[i][j][0] + up * P0[i][j][1] for i in range(n)] for j in range(r)]).reshape(-1, 3)
    uv = np.array([(uvu[0] + (uvu[1] - uvu[0]) * i / n, uvv[0] + (uvv[1] - uvv[0]) * j / max(1, r - 1)) for j in range(r) for i in range(n)]); f = np.array(grid_faces(n, r, closed)); N = normals(V, f); c = (N * np.tile(out, (r, 1))).sum(1)
    if c[:n * max(1, r // 2)].sum() < 0: f = f[:, ::-1]
    pt.add(V, f, np.tile(Wt, (r, 1)), uv, lay=lay, **k)
def resample(L, n, V, W):
    p = V[L]; w = W[L]; q = np.r_[p, p[:1]]; ww = np.r_[w, w[:1]]; d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; t = np.linspace(0, d[-1], n, endpoint=False)
    return np.stack([np.interp(t, d, q[:, k]) for k in range(3)], 1), np.stack([np.interp(t, d, ww[:, k]) for k in range(ww.shape[1])], 1)
def smooth_loop(p, it=6):
    for _ in range(it): p = .5 * p + .25 * (np.roll(p, 1, 0) + np.roll(p, -1, 0))
    return p
def neck_ring(g, n=48, start_back=True):
    L = max((l for l in boundary(g['F']) if g['V'][l][:, 1].mean() > 1.33), key=len); p, w = resample(L, 240, g['V'], g['W']); a = np.arctan2(p[:, 0], (p[:, 2] - .01)); p = np.roll(p, -int(np.argmin(np.abs(a))), 0); w = np.roll(w, -int(np.argmin(np.abs(a))), 0)
    p, w = resample(list(range(240)), n, p, w); p = smooth_loop(p, 3); c = np.array([0, 0, .008]); o = (p - c) * [1, 0, 1]; o /= np.linalg.norm(o, axis=1, keepdims=True); fr = .5 - .5 * o[:, 2] # 1 in front, 0 behind
    return p, w, o, fr
UPV = np.array([0, 1., 0])
def rib(pt, g, lay, h=.014, th=.006, n=56, **k):
    p, w, o, fr = neck_ring(g, n); prof = lambda i: [(.0015, -.006), (.004, 0), (.0035 - .004, h * .6), (-.006, h), (-.010, h * .9), (-.010, 0)]; sweep(pt, p, UPV, o, w, prof, lay, **k)
def collar_(pt, g, h, leaf, spread, gap, col, a_lay=LAYER['plain'], open_=0.0, stand=.006, m=56, pts=0.0):
    p, w, o, fr = neck_ring(g, m); keep = [i for i in range(m) if fr[i] < 1 - gap]; k0 = keep; order = sorted(k0, key=lambda i: (i + m // 2) % m); order = [i for i in order]
    j = [i for i in range(m // 2, m) if i in k0] + [i for i in range(0, m // 2 + 1) if i in k0]; j = [i for i in range(m) if i in k0]; mid = m // 2; j = [i for i in range(mid, m) if i in k0] + [i for i in range(0, mid) if i in k0]
    P_, Wk, O_, fk = p[j], w[j], o[j], fr[j]; tip = np.abs(np.linspace(-1, 1, len(j))) ** 6
    prof = lambda i: [(.002, -.004), (stand * .4, h * .5), (stand * .2 + spread * .15, h), (stand + spread * .55, h * .92), (stand + spread, h - leaf * (.55 + pts * tip[i])), (stand + spread * 1.05, h - leaf * (1 + pts * 2.0 * tip[i])), (stand + spread * .8, h - leaf * (1 + pts * 2.0 * tip[i]) + .004)]
    sweep(pt, P_, UPV, O_, Wk, prof, a_lay, closed=False, a=col, ol=.15)
def tie_(pt, S, lay, y0, col=B2):
    rows = []; ys = [1.418, 1.405, 1.395, 1.36, 1.30, 1.22, 1.14, y0 + .035, y0]; ws = [.016, .013, .010, .013, .017, .021, .025, .027, .002]
    for y, w in zip(ys, ws): rows.append([(-w, y), (-w * .3, y), (w * .3, y), (w, y)])
    patch(pt, S, rows, [[.011, .015, .015, .011]] * 2 + [[.008, .011, .011, .008]] * 7, lay, uvb=(.02, .02, .10, .30), a=col, b=A, ol=.1)
def dress(pt, g, k, sex, col, with_tie):
    if k == 'shirt': collar_(pt, g, .034, .036, .016, .03, col, pts=.35)
    else: rib(pt, g, LAYER['plain'], h=.022 if k == 'jumper' else .014, a=col)
    if with_tie: tie_(pt, Surf(g), LAYER['plain'], 1.09)
def calm(g, n, legs):
    g = dict(g)
    """Even out crumpled hems and cuffs, and drop the part of a shirt that is tucked in."""
    V = g['V'].copy(); F_ = [f for f in g['F'] if not (n == 'shirt' and g['P'][list(f)][:, 1].mean() < .990 and abs(g['P'][list(f)][:, 0].mean()) < .25)]; T = tris(F_); nb = {}
    for t in T:
        for i in range(3): nb.setdefault(t[i], set()).update((t[(i + 1) % 3], t[(i + 2) % 3]))
    for L in boundary(F_):
        ring = {i: 0 for i in L}; fr = list(L); deep = 7 if legs or n in ('hoodie', 'jumper', 'track', 'bomber', 'puffer', 'shirt') else 3
        for d in range(1, deep):
            fr = [j for i in fr for j in nb[i] if j not in ring and not ring.update({j: d})]
        on = set(L); nx = {L[i]: (L[i - 1], L[(i + 1) % len(L)]) for i in range(len(L))}
        for _ in range(26):
            U = V.copy()
            for i, d in ring.items(): q = list(nx[i]) if i in on else list(nb[i]); w = .6 * (1 - d / deep); U[i] = V[i] * (1 - w) + V[q].mean(0) * w
            V = U
        # put back the girth lost by averaging, and level the hem
        c1 = V[L].mean(0); q = V[L] - c1; ax = np.linalg.svd(q, full_matrices=False)[2][2]; P0 = g['V'][L]; p0 = P0 - P0.mean(0); rad = lambda z: np.linalg.norm(z - (z @ ax)[:, None] * ax, axis=1).mean(); r = rad(p0) / max(rad(q), 1e-6) * (TAPER.get(n, (1, 1))[0 if c1[1] < 1.25 and abs(c1[0]) > .25 else 1] if not legs else 1.0)
        flat = abs(ax[1]) > .75 and c1[1] < 1.25; Vl = V[L].copy(); ids_ = np.array(list(ring)); fall = np.array([1 - ring[i] / deep for i in ids_]); near = np.argmin(((V[ids_][:, None] - Vl[None]) ** 2).sum(2), 1)
        d_ = V[ids_] - c1; al = (d_ @ ax)[:, None] * ax; V[ids_] = c1 + al + (d_ - al) * (1 + (r - 1) * fall)[:, None]
        if flat: V[ids_, 1] += (c1[1] - Vl[near, 1]) * fall
    ks = list(nb); idx = [np.array(list(nb[i])) for i in ks]; mx = max(map(len, idx)); M = np.array([np.r_[q, np.full(mx - len(q), -1)] for q in idx]); cn = (M >= 0).sum(1)[:, None]; on = {i for L in boundary(F_) for i in L}; free_ = np.array([i not in on for i in ks])[:, None]
    for _ in range(SMOOTH.get(n, 12)):
        for lam in (.6, -.62): Z = np.r_[V, [[0, 0, 0]]]; avg_ = Z[M].sum(1) / cn; V[ks] += (avg_ - V[ks]) * lam * free_
    if n == 'shirt': t_ = ss(1.045, .985, V[:, 1]) * (np.abs(V[:, 0]) < .24); V[:, [0, 2]] *= (1 - .13 * t_)[:, None]
    return dict(g, V=V, F=F_)
TAPER = dict(hoodie=(.70, .95), jumper=(.72, .95), track=(.68, .93), bomber=(.66, .92), puffer=(.62, .94), shirt=(.66, 1.0)) # elastic cuffs, elastic hems
SMOOTH = dict(leggings=2, mini=4, long=4, puffer=40, coat=24, blazer=20, bomber=20)
def inner(pt, sex, g, n):
    """What shows in the opening of a jacket."""
    k = {'blazer': 'shirt', 'coat': 'jumper', 'bomber': 'tee'}[n]; f = f'{OUT}/sim_{k}_{sex}.npz'
    if not os.path.exists(f): np.savez(f, **{a: (b if a != 'F' else np.array([list(x) for x in b], object)) for a, b in simulate(k, sex).items()})
    q = np.load(f, allow_pickle=True); h = calm(dict(V=q['V'], P=q['P'], W=q['W'], F=[tuple(x) for x in q['F']]), k, False); T = tris(h['F']); N = normals(h['V'], T); c = h['P'][T].mean(1); keep = (c[:, 1] > 1.10) & (np.abs(c[:, 0]) < .115) & (c[:, 2] < .03) | (c[:, 1] > 1.40) & (np.abs(c[:, 0]) < .10); T = T[keep]; ids = np.unique(T); r = -np.ones(len(N), int); r[ids] = np.arange(len(ids)); open_ = np.clip((np.abs(h['P'][:, 0]) - .055) / .05, 0, 1); V = h['V'] - N * (.002 + .010 * open_)[:, None]; col = {'blazer': WHITE, 'coat': DARK, 'bomber': WHITE}[n]
    jt = Surf(g)
    def tuck(P, d):
        P = np.array(P, float)
        for i in range(len(P)):
            h_ = jt.b.ray_cast(Vector(P[i]) + Vector((0, 0, -.12)), Vector((0, 0, 1)), .30) if P[i][1] < 1.44 else (None,)
            if h_[0] is not None and h_[0][2] < 0 and P[i][2] < h_[0][2] + d: P[i][2] = h_[0][2] + d
        return P
    V = tuck(V, .007)
    pt.add(V[ids], r[T], h['W'][ids], np.zeros((len(ids), 2)), a=col, b=col, c=col, kind=5, lay=LAYER['plain'], P=h['P'][ids]); sub = Part(); h = dict(h, V=V); dress(sub, h, k, sex, col, n == 'blazer')
    for i in range(len(sub.V)): pt.add(tuck(sub.V[i], .003), np.asarray(sub.F[i]) - sum(len(v) for v in sub.V[:i]), sub.W[i], sub.UV[i], a=sub.a[i], b=sub.b[i], c=sub.c[i], kind=np.where(np.asarray(sub.kind[i]) == 0, 5, sub.kind[i]), lay=LAYER['plain'], ol=sub.ol[i])
def finish(n, sex, g):
    lay = LAYER[n]; legs = n in LEGS; pt = Part(); g = calm(g, n, legs); S = Surf(g); V, W_ = g['V'].copy(), g['W']; T0 = tris(g['F']); N = normals(V, T0)
    if n == 'puffer': # quilting
        a = armt(g['P'], sex); q = np.where(a > .06, (a + .02) / .062, (1.50 - g['P'][:, 1]) / .066); V = V + N * (.016 * np.abs(np.sin(np.pi * q)) ** .6 - .010)[:, None]; g = dict(g, V=V); S = Surf(g)
    if n == 'jumper': a = armt(g['P'], sex); V = V + N * (.0015 * np.sin(np.arctan2(g['P'][:, 0], -g['P'][:, 2]) * 26) * (a < .05))[:, None]
    Q = V.copy() # texture space: the finished cloth, stretched so the hem sits where it was drawn
    if not legs:
        cy = {'tee': .885, 'football': .88, 'polo': .88, 'tabard': .88, 'tank': .89, 'hoodie': .90, 'jumper': .905, 'track': .90, 'bomber': .93, 'puffer': .90, 'blazer': .84, 'coat': .50, 'crop': 1.105}.get(n); at = armt(V, sex)
        if cy: y0 = V[at < .1][:, 1].min(); q = (Q[:, 1] < 1.2) & (at < SEAM + .02); Q[q, 1] = 1.2 - (1.2 - Q[q, 1]) * (1.2 - cy) / (1.2 - y0)
        if n != 'tank':
            for s_, k_ in (('r', 1), ('l', -1)): V, W_, g['P'], Q, F2 = slice_(V, g['F'], W_, g['P'], Q, lambda C: (lambda t, r: np.where((C[:, 0] * k_ > .09) & (np.linalg.norm(r, axis=1) < .20), t - SEAM, -9.0))(*arm_t(V if len(V) == len(C) else C, sex, s_))); g = dict(g, F=F2, P=g['P'], V=V, W=W_)
            S = Surf(g); T0 = tris(g['F'])
    ix, uv, nt = charted(V, g['F'], W_, Q, sex, legs, n in SKIRTS); sl = LG if legs else A; pt.add(V[ix], nt, W_[ix], uv, a=sl, b=LG if legs else B2, c=SK if n == 'ripped' else WHITE, lay=lay, P=g['P'][ix])
    # turned edges give the cloth thickness; necklines with a rib or collar sewn on do not need one
    Nn = normals(V, tris(g['F'])); nbr = {}
    for t in T0:
        for i in range(3): nbr.setdefault(t[i], set()).update((t[(i + 1) % 3], t[(i + 2) % 3]))
    first = {}
    for k_, i in enumerate(ix): first.setdefault(i, k_)
    for L in boundary(g['F']):
        L = np.array(L); m = len(L); top = g['P'][L][:, 1].mean() > (1.30 if not legs else .93)
        if top and n != 'tank' or n == 'shirt' and g['P'][L][:, 1].mean() < 1.05 and np.abs(g['P'][L][:, 0]).max() < .3: continue
        inw = np.array([V[list(nbr[i])].mean(0) - V[i] for i in L]); tan = np.roll(V[L], -1, 0) - np.roll(V[L], 1, 0); tan /= np.maximum(np.linalg.norm(tan, axis=1, keepdims=True), 1e-9); inw -= tan * (inw * tan).sum(1, keepdims=True); inw -= Nn[L] * (inw * Nn[L]).sum(1, keepdims=True); inw = smooth_loop(inw, 4); inw /= np.maximum(np.linalg.norm(inw, axis=1, keepdims=True), 1e-9)
        u0 = uv[[first[i] for i in L]]; th = .010 if n in ('puffer', 'coat', 'blazer') else .005
        A1, A2 = V[L], V[L] - Nn[L] * th - inw * .001; A3 = A2 + inw * .022 - Nn[L] * .001; VV = np.r_[A1, A2, A3]; f = np.array(grid_faces(m, 3, True))
        if ((normals(VV, f)[:m] - normals(VV, f)[2 * m:]) * Nn[L]).sum() < 0: f = f[:, ::-1]
        pt.add(VV, f, np.tile(W_[L], (3, 1)), np.tile(u0, (3, 1)), a=sl, b=LG if legs else B2, c=SK if n == 'ripped' else WHITE, lay=lay, ol=1.0, P=np.tile(g['P'][L], (3, 1)))
    if n in ('blazer', 'coat', 'bomber'): inner(pt, sex, g, n)
    c0 = dict(lay=LAYER['plain'], uv=None)
    pl = LAYER['plain']; fx = lambda y0, y1, k, x=0.0: [[(x - .001, y0 + (y1 - y0) * j / k), (x + .001, y0 + (y1 - y0) * j / k)] for j in range(k + 1)]
    strip = lambda x0, x1, y0, y1, nx, ny: [[(x0 + (x1 - x0) * i / nx, y0 + (y1 - y0) * j / ny) for i in range(nx + 1)] for j in range(ny + 1)]
    def lapels(y0, w0, col, off=.010, notch=1.40):
        Lp = [l for l in boundary(g['F']) if V[l][:, 1].mean() > 1.2]; e = V[max(Lp, key=len)]; e = e[e[:, 2] < -.0]
        for s in (1, -1):
            q = e[e[:, 0] * s >= -.002]; q = q[np.argsort(q[:, 1])]; ys = np.linspace(q[0, 1] + .002, 1.425, 14); xs = np.interp(ys, q[:, 1], np.abs(q[:, 0])); rows = []
            for y, x in zip(ys, xs): t = (y - ys[0]) / (ys[-1] - ys[0]); w = w0 * np.clip(t * 1.5, .06, 1) * (1.0 if t < .72 else (.55 if t < .80 else .85)); rows.append([(s * (x + w * i / 4 - .002), y - .010 * i / 4) for i in range(5)])
            patch(pt, S, rows, [[off * (.75 + .25 * (i < 4)) for i in range(5)]] * 14, pl, a=col, ol=.2)
    collar = lambda *a_, **k_: collar_(pt, g, *a_, **k_)
    def zip_(y0, y1, w=.0075): patch(pt, S, strip(-w, w, y0, y1, 2, 26), .0045, pl, a=DARK, ol=.6); patch(pt, S, strip(-w * .32, w * .32, y0, y1, 1, 26), .0065, pl, a=METAL, ol=1, kind=3); patch(pt, S, strip(-.005, .005, y1 - .035, y1 - .012, 1, 2), .011, pl, a=METAL, ol=.5, kind=3)
    def dots(xs, ys, r=.0055, col=WHITE):
        for x, y in zip(xs, ys):
            q, nn, w = S.front(x, y); t1 = np.cross(nn, UPV); t1 /= np.linalg.norm(t1); t2 = np.cross(nn, t1); m = 8; V_ = [q + nn * .005] + [q + nn * .0025 + (t1 * np.cos(a) + t2 * np.sin(a)) * r for a in np.arange(m) * 2 * np.pi / m]; f = np.array([(0, 1 + i, 1 + (i + 1) % m) for i in range(m)])
            if (normals(np.array(V_), f)[0] @ nn) < 0: f = f[:, ::-1]
            pt.add(V_, f, [w] * (m + 1), [(0, 0)] * (m + 1), lay=pl, a=col, ol=.7)
    def cord(pts, r=.0032, col=WHITE, off=.006):
        V_, W2 = [], []; m = 6
        for j, (x, y, *z) in enumerate(pts): q, nn, w = S.front(x, y); q = q + nn * (off + (z[0] if z else 0)); t = np.cross(nn, [1, 0, 0]); [V_.append(q + r * (np.array([1, 0, 0]) * np.cos(a) + nn * np.sin(a)) * (1.7 if j >= len(pts) - 2 else 1)) for a in np.arange(m) * 2 * np.pi / m]; W2 += [w] * m
        f = np.array(grid_faces(m, len(pts), True)); 
        if (normals(np.array(V_), f)[0] @ np.array([1, 0, 0])) < 0: f = f[:, ::-1]
        pt.add(V_, f, W2, [(0, 0)] * len(V_), lay=pl, a=col, ol=.3)
    tie = lambda y0, col=B2: tie_(pt, S, lay, y0, col)
    if n in ('tee', 'football', 'crop'): rib(pt, g, pl, a=A if n != 'football' else B2)
    if n == 'jumper': rib(pt, g, pl, h=.024, a=A)
    if n == 'tank': pass
    if n in ('polo', 'tabard'): collar(.026, .034, .024, .035, B2 if n == 'tabard' else A, pts=.12); dots([0, 0], [1.405, 1.385])
    if n == 'tabard':
        patch(pt, S, strip(-.095, -.040, 1.290, 1.318, 4, 2), .005, lay, uvb=(.012, .02, .11, .07), a=WHITE, b=DARK, ol=.3) # name badge
    if n == 'shirt': collar(.032, .040, .020, .03, A, pts=.35); tie(.985); dots([0] * 5, [1.33, 1.25, 1.17, 1.09, 1.02], r=.0045) if False else None
    if n == 'hoodie':
        p, w, o, fr = neck_ring(g, 64); w2 = w * .8; w2[:, BN.index('chest')] += .2; bk = np.clip(1 - fr, 0, 1); L = bk ** 1.3
        def prof(i):
            b = L[i]; f = fr[i]; return [(.000, -.012), (.010 + .012 * b, .012 + .010 * b), (.006 + .020 * b, .030 + .026 * b), (.016 + .050 * b, .038 + .030 * b), (.030 + .090 * b, .026 + .012 * b), (.034 + .115 * b, .004 - .040 * b), (.026 + .112 * b, -.018 - .095 * b), (.010 + .082 * b, -.026 - .125 * b), (.002 + .035 * b, -.022 - .120 * b)]
        pw = p + np.c_[np.zeros(len(p)), np.zeros(len(p)), np.zeros(len(p))]; sweep(pt, pw, UPV, o, w2, prof, pl, a=A)
        prof2 = lambda i: [(.006 + .020 * L[i], .030 + .026 * L[i]), (-.004 + .008 * L[i], .020 + .010 * L[i]), (-.006, -.004)]; sweep(pt, pw, UPV, o, w2, prof2, pl, a=B2, ol=1)
        for s in (1, -1): cord([(s * .030, 1.425, .012), (s * .034, 1.40, .008), (s * .037, 1.36), (s * .036, 1.31), (s * .038, 1.27), (s * .038, 1.262)])
        x0 = .125 if sex == 'male' else .112; rows = [[(x * (x0 - .040 * ss(.45, 1, t)), .968 + .165 * t) for x in np.linspace(-1, 1, 11)] for t in np.linspace(0, 1, 7)]; patch(pt, S, rows, .012, pl, a=A, ol=.1)
    if n == 'track': collar(.046, .002, .004, .05, B2, stand=.004); zip_(.905, 1.385)
    if n == 'bomber': collar(.040, .003, .010, .075, DARK, stand=.004); zip_(.935, 1.268); [patch(pt, S, [[(s * (.075 + .018 * t) + (u - .5) * .008, 1.02 + .085 * t) for u in (0, 1)] for t in np.linspace(0, 1, 6)], .005, pl, a=DARK, ol=.5) for s in (1, -1)]
    if n == 'puffer': collar(.058, .003, .004, .03, A, stand=.004); zip_(.90, 1.41)
    if n == 'blazer': lapels(1.16, .062, A); collar(.030, .034, .026, .28, A); dots([.006, .006], [1.135, 1.065], r=.008, col=DARK); [patch(pt, S, strip(s * .062, s * .128, 1.005, 1.026, 4, 1), .006, pl, a=A, ol=.1) for s in (1, -1)]; patch(pt, S, [[(-.075 - .042 * i / 3, 1.292 + .012 * j + (.010 * ((i + 1) % 2) if j == 1 else 0)) for i in range(4)] for j in range(2)], .007, pl, a=B2, ol=.3)
    if n == 'coat': lapels(1.19, .072, A, off=.013); collar(.042, .046, .036, .28, A, stand=.010); [dots([.045, -.045], [y, y], r=.010, col=DARK) for y in (1.15, 1.06, .97)]; [patch(pt, S, strip(s * .068, s * .140, .90, .925, 4, 1), .009, pl, a=A, ol=.1) for s in (1, -1)]
    if legs:
        z = n in ('jeans', 'ripped', 'cargo', 'suit', 'shorts', 'mini')
        L = max((l for l in boundary(g['F']) if V[l][:, 1].mean() > .9), key=len); p, w = resample(L, 48, V, W_); p[:, 1] = p[:, 1].mean(); o = (p - [0, 0, .005]) * [1, 0, 1]; o /= np.linalg.norm(o, axis=1, keepdims=True)
        prof = lambda i: [(.001, -.034), (.005, -.032), (.005, -.002), (.0005, 0), (-.005, -.004), (-.006, -.03)]; sweep(pt, p, UPV, o, w, prof, pl, a=DARK if n in ('suit', 'cargo', 'jeans', 'ripped') else LG, ol=.1)
        if z and n not in ('mini', 'shorts'): patch(pt, S, strip(-.020, .020, .968, .997, 2, 2), .011, pl, a=METAL, kind=3, ol=.3)
        if n in ('joggers', 'shorts'): [cord([(s * .012, .985, .004), (s * .016, .955), (s * .020, .915), (s * .021, .908)]) for s in (1, -1)]
        if n == 'cargo':
            for s in (1, -1): # thigh pockets on the outside of each leg
                Vp, Wp, uvp = [], [], []; r, c = 6, 6
                for j in range(r):
                    for i in range(c):
                        y = .56 + .15 * j / (r - 1); zz = -.062 + .125 * i / (c - 1); h = S.b.ray_cast(Vector((s * .5, y, zz)), Vector((-s, 0, 0))); q = np.array(h[0]); nn = np.array(h[1]); nn *= np.sign(nn[0] * s) or 1; edge = i in (0, c - 1) or j in (0, r - 1); Vp.append(q + nn * (-.001 if edge else (.020 if j < r - 2 else .024))); Wp.append(S.W[S.T[h[2]]].mean(0)); uvp.append((0, 0))
                f = np.array(grid_faces(c, r)); f = f if normals(np.array(Vp), f)[r * c // 2][0] * s > 0 else f[:, ::-1]; pt.add(Vp, f, Wp, uvp, lay=pl, a=LG, ol=.1)
    return pt
def pack(pt, sex, alone=False):
    V, P, T = np.concatenate(pt.V), np.concatenate(pt.P), np.concatenate(pt.F); N = np.concatenate([normals(v, np.asarray(f) - o) for v, f, o in zip(pt.V, pt.F, np.cumsum([0] + [len(v) for v in pt.V[:-1]]))])
    # heal normals across texture seams
    k = np.round(V * 20000).astype(int); _, inv = np.unique(k, axis=0, return_inverse=True); inv = inv.ravel(); parts = np.repeat(np.arange(len(pt.V)), [len(v) for v in pt.V]); key = inv * 100 + parts; _, inv = np.unique(key, return_inverse=True); M = np.zeros((inv.max() + 1, 3)); np.add.at(M, inv, N); N = M[inv]; N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    nbq = np.r_[T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]; soft = np.isin(np.concatenate(pt.lay), range(23))[:, None]
    for _ in range(5): # calmer shading normals on cloth
        M = N.copy(); np.add.at(M, nbq[:, 0], N[nbq[:, 1]] * .5); np.add.at(M, nbq[:, 1], N[nbq[:, 0]] * .5); Q = np.zeros((inv.max() + 1, 3)); np.add.at(Q, inv, M); M = Q[inv]; M /= np.maximum(np.linalg.norm(M, axis=1, keepdims=True), 1e-9); N = np.where(soft, M, N)
    # ambient occlusion against itself and the body
    bv = slim(sex); used = sorted({i for f in TF for i in f}); r = {v: i for i, v in enumerate(used)}; allv = np.r_[V, bv[used] ]; allf = [tuple(t) for t in T] + ([] if alone else [tuple(r[i] + len(V) for i in f[:3]) for f in TF]); tree = BVHTree.FromPolygons([Vector(v) for v in allv], allf); rng = np.random.default_rng(1); D_ = rng.normal(size=(28, 3)); D_ /= np.linalg.norm(D_, axis=1, keepdims=True); ao = np.empty(len(V))
    for i in range(len(V)):
        n = N[i]; h = 0; o = Vector(V[i] + n * .004)
        for d in D_:
            q = d + n * 1.05; q /= np.linalg.norm(q)
            hit = tree.ray_cast(o, Vector(q), .16)
            if hit[0] is not None: h += 1 - (hit[3] / .16) ** .5
        ao[i] = 1 - h / len(D_)
    W_ = np.concatenate(pt.W); 
    cat = lambda l: np.concatenate(l)
    return dict(V=V, N=N, UV=cat(pt.UV), W=W_, T=T, P=P, a=cat(pt.a), b=cat(pt.b), c=cat(pt.c), kind=cat(pt.kind), lay=cat(pt.lay), ol=cat(pt.ol), ao=ao)
def main(sex, names):
    for n in names:
        t = time.time(); f = f'{OUT}/sim_{n}_{sex}.npz'; reset()
        if os.path.exists(f) and not os.environ.get('RESIM'): q = np.load(f, allow_pickle=True); g = dict(V=q['V'], P=q['P'], W=q['W'], F=[tuple(x) for x in q['F']])
        else: g = simulate(n, sex); np.savez(f, V=g['V'], P=g['P'], W=g['W'], F=np.array([list(x) for x in g['F']], object))
        d = pack(finish(n, sex, g), sex); np.savez(f'{OUT}/w_{n}_{sex}.npz', **d); print('OK', n, sex, len(d['V']), 'verts', len(d['T']), 'tris %.0fs' % (time.time() - t), flush=True)
if __name__ == '__main__': main(sys.argv[1], sys.argv[2:])
