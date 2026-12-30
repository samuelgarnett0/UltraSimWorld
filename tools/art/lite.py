"""Light versions for speed, made from what the other builders wrote. Run last: python lite.py
people/lite.bin  part2: a few hundred triangles per garment, only ever seen as a shadow
hero/lite.bin    two thinner orders for Aethel's cloth and hair, and one small body that throws his shadow"""
import os, sys, json, struct, zlib; import numpy as np, ctypes as ct
HERE = os.path.dirname(os.path.abspath(__file__)); src = open(HERE + '/pack.py').read().replace('\nif __name__ == "__main__": main()\n', '\n'); WHAT = sys.argv[1:]; sys.argv = sys.argv[:1]; exec(compile(src, HERE + '/pack.py', 'exec'), globals())
A = HERE + '/../../assets/'; 
def thin(V, T, target, err=1., attr=None, opt=0, lock=None): # lock: corners that must stay
    if len(T) <= target: return T
    p = np.ascontiguousarray(V, 'f4'); a = np.ascontiguousarray(attr if attr is not None else np.zeros((len(V), 1)), 'f4'); w = np.full(a.shape[1], 1., 'f4'); I = np.ascontiguousarray(T.ravel(), 'u4'); out = np.zeros(len(I), 'u4'); q = lambda x, t: x.ctypes.data_as(t)
    n = SIMP(q(out, _u), q(I, _u), len(I), q(p, _f), len(p), p.strides[0], q(a, _f), a.strides[0], q(w, _f), a.shape[1], None if lock is None else q(np.ascontiguousarray(lock, 'u1'), ct.POINTER(ct.c_ubyte)), int(target) * 3, err, opt, None); return out[:n].reshape(-1, 3).astype(int)
SL = _ms.lib.meshopt_simplifySloppy; SL.restype = _z
def rough(V, T, target): # only the outline matters
    p = np.ascontiguousarray(V, 'f4'); I = np.ascontiguousarray(T.ravel(), 'u4'); out = np.zeros(len(I), 'u4'); q = lambda x, t: x.ctypes.data_as(t); n = SL(q(out, SL.argtypes[0]), q(I, SL.argtypes[1]), len(I), q(p, SL.argtypes[3]), len(p), p.strides[0], int(target) * 3, 1., None); return out[:n].reshape(-1, 3).astype(int)
def weld(V, T, k=2500): _, first, inv = np.unique(np.round(V * k).astype(int), axis=0, return_index=True, return_inverse=True); T = inv.ravel()[T]; T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]; return first, T
def keep(T, *arrs): u = np.unique(T); r = np.zeros(T.max() + 1, int); r[u] = np.arange(len(u)); return (r[T],) + tuple(a[u] for a in arrs)
def orders(): # thinner drawing orders for the full parts and the plain ones, each no further from the real surface than so many metres
    from thinner import one as cut_, rank; out = {}; tot = {}
    for nm in ('people', 'wear', 'hair'):
        f = open(A + f'people/{nm}.bin', 'rb'); n = struct.unpack('<I', f.read(4))[0]; J = json.loads(f.read(n)); base = 4 + n; feel = J.get('feel', []) or out.get('_feel', []); out['_feel'] = feel
        for k, e in J['parts'].items():
            if k[:2] == 'h_' or k[-1] not in '01' or 'N' not in e['a']: continue
            f.seek(base + e['o']); r = zlib.decompress(f.read(e['z'])); g = lambda q, t, c: np.frombuffer(r[e['a'][q][0]:e['a'][q][0] + e['a'][q][1]], t).reshape(-1, c)
            V, N, T, U, U2 = g('V', '<f4', 3), g('N', '<f4', 3), g('I', '<i4', 3), g('UV', '<f4', 2), g('UV2', '<f4', 2); C = g('C', '<f4', 4) if 'C' in e['a'] else np.zeros((len(V), 4)); K = rank(np.c_[np.round(C[:, :1] * 255), np.floor(U2[:, :1] + .5), np.floor(U2[:, 1:])])
            M = [g(f'M{feel.index(q)}', '<f4', 3) for q in ('blink', 'A', 'joy') if q in feel and f'M{feel.index(q)}' in e['a']]; last = T; hair = k.startswith('hair')
            for x in ((.0016, .0045) if k[-1] == '0' else (.009, .024)):
                at = np.c_[N, C[:, 2:], U, K] if not M else np.c_[N, C[:, 2:], U, K, np.concatenate(M, 1)]; wt = np.r_[np.full(3, x * (.55 if not hair else .25)), np.full(2, x * 2), np.full(2, x * (30 if not hair else 4)), np.full(1, 1.), np.full(9 if M else 0, 1.)]
                T2 = cut_(V, at, wt, T, x if k[-1] == '1' else x * (.45 if k[:4] == 'head' else .7))
                if len(T2) < 1: T2 = T[:1]
                if len(T2) < len(last) * .85: out.setdefault(k + '~', {})['%g' % x] = T2.astype('<i4'); last = T2
                q = (k.rstrip('01').rstrip('0123456789')[:4], k[-1], x); tot.setdefault(q, []).append((len(T), len(last)))
    out.pop('_feel'); print({q: tuple(int(np.mean([v[i] for v in l])) for i in (0, 1)) for q, l in tot.items() if q[0] in ('skin', 'head', 'hair', 'hood', 'jean', 'trai')}); return out
def people():
    tgt = dict(skin=520, head=170, hat=110, beard=60, glasses=0, hair=190, trainers=70, hightops=70, boots=80, smart=70, sliders=70); legs = json.load(open(HERE + '/x.json')) if False else None; blobs, idx, off = [], {}, 0
    for nm in ('people', 'wear', 'hair'):
        f = open(A + f'people/{nm}.bin', 'rb'); n = struct.unpack('<I', f.read(4))[0]; J = json.loads(f.read(n)); base = 4 + n; LG = J.get('legs', [])
        for k, e in J['parts'].items():
            if k[:2] == 'h_' or not k.endswith('1') or 'V' not in e['a']: continue
            f.seek(base + e['o']); r = zlib.decompress(f.read(e['z'])); g = lambda q, t, c: np.frombuffer(r[e['a'][q][0]:e['a'][q][0] + e['a'][q][1]], t).reshape(-1, c)
            V, T, B, W = g('V', '<f4', 3), g('I', '<i4', 3), g('B', '<i4', 4), g('W', '<f4', 4); stem = k[:-1].split('_')[0]; to = next((v for q, v in tgt.items() if stem.startswith(q)), 330 if stem in LG else 430)
            if to == 0: continue
            first, T2 = weld(V, T); V2 = V[first]; T3 = thin(V2, T2, to, .2); T3, sel = keep(T3, first); out = dict(V=V[sel], B=B[sel], W=W[sel], I=T3); [out.__setitem__(q, g(q, '<f4', 3)[sel]) for q in ('D0', 'D1', 'D2', 'D3') if q in e['a']]
            b = b''; m = {}
            for q, v in out.items(): y = np.ascontiguousarray(v).astype('<i4' if q in 'BI' else '<f4').tobytes(); m[q] = [len(b), len(y)]; b += y
            z = zlib.compress(b, 9); idx[k[:-1] + '2'] = dict(o=off, z=len(z), n=len(b), a=m); blobs.append(z); off += len(z); idx[k[:-1] + '2']['t'] = len(T3)
    t_ = [e['t'] for e in idx.values()]
    for k, d in orders().items():
        b = b''; m = {}
        for q, v in d.items(): y = v.astype('<i4').tobytes(); m['O' + q] = [len(b), len(y)]; b += y
        z = zlib.compress(b, 9); idx[k] = dict(o=off, z=len(z), n=len(b), a=m, t=0); blobs.append(z); off += len(z)
    j = json.dumps(dict(parts=idx), separators=(',', ':')).encode(); open(A + 'people/lite.bin', 'wb').write(struct.pack('<I', len(j)) + j + b''.join(blobs)); t = [e['t'] for e in idx.values()]; print('people', len(idx), 'parts', round((off + len(j)) / 1e6, 2), 'MB, triangles', min(t), int(np.mean(t)), max(t))
def hero(her=False): # her: the same corners stood where they are on her, so what is left out never opens her jacket
    f = open(A + 'hero/hero.bin', 'rb'); n = struct.unpack('<I', f.read(4))[0]; J = json.loads(f.read(n)); r = zlib.decompress(f.read()); p = 0; P = {}
    for e in J['parts']:
        nv = e['nv']; o = {}
        for k, c in (('V', 3), ('N', 3), ('UV', 2), ('UV2', 2), ('C', 4), ('B', 4), ('W', 4)): o[k] = np.frombuffer(r, '<i4' if k == 'B' else '<f4', nv * c, p).reshape(-1, c); p += nv * c * 4
        o['T'] = np.frombuffer(r, '<i4', e['ni'], p).reshape(-1, 3); p += e['ni'] * 4 + e['nm'] * nv * 12; P[e['name']] = o
    if her:
        g_ = open(A + 'hero/girl.bin', 'rb'); m_ = struct.unpack('<I', g_.read(4))[0]; g_.read(m_); w_ = zlib.decompress(g_.read()); at_ = 0
        for e in J['parts']: nv = e['nv']; P[e['name']]['V'] = np.frombuffer(w_, '<f4', nv * 3, at_).reshape(-1, 3); at_ += nv * 12; P[e['name']]['N'] = np.frombuffer(w_, '<f2', nv * 3, at_).reshape(-1, 3).astype('f4'); at_ += nv * 6
    b = b''; H = {}
    def put(k, v): nonlocal b; y = np.ascontiguousarray(v).astype('<i4' if v.dtype.kind in 'iu' else '<f4').tobytes(); H[k] = [len(b), len(y)]; b += y
    for nm, ts in (('cloth', (42000, 13000, 4500)), ('skin', (9000, 3600, 1500))):
        q = P[nm]; at = np.c_[q['N'] * .02, q['UV'] * .6, np.round(q['C'][:, :1]) * .2]
        for i, t in enumerate(ts): T = thin(q['V'], q['T'], t, .5, at, 8 if i else 0); put(f'{nm}{i + 1}', T.astype(int)); print(nm, len(q['T']), '->', len(T))
    V = np.concatenate([P[k]['V'] for k in ('cloth', 'skin')]); off = np.cumsum([0] + [len(P[k]['V']) for k in ('cloth',)]); T = np.concatenate([P[k]['T'] + o for k, o in zip(('cloth', 'skin'), off)]); B = np.concatenate([P[k]['B'] for k in ('cloth', 'skin')]); W = np.concatenate([P[k]['W'] for k in ('cloth', 'skin')])
    T = np.concatenate([thin(P['cloth']['V'], P['cloth']['T'], 9000, .5), thin(P['skin']['V'], P['skin']['T'], 1500, .5) + off[1]]); first, T2 = weld(V, T, 1500); T3 = rough(V[first], T2, 3000); T3, sel = keep(T3, first); put('V', V[sel]); put('B', B[sel]); put('W', W[sel]); put('I', T3); print('hero shadow', len(T3))
    # Aethel as he is played, a few metres off: far fewer corners to bend. P picks them out of the full body, I and the two after it join them up
    q0 = 0; M = {}
    for e in J['parts']:
        nv = e['nv']; q0 += nv * 88 + e['ni'] * 4; M[e['name']] = np.frombuffer(r, '<f4', e['nm'] * nv * 3, q0).reshape(e['nm'], nv, 3); q0 += e['nm'] * nv * 12
    for nm, ts in (('cloth', (15000, 6000, 2200)), ('skin', (5000, 2200, 900)), ('eyes', (1500, 700, 300))):
        q = P[nm]; at = np.c_[q['N'] * .02, q['UV'] * .6, np.round(q['C'][:, :1]) * .2]
        if len(M[nm]): at = np.c_[q['N'] * .015, q['UV'] * .3, np.concatenate([M[nm][J['morphs'].index(k)] for k in ('blink', 'A', 'grin', 'lift') if k in J['morphs']], 1) * 1.5]
        T = thin(q['V'], q['T'], ts[0], .5, at, 0); print('play', nm, len(q['T']), '->', len(T), end=' '); T, pk = keep(T, np.arange(len(q['V']))); put(f'p_{nm}P', pk.astype(int)); put(f'p_{nm}0', T.astype(int)); print(len(pk), 'corners')
        for i, t in enumerate(ts[1:]): put(f'p_{nm}{i + 1}', thin(q['V'][pk], T, t, .5, at[pk], 8).astype(int))
    z = zlib.compress(b, 9); H['raw'] = len(b); j = json.dumps(H).encode(); open(A + ('hero/lite_g.bin' if her else 'hero/lite.bin'), 'wb').write(struct.pack('<I', len(j)) + j + z); print('hero lite', round(len(z) / 1e6, 2), 'MB')
if 'hero' not in WHAT and 'her' not in WHAT: people()
if 'people' not in WHAT and 'her' not in WHAT: hero()
if 'people' not in WHAT: hero(True)
