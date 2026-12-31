"""Dogs, cats and what stands in the fields, sculpted from soft shapes and skinned to one shared skeleton. python beasts.py -> assets/beast/beasts.bin
Metres, standing square, facing -Z, right = +X."""
import numpy as np, json, struct, zlib, os, sys, ctypes as ct
from skimage.measure import marching_cubes
from scipy.spatial import cKDTree
import meshoptimizer.simplifier as _ms
H_ = os.path.dirname(os.path.abspath(__file__)); rgb = lambda c: np.array([int(c[i:i + 2], 16) / 255 for i in (0, 2, 4)])
_z, _f, _u = ct.c_size_t, ct.POINTER(ct.c_float), ct.POINTER(ct.c_uint); SIMP = _ms.lib.meshopt_simplifyWithAttributes; SIMP.restype = _z
SIMP.argtypes = [_u, _u, _z, _f, _z, _z, _f, _z, _f, _z, ct.POINTER(ct.c_ubyte), _z, ct.c_float, ct.c_uint, _f]
def lean(V, T, n, C):
    p = np.ascontiguousarray(V, 'f4'); a = np.ascontiguousarray(C, 'f4'); w = np.full(3, .22, 'f4'); I = np.ascontiguousarray(T.ravel(), 'u4'); out = np.zeros(len(I), 'u4'); q = lambda x, t: x.ctypes.data_as(t)
    k = SIMP(q(out, _u), q(I, _u), len(I), q(p, _f), len(p), 12, q(a, _f), 12, q(w, _f), 3, None, int(n) * 3, .20, 0, None); return out[:k].reshape(-1, 3).astype(int)
BONES = ['hips', 'spine', 'chest', 'neck', 'head', 'jaw', 'ear_l', 'ear_r', 'tail1', 'tail2', 'tail3', 'fl1', 'fl2', 'fl3', 'fr1', 'fr2', 'fr3', 'bl1', 'bl2', 'bl3', 'br1', 'br2', 'br3']; BI = {b: i for i, b in enumerate(BONES)}
PAR = [-1, 0, 1, 2, 3, 4, 4, 4, 0, 8, 9, 2, 11, 12, 2, 14, 15, 0, 17, 18, 0, 20, 21]
def cap(P, a, b, ra, rb): # tapered capsule
    a, b = np.array(a, float), np.array(b, float); d = b - a; t = np.clip(((P - a) @ d) / max(d @ d, 1e-9), 0, 1); return np.linalg.norm(P - a - t[:, None] * d, axis=1) - (ra + (rb - ra) * t)
def ell(P, c, r, R=None):
    q = P - np.array(c, float); q = q @ R if R is not None else q; r = np.array(r, float); k0 = np.linalg.norm(q / r, axis=1); k1 = np.linalg.norm(q / r ** 2, axis=1); return k0 * (k0 - 1) / np.maximum(k1, 1e-9)
def rot(rx=0, ry=0, rz=0):
    x, y, z = np.radians([rx, ry, rz]); X = np.array([[1, 0, 0], [0, np.cos(x), -np.sin(x)], [0, np.sin(x), np.cos(x)]]); Y = np.array([[np.cos(y), 0, np.sin(y)], [0, 1, 0], [-np.sin(y), 0, np.cos(y)]]); Z = np.array([[np.cos(z), -np.sin(z), 0], [np.sin(z), np.cos(z), 0], [0, 0, 1]]); return Y @ X @ Z
def shape(s):
    """s: H height at the shoulder, L half body length, w leg gap, bulk, waist, leg thickness, neck, head size, muzzle length/width, ear kind, tail"""
    H, L, w, g = s['H'], s['L'], s['w'], s['bulk']; k = s['leg']; hd = s['head']; m = s['muz']; mw = s.get('mw', 1.); cat = s.get('cat', 0); lo = s.get('low', 1.)
    J = {}; top = H * lo
    J['hips'] = (0, H * .88, L * .62); J['spine'] = (0, H * .90, L * .05); J['chest'] = (0, H * .84, -L * .45); nk = s['neck']; J['neck'] = (0, H * .93, -L * .72); hx = np.array([0, H * .93 + nk * s.get('up', .80), -L * .72 - nk * s.get('fw', .62)]); J['head'] = tuple(hx)
    J['jaw'] = (0, hx[1] - hd * .22, hx[2] - hd * .30); e = s['ear']; J['ear_l'] = (-hd * .62, hx[1] + hd * .55, hx[2] + hd * .10); J['ear_r'] = (hd * .62, hx[1] + hd * .55, hx[2] + hd * .10)
    tl = s['tail']; ta = np.array([0, H * .865, L * .90]); td = np.array([0, s.get('td', -.55), 1.]); td /= np.linalg.norm(td); J['tail1'] = tuple(ta); J['tail2'] = tuple(ta + td * tl * .34); J['tail3'] = tuple(ta + td * tl * .68); tend = ta + td * tl
    for sd, x in (('l', -w), ('r', w)):
        J['f' + sd + '1'] = (x, H * .70, -L * .52); J['f' + sd + '2'] = (x * 1.02, H * .48, -L * .36); J['f' + sd + '3'] = (x * 1.0, H * .17, -L * .42)
        J['b' + sd + '1'] = (x * .92, H * .78, L * .60); J['b' + sd + '2'] = (x * 1.05, H * .47, L * .38); J['b' + sd + '3'] = (x * 1.0, H * .27, L * .86)
    foot = {'f': (H * .0, -L * .52), 'b': (H * .0, L * .74)}; pr = []
    if s.get('farm'): # straighter behind, and up on their toes
        foot = {'f': (0., -L * .50), 'b': (0., L * .72)}
        for sd, x in (('l', -w), ('r', w)): J['f' + sd + '2'] = (x * 1.02, H * .43, -L * .50 + H * .035); J['f' + sd + '3'] = (x, H * .16, -L * .50); J['b' + sd + '2'] = (x * 1.05, H * .50, L * .52); J['b' + sd + '3'] = (x, H * .30, L * .72 + H * .055)
    toe = (lambda P, t, q: cap(P, t + [0, H * .02, 0], t + [0, -H * .045, -H * .018], H * .040 * k, H * .058 * k)) if s.get('farm') else (lambda P, t, q: ell(P, t + [0, -H * .012, -H * .045], q)) # [bone, fn]
    A = lambda b, f: pr.append((b, f)); by = H * (.70 if not cat else .74); r = H * g
    A('chest', lambda P: ell(P, (0, by, -L * .46), (r * .70, r * 1.0, L * .50))); A('spine', lambda P: ell(P, (0, by + H * .05 * (2 - s['waist']), L * .10), (r * .60 * s['waist'], r * .70 * s['waist'], L * .55))); A('hips', lambda P: ell(P, (0, H * .76, L * .60), (r * .64, r * .74, L * .38)))
    A('neck', lambda P: cap(P, (0, H * .80, -L * .62), hx + [0, -hd * .05, hd * .25], r * .62 * s.get('nt', 1.), hd * .66 * s.get('nt', 1.)))
    A('head', lambda P: ell(P, hx + [0, hd * .10, -hd * .05], (hd * .78, hd * .74, hd * .88))); mz = hx + np.array([0, -hd * .16, -hd * .55]); dr = s.get('droop', 0.); mt = mz + np.array([0, -hd * .10 - m * np.sin(dr), -m * np.cos(dr)])
    A('head', lambda P: cap(P, mz + [0, hd * .04, 0], mt + [0, hd * .06, 0], hd * .40 * mw, hd * .25 * mw)); A('jaw', lambda P: cap(P, mz + [0, -hd * .20, 0], mt + [0, -hd * .13, hd * .10], hd * .26 * mw, hd * .15 * mw))
    for sg in (-1, 1): A('head', lambda P, sg=sg: ell(P, hx + [sg * hd * .40, -hd * .12, -hd * .22], (hd * .40, hd * .40, hd * .44)))
    ears = []
    for sd, sg in (('ear_l', -1), ('ear_r', 1)):
        o = np.array(J[sd])
        if e == 'drop': ears.append((sd, lambda P, o=o, sg=sg: ell(P, o + [sg * hd * .16, -hd * .42, hd * .02], (hd * .13, hd * .60, hd * .36), rot(0, 0, sg * 13))))
        elif e == 'fold': ears.append((sd, lambda P, o=o, sg=sg: np.minimum(ell(P, o + [sg * hd * .06, hd * .10, 0], (hd * .13, hd * .32, hd * .26), rot(0, 0, -sg * 24)), ell(P, o + [sg * hd * .20, hd * .16, -hd * .20], (hd * .12, hd * .30, hd * .20), rot(-40, 0, sg * 20)))))
        elif e == 'side': ears.append((sd, lambda P, o=o, sg=sg: ell(P, o + [sg * hd * .50, -hd * .22, hd * .06], (hd * .56, hd * .20, hd * .11), rot(0, sg * -18, sg * s.get('er', -14)))))
        elif e == 'back': ears.append((sd, lambda P, o=o, sg=sg: ell(P, o + [sg * hd * .02, -hd * .02, hd * .32], (hd * .14, hd * .20, hd * .46), rot(-22, sg * 14, 0))))
        else: hh = s.get('eh', 1.0); ears.append((sd, lambda P, o=o, sg=sg, hh=hh: np.maximum(cap(P, o + [sg * -hd * .04, -hd * .20, 0], o + [sg * hd * .12, hd * .78 * hh, hd * .02], hd * .40, hd * .035), np.abs((P - o) @ (rot(0, sg * -28, 0) @ np.array([0, .10, 1.]))) - hd * .10)))
    if s.get('mane'): # along the crest and falling to one side, and a forelock
        a0 = np.array([0, H * 1.00, -L * .52]); b0 = hx + [0, hd * .72, hd * .30]; ears.append(('neck', lambda P: np.maximum(cap(P, a0, b0, hd * .46, hd * .40), np.abs(P[:, 0]) - H * .022)))
        for q in range(5): c0 = a0 + (b0 - a0) * (.12 + .19 * q); ears.append(('neck', lambda P, c0=c0: ell(P, c0 + [hd * .74, -hd * .52, 0], (hd * .20, hd * .88, hd * .44), rot(0, 0, 22))))
        ears.append(('head', lambda P: ell(P, hx + [0, hd * .66, -hd * .52], (hd * .26, hd * .20, hd * .50), rot(-38, 0, 0))))
    for sd, x in (('l', -w), ('r', w)):
        a, b, c = [np.array(J['f' + sd + str(i)]) for i in (1, 2, 3)]; t = np.array([x, H * .055, foot['f'][1]]); A('f' + sd + '1', lambda P, a=a, b=b: cap(P, a + [0, H * .03, 0], b, H * .135 * k, H * .078 * k)); A('f' + sd + '2', lambda P, b=b, c=c: cap(P, b, c, H * .070 * k, H * .046 * k)); A('f' + sd + '3', lambda P, c=c, t=t: cap(P, c, t, H * .046 * k, H * .050 * k)); A('f' + sd + '3', lambda P, t=t: toe(P, t, (H * .062 * k, H * .046 * k, H * .092 * k)))
        a, b, c = [np.array(J['b' + sd + str(i)]) for i in (1, 2, 3)]; t = np.array([x, H * .055, foot['b'][1]]); A('b' + sd + '1', lambda P, a=a, b=b: cap(P, a + [0, -H * .02, 0], b, H * .185 * k, H * .095 * k)); A('b' + sd + '2', lambda P, b=b, c=c: cap(P, b, c, H * .088 * k, H * .046 * k)); A('b' + sd + '3', lambda P, c=c, t=t: cap(P, c, t, H * .044 * k, H * .046 * k)); A('b' + sd + '3', lambda P, t=t: toe(P, t, (H * .060 * k, H * .044 * k, H * .090 * k)))
    tr = s['tr'] * H; T = [ta - td * L * .04, np.array(J['tail2']), np.array(J['tail3']), tend]; fl = s.get('brush', 1.)
    for i, b in enumerate(('tail1', 'tail2', 'tail3')): R0 = [1., .95 * fl, .85 * fl, .30 * fl]; A(b, lambda P, i=i, R0=R0: cap(P, T[i], T[i + 1], tr * R0[i], tr * R0[i + 1]))
    if s.get('ruff'): q = s['ruff']; A('neck', lambda P: ell(P, (0, H * .84, -L * .72), (r * .82 * q, r * 1.02 * q, L * .34))); A('chest', lambda P: ell(P, (0, H * .56, -L * .50), (r * .5, r * .62, L * .34)))
    if s.get('udder'): A('hips', lambda P: ell(P, (0, H * .47, L * .46), (H * .105, H * .10, H * .13)))
    eye = [hx + [sg * hd * (.40 if not cat else .37), hd * (.16 if not cat else .10), -hd * (.66 if not cat else .74)] for sg in (-1, 1)]; nose = mt + [0, hd * .16, -hd * .20 * mw]
    if s.get('farm'): eye = [hx + [sg * hd * .74, hd * .16, -hd * .46] for sg in (-1, 1)]; nose = mt + [0, hd * .02 - hd * .12 * np.sin(dr), -hd * .20 * mw]
    if s.get('jowl'): A('head', lambda P: ell(P, hx + [0, -hd * .42, -hd * .20], (hd * .52, hd * .66, hd * .74), rot(np.degrees(-dr * .5), 0, 0)))
    return J, pr, ears, foot, eye, nose, hx, tend
def build(name, s, paint, n0, n1):
    J, pr, ears, foot, eye, nose, hx, tend = shape(s); H, L = s['H'], s['L']; hd = s['head']; res = H * .0155; k = H * .024
    lo = np.array([-H * .42, -H * .02, hx[2] - hd * 1.4 - s['muz']]); hi = np.array([H * .42, max(hx[1] + hd * 2.0, H * 1.12), max(tend[2], L) + H * .10]); N = np.ceil((hi - lo) / res).astype(int); G = np.stack(np.meshgrid(*[lo[i] + np.arange(N[i]) * res for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
    WB = [i for i, (b, _) in enumerate(pr) if b in ('chest', 'spine', 'hips', 'neck')]
    def woolly(P, D): # a fleece: rounded tufts, on the body only
        if not s.get('wool'): return 0.
        f = 2 * np.pi / (H * .21); q = P + H * .02 * np.sin(P[:, [1, 2, 0]] * f * .6); b = np.abs(np.sin(q[:, 0] * f * .5) * np.sin(q[:, 1] * f * .5 + 1) ) + np.abs(np.sin(q[:, 2] * f * .5 + .5) * np.sin(q[:, 1] * f * .5 + q[:, 0] * f * .3)); return H * .026 * b * np.clip((D.min(1) - D[:, WB].min(1)) / (H * .03) + 1, 0, 1)
    def field(P):
        D = np.stack([f(P) for _, f in pr], 1); m = D.min(1); d = m - k * np.log(np.exp(-(D - m[:, None]) / k).sum(1)) + k * .35; E = np.stack([f(P) for _, f in ears], 1); return -.0 + np.minimum(d, E.min(1)) - woolly(P, D), D, E
    F = np.concatenate([field(G[i:i + 200000])[0] for i in range(0, len(G), 200000)]).reshape(N); V, T, _, _ = marching_cubes(F, 0.0); V = V * res + lo; V[:, 1] = np.maximum(V[:, 1], 0)
    e = H * .004; Nn = np.stack([field(V + np.eye(3)[i] * e)[0] - field(V - np.eye(3)[i] * e)[0] for i in range(3)], 1); Nn /= np.linalg.norm(Nn, axis=1, keepdims=True) + 1e-9
    f = np.einsum('ij,ij->i', np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]), Nn[T].sum(1)) > 0; T[f] = T[f][:, ::-1] # clockwise = front in the engine
    _, D, E = field(V); names = [b for b, _ in pr] + [b for b, _ in ears]; X = np.c_[D, E]; W = np.zeros((len(V), 23)); sft = H * .035
    for j, b in enumerate(names): W[:, BI[b]] = np.maximum(W[:, BI[b]], np.exp(-(X[:, j] - X.min(1)) / sft))
    for a, b in (('l', 'r'), ('r', 'l')): # one leg never pulls on the other
        for q in 'fb': own = W[:, [BI[q + a + str(i)] for i in (1, 2, 3)]].max(1); oth = W[:, [BI[q + b + str(i)] for i in (1, 2, 3)]].max(1); W[np.ix_(own > oth, [BI[q + b + str(i)] for i in (1, 2, 3)])] = 0
    W[W < W.max(1, keepdims=True) * .06] = 0; W /= W.sum(1, keepdims=True)
    par = X.argmin(1); part = np.array(names)[par]; ao = np.clip(field(V + Nn * H * .10)[0] / (H * .10), 0, 1) ** .7
    outs = {}; geo = None
    for pn, fn in paint.items():
        C = np.clip(fn(V, Nn, part, dict(mane=(par >= len(pr) + 2), H=H, L=L, hx=hx, hd=hd, eye=eye, nose=nose, tend=tend, foot=foot)), 0, 1); outs[pn] = C
    C0 = list(outs.values())[0]; lods = []
    for n in (n0, n1):
        t = lean(V, T, n, C0); u = np.unique(t); r = np.zeros(len(V), int); r[u] = np.arange(len(u)); parts = [(V[u], Nn[u], {p: c[u] for p, c in outs.items()}, ao[u], W[u], r[t])]
        def blob(c, rd, cols, bone, seg=(10, 7), R=None): # eyes, nose, collar tag
            a, b = seg; th = np.pi * np.arange(b + 1) / b; ph = 2 * np.pi * np.arange(a) / a; v = np.array([[np.sin(t_) * np.cos(p_), np.cos(t_), np.sin(t_) * np.sin(p_)] for t_ in th for p_ in ph]); q = np.array([[i * a + j, i * a + (j + 1) % a, (i + 1) * a + (j + 1) % a, (i + 1) * a + j] for i in range(b) for j in range(a)]); tt = np.r_[q[:, [0, 1, 2]], q[:, [0, 2, 3]]]; rd = np.broadcast_to(np.array(rd, float), 3); nn = v / rd; nn /= np.linalg.norm(nn, axis=1, keepdims=True); vv = v * rd
            if R is not None: vv = vv @ R.T; nn = nn @ R.T
            vv = vv + np.array(c); fl = np.einsum('ij,ij->i', np.cross(vv[tt[:, 1]] - vv[tt[:, 0]], vv[tt[:, 2]] - vv[tt[:, 0]]), nn[tt].sum(1)) > 0; tt[fl] = tt[fl][:, ::-1]; w = np.zeros((len(vv), 23)); w[:, BI[bone]] = 1; parts.append((vv, nn, {p: np.tile(rgb(cols if isinstance(cols, str) else cols[p]), (len(vv), 1)) for p in outs}, np.full(len(vv), .999 if bone == 'head' else .9), w, tt))
        ec = s['eyec']; cat = s.get('cat', 0)
        def surf(p, o): # push out from inside the head to the skin
            d = p - o; d /= np.linalg.norm(d); a_, b_ = 0., hd * 3
            for _ in range(24): md = (a_ + b_) / 2; ins = field((o + d * md)[None])[0][0] < 0; a_, b_ = (md, b_) if ins else (a_, md)
            return o + d * a_
        ej = [surf(q, hx + [0, hd * .06, -hd * .10]) for q in eye]; nz = surf(nose, nose + [0, -hd * .05, hd * .25])
        for sg, e_ in zip((-1, 1), ej):
            R = rot(-8, -sg * (62 if s.get('farm') else 30 if not cat else 20), 0); er = hd * (.180 if s.get('farm') else .175 if not cat else .225); blob(e_ + R @ np.array([0, 0, er * (.30 if not cat else .42)]), (er * 1.18, er * 1.12, er * .7), '191615', 'head', (10, 6), R); blob(e_ + R @ np.array([0, 0, er * (.22 if not cat else .34)]), (er, er * .96, er * .7), ec, 'head', (12, 7), R)
            blob(e_ + R @ np.array([0, 0, er * (-.16 if not cat else -.06)]), (er * (.58 if not cat else .34), er * (.60 if not cat else .74), er * .36), '14110f', 'head', (10, 6), R); blob(e_ + R @ np.array([-er * .24, er * .36, er * (-.36 if not cat else -.24)]), er * .22, 'ffffff', 'head', (6, 4))
        if not s.get('farm'): blob(nz, (hd * (.17 if not cat else .085), hd * (.125 if not cat else .06), hd * (.10 if not cat else .05)), s.get('nosec', '1d1a1b'), 'head', (9, 6))
        if s.get('collar'): # ring round the neck
            a = np.array([0, H * .80, -L * .62]); b = hx + [0, -hd * .05, hd * .25]; c = a + (b - a) * s.get('cl', .62); d = (b - a) / np.linalg.norm(b - a); x = np.array([1., 0, 0]); y = np.cross(d, x); n = 18; P = []
            for i in range(n):
                q = x * np.cos(2 * np.pi * i / n) + y * np.sin(2 * np.pi * i / n); lo_, hi_ = 0., H * .5
                for _ in range(22): md = (lo_ + hi_) / 2; ins = field((c + q * md)[None])[0][0] < 0; lo_, hi_ = (md, hi_) if ins else (lo_, md)
                P.append(c + q * (lo_ + H * .006))
            P = np.array(P); wd = H * .028; vv = np.r_[P - d * wd, P + d * wd, P - d * wd, P + d * wd]; o_ = P - c; o_ /= np.linalg.norm(o_, axis=1, keepdims=True); vv[2 * n:] -= np.r_[o_, o_] * H * .02; nn = np.r_[o_, o_, -d + 0 * o_, d + 0 * o_]; q = []
            for i in range(n): j = (i + 1) % n; q += [(i, j, n + j), (i, n + j, n + i), (2 * n + i, 2 * n + j, j), (2 * n + i, j, i), (n + i, n + j, 3 * n + j), (n + i, 3 * n + j, 3 * n + i)]
            q = np.array(q); fl = np.einsum('ij,ij->i', np.cross(vv[q[:, 1]] - vv[q[:, 0]], vv[q[:, 2]] - vv[q[:, 0]]), np.r_[o_, o_, o_, o_][q].sum(1)) > 0; q[fl] = q[fl][:, ::-1]; w = np.zeros((len(vv), 23)); w[:, BI['neck']] = 1; parts.append((vv, nn, {p: np.tile(rgb(s['collar']), (len(vv), 1)) for p in outs}, np.full(len(vv), .9), w, q))
        off = 0; VV, NN, CC, AA, WW, TT = [], [], {p: [] for p in outs}, [], [], []
        for v, nn, c, a, w, t_ in parts: VV.append(v); NN.append(nn); [CC[p].append(c[p]) for p in outs]; AA.append(a); WW.append(w); TT.append(t_ + off); off += len(v)
        VV, NN, AA, WW, TT = map(np.concatenate, (VV, NN, AA, WW, TT)); o4 = np.argsort(-WW, 1)[:, :4]; w4 = np.take_along_axis(WW, o4, 1); w4 /= w4.sum(1, keepdims=True); lods.append((VV, NN, {p: np.c_[np.concatenate(c), AA] for p, c in CC.items()}, o4, w4, TT))
    neckc = np.array([0, H * .80, -L * .62]) + (hx + [0, -hd * .05, hd * .25] - np.array([0, H * .80, -L * .62])) * s.get('cl', .62)
    info = dict(H=H, L=L, joints=[list(map(float, J[b])) for b in BONES], par=PAR, foot=dict(f=foot['f'][1], b=foot['b'][1]), w=s['w'], cat=s.get('cat', 0), collar=(neckc + [0, H * .06, H * .05]).tolist(), up=s.get('tup', .5), coats=list(paint)); print(name, [len(l[5]) for l in lods], len(V)); return name, info, lods
# ------------------------------------------------------------------ coats
def noise(V, f, seed=0):
    r = np.random.default_rng(seed); o = 0
    for i in range(5): d = r.normal(size=3); d /= np.linalg.norm(d); o = o + np.sin(V @ d * f * (1 + .35 * i) + r.uniform(0, 6.28))
    return o / 5
def mixc(a, b, t): t = np.clip(t, 0, 1)[:, None]; return a * (1 - t) + b * t
st = lambda x, a, b: np.clip((x - a) / (b - a), 0, 1)
def farm(base, face=None, legs=None, blotch=None, white=0, muzzle=None, hoof='2c2825', mane=None, pink=None, belly=None):
    def f(V, N, part, k):
        H, L, hx, hd = k['H'], k['L'], k['hx'], k['hd']; c = np.tile(rgb(base), (len(V), 1)) * (1 + .05 * noise(V, 20 / H, 1))[:, None]; q = noise(V, 14 / H, 4) * H * .02; leg = np.array([p[:2] in ('fl', 'fr', 'bl', 'br') for p in part]); head = np.isin(part, ['head', 'jaw']); ears = np.array([p.startswith('ear') for p in part]); tail = np.array([p.startswith('tail') for p in part])
        if belly: c = mixc(c, rgb(belly), st(-N[:, 1], .1, .7) * ~head)
        if blotch: b = noise(V * [1, .8, 1], 4.2 / H, blotch[1]) + .35 * noise(V, 9 / H, 5); c = mixc(c, rgb(blotch[0]), st(b, .02, .06) * np.where(leg, st(V[:, 1], H * .42, H * .5), 1) * ~head); c = mixc(c, rgb(blotch[0]), (head | ears) * st(np.abs(V[:, 0]) + q, hd * .20, hd * .27))
        if legs: c = mixc(c, rgb(legs), leg * st(H * .47 - V[:, 1] + q, 0, H * .05))
        if face: c = mixc(c, rgb(face), (head | ears) * st(hx[2] + hd * 1.0 - V[:, 2] + q, 0, hd * .2))
        if white: w = rgb('f1ebe0'); c = mixc(c, w, head * st(hd * (.26 if white == 1 else 9) - np.abs(V[:, 0]) + q * .3, 0, hd * .08) * (V[:, 2] < hx[2] + hd * .3)); c = mixc(c, w, leg * st(H * .20 - V[:, 1] + q, 0, H * .03))
        if white == 2: c = mixc(c, w, np.isin(part, ['neck', 'chest']) * st(-N[:, 1] - N[:, 2] * .5 + q / H * 2, .5, .8))
        mz = hx[2] - hd * .55
        if muzzle: c = mixc(c, rgb(muzzle), head * st((mz - V[:, 2]) - (mz - k['nose'][2]) * .62, 0, hd * .22))
        for sg in (-1, 1): c = mixc(c, rgb('1d1717'), head * st(hd * .10 - np.linalg.norm((V - (k['nose'] + [sg * hd * .20, hd * .02, 0])) * [1, 1, .6], axis=1), 0, hd * .04)) # nostrils
        if pink: c = mixc(c, rgb(pink), (part == 'hips') * st(H * .52 - V[:, 1], 0, H * .03) * st(H * .15 - np.abs(V[:, 0]), 0, H * .02) * (np.abs(V[:, 2] - L * .46) < H * .16))
        if mane: c = mixc(c, rgb(mane) * (1 + .10 * np.sign(noise(V * [1, .3, 1], 60 / H, 9)))[:, None], (k['mane'] | tail) * 1.)
        elif blotch or tail.any(): c = mixc(c, rgb(base if not blotch else 'efe9dc'), tail * .6)
        c = mixc(c, rgb(hoof), leg * st(H * .050 - V[:, 1], 0, H * .008)); return c
    return f
def coat(base, belly=None, ear=None, white=None, saddle=None, patch=None, stripes=None, mask=None, socks=None, tip=None, points=None):
    def f(V, N, part, k):
        H, L, hx, hd = k['H'], k['L'], k['hx'], k['hd']; c = np.tile(rgb(base), (len(V), 1)) * (1 + .05 * noise(V, 40 / H * .5, 1))[:, None]; q = noise(V, 14 / H, 4) * H * .03; leg = np.array([p[:2] in ('fl', 'fr', 'bl', 'br') for p in part]); body = np.isin(part, ['chest', 'spine', 'hips', 'neck']); head = np.isin(part, ['head', 'jaw']); tail = np.array([p.startswith('tail') for p in part]); ears = np.array([p.startswith('ear') for p in part])
        if belly: c = mixc(c, rgb(belly), st(-N[:, 1] + q / H * 2, .15, .55) * (body | head) * .9); c = mixc(c, rgb(belly), st(H * .34 - V[:, 1] + q, 0, H * .10) * leg)
        if saddle: c = mixc(c, rgb(saddle), st(V[:, 1] + q * 2, H * .70, H * .76) * (V[:, 2] > -L * .75) * (body | leg)); c = mixc(c, rgb(saddle), tail * st(N[:, 1], -.2, .2))
        if stripes: ph = np.where(tail, V[:, 2] * 62 / H * .34, np.where(head, np.abs(V[:, 0]) * 105 / H * .25 + V[:, 2] * 10, V[:, 2] * 46 / H * .30 + V[:, 1] * 9 / H * .25)) + q * 60 / H * .25; s_ = st(np.sin(ph * 2), .15, .55) * np.where(body, st(N[:, 1], -.45, .1), np.where(leg, .75, np.where(head, st(V[:, 1], hx[1] + hd * .05, hx[1] + hd * .25), .95))); c = mixc(c, rgb(stripes), s_ * .85)
        if patch: pcol, spots = patch; 
        if patch:
            for (px, py, pz, r) in spots: c = mixc(c, rgb(pcol), st(r * H - np.linalg.norm((V - [px * H, py * H, pz * L]) * [1, 1, 1], axis=1) + q * 2, 0, H * .02))
            c = mixc(c, rgb(pcol), (head | ears) * st(np.abs(V[:, 0]) + q * .4, hd * .16, hd * .24) * st(V[:, 1], hx[1] - hd * .30, hx[1] - hd * .1))
        if ear: c = mixc(c, rgb(ear), ears * .9)
        if mask: c = mixc(c, rgb(mask), head * st(hx[2] - hd * .45 - V[:, 2], 0, hd * .35))
        if points: c = mixc(c, rgb(points), np.maximum.reduce([ears * 1., head * st(hx[2] - hd * .30 - V[:, 2], 0, hd * .5), leg * st(H * .30 - V[:, 1], 0, H * .22), tail * 1.]))
        if white: w = rgb('f1eee6'); c = mixc(c, w, st(-N[:, 1] * .4 - N[:, 2] + q / H * 3, .45, .70) * np.isin(part, ['chest', 'neck']) * st(H * .98 - V[:, 1], 0, H * .05)); c = mixc(c, w, st(-N[:, 1] + q / H * 3, .35, .6) * body); c = mixc(c, w, head * st(hx[1] - hd * .05 - V[:, 1] + q * .5, 0, hd * .10) * st(hx[2] - hd * .10 - V[:, 2], 0, hd * .2))
        if white == 2: w = rgb('f1eee6'); c = mixc(c, w, head * st(hd * .15 - np.abs(V[:, 0]) + q * .2, 0, hd * .05) * (V[:, 2] < hx[2])); c = mixc(c, w, np.isin(part, ['neck']) * st(L * .16 - np.abs(V[:, 2] + L * .74) + q, 0, L * .05))
        if socks: c = mixc(c, rgb(socks), leg * st(H * .22 - V[:, 1] + q, 0, H * .03))
        if tip: d = np.linalg.norm(V - k['tend'], axis=1); c = mixc(c, rgb(tip), tail * st(H * .22 - d, 0, H * .04))
        return c
    return f
DOG = dict(waist=.90, up=.74, fw=.72, eyec='7a4a26', collar='b8413c', td=-.62)
FARM = dict(farm=1, eyec='3a2417', td=-6.)
S = {
 'cow': (dict(FARM, H=1.38, L=.98, w=.235, bulk=.345, waist=1.28, leg=.80, droop=.55, jowl=1, neck=.50, up=.26, fw=.98, head=.205, muz=.270, mw=1.42, nt=1.02, ear='side', tail=.80, tr=.020, brush=1.3, udder=1), dict(friesian=farm('efe9dc', blotch=('26242a', 3), muzzle='c99a90', pink='d9a59a'), friesian2=farm('efe9dc', blotch=('2b282c', 11), muzzle='4a4040', pink='d9a59a'), hereford=farm('9a4f30', white=2, muzzle='d9a99c', pink='cf9c90'), angus=farm('2c2a2f', muzzle='3a3536', pink='4a4042')), 3600, 700),
 'sheep': (dict(FARM, H=.66, L=.45, w=.115, bulk=.375, waist=1.36, leg=.72, neck=.17, up=.66, fw=.72, droop=.5, jowl=1, head=.108, muz=.098, mw=1.08, nt=1.18, ear='side', er=-24, tail=.20, tr=.060, wool=1), dict(suffolk=farm('ece5d2', face='2f2c2f', legs='2f2c2f'), white=farm('eee7d6', face='e6dccb', legs='ded3c0', muzzle='b98f86'), grey=farm('b3aa9c', face='46403f', legs='46403f')), 5200, 700),
 'horse': (dict(FARM, H=1.54, L=.90, w=.180, bulk=.290, waist=1.10, leg=.80, droop=.85, jowl=1, neck=.66, up=.84, fw=.76, head=.200, muz=.360, mw=1.12, nt=1.22, ear='prick', eh=.75, tail=.86, tr=.050, brush=1.7, mane=1), dict(bay=farm('7d4a2c', legs='2a2422', mane='241f1e', muzzle='3a2c28'), grey=farm('c3c2c0', legs='8d8c90', mane='e6e3dc', muzzle='6a666a'), chestnut=farm('a05c30', white=1, mane='c98a50', muzzle='b98a78'), pinto=farm('efe8da', blotch=('6a4028', 7), mane='3a2a22', muzzle='c9a094')), 4800, 820),
 'lab': (dict(DOG, H=.56, L=.33, w=.085, bulk=.285, leg=1.05, neck=.15, head=.110, muz=.085, mw=1.08, ear='drop', tail=.36, tr=.050), dict(golden=coat('d9b277', 'ecd3a3', 'c4935a'), black=coat('2b2a2e', '3a383c'), choc=coat('6a4430', '7d5640', '57372a')), 3000, 700),
 'staff': (dict(DOG, H=.40, L=.27, w=.090, bulk=.36, leg=1.35, neck=.10, head=.112, muz=.050, mw=1.25, ear='fold', tail=.24, tr=.042, waist=.90, nt=1.15, collar='4f7f9a'), dict(blue=coat('6f757e', None, None, 1), brindle=coat('6b4a34', None, None, 1, stripes='3a2a22'), red=coat('a8683f', None, None, 1)), 2800, 650),
 'collie': (dict(DOG, H=.52, L=.32, w=.075, bulk=.27, leg=.92, neck=.14, head=.096, muz=.092, mw=.86, ear='fold', tail=.40, tr=.060, brush=1.6, ruff=1.12, collar='3f78a8'), dict(black=coat('29292e', None, None, 2, socks='f1eee6', tip='f1eee6'), red=coat('8a4f30', None, None, 2, socks='f1eee6', tip='f1eee6')), 3000, 700),
 'jack': (dict(DOG, H=.30, L=.21, w=.055, bulk=.30, leg=1.05, neck=.085, head=.076, muz=.058, mw=.95, ear='fold', tail=.13, tr=.050, td=.9, tup=.2, collar='b8413c'), dict(tan=coat('efebe0', patch=('a9683a', [(.2, .85, .5, .30), (-.25, .75, -.1, .22)])), dark=coat('efebe0', patch=('3a302b', [(-.2, .85, .4, .32), (.2, .8, -.3, .16)]))), 2600, 600),
 'grey': (dict(DOG, H=.68, L=.37, w=.070, bulk=.245, leg=.72, neck=.205, head=.088, muz=.115, mw=.74, ear='back', tail=.46, tr=.028, waist=.68, nt=.78, td=-1.6, collar='6f4f8a', cl=.5), dict(grey=coat('8b8f98', 'a9adb4', None, 1), fawn=coat('c9a277', 'e0c49c')), 2800, 650),
 'sausage': (dict(DOG, H=.245, L=.29, w=.060, bulk=.40, leg=1.45, neck=.10, head=.075, muz=.078, mw=.86, ear='drop', tail=.22, tr=.070, waist=1.0, collar='3f7f5a'), dict(tan=coat('9a5a34', 'ab6a40', '7f4628'), blacktan=coat('2f2826', 'a8683c', None, None, socks='a8683c', mask='7a4a30')), 2600, 600),
 'shep': (dict(DOG, H=.62, L=.38, w=.080, bulk=.275, leg=1.0, neck=.165, head=.106, muz=.108, mw=.92, ear='prick', eh=1.15, tail=.44, tr=.056, brush=1.3, ruff=1.02, td=-1.1, collar='2f3337'), dict(saddle=coat('b98a58', 'd2ad7c', None, None, saddle='2c2826', mask='352c29')), 3000, 700),
 'cat': (dict(H=.245, L=.175, w=.045, bulk=.285, leg=.92, neck=.070, head=.062, muz=.010, mw=.90, ear='prick', eh=.95, tail=.29, tr=.058, waist=1.02, up=.92, fw=.70, td=.10, eyec=dict(tabby='9fbf4a', ginger='d9a03a', black='d9c23a', tux='8fbf5a', siam='5fa8d9', calico='b9bf4a'), nosec=dict(tabby='a8685f', ginger='d98a80', black='2a2526', tux='d98a80', siam='4a3a36', calico='d98a80'), cat=1), dict(tabby=coat('9a8c7a', 'cbbfa8', None, None, stripes='4a4038'), ginger=coat('d08a48', 'efd2a4', None, None, stripes='a8602c'), black=coat('2a2a30', '35353b'), tux=coat('2c2c32', None, None, 1, socks='f1eee6'), siam=coat('e6d8c0', 'f0e6d4', points='5a463c'), calico=coat('f0ece2', patch=('c9803f', [(.2, .9, .5, .5), (-.2, .9, -.5, .45), (.1, .8, .1, .2)]))), 2400, 560)}
def one(k): return build(k, *S[k])
if __name__ == '__main__':
    os.makedirs(H_ + '/../../../assets/beast', exist_ok=True); from concurrent.futures import ProcessPoolExecutor
    ks = sys.argv[1:] or list(S)
    with ProcessPoolExecutor(3) as ex: R = list(ex.map(one, ks))
    idx, blob = {}, b''
    old = H_ + '/../../../assets/beast/beasts.bin'
    if sys.argv[1:] and os.path.exists(old): # only some of them: the others stay as they are
        o = open(old, 'rb').read(); n0 = struct.unpack('<I', o[:4])[0]; was = json.loads(o[4:4 + n0])
        for q, e in was.items():
            if q not in ks: z = o[4 + n0 + e['o']:4 + n0 + e['o'] + e['z']]; idx[q] = dict(e, o=len(blob)); blob += z
    for n, info, lods in R:
        raw, e = b'', []
        for V, N, C, B, W, T in lods:
            d = {}
            for k, a in [('V', V.astype('<f4')), ('N', N.astype('<f4')), ('B', B.astype('<i4')), ('W', W.astype('<f4')), ('I', T.astype('<i4'))] + [('C_' + p, np.round(np.clip(c, 0, 1) * 255).astype('u1')) for p, c in C.items()]: b = a.tobytes(); d[k] = [len(raw), len(b)]; raw += b; raw += b'\0' * (-len(raw) % 4)
            e.append(d)
        z = zlib.compress(raw, 9); idx[n] = dict(info=info, o=len(blob), z=len(z), n=len(raw), lods=e); blob += z
    j = json.dumps(idx, separators=(',', ':')).encode(); open(H_ + '/../../../assets/beast/beasts.bin', 'wb').write(struct.pack('<I', len(j)) + j + blob); print(round(len(blob) / 1e6, 2), 'MB')
