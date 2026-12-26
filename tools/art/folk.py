"""Townspeople's heads in the same drawn style as the lead. Starts from two free VRoid Project sample heads (Base_Male: CC0; AvatarSample_G: free to modify and redistribute, no credit needed),
reshaped into grown-up proportions, fitted to our own skull so hair and hats still sit right, and drawn afresh.  python folk.py <folder with the .vrm files>"""
import sys, json, struct, io; from head import *; from PIL import Image, ImageDraw, ImageFilter; from scipy.spatial import cKDTree; import trimesh
SRC = sys.argv[1] if len(sys.argv) > 1 else '/home/user/art/oga'; GAME = __file__.rsplit('/', 1)[0] + '/../../assets/people/'
CT = {5120: 'i1', 5121: 'u1', 5122: '<i2', 5123: '<u2', 5125: '<u4', 5126: '<f4'}; NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
class VRM:
    def __init__(s, f): b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; s.j = json.loads(b[20:20 + n]); s.b = b[28 + n:]
    def raw(s, v, off, ty, n): v = s.j['bufferViews'][v]; return np.frombuffer(s.b, ty, n, v.get('byteOffset', 0) + off)
    def acc(s, i):
        a = s.j['accessors'][i]; c = NC[a['type']]; o = s.raw(a['bufferView'], a.get('byteOffset', 0), CT[a['componentType']], a['count'] * c).reshape(-1, c).copy() if 'bufferView' in a else np.zeros((a['count'], c), CT[a['componentType']])
        if 'sparse' in a: q = a['sparse']; k = q['count']; o[s.raw(q['indices']['bufferView'], q['indices'].get('byteOffset', 0), CT[q['indices']['componentType']], k)] = s.raw(q['values']['bufferView'], q['values'].get('byteOffset', 0), CT[a['componentType']], k * c).reshape(k, -1)
        return o
    def img(s, t): i = s.j['images'][s.j['textures'][t]['source']]; v = s.j['bufferViews'][i['bufferView']]; o = v.get('byteOffset', 0); return Image.open(io.BytesIO(s.b[o:o + v['byteLength']])).convert('RGBA')
    def face(s):
        m = [m for m in s.j['meshes'] if m['name'].startswith('Face')][0]; P = m['primitives']; at = P[0]['attributes']; tn = P[0].get('extras', {}).get('targetNames') or m.get('extras', {}).get('targetNames'); o = dict(V=s.acc(at['POSITION']).astype(float), U=s.acc(at['TEXCOORD_0']).astype(float), p={})
        o['mo'] = {n.split('Fcl_')[-1]: s.acc(t['POSITION']).astype(float) for n, t in zip(tn, P[0]['targets'])}
        for p in P: M = s.j['materials'][p['material']]; o['p'].setdefault(M['name'].split('_')[3], []).append((s.acc(p['indices']).reshape(-1, 3).astype(int), M['pbrMetallicRoughness']['baseColorTexture']['index']))
        return o
FILES = dict(male='x_base_male/Base_Male.vrm', female='x_avatarsample_g/AvatarSample_G.vrm')
MO = dict(blink=dict(EYE_Close=1), A=dict(MTH_A=.85), O=dict(MTH_O=.9), smile=dict(MTH_Fun=.9), joy=dict(MTH_Joy=.8, EYE_Joy=.45, BRW_Joy=.6), sad=dict(MTH_Sorrow=.8, BRW_Sorrow=.9), angry=dict(BRW_Angry=1, EYE_Angry=.5, MTH_Angry=.35))
PARTS = [('Face', 0), ('EyeWhite', 3), ('FaceMouth', 4), ('EyeIris', 5), ('FaceEyeline', 6), ('FaceEyelash', 6), ('FaceBrow', 7)] # part numbers: 0 face 1 ears 2 skull 3 white 4 mouth 5 iris 6 lash 7 brow
TX = dict(EyeWhite=(0, 0, .25, .25), EyeIris=(.25, 0, .5, .25), FaceMouth=(.75, 0, .25, .25)); LN = dict(male=(0, .25), female=(0, .625)) # atlas boxes; lash and brow rows per sex
g1 = lambda v, c, s: np.exp(-((v - c) / s) ** 2)
def build2(sex):
    m = sex == 'male'; o = VRM(f'{SRC}/{FILES[sex]}').face(); V0 = o['V']; pt = lambda k, i=0: o['p'][k][i][0]; mid = lambda k: V0[np.unique(pt(k))]; ey = mid('EyeWhite')[:, 1].mean(); ex = np.abs(mid('EyeWhite')[:, 0]).mean(); chin = V0[np.unique(pt('Face'))][:, 1].min(); top = V0[np.unique(pt('Face'))][:, 1].max(); S = (.234 if m else .229) / (top + .007 - chin); lid = np.percentile(mid('FaceEyeline')[:, 2], 20)
    def fit(P, var={}): # sample space -> our head space (origin where the old eyes were)
        P = P - [0.0005 if m else .0004, 0, 0]; a = np.abs(P[:, 0]); y = P[:, 1] - ey; z = P[:, 2] - lid; P = np.c_[P[:, 0], y, z]
        e = np.exp(-((a - ex) / .036) ** 6 - (y / .026) ** 4) * ss(.045, .02, z); ch = 1.04 if m else .67; P[:, 1] -= e * (y + .004) * (1 - ch); P[:, 0] += np.sign(P[:, 0]) * e * ((a - ex) * (.155 if m else .075) + (.0014 if m else .0010)) # eyes the size of Aethel's, long rather than tall
        y = P[:, 1]; lo = np.clip(-y - .012, 0, 1); P[:, 1] -= lo * (.10 if m else .15); a = np.abs(P[:, 0]); P[:, 0] = np.sign(P[:, 0]) * (a * .95 - 3.6 * np.maximum(a - .040, 0) ** 2) * (1.0 if m else .97)
        n = g1(P[:, 0], 0, .011) * g1(P[:, 1], -.032, .013) * ss(.02, -.01, P[:, 2]); P[:, 2] -= n * (.0035 if m else .0005)
        P = P * S; return P + [0, -.0045 if m else -.0085, -.0835]
    V = fit(V0); D = {k: fit(V0 + sum(o['mo'][n] * w for n, w in e.items())) - V for k, e in MO.items()}
    sk, Ns, Fs, J, *_ = build(sex); sk = sk * [1.0, 1, 1]; Ts = tris(Fs); tree = BVHTree.FromPolygons([Vector(v) for v in sk], [tuple(t) for t in Ts]) # our skull
    F = pt('Face'); u = np.unique(F); cc = trimesh.Trimesh(V0, F, process=False); weld = trimesh.grouping.unique_rows(V0.round(5))[1]; Fw = weld[F]; E = {}
    for f in Fw:
        for a, b in zip(f, np.roll(f, -1)): E[(min(a, b), max(a, b))] = E.get((min(a, b), max(a, b)), 0) + 1
    rim_ = np.unique([k for k, c in E.items() if c == 1]); rim = [i for i in u if weld[i] in set(rim_)]; rim = np.array([i for i in rim if not (np.abs(V[i][0]) < .056 and -.075 < V[i][1] < .030 and V[i][2] < -.030)]) # outer edge, not the eye and mouth openings
    d = np.array([np.array(tree.find_nearest(Vector(V[i]))[0]) - V[i] for i in rim]); print(sex, 'rim', len(rim), 'gap mm', (np.linalg.norm(d, axis=1).mean() * 1000).round(1), 'max', (np.linalg.norm(d, axis=1).max() * 1000).round(1)); rt = cKDTree(V[rim]); dd, ii = rt.query(V[u], 8); w = 1 / (dd + .001) ** 2; w /= w.sum(1, keepdims=True); V[u] += (d[ii] * w[..., None]).sum(1) * ss(.034, .0, dd[:, 0])[:, None]
    out = dict(V=[], N=[], UV=[], P=[], T=[], M=[]); n0 = 0; low = []
    def add(P, T, U, part, M, N=None, q=None):
        nonlocal n0
        out['V'].append(P); out['T'].append(T + n0); out['UV'].append(U); out['P'].append(np.full(len(P), part)); out['M'].append(M); out['N'].append(normals(P, T) if N is None else N); low.append((n0, T + n0, q)); n0 += len(P)
    half = 0 if m else .5
    for k, part in PARTS:
        for i, (T, _) in enumerate(o['p'][k][:2 if k == 'Face' else 1]):
            ears = k == 'Face' and i == 1; u, inv = np.unique(T, return_inverse=True); F = inv.reshape(-1, 3); P = V[u].copy(); U = o['U'][u] % 1.00001; M = np.stack([D[x][u] for x in MO])
            if k == 'Face':
                if ears:
                    for s in (1, -1): q = P[:, 0] * s > 0; c = P[q].mean(0) * [.80, 1, 1]; P[q] = (P[q] - P[q].mean(0)) * [.55, .84, .86] + [s * (.0715 if m else .0690), P[q].mean(0)[1], .004]
                X = np.c_[U, np.zeros(len(U))]; f, r = None, []
                for q in [P, X] + list(M): v, f = trimesh.remesh.subdivide_loop(q, F, 1); r.append(v)
                P, U, M, F = r[0], r[1][:, :2], np.stack(r[2:]), f; N = normals(P, F)
                if not ears: e = (P - [0, -.005, .012]) / np.array([.075, .125, .10]) ** 2; e /= np.linalg.norm(e, axis=1, keepdims=True); nose = g1(P[:, 0], 0, .012) * ss(-.050, -.044, P[:, 1]) * ss(.0, -.012, P[:, 1]); kk = (.80 * ss(.02, -.02, P[:, 2]) * (1 - (.55 if m else .12) * nose))[:, None]; N = N * (1 - kk) + e * kk; N /= np.linalg.norm(N, axis=1, keepdims=True)
                add(P, F, np.c_[U[:, 0] * .5 + half, U[:, 1]], 1 if ears else 0, M, N, (90 if ears else 620))
            else:
                P = P - [0, .0045 if k == 'FaceBrow' and not m else 0, 0]; x, y, w, h = TX[k] if k in TX else ((0 if 'Eye' in k else .5), LN[sex][1] + (.125 * 1.5 if k == 'FaceEyelash' else 0), .5, .1875 if 'Eye' in k else .375); g = 3 / 2048
                add(P, F, np.c_[x + g + U[:, 0] * (w - 2 * g), y + g + U[:, 1] * (h - 2 * g)], part, M, np.tile([0, 0, -1.], (len(P), 1)), {'EyeWhite': 40, 'FaceMouth': 0, 'EyeIris': 40, 'FaceEyeline': 90, 'FaceEyelash': 40, 'FaceBrow': 40}[k])
    ft = BVHTree.FromPolygons([Vector(v) for v in out['V'][0]], [tuple(t) for t in out['T'][0]]); cov = np.array([ft.ray_cast(Vector(p - n * .004), Vector(n), .035)[0] is not None for p, n in zip(sk, Ns)]); keep = ~cov[Ts].all(1); P = sk - Ns * np.where(cov, .0045, .0004)[:, None]
    c = compact2(P, Ts[keep], Ns); add(c[0], c[1], np.zeros((len(c[0]), 2)) + [half + .25, .30], 2, np.zeros((len(MO), len(c[0]), 3)), c[2], 160)
    Vv, Tt, Pp = np.concatenate(out['V']), np.concatenate(out['T']), np.concatenate(out['P']); x, y, z = Vv.T; a = np.abs(x); fr = ss(.03, -.03, z); O = np.zeros_like(x); exn = .0295
    ch = dict(jaw=np.c_[x * .26 * g1(y, -.072, .034) * ss(.03, -.02, z), O, O], long=np.c_[O, -np.clip(-y - .020, 0, 1) * .16 - ss(.04, .12, y) * 0, O], nose=np.c_[x * .55 * g1(y, -.040, .010) * g1(x, 0, .014) * fr, O, -.0062 * g1(x, 0, .011) * g1(y, -.034, .013) * fr],
        eye=np.c_[O, -(y - (-.0045 if m else -.0085)) * np.exp(-((a - exn) / .030) ** 6 - ((y + .005) / .019) ** 4) * fr * .34, O], tilt=np.c_[O, (a - exn) * .24 * np.exp(-((a - exn) / .034) ** 6 - ((y - .006) / .030) ** 4) * fr, O], full=np.c_[x * .13 * g1(y, -.052, .036) * ss(.05, -.02, z), -.004 * ss(-.075, -.10, y) * fr, -.003 * g1(y, -.095, .02) * fr])
    # distance version: each layer thinned on its own
    T1 = [np.zeros((0, 3), int)]
    for (o0, T, q) in low:
        if q: T1.append(lean(Vv, T, q, np.concatenate(out['UV'])))
    np.savez(f'{OUT}/folk_{sex}.npz', V=Vv, N=np.concatenate(out['N']), UV=np.concatenate(out['UV']), P=Pp, T=Tt, T1=np.concatenate(T1), M=np.concatenate(out['M'], 1), mn=list(MO), C=np.stack(list(ch.values())), cn=list(ch)); print('OK folk', sex, len(Vv), 'verts', len(Tt), 'tris', len(np.concatenate(T1)), 'far', Vv.min(0).round(3), Vv.max(0).round(3))
def compact2(V, T, N): u = np.unique(T); r = np.zeros(len(V), int); r[u] = np.arange(len(u)); return V[u], r[T], N[u]
import ctypes as ct, meshoptimizer.simplifier as _ms
_z, _f, _u = ct.c_size_t, ct.POINTER(ct.c_float), ct.POINTER(ct.c_uint); SIMP = _ms.lib.meshopt_simplifyWithAttributes; SIMP.restype = _z # the wheel leaves the signature undeclared
SIMP.argtypes = [_u, _u, _z, _f, _z, _z, _f, _z, _f, _z, ct.POINTER(ct.c_ubyte), _z, ct.c_float, ct.c_uint, _f]
def lean(V, T, n, UV):
    u, inv = np.unique(T, return_inverse=True); p = np.ascontiguousarray(V[u], 'f4'); a = np.ascontiguousarray(UV[u], 'f4'); w = np.full(2, .4, 'f4'); I = np.ascontiguousarray(inv.ravel(), 'u4'); out = np.zeros(len(I), 'u4'); q = lambda x, t: x.ctypes.data_as(t)
    k = SIMP(q(out, _u), q(I, _u), len(I), q(p, _f), len(p), p.strides[0], q(a, _f), a.strides[0], q(w, _f), 2, None, int(n) * 3, .30, 0, None); return u[out[:k]].reshape(-1, 3).astype(int)
# ------------------------------------------------ drawing
def stroke(d, pts, ws, col, k=1.):
    p = np.array(pts, float); t = np.linspace(0, 1, 90); n = len(p) - 1; q = np.zeros((90, 2)); from math import comb
    for i in range(n + 1): q += comb(n, i) * (t ** i * (1 - t) ** (n - i))[:, None] * p[i]
    w = np.interp(t, np.linspace(0, 1, len(ws)), ws)
    for (x, y), r in zip(q * k, w * k): d.ellipse([x - r, y - r, x + r, y + r], fill=col)
def soft(im, r): return im.filter(ImageFilter.GaussianBlur(r))
def sheets():
    K = 2; n = 1024 * K; big = np.zeros((2048, 2048, 3))
    for c, sex in enumerate(('male', 'female')):
        m = sex == 'male'; L, G, B, Wr, St, Fk = [Image.new('L', (n, n)) for _ in range(6)]; dl, dg, db, dw, ds, df = [ImageDraw.Draw(i) for i in (L, G, B, Wr, St, Fk)]; X = lambda x, s: x if s else 1024 - x; my = 776 if m else 773; ny = 690 if m else 703
        # nose, lips, lids: only the strokes a line artist would leave
        dg.polygon([(x * K, y * K) for x, y in ([(513, 622), (522, 655), (536, ny - 4), (518, ny + 5), (511, ny - 6)] if m else [(513, 664), (518, 684), (525, ny - 2), (515, ny + 3)])], fill=150 if m else 95)
        stroke(dl, [(503, ny - 8), (508, ny + 3), (520, ny + 2)], [.6, 2.0 if m else 1.3, .5], 215, K); stroke(dl, [(530, ny - 4), (534, ny)], [.8, .5], 150, K)
        hw = 58 if m else 40; stroke(dl, [(512 - hw, my + 1), (512 - hw * .45, my - 3), (512, my + 2), (512 + hw * .45, my - 3), (512 + hw, my + 1)], [.6, 1.7, 2.2, 1.7, .6], 235, K); stroke(dl, [(490, my + 26), (512, my + 31), (534, my + 26)], [.3, 1.4, .3], 120, K)
        U = [(512 - hw, my), (512 - hw * .5, my - 11), (505, my - 14), (512, my - 10), (519, my - 14), (512 + hw * .5, my - 11), (512 + hw, my)]; lo_ = [(512 + hw * .7, my + 11), (512 + hw * .3, my + 19), (512, my + 21), (512 - hw * .3, my + 19), (512 - hw * .7, my + 11)]; db.polygon([(x * K, y * K) for x, y in U + lo_], fill=255)
        for s in (0, 1):
            stroke(dl, [(X(300, s), 486), (X(345, s), 464), (X(396, s), 474), (X(430, s), 500)] if m else [(X(292, s), 492), (X(330, s), 458), (X(392, s), 462), (X(428, s), 492)], [.3, 1.4, 1.4, .3], 130, K)
            if m: stroke(dl, [(X(290, s), 556), (X(304, s), 580), (X(330, s), 596)], [1.6, 1.3, .4], 190, K)
            dg.ellipse([(X(215, s) - 0) * K if s else (1024 - 335) * K, 640 * K, 335 * K if s else (1024 - 215) * K, 712 * K], fill=40 if m else 70) # colour in the cheeks
            # age: eye bags, crow's feet, smile lines, forehead
            stroke(dw, [(X(305, s), 610), (X(350, s), 634), (X(420, s), 618)], [.4, 2.0, .4], 220, K); stroke(dw, [(X(438, s), 690), (X(405, s), 735), (X(420, s), 790)], [.6, 2.2, .5], 230, K)
            for q in ((548, 530), (560, 562), (572, 592)): stroke(dw, [(X(262, s), q[0]), (X(236, s), q[0] + (q[1] - q[0]) * .4), (X(214, s), q[1])], [1.4, 1.2, .3], 200, K)
            stroke(dw, [(X(498, s), 470), (X(494, s), 440), (X(500, s), 420)], [.4, 1.3, .3], 170, K); stroke(dw, [(X(452, s), 842), (X(438, s), 862), (X(446, s), 888)], [.4, 1.6, .3], 150, K)
        for q in (372, 404): stroke(dw, [(380, q + 8), (440, q - 4), (512, q + 3), (584, q - 4), (644, q + 8)], [.3, 1.5, 1.3, 1.5, .3], 170, K)
        ds.polygon([(x * K, y * K) for x, y in [(110, 610), (190, 720), (330, 760), (430, 742), (470, 722), (512, 730), (554, 722), (594, 742), (694, 760), (834, 720), (914, 610), (930, 760), (760, 900), (512, 940), (264, 900), (94, 760)]], fill=255); ds.polygon([(x * K, y * K) for x, y in [(462, my), (512, my - 14), (562, my), (540, my + 22), (484, my + 22)]], fill=0)
        rg = np.random.default_rng(3)
        for _ in range(130): x = rg.normal(0, 125); y = 660 + rg.normal(0, 24) + abs(x) * .05; r = rg.uniform(1.4, 3.0); df.ellipse([(512 + x - r) * K, (y - r) * K, (512 + x + r) * K, (y + r) * K], fill=int(rg.uniform(120, 235)))
        G = soft(G, 7 * K); St = soft(St, 16 * K); put_ = lambda im, x, y, ch, w=1024: big.__setitem__((slice(y, y + 1024), slice(x, x + w), ch), np.asarray(im.resize((w, 1024), Image.LANCZOS)) / 255.)
        for ch, im in enumerate((L, G, B)): put_(im, c * 1024, 0, ch)
        for ch, im in enumerate((Wr, St, Fk)): put_(im, c * 1024, 1024, ch)
    Image.fromarray((big * 255).astype('u1')).save(GAME + 'folk_face.png')
    # eyes: red = how much of the eye colour, green = highlight, blue = pupil
    at = np.zeros((2048, 2048, 4)); y, x = np.mgrid[0:512, 0:1024]; w_ = np.zeros((512, 512, 4)); w_[..., :3] = .955; w_[..., 3] = 1; yy = np.mgrid[0:512, 0:512][0]; w_[..., :3] -= ss(268, 205, yy)[..., None] * [.27, .24, .16]; at[0:512, 0:512] = w_
    I = np.zeros((512, 1024, 4))
    for cx, s in ((251, 1), (773, -1)):
        X_, Y_ = (x - cx) / 118 * s, (y - 256) / 134; r = np.hypot(X_, Y_); m_ = r < 1.02; tone = .22 + .62 * ss(-.7, .75, Y_) + .30 * ss(.2, .8, Y_) * ss(1., .4, np.hypot(X_ / 1.1, (Y_ - .55) / .55)); tone *= 1 - .30 * np.exp(-((r - .60) / .038) ** 2); tone *= 1 - .22 * (np.abs(np.sin(np.arctan2(Y_, X_) * 9)) ** 14) * ss(.62, .66, r) * ss(.88, .84, r); tone *= 1 - .78 * ss(.84, .97, r); tone *= 1 - .5 * ss(-.35, -.85, Y_); hi = np.maximum(1 - ss(.82, 1.12, np.hypot((X_ + .36) / .21, (Y_ + .40) / .20)), .92 * (1 - ss(.8, 1.15, np.hypot((X_ - .50) / .24, (Y_ - .38) / .060)))); pu = 1 - ss(.88, 1.10, np.hypot(X_ / .33, (Y_ + .02) / .37)); q = np.stack([np.clip(tone, 0, 1), np.clip(hi, 0, 1), np.clip(pu, 0, 1), 1 - ss(.985, 1.02, r)], -1); I[m_] = q[m_]
    at[0:512, 512:1536] = I
    mt = np.zeros((512, 512, 4)); mt[..., 3] = 1; mt[..., :3] = [.27, .10, .13]; mt[:256, :256, :3] = [.95, .94, .93]; t = np.asarray(VRM(f'{SRC}/{FILES["male"]}').img(VRM(f'{SRC}/{FILES["male"]}').face()['p']['FaceMouth'][0][1]).resize((512, 512))) / 255.; tg = t[:256, 256:, 0] > .60; mt[:256, 256:, :3] = np.where(tg[..., None], [.77, .38, .42], [.27, .10, .13]); at[0:512, 1536:] = mt
    for sex in ('male', 'female'):
        v = VRM(f'{SRC}/{FILES[sex]}'); p = v.face()['p']; y0 = int(LN[sex][1] * 2048); al = lambda k, w, h: np.asarray(v.img(p[k][0][1]).resize((w * 2, h * 2), Image.LANCZOS).getchannel('A').resize((w, h), Image.LANCZOS)) / 255.
        a = al('FaceEyeline', 1024, 384); yy = np.linspace(0, 1, 384)[:, None]; a = np.where(yy > .455, a * .9, np.clip(a * 1.5, 0, 1)); dn = 0 if sex == 'male' else 30; a[:175] = np.minimum(a[:175], np.r_[np.zeros((dn, 1024)), a[:175 - dn]] if dn else a[:175]); at[y0:y0 + 384, 0:1024] = np.dstack([np.zeros((384, 1024, 3)), a]); a = al('FaceEyelash', 1024, 384); xx = np.minimum(np.arange(1024), 1023 - np.arange(1024)); at[y0 + 384:y0 + 768, 0:1024] = np.dstack([np.zeros((384, 1024, 3)), np.clip(a * 1.3, 0, 1) * (xx < (1024 if sex == 'male' else 172))])
        im = Image.new('L', (4096, 1536)); d = ImageDraw.Draw(im); q = 4096 / 490; yk = 1536 / (490 / 4 * q)
        for s in (0, 1):
            X = lambda x_: (490 - x_ if s else x_); B_ = [(X(34), 80), (X(80), 64), (X(140), 62), (X(200), 70), (X(217), 75)] if sex == 'male' else [(X(30), 82), (X(84), 66), (X(146), 66), (X(196), 73), (X(214), 77)]; pts = np.array(B_, float) * [q, q * yk]; tt = np.linspace(0, 1, 160); from math import comb
            c_ = sum(comb(4, i) * (tt ** i * (1 - tt) ** (4 - i))[:, None] * pts[i] for i in range(5)); wd = np.interp(tt, np.linspace(0, 1, 5), [.8, 4.4, 7.4, 8.4, 5.2] if sex == 'male' else [.5, 3.0, 5.0, 5.8, 4.0]) * q
            for (x_, y_), r in zip(c_, wd): d.ellipse([x_ - r, y_ - r * yk, x_ + r, y_ + r * yk], fill=255)
        at[y0:y0 + 768, 1024:, 3] = np.asarray(im.resize((1024, 768), Image.LANCZOS)) / 255.
    Image.fromarray((np.clip(at, 0, 1) * 255).astype('u1')).save(GAME + 'folk_eyes.png'); print('OK sheets')
if __name__ == '__main__':
    reset(); sheets()
    for sex in ('male', 'female'): reset(); build2(sex)
