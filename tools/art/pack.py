"""Packs every finished part into assets/people/people.bin. python pack.py"""
import sys, json, zlib, struct
from acc import *
from scipy.spatial import cKDTree
import meshoptimizer as mo, body as Bd
DST = __file__.rsplit('/', 1)[0] + '/../../assets/people/people.bin'
blobs, idx, off = [], {}, 0
def put(name, **arr):
    global off
    e = {}; raw = b''
    for k, (a, ty) in arr.items(): b = np.ascontiguousarray(a).astype(ty).tobytes(); e[k] = [len(raw), len(b)]; raw += b
    z = zlib.compress(raw, 9); idx[name] = dict(o=off, z=len(z), n=len(raw), a=e); blobs.append(z); off += len(z)
q_ = lambda a, s: np.round(np.asarray(a, float) * s) / s
HI = dict(track=6800, trainers=2600, hightops=2600, boots=2600, smart=2200, coat=6500, hoodie=6500)
import ctypes as ct, meshoptimizer.simplifier as _ms
_z, _f, _u = ct.c_size_t, ct.POINTER(ct.c_float), ct.POINTER(ct.c_uint)
SIMP = _ms.lib.meshopt_simplifyWithAttributes; SIMP.restype = _z # the wheel leaves the signature undeclared
SIMP.argtypes = [_u, _u, _z, _f, _z, _z, _f, _z, _f, _z, ct.POINTER(ct.c_ubyte), _z, ct.c_float, ct.c_uint, _f]
def simp(V, T, target, err=.08, UV=None):
    if len(T) <= target: return T
    p = np.ascontiguousarray(V, 'f4'); a = np.ascontiguousarray(UV if UV is not None else np.zeros((len(V), 2)), 'f4'); w = np.full(2, 1.6 if UV is not None else 0, 'f4'); I = np.ascontiguousarray(T.ravel(), 'u4'); out = np.zeros(len(I), 'u4'); q = lambda x, t: x.ctypes.data_as(t)
    n = SIMP(q(out, _u), q(I, _u), len(I), q(p, _f), len(p), p.strides[0], q(a, _f), a.strides[0], q(w, _f), 2, None, int(target) * 3, err, 0, None); return out[:n].reshape(-1, 3).astype(int)
def compact(d, T): u = np.unique(T); r = np.zeros(len(d['V']), int); r[u] = np.arange(len(u)); return {k: (v[u] if len(v) == len(d['V']) and k != 'T' else v) for k, v in d.items() if k != 'T'} | dict(T=r[T])
class Fat: # how the figure changes with the weight and muscle sliders
    def __init__(s, sex):
        base = slim(sex); av = avg(sex); used = sorted({i for f in F for i in f}); X = [retarget(shape(sex, 'average', 'min'), sex) - base, retarget(shape(sex, 'average', 'max'), sex) - base, retarget(shape(sex, 'min', 'average'), sex) - av, retarget(shape(sex, 'max', 'average'), sex) - av]; s.t = cKDTree(base[used]); s.D = np.stack([x[used] for x in X], 1)
    def __call__(s, V): d, i = s.t.query(V, 6); w = 1 / (d + .004); w /= w.sum(1, keepdims=True); D = (s.D[i] * w[..., None, None]).sum(1); return D * np.clip((1.56 - V[:, 1]) / .07, 0, 1)[:, None, None]
def bones4(W_): o = np.argsort(-W_, 1)[:, :4]; w = np.take_along_axis(W_, o, 1); w /= np.maximum(w.sum(1, keepdims=True), 1e-9); return o, w
KS = {'male': .855, 'female': .805}
def anime(V, sex, W_=None, arm=None):
    """Drawn proportions: narrower shoulders, slender neck, slightly bigger head sitting lower."""
    V = np.array(V, float); sx = SX[sex]['sx']; k = 1 - KS[sex]; y = V[:, 1].copy(); a = W_[:, ARM['r'] + ARM['l']].sum(1) if arm is None else arm; tr = k * ss(.98, 1.14, y); V[:, 0] *= 1 - .06 * (1 - a) * (1 - ss(.98, 1.14, y)); V[:, 0] -= np.sign(V[:, 0]) * (tr * np.minimum(np.abs(V[:, 0]), sx) * (1 - a) + k * sx * a)
    neck = ss(1.455, 1.50, y) * (1 - ss(1.56, 1.60, y)); hd = W_[:, BN.index('head')] + W_[:, BN.index('neck')] if W_ is not None else np.zeros(len(V)); r = np.hypot(V[:, 0], V[:, 2] - .008); q = 1 - .15 * neck * (r < .075) * (hd > .25); V[:, 0] *= q; V[:, 2] = .008 + (V[:, 2] - .008) * q
    t = ss(1.47, 1.545, y)[:, None]; pv = np.array([0, 1.535, .010]); return V * (1 - t) + (pv + (V - pv) * 1.13 - [0, .030, 0]) * t
def jaw(P): # fuller cheeks, a rounder and slightly higher chin. Head space, eyes at the origin
    P = np.array(P, float); y = P[:, 1]; f = ss(.012, -.030, P[:, 2]); lo = np.clip(-y - .014, 0, 1); b = np.exp(-((y + .068) / .034) ** 2); c = np.exp(-((y + .104) / .016) ** 2) * ss(-.05, -.08, P[:, 2]); P[:, 0] *= 1 + f * (.085 * b + .16 * c); P[:, 1] += f * lo * .115; return P
def bonepos(P, sex): P = np.array(P, float); arm = np.array([1.0 if b[:3] in ('ua_', 'fa_', 'ha_', 'f1_', 'f2_', 't1_', 't2_') or Bd.finger(b) else 0 for b in BN]); return anime(P, sex, None, arm)
def write(name, d, fat, target, extra=None):
    d = dict(d); d['uv2'] = np.c_[d['lay'] + 64 * d['kind'], d['ol']]; d['col'] = np.c_[d['a'] / 255, d['b'] / 255, d['ao'], d['c'] / 255]; D = fat(d['V']) if fat is not None else None
    if D is not None:
        for _ in range(0): pass
        d['D'] = D
    d['V'] = anime(d['V'], 'male' if name.endswith('_m') else 'female', d['W'])
    keep = {k: d[k] for k in ('V', 'N', 'UV', 'uv2', 'col', 'W', 'T') + (('D',) if D is not None else ())}
    for l, T in ((0, simp(d['V'], d['T'], HI.get(name[:-2], 5200), .006, d['UV'])), (1, simp(d['V'], d['T'], target, .08, d['UV']) if target else None)):
        if T is None: continue
        c = compact(keep, T); o, w = bones4(c['W']); arr = dict(V=(q_(c['V'], 8192), '<f4'), N=(q_(c['N'], 256), '<f4'), UV=(q_(c['UV'], 4096), '<f4'), UV2=(q_(c['uv2'], 64), '<f4'), C=(np.c_[c['col'][:, :2], q_(c['col'][:, 2], 128), c['col'][:, 3]], '<f4'), B=(o, '<i4'), W=(q_(w, 1024), '<f4'), I=(c['T'][:, ::-1], '<i4')) # Godot winds the other way
        if D is not None: arr |= {f'D{i}': (q_(c['D'][:, i], 4096), '<f4') for i in range(4)}
        put(f'{name}{l}', **arr)
def load(n, sex): z = np.load(f'{OUT}/w_{n}_{sex}.npz'); return pad({k: z[k] for k in z.files})
def join(a, b): o = {k: np.concatenate([a[k], b[k]]) for k in a if k != 'T'}; o['T'] = np.r_[a['T'], b['T'] + len(a['V'])]; return o
def hidden(sk, g, reach, rings=2):
    tree = BVHTree.FromPolygons([Vector(v) for v in g['V']], [tuple(t) for t in g['T']]); cov = np.array([tree.ray_cast(Vector(p + n * .0005), Vector(n), reach)[0] is not None or (lambda q: q[0] is not None and q[3] < .012 and (np.array(q[0]) - p) @ n < 0)(tree.find_nearest(Vector(p), .012)) for p, n in zip(sk['V'], sk['N'])]); T = sk['T']
    for _ in range(rings): bad = np.zeros(len(cov), bool); t = ~cov[T].all(1); bad[T[t].ravel()] = True; cov &= ~bad
    return cov[T].all(1)
def pad(d): # older parts were weighted before the fingers had bones of their own
    if d['W'].shape[1] < len(BN): d['W'] = np.c_[d['W'], np.zeros((len(d['W']), len(BN) - d['W'].shape[1]))]
    return d
def handed(sk, sex): # off with the scanned hands, on with the good ones, sewn into the arm just above the wrist
    import handkit as K; Rb, Tb = bind(sex); V = sk['V']; cut = np.zeros(len(V), bool); T0s, T1s, add = [], [], []; off = len(V); k = Bd.HANDS[sex]; S = {q: sk[q].copy() for q in sk}
    for s in 'rl':
        i = BN.index('ha_' + s); q = (V - Tb[i]) @ Rb[i]; near = (np.abs(q[:, 0]) < .13) & (np.abs(q[:, 2]) < .13) & (q[:, 1] < .10); cut |= near & (q[:, 1] < .024)
        hv, ht, hn, hw, uv, _ = K.side(s, k); arm = np.where(near & (q[:, 1] > .008))[0]; A = q[arm]; f = ss(.004, .030, hv[:, 1]); up = f > 0; t = cKDTree(A); D, I = t.query(hv[up], 5); w = 1 / (D + 1e-4) ** 2; w /= w.sum(1, keepdims=True); on = (A[I] * w[..., None]).sum(1); hv = hv.copy(); c = np.array([A[:, 0].mean(), 0, A[:, 2].mean()])
        # follow the arm's own section: same height, its radius in that direction
        ang = np.arctan2(A[:, 2] - c[2], A[:, 0] - c[0]); rad = np.hypot(A[:, 0] - c[0], A[:, 2] - c[2]); kt = cKDTree(np.c_[np.cos(ang) * .03, np.sin(ang) * .03, A[:, 1]]); u = hv[up]; a2 = np.arctan2(u[:, 2] - c[2], u[:, 0] - c[0]); D, I = kt.query(np.c_[np.cos(a2) * .03, np.sin(a2) * .03, u[:, 1]], 6); w = 1 / (D + 1e-3) ** 2; w /= w.sum(1, keepdims=True); r = (rad[I] * w).sum(1) - .0004
        tgt_ = np.c_[c[0] + np.cos(a2) * r, u[:, 1], c[2] + np.sin(a2) * r]; hv[up] = u + (tgt_ - u) * f[up][:, None]; hn = normals(hv, ht)
        W = np.zeros((len(hv), len(BN))); W[:, i] = hw[:, 0]; [W.__setitem__((slice(None), BN.index(f'{K.FN[j // 3]}{j % 3 + 1}_{s}')), hw[:, j + 1]) for j in range(15)]; g_ = ss(-.012, .030, hv[:, 1])[:, None] * .85; W = W * (1 - g_); W[:, BN.index('fa_' + s)] += g_[:, 0]
        n = len(hv); e = dict(V=hv @ Rb[i].T + Tb[i], N=hn @ Rb[i].T, UV=uv, W=W, P=np.zeros((n, sk['P'].shape[1])), a=np.full(n, sk['a'][0]), b=np.full(n, sk['b'][0]), c=np.full(n, sk['c'][0]), kind=np.ones(n), lay=np.full(n, 31.), ol=np.zeros(n), ao=np.clip(1 - .5 * ss(.0, -.03, hv[:, 1]) * 0, 0, 1)); add.append(e); T0s.append(simp(hv, ht, 2600, .02, np.clip(uv, -1.5, 3)) + off); T1s.append(simp(hv, ht, 300, .12) + off); off += n
    keepT = sk['T'][~cut[sk['T']].any(1)]
    for q in S:
        if q != 'T': S[q] = np.concatenate([sk[q]] + [e[q] for e in add])
    S['T'] = keepT; return S, np.concatenate(T0s), np.concatenate(T1s)
def main():
    reset(); man = dict(hem={}, parts=idx)
    for sex, s in (('male', 'm'), ('female', 'f')):
        fat = Fat(sex); sk, h0, h1 = handed(load('skin', sex), sex); t_ = sk['T']; sk['T'], T1 = np.r_[simp(sk['V'], t_, 5200, .003), h0], np.r_[simp(sk['V'], t_, 620), h1]; 
        for n in []: # tops and legs are cut by tailor.py now and live in wear.bin
            d = load(n, sex)
            if n in SKIRTS: # opaque shorts beneath
                u = load('leggings', sex); k = u['P'][u['T']].mean(1)[:, 1] > .64; u = compact(u, u['T'][k]); u['a'][:] = u['b'][:] = u['c'][:] = DARK; u['lay'][:] = LAYER['plain']; u['ol'][:] = 1; d = join(d, u)
            write(f'{n}_{s}', d, fat, 1300 if n in TOPS else 750); man['hem'][f'{n}_{s}'] = float(d['V'][d['T']][:, :, 1][np.abs(d['V'][d['T']][:, :, 0]).max(1) < .16].min()) if n in TOPS else float(d['V'][:, 1].min())
            for l, T in ((0, sk['T']), (1, T1)):
                h = hidden(dict(sk, T=T), d, .26 if n in SKIRTS + ('coat',) else .07, 2 if l == 0 else 1); put(f'h_{n}_{s}{l}', H=(h, 'u1'))
        for n in ('trainers', 'hightops', 'boots', 'smart', 'sliders'):
            d = load(n, sex); write(f'{n}_{s}', d, None, 420)
            for l, T in ((0, sk['T']), (1, T1)): h = hidden(dict(sk, T=T), d, .05, 1) if n != 'sliders' else np.zeros(len(T), bool); h |= (sk['V'][T].mean(1)[:, 1] < (.05 if n != 'sliders' else .0)); put(f'h_{n}_{s}{l}', H=(h, 'u1'))
        # skin keeps vertex order so the masks line up: write both levels by hand
        for l, T in ((0, sk['T']), (1, T1)):
            c = compact({k: sk[k] for k in ('V', 'N', 'UV', 'W', 'T', 'a', 'b', 'c', 'ao', 'kind', 'lay', 'ol')}, T); o, w = bones4(c['W']); D = fat(c['V']); put(f'skin_{s}{l}', V=(q_(anime(c['V'], sex, c['W']), 8192), '<f4'), N=(q_(c['N'], 256), '<f4'), UV=(q_(np.where((c['lay'] > 30.5)[:, None], c['UV'], anime(c['V'], sex, c['W'])[:, :2]), 4096), '<f4'), UV2=(np.c_[c['lay'] + 64 * c['kind'], c['ol']], '<f4'), C=(np.c_[c['a'] / 255, c['b'] / 255, q_(c['ao'], 128), c['c'] / 255], '<f4'), B=(o, '<i4'), W=(q_(w, 1024), '<f4'), I=(c['T'][:, ::-1], '<i4'), **{f'D{i}': (q_(D[:, i], 4096), '<f4') for i in range(4)})
        for i in range(1, 8): write(f'hat{i}_{s}', load(f'hat{i}', sex), None, 420)
        for i in range(1, 5): write(f'glasses{i}_{s}', load(f'glasses{i}', sex), None, 160)
        for i in range(2, 5): write(f'beard{i}_{s}', (lambda d: dict(d, V=jaw(d['V'] - EYE_) + EYE_))(load(f'beard{i}', sex)), None, 200)
        h = dict(np.load(f'{OUT}/folk_{sex}.npz')); h['P'] = np.where((h['P'] == 2) & (h['V'][:, 1] < -.055) & (h['V'][:, 2] < -.02), 1, h['P']); V = h['V'] + EYE_; W_ = one('head', len(V)); o, w = bones4(W_); base = anime(V, sex, W_); fj = lambda Q: anime(jaw(Q - EYE_) + EYE_, sex, W_); base = fj(V); mv = lambda D: fj(V + D) - base
        for l in (0, 1):
            T = h['T'] if l == 0 else h['T1']; c = compact(dict(V=base, N=h['N'], UV=h['UV'], U2=np.c_[h['P'], np.zeros(len(V))], o=o, w=w, T=T, **{f'C{i}': mv(D) for i, D in enumerate(h['C'])}, **({f'M{i}': mv(D) for i, D in enumerate(h['M'])} if l == 0 else {})), T)
            put(f'head_{s}{l}', V=(q_(c['V'], 8192), '<f4'), N=(q_(c['N'], 256), '<f4'), UV=(c['UV'], '<f4'), UV2=(c['U2'], '<f4'), B=(c['o'], '<i4'), W=(c['w'], '<f4'), I=(c['T'][:, ::-1], '<i4'), **{k: (q_(c[k], 8192), '<f4') for k in c if k[0] in 'CM' and len(k) == 2})
        man['shape'] = [str(x) for x in h['cn']]; man['feel'] = [str(x) for x in h['mn']]
        BR, BT = bind(sex); man['bind_' + s] = [[*map(float, R.T.ravel()), *map(float, T_)] for R, T_ in zip(BR, bonepos(BT, sex))]; man['rest_' + s] = [list(map(float, x)) for x in bonepos(rest(sex), sex)]
    man['bones'] = BN; man['par'] = PAR; j = json.dumps(man, separators=(',', ':')).encode()
    with open(DST, 'wb') as f: f.write(struct.pack('<I', len(j))); f.write(j); [f.write(b) for b in blobs]
    print('OK', round((off + len(j)) / 1e6, 2), 'MB', len(idx), 'parts'); print(man['hem'])
    for k in ('skin_m', 'trainers_m', 'hat1_m', 'head_m'): print(k, [idx[k + str(l)]['a']['I'][1] // 12 for l in (0, 1)], end=' ')
if __name__ == "__main__": main()
