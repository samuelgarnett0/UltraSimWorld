"""Packs the haircuts for the game: assets/hero/hair/<cut>_<length>.bin
One JSON header, then deflated arrays. Each file holds the hair in four thicknesses for near and far, a small body for the shadow, the shade its fringe throws on the face, and the chains that let it swing.
chains: the first joint is fixed to the head, the rest are loose. Bones: 0 is the head, then one per link in the order listed."""
import sys, os, json, zlib, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(1, HERE)
import hairpatch as P, faceshade as FS; from geo import ss; import trimesh; from scipy.ndimage import gaussian_filter, distance_transform_edt, zoom
SRC = '/home/user/art/cuts/'; OUT = P.GAME + 'hair/'; R = lambda *v: np.array(v, float); un = lambda q: q / np.maximum(np.linalg.norm(q, axis=-1, keepdims=True), 1e-9); AZ = [-150, -122, -98, -78, -56, -30, 0, 30, 56, 78, 98, 122, 150, 180]; SPLIT = 87; S = 192
# SPLIT: hair that leaves the head in front of this direction falls before the shoulder, the rest behind it. S: size of the fringe-shade picture
def crest(V, T): # the few thin strands that stick up above the rest: a thinner copy would lose them, and they make the outline
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    n = len(V); _, l = connected_components(coo_matrix((np.ones(len(T) * 2), (np.r_[T[:, 0], T[:, 1]], np.r_[T[:, 1], T[:, 2]])), (n, n)), False)
    top = np.full(l.max() + 1, -9.); np.maximum.at(top, l, V[:, 1]); size = np.bincount(l); order = np.argsort(-top); m = np.median(top[order[:60]]); pick = [i for i in order[:12] if top[i] > m + .018 and size[i] < 260][:8]
    return np.isin(l, pick)
def lite():
    global thin, rough, weld
    src = open(HERE + '/../lite.py').read().split('\ndef people():')[0]; g = {'__file__': HERE + '/../lite.py', '__name__': 'lite'}; sys.path.insert(1, HERE + '/..'); exec(compile(src, HERE + '/../lite.py', 'exec'), g); thin, rough, weld = g['thin'], g['rough'], g['weld']
_f = None
def fringe(V, T, es=(36, 42, 48)): # where the hair keeps the light off his face, as distance to the edge of the shade
    global _f
    c = '/home/user/art/cache/fringe_face.npz'
    if _f is None:
        if not os.path.exists(c):
            v, n, U, t = FS.raw(); cen = R(0, .112, .020); ns = un((v - cen) * R(1 / .080 ** 2, .55 / .12 ** 2, 1 / .105 ** 2)); A, m = FS.raster(U, t, np.c_[v, ns, v[:, 0]], S); np.savez(c, P=A[..., :3], N=A[..., 3:6], m=m)
        _f = dict(np.load(c)) # read it all now: workers must not share an open file
    p, n, m = _f['P'], _f['N'], _f['m']; ii = np.where(m); O = p[ii] + n[ii] * .0012; hair = trimesh.Trimesh(V, T, process=False); acc = np.zeros(len(O)); Ls = [(a, e) for a in (-9, -3, 3, 9) for e in (es or ())]
    if es == 0: # his own cut: each lock throws a thin even edge of shade, down and to one side, however far off the skin it stands
        n = n[ii]; w = ss(.50, .74, np.abs(n[:, 0]))[:, None]; b = un(R(0, 0, -1) * (1 - w) + R(1, 0, 0) * np.sign(n[:, :1]) * w); e1 = un(np.cross(np.tile(R(0, 1, 0), (len(b), 1)), b)); Ls = (0,)
        for x, y in ((0, 0), (.0026, .0008), (-.0026, .0008), (.0014, .0030), (-.0014, .0030)): acc = np.maximum(acc, hair.ray.intersects_any(O + e1 * x + R(0, y, 0) + b * .0005, b)) # looking straight at him, everything within a few millimetres of a lock
    else:
      for a, e in Ls: a, e = np.radians(a), np.radians(e); L = R(np.sin(a) * np.cos(e), np.sin(e), -np.cos(a) * np.cos(e)); acc += hair.ray.intersects_any(O + L * .0005, np.tile(L, (len(O), 1)))
    f = np.zeros((S, S)); f[ii] = acc / len(Ls) * ss(.040, .060, p[ii][:, 1]); f = f[tuple(distance_transform_edt(~m, return_indices=True)[1])]; f = zoom(gaussian_filter(f, .9), 4, order=1, grid_mode=True, mode='nearest'); b = gaussian_filter(f, 2.5) > .5; sd = gaussian_filter((distance_transform_edt(~b) - distance_transform_edt(b)) / 4., 3)[1::4, 1::4]; return (np.clip(.5 + gaussian_filter(sd, .5) * 4 / 28, 0, 1) * 255 + .5).astype('u1')
def top(a): a = abs(a); return np.interp(a, [0, 32, 62, 91, 120, 180], [.172, .168, .150, .132, .118, .112]) # where hair on this side starts to be loose
def chains(c, l, o):
    Sp, G, t, az = o['S'].astype(float), o['G'], o['C'][:, 2], o['Z']; H = []; free = (G == 0) & (o['C'][:, 3] > .01)
    if free.sum() < 200: return []
    for i, a in enumerate(AZ):
        d = np.abs((az - a + 180) % 360 - 180); y0 = float(top(a)); m = free & (d < 16) & ((np.abs(az) < SPLIT) == (abs(a) < SPLIT)); tip = m & (t > .95)
        yt = float(np.percentile(Sp[tip][:, 1], 14)) if tip.sum() > 8 else y0 - .03; yt = min(yt, y0 - .028); ln = y0 - yt; n = int(np.clip(round(ln / .046), 1, 6)); pts = []
        for y in np.linspace(y0, yt, n + 1):
            b = m & (np.abs(Sp[:, 1] - y) < max(.012, ln / n * .3))
            if b.sum() < 6: b = m & (np.abs(Sp[:, 1] - y) <= np.sort(np.abs(Sp[m][:, 1] - y))[min(12, m.sum() - 1)]) if m.sum() else free
            q = Sp[b]; c_ = q.mean(0); r = np.hypot(q[:, 0], q[:, 2] - .008); r_ = np.percentile(r, 60); w = np.arctan2(c_[0], -(c_[2] - .008)); pts.append([np.sin(w) * r_, y, .008 - np.cos(w) * r_])
        H.append(dict(az=a, p=pts))
    hi = float(o['V'][:, 1].max())
    if hi > .286: H.append(dict(az=None, up=1, p=[[0, .238, .005], [0, max(hi, .300), .005]]))
    if (G == 1).any():
        m = G == 1; n = (1 if l == 0 else (3 if l == 1 else 6)) if c != 15 else (5, 8, 10)[l]; pts = [Sp[m & (np.abs(t - v) < .5 / n * .5 + .02)].mean(0).tolist() for v in np.linspace(.04 if l else .10, .98, n + 1)]; H.append(dict(az=None, tail=1, p=pts))
    return H
def down(p, q): # how many links down the chain each point sits
    best = np.full(len(q), 9e9); u = np.zeros(len(q))
    for j in range(len(p) - 1): a, b = p[j], p[j + 1] - p[j]; k = np.clip(((q - a) @ b) / (b @ b), 0, 1); d = ((q - a - k[:, None] * b) ** 2).sum(1); g = d < best; best[g] = d[g]; u[g] = j + k[g]
    return u
def bind(o, H):
    n = len(o['V']); Sp, G, t = o['S'].astype(float), o['G'], o['C'][:, 2]; first = []; k = 1
    for h in H: first.append(k); k += len(h['p']) - 1
    W = np.zeros((n, k)); y = Sp[:, 1]; az = (o['Z'].astype(float) + 180) % 360 - 180; f_ = np.abs(az) < SPLIT; az = np.where(f_, np.clip(az, -78, 78), np.where(az > 0, np.maximum(az, 98), np.minimum(az, -98))) # nothing is shared across the shoulder
    def along(h, f0, u, w): # u in links from the first joint
        m = len(h['p']) - 1; u = np.clip(u, 0, m - 1e-6)
        if m > 3: # a long one bends smoothly: every point shares its two nearest links
            for j in range(m): d = u - (j + .5); W[:, f0 + j] += w * np.clip(1 - np.where(((j == 0) & (d < 0)) | ((j == m - 1) & (d > 0)), 0, np.abs(d)), 0, 1)
            return
        for j in range(m): W[:, f0 + j] += w * np.clip(np.minimum((u - j) / .30 + .5 if j else 9, (j + 1 - u) / .30 + .5 if j < m - 1 else 9), 0, 1)
    A = [h['az'] for h in H if h['az'] is not None]; na = len(A)
    for i in range(na):
        a, b0, b1 = A[i], A[i - 1], A[(i + 1) % na]; d = (az - a + 180) % 360 - 180; gl = (a - b0) % 360; gr = (b1 - a) % 360; w = np.where(d < 0, 1 + d / gl, 1 - d / gr).clip(0, 1); w = w * w * (3 - 2 * w); p = np.array(H[i]['p']); u = (p[0, 1] - y) / (p[0, 1] - p[-1, 1]) * (len(p) - 1); along(H[i], first[i], u, w * ss(-.25, .30, u * (p[0, 1] - p[-1, 1]) / (len(p) - 1) / .046) * ((G == 0) & (o['C'][:, 3] > .01)))
    for h, f0 in zip(H, first):
        if h.get('up'): w = ss(.262, .305, y) * (G == 0) * (o['C'][:, 3] > .01) * ss(.3, 1, t); W *= (1 - w)[:, None]; along(h, f0, np.zeros(n), w)
        if h.get('tail'): m = G == 1; W[m] = 0; along(h, f0, down(np.array(h['p']), Sp), m * ss(.0, .08, np.where(o['C'][:, 2] > 0, t, 0)) if len(h['p']) < 5 else m * 1.)
    if k < 4: W = np.c_[W, np.zeros((n, 4 - k))]
    s = W[:, 1:].sum(1); over = np.maximum(s, 1); W[:, 1:] /= over[:, None]; W[:, 0] = 1 - W[:, 1:].sum(1); i = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, i, 1); w /= w.sum(1, keepdims=True); return i.astype('i4'), w
half = lambda a, q: (np.round(np.asarray(a, float) * q) / q).astype('<f2')
def one(k):
    c, l = [int(x) for x in k.split('_')]; z = np.load(SRC + k + '.npz'); o = {q: z[q] for q in z.files}; H = chains(c, l, o); F = fringe(o['V'].astype(float), o['T'] if 'L' not in o else o['T'][o['L'][o['T'][:, 0]] <= 0], (36, 42, 48) if c not in (0, 14, 15) else 0)
    if 'L' in o: # built in four thicknesses already (mould.py): nothing to simplify
        n0 = len(o['T']); v = o['L'][o['T'][:, 0]]; cap_ = o['C'][o['T'][:, 0], 3] < .01; T = o['T']; L = [T[(v == i) | ((v < 0) & ((i < 2) | ~cap_))] for i in range(4)]; B, W = bind(o, H); q = L[1:]; pk = np.unique(np.concatenate(q)); rr = np.zeros(len(o['V']), int); rr[pk] = np.arange(len(pk)); PL = [rr[x] for x in q]
        first, T2 = weld(o['V'], L[2], 3000); sel = np.unique(T2); r = np.zeros(len(first), int); r[sel] = np.arange(len(sel)); return write(k, o, H, F, B, W, L, PL, pk, first[sel], r[T2], n0)
    at = np.c_[o['N'] * .035, o['U'][:, :1] * .010, o['C'][:, :1] * .02, np.round(o['C'][:, 1:2] * 997) * 1e-5]; n0 = len(o['T']); goal = int(n0 * .56); T = thin(o['V'], o['T'], goal, .02, at) if len(o['V']) > 9000 else o['T']; u = np.unique(T); r = np.zeros(len(o['V']), int); r[u] = np.arange(len(u)); T = r[T]; o = {q: (v[u] if q != 'T' else T) for q, v in o.items()}; at = at[u]
    B, W = bind(o, H); L = [T] + [x for x in (thin(o['V'], T, g, .5, at, 8 if g < 9000 else 0) for g in (14000, 6000, 2200)) if len(x) < len(T) * .8]; first, T2 = weld(o['V'], T, 1500); T3 = rough(o['V'][first], T2, 5000); sel = np.unique(T3); r = np.zeros(len(first), int); r[sel] = np.arange(len(sel)); sh = first[sel]; cap = o['C'][:, 3] < .01
    tuft = crest(o['V'], T); q0 = thin(o['V'], T, 7600, .5, at, 0, tuft if tuft.any() else None); pk = np.unique(q0); rr = np.zeros(len(o['V']), int); rr[pk] = np.arange(len(pk)); q0 = rr[q0]; PL = [q0] + [thin(o['V'][pk], q0, g, .5, at[pk], 8) for g in (3200, 1300) if g < len(q0) * .8]; PL = PL[:1] + [x for x, g in zip(PL[1:], (3200, 1300)) if len(x) > g * .55] # as he is played: P picks the corners out, Q0.. join them up
    return write(k, o, H, F, B, W, L, PL, pk, sh, r[T3], n0)
def write(k, o, H, F, B, W, L, PL, pk, sh, ST, n0):
    A = [('V', half(o['V'] + P.at_, 16384)), ('N', half(un(o['N'].astype(float)), 127)), ('U', half(o['U'], 1024)), ('C', (np.clip(o['C'], 0, 1) * 255 + .5).astype('u1')), ('B', B), ('W', (w8(W))), ('F', F), ('SV', half(o['V'][sh] + P.at_, 4096)), ('SB', B[sh]), ('SW', w8(W[sh])), ('SI', ST[:, ::-1].astype('<i4'))] + [('I%d' % i, x[:, ::-1].astype('<i4')) for i, x in enumerate(L)]
    A += [('P', pk.astype('<i4'))] + [('Q%d' % i, x[:, ::-1].astype('<i4')) for i, x in enumerate(PL)]
    b = b''; J = dict(n=len(o['V']), plays=len(PL), lods=len(L), size=S, links=1 + sum(len(h['p']) - 1 for h in H), chains=[dict(p=np.round(np.array(h['p']) + P.at_, 4).tolist(), kind='tail' if h.get('tail') else ('up' if h.get('up') else ('front' if abs(h['az']) < 45 else 'side' if abs(h['az']) < 100 else 'back'))) for h in H])
    for nm, x in A: y = np.ascontiguousarray(x).tobytes(); J[nm] = [len(b), len(y)]; b += y
    J['raw'] = len(b); j = json.dumps(J, separators=(',', ':')).encode(); y = zlib.compress(b, 9); open(OUT + k + '.bin', 'wb').write(len(j).to_bytes(4, 'little') + j + y); return k, J['n'], n0, [len(x) for x in L], len(pk), [len(x) for x in PL], len(ST), J['links'], round((len(j) + len(y)) / 1024), 'KB'
def w8(W): q = np.floor(W * 255 + .5).astype(int); q[:, 0] += 255 - q.sum(1); return q.clip(0, 255).astype('u1')
def init(): lite()
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); from multiprocessing import Pool; todo = sys.argv[1:] or sorted(f[:-4] for f in os.listdir(SRC) if f.endswith('.npz')); fringe(np.array([[0, 9, 9], [0, 9, 9.1], [.1, 9, 9]], float), np.array([[0, 1, 2]])); tot = 0
    with Pool(4, init) as p:
        for r in p.imap_unordered(one, todo): print(*r, flush=True); tot += r[-2]
    print('all', round(tot / 1024, 1), 'MB')
