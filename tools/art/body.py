"""Adult body shapes and skeleton from the CC0 MPFB2 base mesh (makehuman community). Metres, facing -Z, Y up."""
import gzip, json, os, numpy as np
D = os.environ.get('MPFB', '/home/user/art/anny/x/anny/data/mpfb2')
def load_obj():
    V, T, F, FT, G = [], [], [], [], []; g = ''
    for l in open(D + '/3dobjs/base.obj'):
        p = l.split()
        if not p: continue
        if p[0] == 'v': V.append([float(x) for x in p[1:4]])
        elif p[0] == 'vt': T.append([float(x) for x in p[1:3]])
        elif p[0] == 'g': g = p[1]
        elif p[0] == 'f':
            q = [x.split('/') for x in p[1:]]; F.append([int(x[0]) - 1 for x in q]); FT.append([int(x[1]) - 1 for x in q]); G.append(g)
    return np.array(V), np.array(T), F, FT, G
_c = {}
def tgt(p):
    if p not in _c:
        i, d = [], []
        for l in gzip.open(f'{D}/targets/{p}.target.gz', 'rt'):
            if l[0] == '#' or not l.strip(): continue
            q = l.split(); i.append(int(q[0])); d.append([float(x) for x in q[1:4]])
        _c[p] = (np.array(i, int), np.array(d).reshape(-1, 3))
    return _c[p]
B, UV, F, FT, G = load_obj()
def add(V, p, k=1.0):
    if k: i, d = tgt(p); V[i] += d * k
def shape(sex, mus='average', wgt='average', extra=()):
    """sex: 'male'|'female'. Always the adult ('young' = 25) macro shapes."""
    V = B.copy()
    for r in ('caucasian', 'african', 'asian'): add(V, f'macrodetails/{r}-{sex}-young', 1 / 3)
    add(V, f'macrodetails/universal-{sex}-young-{mus}muscle-{wgt}weight')
    for p, k in extra: add(V, p, k)
    return V
def groups():
    out = {}
    for f, g in zip(F, G):
        out.setdefault(g, set()).update(f)
    return {k: np.array(sorted(v)) for k, v in out.items()}
GR = groups()
def joint(V, n): return V[GR['joint-' + n]].mean(0)
def game(P): # decimetres facing +Z -> metres facing -Z
    P = np.asarray(P) * .1; return P * np.array([-1, 1, -1])

# ------------------------------------------------------------------ game skeleton
BN = ["hips", "spine", "chest", "neck", "head", "ua_r", "fa_r", "ha_r", "ua_l", "fa_l", "ha_l", "th_r", "sh_r", "ft_r", "th_l", "sh_l", "ft_l",
      "cl_r", "cl_l", "f1_r", "f2_r", "t1_r", "t2_r", "f1_l", "f2_l", "t1_l", "t2_l", "to_r", "to_l"]
PAR = [-1, 0, 1, 2, 3, 17, 5, 6, 18, 8, 9, 0, 11, 12, 0, 14, 15, 2, 2, 7, 19, 7, 21, 10, 23, 10, 25, 13, 16]
HANDS = {'male': .93, 'female': .85} # the shared hand (handkit.py) at each one's size
def _fingers(): import handkit as K; BN.extend(K.BONES); PAR.extend(BN.index(q) for q in K.PARS)
def finger(b): return b[0] in 'himnp' and b[1:3] in ('1_', '2_', '3_')
ABD = np.radians(42.0) # arm angle of the bind pose
# game's right is +X. The source model's left side (+x) becomes -X after turning round, so game right = source right.
SX = {'male': dict(sx=.182, cx=.03), 'female': dict(sx=.160, cx=.028)}
def rest(sex):
    """Bone positions in the rest pose, arms hanging straight down, all axes aligned to the world."""
    sx, cx = SX[sex]['sx'], SX[sex]['cx']; hx = .088 if sex == 'male' else .086
    P = {'hips': (0, .95, 0), 'spine': (0, 1.08, 0), 'chest': (0, 1.25, 0), 'neck': (0, 1.475, .012), 'head': (0, 1.565, -.008)}
    for s, k in ((1, 'r'), (-1, 'l')):
        P['cl_' + k] = (cx * s, 1.435, -.01); P['ua_' + k] = (sx * s, 1.408, .004); P['fa_' + k] = (sx * s, 1.408 - .262, .004); P['ha_' + k] = (sx * s, 1.408 - .262 - .25, .004)
        h = np.array(P['ha_' + k]); P['f1_' + k] = h + (0, -.090, -.004); P['f2_' + k] = h + (0, -.130, -.004); P['t1_' + k] = h + (0, -.022, -.022); P['t2_' + k] = h + (0, -.060, -.045)
        P['th_' + k] = (hx * s, .92, 0); P['sh_' + k] = (hx * s + .004 * s, .50, .002); P['ft_' + k] = (hx * s + .006 * s, .085, .012); P['to_' + k] = (hx * s + .010 * s, .022, -.105)
    import handkit as K; P.update(K.rests({k: P['ha_' + k] for k in 'rl'}, HANDS[sex])); return np.array([P[b] for b in BN], float)
def rotz(a): c, s = np.cos(a), np.sin(a); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.]])
def bind(sex):
    """Global (rotation, position) of each bone in the bind pose: arms lifted by ABD."""
    R0 = rest(sex); R = [np.eye(3) for _ in BN]; T = R0.copy()
    for i, b in enumerate(BN):
        k = b[-1]
        if b[:2] in ('ua', 'fa', 'ha', 'f1', 'f2', 't1', 't2') or finger(b):
            q = rotz(ABD if k == 'r' else -ABD); p = BN.index('ua_' + k); R[i] = q; T[i] = T[p] + q @ (R0[i] - R0[p])
    return R, T
_w = None
def weights():
    """Per source vertex: dense matrix over the game's bones."""
    global _w
    if _w is not None: return _w
    W = np.zeros((len(B), len(BN))); src = json.load(open(D + '/rigs/standard/weights.game_engine.json'))['weights']
    M = {'pelvis': 'hips', 'spine_01': 'spine', 'spine_02': ('spine', 'chest'), 'spine_03': 'chest', 'neck_01': 'neck', 'head': 'head'}
    for k in 'rl':
        M.update({f'clavicle_{k}': f'cl_{k}', f'upperarm_{k}': f'ua_{k}', f'lowerarm_{k}': f'fa_{k}', f'hand_{k}': f'ha_{k}', f'thigh_{k}': f'th_{k}', f'calf_{k}': f'sh_{k}', f'foot_{k}': f'ft_{k}', f'ball_{k}': f'to_{k}', f'thumb_01_{k}': f't1_{k}', f'thumb_02_{k}': f't2_{k}', f'thumb_03_{k}': f't2_{k}'})
        for f in ('index', 'middle', 'ring', 'pinky'): M.update({f'{f}_01_{k}': f'f1_{k}', f'{f}_02_{k}': f'f2_{k}', f'{f}_03_{k}': f'f2_{k}'})
    for b, l in src.items():
        if b not in M: continue
        t = M[b] if isinstance(M[b], tuple) else (M[b],)
        a = np.array(l)
        for x in t: W[a[:, 0].astype(int), BN.index(x)] += a[:, 1] / len(t)
    s = W.sum(1, keepdims=True); _w = W / np.where(s > 0, s, 1); return _w
def frame(y, z): # orthonormal columns x,y,z with y exact
    y = y / np.linalg.norm(y); x = np.cross(y, z); x /= np.linalg.norm(x); return np.stack([x, y, np.cross(x, y)], 1)
def retarget(V, sex):
    """Moves a source shape onto the game's bind pose, bone by bone, so every body shares one skeleton."""
    P = game(V); J = lambda n: game(joint(V, n)); R, T = bind(sex); W = weights(); s1 = 'r'
    A = np.zeros((len(BN), 3, 4)); y0 = game(V[GR['body']])[:, 1].min()
    def seg(name, a, b, ca, cb, za, zc, thick=1.0):
        i = BN.index(name); L = np.linalg.norm(cb - ca) / np.linalg.norm(b - a)
        S = np.diag([thick, L, thick]); M = frame(cb - ca, zc) @ S @ frame(b - a, za).T
        A[i, :, :3] = M; A[i, :, 3] = ca - M @ a
    g = lambda n: T[BN.index(n)]; Z = np.array([0, 0, 1.]); up = np.array([0, 1, 0.])
    k0 = .47 / (J('neck')[1] - J('l-upper-leg')[1]) if sex == 'male' else .485 / (J('neck')[1] - J('l-upper-leg')[1]); k0 = k0 * 1.1
    hipj = (J('l-upper-leg') + J('r-upper-leg')) / 2; neck = J('neck')
    lerp = lambda t: hipj + (neck - hipj) * t
    c0, c1 = np.array([0, .92, 0]), g('neck')
    for n, t0, t1 in (('hips', 0, .3), ('spine', .3, .6), ('chest', .6, 1)): # one affine for the whole trunk keeps its curves
        seg(n, hipj * [0, 1, 1], neck * [0, 1, 1], c0, c1, Z, Z, k0)
    seg('neck', neck, J('head'), g('neck'), g('head'), Z, Z, k0); seg('head', neck, J('head'), g('neck'), g('head'), Z, Z, k0)
    for k, m in (('r', 'r'), ('l', 'l')):
        sh, el, wr = J(m + '-shoulder'), J(m + '-elbow'), J(m + '-hand'); mid = J(m + '-finger-3-1'); idx, pin = J(m + '-finger-2-1'), J(m + '-finger-5-1')
        A[BN.index('cl_' + k)] = A[2]; i = BN.index('cl_' + k); A[i, :, 3] += (g('ua_' + k) - (A[2, :, :3] @ sh + A[2, :, 3])) * [1, 1, 1]
        seg('ua_' + k, sh, el, g('ua_' + k), g('fa_' + k), Z, Z, k0); seg('fa_' + k, el, wr, g('fa_' + k), g('ha_' + k), Z, Z, k0)
        down = R[BN.index('ha_' + k)] @ np.array([0, -1, 0.])
        th = idx - pin; hh = 1.02
        for n in ('ha_', 'f1_', 'f2_', 't1_', 't2_'):
            i = BN.index(n + k); M = frame(down, -Z) @ (np.eye(3) * hh) @ frame(mid - wr, th).T; A[i, :, :3] = M; A[i, :, 3] = g('ha_' + k) - M @ wr
        kn, an = J(m + '-knee'), J(m + '-ankle'); hp = J(m + '-upper-leg'); an = np.array([an[0], an[1], an[2]])
        seg('th_' + k, hp, kn, g('th_' + k), g('sh_' + k), Z, Z, k0); seg('sh_' + k, kn, an, g('sh_' + k), g('ft_' + k), Z, Z, k0)
        t = J(m + '-foot-1'); d = (t - an) * [1, 0, 1]; a = np.arctan2(d[0], -d[2]); c, s = np.cos(a), np.sin(a); M = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]) * k0
        M[1] = [0, .085 / (an[1] - y0), 0]
        for n in ('ft_', 'to_'): i = BN.index(n + k); A[i, :, :3] = M; A[i, :, 3] = g('ft_' + k) - M @ an
    Wd = W; out = np.einsum('vb,bij,vj->vi', Wd, A, np.c_[P, np.ones(len(P))]); return out
if __name__ != '__main__' and not any(b == 'h1_r' for b in BN): _fingers()
