"""Packs the tailored wardrobe into assets/people/wear.bin and wear.png. python wearpack.py [names to rebuild]"""
import sys, os, json, struct, zlib, subprocess; HERE = os.path.dirname(os.path.abspath(__file__)); sys.argv, ARGS = [sys.argv[0]], sys.argv[1:]
src = open(HERE + '/pack.py').read().replace('\nif __name__ == "__main__": main()\n', '\n'); exec(compile(src, HERE + '/pack.py', 'exec'), globals())
from tailor import TOPS2, LEGS2, Fig, S as SZ; from PIL import Image
GP = HERE + '/../../assets/people/'; COLS = 6
def simpn(V, T, N, UV, target, err, seams=False): # keeps folds and drawn detail when thinning
    if len(T) <= target: return T
    p = np.ascontiguousarray(V, 'f4'); a = np.ascontiguousarray(np.c_[UV * 1.0, N * .035], 'f4'); w = np.full(5, 1., 'f4'); I = np.ascontiguousarray(T.ravel(), 'u4'); out = np.zeros(len(I), 'u4'); q = lambda x, t: x.ctypes.data_as(t)
    lk = None
    if seams: _, iv, ct_ = np.unique(np.round(V * 20000).astype(int), axis=0, return_inverse=True, return_counts=True); used = np.zeros(len(V), bool); used[np.unique(T)] = True; lkb = np.ascontiguousarray((ct_[iv.ravel()] > 1) & used, 'u1'); lk = lkb.ctypes.data_as(ct.POINTER(ct.c_ubyte)) # cloth never opens along a seam
    n = SIMP(q(out, _u), q(I, _u), len(I), q(p, _f), len(p), p.strides[0], q(a, _f), a.strides[0], q(w, _f), 5, lk, int(target) * 3, err, 0, None); return out[:n].reshape(-1, 3).astype(int)
f = open(GP + 'people.bin', 'rb'); n_ = struct.unpack('<I', f.read(4))[0]; PM = json.loads(f.read(n_)); PB = 4 + n_
def old(k): e = PM['parts'][k]; f = open(GP + 'people.bin', 'rb'); f.seek(PB + e['o']); r = zlib.decompress(f.read(e['z'])); g_ = lambda q, t, c: np.frombuffer(r[e['a'][q][0]:e['a'][q][0] + e['a'][q][1]], t).reshape(-1, c); return dict(V=g_('V', '<f4', 3).astype(float), N=g_('N', '<f4', 3).astype(float), T=g_('I', '<i4', 3)[:, ::-1])
class Fat2(Fat): # measured on the drawn proportions, since these clothes are cut to them
    def __init__(s, sex): super().__init__(sex); used = sorted({i for f in F for i in f}); s.t = cKDTree(anime(slim(sex), sex, weights())[used])
def bake(V, N, T, n=48, dist=.22): # soft contact shade
    import trimesh; m = trimesh.Trimesh(V, T, process=False); it = m.ray; k = np.arange(n) + .5; z = np.sqrt(1 - k / n); r = np.sqrt(k / n); g_ = np.pi * (3 - 5 ** .5); L = np.stack([r * np.cos(g_ * k), r * np.sin(g_ * k), z], 1); a = np.where(np.abs(N[:, :1]) < .9, [[1, 0, 0]], [[0, 1, 0]]); t = np.cross(N, a); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9); b = np.cross(N, t); acc = np.zeros(len(V)); O_ = V + N * .004
    for l in L: d = t * l[0] + b * l[1] + N * l[2]; loc, ir, _ = it.intersects_location(O_, d, multiple_hits=False); q = np.zeros(len(V)); q[ir] = 1 - np.clip(np.linalg.norm(loc - O_[ir], axis=1) / dist, 0, 1) ** .6; acc += q
    return 1 - acc / n
def one_garment(nm, layer):
    """everything about one garment, cached on disk"""
    top = nm in TOPS2; out = {}
    for sex, s in (('male', 'm'), ('female', 'f')):
        fat = Fat2(sex); d = dict(np.load(f'{OUT}/t_{nm}_{sex}.npz')); ppm = float(d.pop('ppm')[0]); n = len(d['V']); sk = [old(f'skin_{s}{l}') for l in (0, 1)]; SV = np.r_[d['V'], sk[0]['V']]; ST = np.r_[d['T'], sk[0]['T'] + n]; h0 = hidden(sk[0], d, .07); a = bake(d['V'], d['N'], np.r_[d['T'], sk[0]['T'][~h0] + n] if False else d['T']) if False else bake(np.r_[d['V'], sk[0]['V']], np.r_[d['N'], sk[0]['N']], np.r_[d['T'], sk[0]['T'][~h0] + n])[:n]; ao = d['ao'] * (.12 + .88 * a ** 1.1); ao = np.maximum(ao, np.where(d['ao'] > .6, .84 * ss(.05, .50, d['N'][:, 1]) * ss(1.28, 1.36, d['V'][:, 1]) if top else 0, 0)) # the top of a shoulder is never dark, whatever the arm was doing on the cutting table
        col = np.c_[d['a'] / 255, d['b'] / 255, ao, d['c'] / 255]; uv2 = np.c_[layer + 64 * d['kind'], np.full(n, 2 + SZ / ppm)]; D = fat(d['V']); keep = dict(V=d['V'], N=d['N'], UV=d['UV'], uv2=uv2, col=col, W=d['W'], D=D); g_ = {k: d[k] for k in ('V', 'T')}
        for l, tgt_, err in ((0, 9000 if top else 6000, .004), (1, 3000 if top else 1800, .02)):
            T = simpn(d['V'], d['T'], d['N'], d['UV'], tgt_, err, l == 0); c = compact(dict(keep, T=T), T); o, w = bones4(c['W']); arr = dict(V=(q_(c['V'], 8192), '<f4'), N=(q_(c['N'], 256), '<f4'), UV=(q_(c['UV'], 8192), '<f4'), UV2=(q_(c['uv2'], 1024), '<f4'), C=(np.c_[c['col'][:, :2], q_(c['col'][:, 2], 128), c['col'][:, 3]], '<f4'), B=(o, '<i4'), W=(q_(w, 1024), '<f4'), I=(c['T'][:, ::-1], '<i4')); arr |= {f'D{i}': (q_(c['D'][:, i], 4096), '<f4') for i in range(4)}; out[f'{nm}_{s}{l}'] = arr
            h = covered(sk[l], g_, Fig(sex), top, hidden(sk[l], g_, .26 if nm in LONG else .07, 2 if l == 0 else 1)); out[f'h_{nm}_{s}{l}'] = dict(H=(h, 'u1'))
        out['hem_' + s] = float(d['V'][d['T']][:, :, 1][np.abs(d['V'][d['T']][:, :, 0]).max(1) < .15].min()) if top else float(d['V'][:, 1].min())
    return out
def covered(sk, d, F, top, h): # skin under a sleeve, a body or a trouser leg never shows, whatever the ray test thinks
    V = sk['V']; Vg = d['V']; lim = np.zeros(len(V), bool)
    if top:
        Sh, E, H = F.arm(1); ax = (H - E) / np.linalg.norm(H - E); f = lambda P: (np.abs(P[:, :1]) * [1, 0, 0] + P * [0, 1, 1] - Sh) @ ax / .512; off = lambda P: np.linalg.norm(np.abs(P[:, :1]) * [1, 0, 0] + P * [0, 1, 1] - Sh - ((np.abs(P[:, :1]) * [1, 0, 0] + P * [0, 1, 1] - Sh) @ ax)[:, None] * ax, axis=1)
        ga = (off(Vg) < .10) & (np.abs(Vg[:, 0]) > F.j[0] + .02); L = f(Vg[ga]).max() if ga.any() else 0; hem = Vg[np.abs(Vg[:, 0]) < .15][:, 1].min()
        if L > .22: u = f(V); arm = (off(V) < .11) & (np.abs(V[:, 0]) > F.j[0] - .035) & (V[:, 1] < 1.475); lim |= arm & (u < L - .055); lim |= (V[:, 1] > hem + .03) & (np.abs(V[:, 0]) < F.j[0] + .02) & ((V[:, 1] < 1.385) | (np.abs(V[:, 0]) > .055) & (V[:, 1] < 1.490) | (V[:, 1] < 1.44) & (V[:, 2] > .02))
        else: lim |= (V[:, 1] > hem + .03) & (V[:, 1] < 1.30) & (np.abs(V[:, 0]) < F.j[0])
    else: lim |= (V[:, 1] > Vg[:, 1].min() + .035) & (V[:, 1] < 1.0) & (np.abs(V[:, 0]) < .21)
    return h | lim[sk['T']].all(1)
def footwear(layer): # all five pairs share one sheet
    import shoes as SH; out = {}; SH.art().save(f'{OUT}/t_shoes.png')
    for nm in SH.NAMES_:
        for sex, s in (('male', 'm'), ('female', 'f')):
            for l in (0, 1):
                d = SH.pair(nm, sex, l, simpn); o, w = bones4(d['W']); n = len(d['V']); out[f'{nm}_{s}{l}'] = dict(V=(q_(d['V'], 8192), '<f4'), N=(q_(d['N'], 256), '<f4'), UV=(q_(d['UV'], 8192), '<f4'), UV2=(q_(np.c_[np.full(n, float(layer)), d['cut']], 1024), '<f4'), C=(np.c_[d['a'] / 255, d['b'] / 255, q_(d['ao'], 128), d['c'] / 255], '<f4'), B=(o, '<i4'), W=(q_(w, 1024), '<f4'), I=(d['T'][:, ::-1], '<i4'))
                sk = old(f'skin_{s}{l}'); top = dict(trainers=.110, hightops=.170, boots=.185, smart=.105, sliders=.185)[nm]; out[f'h_{nm}_{s}{l}'] = dict(H=((sk['V'][sk['T']][:, :, 1].max(1) < top) & (np.abs(sk['V'][sk['T']][:, :, 0]).max(1) < .25), 'u1')); print(nm, s, l, len(d['T']), end='; ')
    return out
LONG = ('coat', 'trench', 'parka', 'raincoat', 'mini', 'long', 'pleat', 'midi', 'pencil')
if __name__ == '__main__':
    import pickle; from multiprocessing import Pool; names = list(TOPS2) + list(LEGS2); lay = {n: i for i, n in enumerate(names)}; want = [n for n in names if n in ARGS or not ARGS or not os.path.exists(f'{OUT}/p_{n}.pkl') or pickle.load(open(f'{OUT}/p_{n}.pkl', 'rb'))['layer'] != lay[n]]
    def job(n): r = one_garment(n, lay[n]); r['layer'] = lay[n]; pickle.dump(r, open(f'{OUT}/p_{n}.pkl', 'wb')); return n
    if want: print('packing', want, flush=True); [print('OK', x, flush=True) for x in Pool(min(3, len(want))).imap_unordered(job, want)]
    man = dict(hem={}, parts=idx, tops=list(TOPS2), legs=list(LEGS2)); rows = (len(names) + COLS - 1) // COLS; sheet_ = Image.new('RGB', (SZ * COLS, SZ * rows), (0, 128, 0))
    for n in names:
        r = pickle.load(open(f'{OUT}/p_{n}.pkl', 'rb')); [man['hem'].__setitem__(f'{n}_{s}', r['hem_' + s]) for s in 'mf']; [put(k, **v) for k, v in r.items() if isinstance(v, dict)]; i = lay[n]; sheet_.paste(Image.open(f'{OUT}/t_{n}.png'), (SZ * (i % COLS), SZ * (i // COLS)))
    FW = footwear(len(names)); [put(k, **v) for k, v in FW.items()]; i = len(names); sheet_.paste(Image.open(f'{OUT}/t_shoes.png'), (SZ * (i % COLS), SZ * (i // COLS))); sheet_.save(GP + 'wear.png'); j = json.dumps(man, separators=(',', ':')).encode()
    with open(GP + 'wear.bin', 'wb') as f: f.write(struct.pack('<I', len(j))); f.write(j); [f.write(b) for b in blobs]
    print('OK', round((off + len(j)) / 1e6, 2), 'MB', len(idx), 'parts, sheet', sheet_.size, {k: idx[k]['a']['I'][1] // 12 for k in idx if k[0] != 'h' and '_m' in k})
