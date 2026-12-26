"""Turns recorded clips (Universal Animation Library 1 and 2 by Quaternius, CC0) into movement for our own skeleton.
python -I moves.py a1.glb a2.glb hero.bin out.bin
Each pose is carried across as world rotations, then the legs are solved again so ankles land where the performer's did, scaled to our leg length: planted feet do not slide."""
import sys, json, struct, zlib, numpy as np
BN = ["hips", "spine", "chest", "neck", "head", "ua_r", "fa_r", "ha_r", "ua_l", "fa_l", "ha_l", "th_r", "sh_r", "ft_r", "th_l", "sh_l", "ft_l", "cl_r", "cl_l", "f1_r", "f2_r", "t1_r", "t2_r", "f1_l", "f2_l", "t1_l", "t2_l", "to_r", "to_l"]
PAR = [-1, 0, 1, 2, 3, 17, 5, 6, 18, 8, 9, 0, 11, 12, 0, 14, 15, 2, 2, 7, 19, 7, 21, 10, 23, 10, 25, 13, 16]
MAP = [dict(hips='DEF-hips', spine='DEF-spine.002', chest='DEF-spine.003', neck='DEF-neck', head='DEF-head', cl='DEF-shoulder', ua='DEF-upper_arm', fa='DEF-forearm', ha='DEF-hand', th='DEF-thigh', sh='DEF-shin', ft='DEF-foot', to='DEF-toe', f1='DEF-f_middle.01', f2='DEF-f_middle.02', t1='DEF-thumb.02', t2='DEF-thumb.03', sfx=('.R', '.L')),
       dict(hips='pelvis', spine='spine_02', chest='spine_03', neck='neck_01', head='Head', cl='clavicle', ua='upperarm', fa='lowerarm', ha='hand', th='thigh', sh='calf', ft='foot', to='ball', f1='middle_01', f2='middle_02', t1='thumb_02', t2='thumb_03', sfx=('_r', '_l'))]
def qm(a, b): x, y, z, w = np.moveaxis(a, -1, 0); X, Y, Z, W = np.moveaxis(b, -1, 0); return np.stack([w * X + x * W + y * Z - z * Y, w * Y - x * Z + y * W + z * X, w * Z + x * Y - y * X + z * W, w * W - x * X - y * Y - z * Z], -1)
def qi(a): return a * [-1, -1, -1, 1]
def qr(q, v): u = q[..., :3]; t = 2 * np.cross(u, v); return v + q[..., 3:] * t + np.cross(u, t)
def qa(ax, a): ax = np.array(ax, float); return np.r_[ax / np.linalg.norm(ax) * np.sin(a / 2), np.cos(a / 2)]
def nz(v): return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def arc(a, b): a, b = np.broadcast_arrays(nz(a), nz(b)); c = np.cross(a, b); w = 1 + (a * b).sum(-1, keepdims=True); return nz(np.concatenate([c, w], -1))
def slerp(a, b, t): d = (a * b).sum(-1, keepdims=True); b = np.where(d < 0, -b, b); return nz(a + (b - a) * t) # close poses only
class Src:
    def __init__(s, path, k):
        b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; s.j = j = json.loads(b[20:20 + n]); s.b = b[28 + n:]; s.m = MAP[k]; s.nd = j['nodes']; s.par = {c: i for i, x in enumerate(s.nd) for c in x.get('children', [])}; s.ix = {x['name']: i for i, x in enumerate(s.nd)}; s.an = {a['name']: a for a in j['animations']}; s.rest = s.pose('A_TPose', np.array([0.]))
    def acc(s, i): a = s.j['accessors'][i]; v = s.j['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); c = {'SCALAR': 1, 'VEC3': 3, 'VEC4': 4}[a['type']]; assert a['componentType'] == 5126; return np.frombuffer(s.b, '<f4', a['count'] * c, o).reshape(-1, c).astype(float)
    def dur(s, nm): return max(s.j['accessors'][x['input']]['max'][0] for x in s.an[nm]['samplers'])
    def pose(s, nm, T): # world rotation and place of every node, turned to face -Z
        L = {}; a = s.an[nm]
        for c in a['channels']:
            sm = a['samplers'][c['sampler']]; t = s.acc(sm['input'])[:, 0]; v = s.acc(sm['output']); i = np.clip(np.searchsorted(t, T, 'right') - 1, 0, max(len(t) - 2, 0)); p = c['target']['path']
            if len(t) == 1 or sm.get('interpolation') == 'STEP': o = v[np.minimum(i, len(v) - 1)]
            else: u = np.clip((T - t[i]) / (t[i + 1] - t[i]), 0, 1)[:, None]; o = slerp(v[i], v[i + 1], u) if p == 'rotation' else v[i] * (1 - u) + v[i + 1] * u
            L[(c['target']['node'], p)] = o
        G = {}; n = len(T)
        def go(i):
            if i in G: return G[i]
            x = s.nd[i]; q = L.get((i, 'rotation'), np.tile(x.get('rotation', [0, 0, 0, 1.]), (n, 1))); p = L.get((i, 'translation'), np.tile(x.get('translation', [0, 0, 0.]), (n, 1))); sc = L.get((i, 'scale'), np.tile(x.get('scale', [1., 1, 1]), (n, 1)))
            if i in s.par: Q, P, S = go(s.par[i]); G[i] = (nz(qm(Q, q)), P + qr(Q, S * p), S * sc)
            else: G[i] = (nz(q), p, sc)
            return G[i]
        f = np.array([0, 1., 0, 0]); return {x['name']: (nz(qm(np.tile(f, (n, 1)), go(i)[0])), go(i)[1] * [-1, 1, -1]) for i, x in enumerate(s.nd)}
def name(m, b): return m[b] if b in m else m[b[:-2]] + m['sfx'][0 if b[-1] == 'r' else 1]
class Rig:
    def __init__(s, path): b = open(path, 'rb').read(); n = struct.unpack('<I', b[:4])[0]; s.r = np.array([x[:3] for x in json.loads(b[4:4 + n])['rest'][:29]], float); s.leg = s.r[11, 1] - s.r[13, 1]
def convert(S, R, nm, fps=30, loop=True):
    d = S.dur(nm); n = max(2, int(round(d * fps))); T = np.arange(n + 1) * d / n; P = S.pose(nm, T); I = S.pose(REF[S.m['sfx'][0]], np.array([0.])); m = S.m; g = lambda b: P[name(m, b)]; r0 = lambda b: S.rest[name(m, b)]; i0 = lambda b: I[name(m, b)]
    k = R.leg / (r0('th_r')[1][0, 1] - r0('ft_r')[1][0, 1]); G = np.zeros((29, n + 1, 4)); nxt = dict(ua='fa', fa='ha', th='sh', sh='ft')
    for i, b in enumerate(BN):
        D = qm(g(b)[0], np.tile(qi(r0(b)[0]), (n + 1, 1))); A = np.array([0, 0, 0, 1.]); sg = 1 if b.endswith('_r') else -1
        if b[:2] in ('ua', 'fa', 'ha', 'f1', 'f2', 't1', 't2'): A = qa([0, 0, 1], sg * np.pi / 2)
        if b[:2] in nxt: c = nxt[b[:2]] + b[2:]; A = qm(arc(qr(A, R.r[BN.index(c)] - R.r[i]), r0(c)[1][0] - r0(b)[1][0]), A)
        G[i] = nz(qm(D, np.tile(A, (n + 1, 1))))
    for i in (17, 18): b = BN[i]; ch, c0 = g('chest')[0], i0('chest')[0]; now = qm(qi(ch), g(b)[0]); was = qm(qi(c0), i0(b)[0]); cr = S.rest[name(m, 'chest')][0]; d_ = qm(now, np.tile(qi(was), (n + 1, 1))); d_ = qm(qm(np.tile(cr, (n + 1, 1)), d_), np.tile(qi(cr), (n + 1, 1))); G[i] = nz(qm(G[2], d_))
    G = {i: G[i] for i in range(29)}; hp = R.r[0] + (g('hips')[1] - r0('hips')[1][0]) * k; return finish(R, G, hp, [(R.r[a] * [0, 1, 0] + (g(BN[a])[1] - r0(BN[a])[1][0]) * k + R.r[a] * [1, 0, 1]) for a in (13, 16)], T, d)
REF = {'.R': 'Idle_Loop', '_r': 'Idle_No_Loop'}
def finish(R, G, hp, ank, T, d):
    off = [R.r[i] - R.r[PAR[i]] if PAR[i] >= 0 else R.r[i] for i in range(29)]
    for s, (th, sh, ft) in enumerate(((11, 12, 13), (14, 15, 16))): # leg solve
        H = hp + qr(G[0], off[th]); K0 = H + qr(G[th], off[sh]); a, b = np.linalg.norm(off[sh]), np.linalg.norm(off[ft]); to = ank[s]; v = to - H; L = np.clip(np.linalg.norm(v, axis=1, keepdims=True), .1, (a + b) * .9985); u = nz(v); pole = K0 - H; pole = pole - (pole * u).sum(1, keepdims=True) * u; fw = qr(G[0], np.array([0, 0, -1.])); fw = fw - (fw * u).sum(1, keepdims=True) * u; pole = nz(nz(pole) * np.clip(np.linalg.norm(pole, axis=1, keepdims=True) / .04, 0, 1) + nz(fw) * .15)
        ca = (a * a + L * L - b * b) / (2 * a * L); K = H + u * a * ca + pole * a * np.sqrt(np.maximum(0, 1 - ca * ca)); A = H + u * L; G[th] = nz(qm(arc(qr(G[th], off[sh]), K - H), G[th])); G[sh] = nz(qm(arc(qr(G[sh], off[ft]), A - K), G[sh]))
    return dict(G=G, hp=hp, T=T, d=d)
def local(c): return np.stack([c['G'][i] if PAR[i] < 0 else nz(qm(qi(c['G'][PAR[i]]), c['G'][i])) for i in range(29)], 1)
def place(R, c): # joint positions
    P = {}; 
    for i in [0, 1, 2, 3, 4, 17, 5, 6, 7, 18, 8, 9, 10, 11, 12, 13, 27, 14, 15, 16, 28]: P[i] = c['hp'] if PAR[i] < 0 else P[PAR[i]] + qr(c['G'][PAR[i]], R.r[i] - R.r[PAR[i]])
    return P
def stride(R, c): # ground speed that keeps planted feet still
    P = place(R, c); dt = c['T'][1]; v = []
    for a, t in ((13, 27), (16, 28)):
        low = np.minimum(P[a][:, 1] - R.r[a, 1], P[t][:, 1] - R.r[t, 1]); q = P[t]; vz = np.gradient(q[:, 2], dt); on = P[t][:, 1] < P[t][:, 1].min() + .018; v += list(vz[on])
    return float(np.median(v))
def report(R, nm, c):
    P = place(R, c); f = lambda x: '%.2f' % x; sh = P[5][:, 1].max(); th = [np.degrees(np.arctan2(-(P[k][:, 2] - P[h][:, 2]), -(P[k][:, 1] - P[h][:, 1]))).max() for h, k in ((11, 12), (14, 15))]; print('%-16s %.2fs hands %s..%s (shoulder %s) knee up to %s deg, ankle max %s, speed %s' % (nm, c['d'], f(min(P[7][:, 1].min(), P[10][:, 1].min())), f(max(P[7][:, 1].max(), P[10][:, 1].max())), f(sh), f(max(th)), f(max(P[13][:, 1].max(), P[16][:, 1].max())), f(stride(R, c))))
if __name__ == '__main__':
    A = [Src(sys.argv[1], 0), Src(sys.argv[2], 1)]; R = Rig(sys.argv[3]); C = {}
    from moves_list import CLIPS, layer # noqa
    for nm, (k, src, loop, o) in CLIPS.items(): C[nm] = convert(A[k], R, src); C[nm]['loop'] = loop; C[nm]['o'] = o
    layer(C, R, sys.modules['__main__']); man = {}; raw = b''
    for nm, c in C.items():
        q = local(c); q = np.where((q[:, :, 3:] < 0), -q, q); h = c['hp']; sp = stride(R, c) if nm in ('walk', 'walk_f', 'jog', 'sprint', 'sneak', 'walk_carry', 'walk_formal') or nm.startswith('walk') else 0.0; report(R, nm, c)
        man[nm] = dict(d=round(c['d'], 4), n=len(q), loop=int(c['loop']), v=round(sp, 3), o=len(raw)); raw += np.round(q * 32767).astype('<i2').tobytes() + h.astype('<f4').tobytes()
    j = json.dumps(man, separators=(',', ':')).encode(); z = zlib.compress(raw, 9); open(sys.argv[4], 'wb').write(struct.pack('<II', len(j), len(raw)) + j + z); print(len(C), 'moves', round(len(z) / 1e6, 2), 'MB')
