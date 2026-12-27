"""Extra drawing orders for the town's pieces: the same corners joined up with fewer and fewer triangles, each marked with how far (in metres) its surface strays
from the real one. The game picks whichever strays by less than about a dot of the picture, so nothing visibly changes and far things cost next to nothing.
python thinner.py            does every .bin in assets/street and assets/town that has a plain drawing order (safe to run again)
python thinner.py shops bits only those"""
import os, sys, json, struct, zlib, ctypes as ct, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); A = HERE + '/../../assets/'
import meshoptimizer as _ms
_l = _ms.lib if hasattr(_ms, 'lib') else __import__('meshoptimizer._loader', fromlist=['lib']).lib
_u, _f, _z = ct.POINTER(ct.c_uint), ct.POINTER(ct.c_float), ct.c_size_t; SIMP = _l.meshopt_simplifyWithAttributes; SIMP.restype = _z
SIMP.argtypes = [_u, _u, _z, _f, _z, _z, _f, _z, _f, _z, ct.POINTER(ct.c_ubyte), _z, ct.c_float, ct.c_uint, _f]
ABS, PRUNE, PERM = 4, 8, 32
LEAF = 7
PIC = [.25] # how much a slipped picture matters; cars are painted from one sheet, so for them it matters a lot
STEPS = (.006, .018, .045, .11, .25) # metres
def one(V, at, wt, F, err, lock=None):
    q = lambda x, t: x.ctypes.data_as(t); p = np.ascontiguousarray(V, 'f4'); a = np.ascontiguousarray(at, 'f4'); w = np.ascontiguousarray(wt, 'f4'); I = np.ascontiguousarray(F.ravel(), 'u4'); out = np.zeros(len(I), 'u4'); r = ct.c_float()
    n = SIMP(q(out, _u), q(I, _u), len(I), q(p, _f), len(p), 12, q(a, _f), a.strides[0], q(w, _f), a.shape[1], None if lock is None else q(np.ascontiguousarray(lock, 'u1'), ct.POINTER(ct.c_ubyte)), 0, err, ABS | PRUNE | PERM, ct.byref(r)); return out[:n].reshape(-1, 3).astype('<i4')
def rank(K): return np.unique(np.round(K, 3), axis=0, return_inverse=True)[1].reshape(-1, 1).astype(float) # small whole numbers: big ones drown the sums
def leaves(V, F, e): # loose leaves and petals: never melted together, just fewer of them, the same ones each time
    keep = {.006: 1., .018: .72, .045: .46, .11: .26, .25: .12}[e]
    if keep >= 1: return F
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    _, w = np.unique(np.round(V * 4000).astype(int), axis=0, return_inverse=True); w = w.ravel(); T = w[F]; n = w.max() + 1; _, lab = connected_components(coo_matrix((np.ones(len(T) * 2), (np.r_[T[:, 0], T[:, 1]], np.r_[T[:, 1], T[:, 2]])), (n, n)), False); l = lab[T[:, 0]]; h = np.random.default_rng(5).random(l.max() + 1); size = np.bincount(l)
    return F[(h[l] < keep) | (size[l] > 40)] # the dark heart behind them stays
def levels(V, N, C, U, K, F): # C 0..1 colours (any width), K whole numbers that may never be mixed
    if len(F) < 60: return []
    kind = K[:, 0]; sign = (kind == 6) | (kind == 4) | (kind == 5) # pictures: their mapping must hold
    out, last = [], len(F); K = rank(K); leaf = (kind[F] == LEAF).all(1); L_, F = F[leaf], F[~leaf]
    for e in STEPS:
        at = np.c_[N, C, U, K]; wt = np.r_[np.full(3, e * .55), np.full(C.shape[1], e * 3.), np.full(2, e * PIC[0] if PIC[0] < 1 else PIC[0]), np.full(1, max(1., e * 9))]
        lock = np.where(sign, 1, 0).astype('u1') if sign.any() else None
        T = one(V, at, wt, F, e, lock) if len(F) else F; T = np.r_[T, leaves(V, L_, e)].astype('<i4') if len(L_) else T
        if len(T) == 0: T = np.r_[F, L_][:1].astype('<i4') # nothing left worth drawing
        if len(T) < last * .80: out.append((e, T)); last = len(T)
    return out
def patch(path):
    f = open(path, 'rb').read(); n = struct.unpack('<I', f[:4])[0]; J = json.loads(f[4:4 + n]); base = 4 + n; blobs, off, a0, a1 = [], 0, {}, 0
    for k, e in J.items():
        raw = zlib.decompress(f[base + e['o']:base + e['o'] + e['z']]); a = {q: v for q, v in e['a'].items() if '~' not in q}; g = lambda q, t, c: np.frombuffer(raw[a[q][0]:a[q][0] + a[q][1]], t).reshape(-1, c); out = {q: raw[v[0]:v[0] + v[1]] for q, v in a.items()}
        for q in [q for q in a if q.endswith('I')]:
            s = q[:-1]; V = g(s + 'V', '<f4', 3); F = g(q, '<i4', 3); kit = s + 'K' in a and len(V) and a[s + 'K'][1] // len(V) == 8
            C = g(s + 'C', '<f4', 4) if kit else g(s + 'C', 'u1', 4) / 255.; K = g(s + 'K', '<f4', 2).astype(float) if kit else g(s + 'K', 'u1', 4)[:, :1].astype(float)
            if '1' in s and any(x.replace('1', '0') in a for x in [q]): lv = [x for x in levels(V, g(s + 'N', '<f4', 3), C, g(s + 'U', '<f4', 2), K, F)]
            else: lv = levels(V, g(s + 'N', '<f4', 3), C, g(s + 'U', '<f4', 2), K, F)
            a0.setdefault(q, []).append((k, len(F), [len(t) for _, t in lv])); 
            for x, t in lv: out['%s~%g' % (q, x)] = t.tobytes()
        b = b''; m = {}
        for q, v in out.items(): m[q] = [len(b), len(v)]; b += v
        z = zlib.compress(b, 9); e.update(o=off, z=len(z), n=len(b), a=m); off += len(z); blobs.append(z)
    j = json.dumps(J, separators=(',', ':')).encode(); open(path, 'wb').write(struct.pack('<I', len(j)) + j + b''.join(blobs)); print(os.path.basename(path), round(len(f) / 1e6, 2), '->', round((off + len(j)) / 1e6, 2), 'MB'); return a0
if __name__ == '__main__':
    for nm in sys.argv[1:] or ['shops', 'inside', 'bits', 'backs', 'rail', 'rooms', 'cars', 'kit']:
        PIC[0] = 7. if nm == 'cars' else .25; r = patch(A + ('town/' if nm == 'kit' else 'street/') + nm + '.bin')
        for q, l in r.items(): l.sort(key=lambda x: -x[1]); print('  ', q, ' | '.join('%s %d>%s' % (k, n, '>'.join(map(str, t))) for k, n, t in l[:7]))
