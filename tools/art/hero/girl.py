"""The other lead: the same person drawn as a woman. Same skeleton, clips, clothes and corner numbers as hero.bin, so everything he can do and wear works for her.
assets/hero/girl.bin: where each corner of the three surfaces stands and faces on her. face_g.png, eyes_g.png, faceshade_g.png: her face, traced like his (face_b.py) with her own lashes, lips and lines.
python girl.py [body|face]   run after hairpatch.py and face_b.py; hair is cuts.py/cutpack.py 14_* and 15_*"""
import sys, os, json, zlib, tempfile, shutil, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, HERE + '/..']
import hairpatch as H; from geo import ss; G = H.GAME; at_ = np.array([0, 1.511, 0]); un = lambda q: q / np.maximum(np.linalg.norm(q, axis=-1, keepdims=True), 1e-9)
def normals(V, T, K): # K: where they stood, to know which corners are one
    _, inv = np.unique(np.round(K * 20000).astype(int), axis=0, return_inverse=True); inv = inv.ravel(); f = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); n = np.zeros((inv.max() + 1, 3))
    for k in range(3): np.add.at(n, inv[T[:, k]], f)
    return un(n)[inv]
PI = np.pi
def body():
    J, raw = H.read(); p = 0; IX = {b: i for i, b in enumerate(J['bones'])}; B = [(np.array(m[:9]).reshape(3, 3).T, np.array(m[9:])) for m in J['bind']]; out = b''; idx = {}
    for e in J['parts']:
        n = e['nv']; g = lambda o, c, t='<f4': np.frombuffer(raw, t, n * c, p + o * n).reshape(-1, c); V = g(0, 3).astype(float); N = g(12, 3).astype(float); C = g(40, 4); bi = g(56, 4, '<i4'); w = g(72, 4).astype(float); T = np.frombuffer(raw, '<i4', e['ni'], p + 88 * n).reshape(-1, 3); p += H.size(e); O = V.copy()
        W = np.zeros((n, len(J['bones']))); [np.add.at(W, (np.arange(n), bi[:, k]), w[:, k]) for k in range(4)]; mat = np.round(C[:, 0]).astype(int); of = lambda *b: W[:, [IX[q] for q in b]].sum(1)
        # limbs: slimmer about their own bones
        D = np.zeros_like(V)
        for s in 'rl':
            fing = [b for b in J['bones'] if b.endswith('_' + s) and b[0] in 'himnpft' and b[1].isdigit()]
            for bs, a, k in (((f'ua_{s}',), f'ua_{s}', (.90, 1, .90)), ((f'fa_{s}',), f'fa_{s}', (.86, 1, .86)), ([f'ha_{s}'] + fing, f'ha_{s}', (.92, .985, .88)), ((f'th_{s}',), f'th_{s}', (.96, 1, .96)), ((f'sh_{s}',), f'sh_{s}', (.89, 1, .90)), ((f'ft_{s}', f'to_{s}'), f'ft_{s}', (.92, 1, .93))):
                M, o = B[IX[a]]; q = (V - o) @ M; D += of(*bs)[:, None] * ((q * np.array(k)) @ M.T + o - V)
        V = V + D
        # the trunk: narrower shoulders and waist, a little more hip
        y = O[:, 1]; tr = of('hips', 'spine', 'chest', 'neck', 'cl_r', 'cl_l') + .6 * of('th_r', 'th_l') * ss(.70, .92, y) + of(*[b for b in J['bones'] if b[:2] in ('cf', 'cb')]); tr = np.where(mat == 10, 0, np.where(np.isin(mat, (9, 11)), 1., np.clip(tr, 0, 1))) if e['name'] == 'cloth' else np.zeros(n)
        ys = [.70, .86, .95, 1.02, 1.09, 1.16, 1.24, 1.33, 1.42, 1.56]; kx = np.interp(y, ys, [.985, 1.03, 1.04, .955, .860, .865, .900, .905, .898, .92]); kz = np.interp(y, ys, [.99, 1.02, 1.03, .97, .89, .89, .92, .93, .94, .95]); jk = np.isin(mat, (0, 1, 2)); kx = np.where(jk, np.interp(y, ys, [1., 1.02, 1.02, .985, .955, .935, .920, .905, .898, .92]), kx); kz = np.where(jk, np.interp(y, ys, [1., 1.01, 1.01, .99, .965, .945, .935, .93, .94, .95]), kz)
        V[:, 0] += V[:, 0] * (kx - 1) * tr; V[:, 2] += (V[:, 2] - .012) * (kz - 1) * tr
        if e['name'] == 'cloth':
            up = np.where(jk, ss(1.22, .90, y) * .098, np.where(mat == 3, ss(1.15, .905, y) * .048, 0)) * tr; V[:, 1] += up # jacket and top cut shorter; the coat falls straight from the chest, the top is the close one
            fr = ss(.02, -.05, O[:, 2]) * np.where(jk | (mat == 3) | (mat == 9) | (mat == 11), 1, 0) * tr; x = np.abs(O[:, 0]); bell = lambda r: .5 + .5 * np.cos(PI * np.clip(r, 0, 1)); dy = y - 1.268; dx = x - .060
            h = np.maximum(bell(np.abs(dy) / np.where(dy > 0, .135, .095)), .24 * ss(1.04, 1.18, y) * (dy < 0)) # a long slope above, a rounder one below, cloth hanging from it
            V[:, 2] -= fr * np.where(mat == 3, np.maximum(bell(np.hypot(dx / np.where(dx > 0, .078, .125), dy / np.where(dy > 0, .135, .095))) , .24 * ss(1.04, 1.18, y) * (dy < 0) * bell(np.maximum(x - .05, 0) / .09)) * .046, np.where(dy < 0, 1 - .42 * ss(0, -.36, dy), h) * ss(.0, .05, x) * ss(.180, .09, x) * .050); V[:, 0] += np.sign(V[:, 0]) * fr * np.where(dy < 0, 1, h) * ss(.07, .13, x) * np.where(mat == 3, 0, .014)
            tee = mat == 3; side = tr * tee * ss(.085, .125, x) * ss(1.0, 1.08, y) * ss(1.40, 1.32, y); V[:, 0] *= 1 - .10 * side; wst = np.exp(-((y - 1.10) / .07) ** 2) * tr * tee; V[:, 0] *= 1 - .07 * wst; V[:, 2] = .012 + (V[:, 2] - .012) * (1 - .10 * wst)
            ln = (mat == 1) & (y > .95) & (y < 1.40); V[ln] += (N * (.0075 * fr * ss(.95, 1.0, y) * ss(1.40, 1.36, y) * ss(.03, .07, x))[:, None])[ln] # the lining keeps well behind the cloth it lines
            pk = mat == 10; V[pk, 2] -= .006; V[pk] = (V[pk] - [.18, 1.13, .19]) * .94 + [.17, 1.13, .184]
        else:
            q = V - at_
            if e['name'] == 'skin':
                nk = ((mat == 1) & (O[:, 1] < 1.56)); k = 1 - .10 * ss(1.535, 1.50, O[:, 1]) * nk; q[:, 0] *= k; q[:, 2] = (q[:, 2] - .018) * k + .018
            hd = mat != 2 if e['name'] == 'skin' else np.ones(n, bool); r = O - at_; f = hd & (r[:, 2] < .03) & ~((mat == 1) & (e['name'] == 'skin') & (r[:, 1] < -.004))
            q[f, 0] *= (1 - .085 * ss(.080, .012, r[:, 1]) + .020 * ss(.020, .0, r[:, 1]))[f]; q[f, 1] += (.0030 * ss(.034, .0, r[:, 1]))[f]; q[f, 2] += (.0022 * np.exp(-(r[:, 0] / .010) ** 2) * ss(.045, .062, r[:, 1]) * ss(.092, .074, r[:, 1]) * ss(-.09, -.115, r[:, 2]))[f]
            c = np.c_[np.sign(r[:, 0]) * .0325, np.full(n, .1045)]; d = np.hypot(*(r[:, :2] - c).T); a = ss(.044, .024, d) * .085 * f * (r[:, 2] < -.05); q[:, :2] += (r[:, :2] - c) * a[:, None]
            if e['name'] == 'eyes':
                br = mat == 4
                for sg in (1, -1): # brows: finer and a touch higher
                    m = br & (r[:, 0] * sg > 0); xs = np.abs(r[m, 0]); o = np.argsort(xs); yc = np.polyval(np.polyfit(xs, r[m, 1], 3), xs); q[m, 1] = yc + (r[m, 1] - yc) * .66 + .0022 + .0034 * ss(.036, .010, xs) - .0022 * ss(.040, .060, xs)
            V = q + at_
        N2 = un(N + (normals(V, T, O) - normals(O, T, O)) * 1.0); idx[e['name']] = n; out += V.astype('<f4').tobytes() + (np.round(N2 * 127) / 127).astype('<f2').tobytes(); print(e['name'], 'moved', round(float(np.linalg.norm(V - O, axis=1).max() * 1000), 1), 'mm')
    j = json.dumps(dict(raw=len(out), parts=idx)).encode(); z = zlib.compress(out, 9); open(G + 'girl.bin', 'wb').write(len(j).to_bytes(4, 'little') + j + z); print('girl', round(len(z) / 1e6, 2), 'MB')
def face():
    import types; src = open(HERE + '/face_b.py').read(); tmp = tempfile.mkdtemp() + '/'
    for f in ('face.png', 'eyes.png', 'faceshade.png', 'hero.bin'): shutil.copy(G + f, tmp + f)
    a, b = src.index('    l = Sheet(0, (284, 246, 352, 288), 14); top ='), src.index('    pts = np.r_[curve(top, 200)'); src = src[:a] + """    l = Sheet(0, (278, 244, 352, 288), 14); top = [(283.6, 262.2), (289.5, 263.4), (296.5, 261.4), (304, 258.2), (312, 256), (320, 255.4), (328, 255.9), (335, 257.6), (341, 260.4), (342.6, 263), (342, 267), (340.6, 271.4)]; low = [(339.2, 272), (338.4, 267), (334, 263.6), (328, 261.6), (321, 261.6), (313, 263.4), (306, 266.4), (301, 269.4), (297.4, 272.4), (293.8, 276.4)]; tip = [(293.8, 276.4), (293.6, 272.8), (295.2, 269.2)]; notch = [(295.2, 269.2), (290.2, 267.8), (283.6, 262.2)]
""" + src[b:]
    m = types.ModuleType('face_g'); m.__file__ = HERE + '/face_b.py'; exec(compile(src, 'face_g', 'exec'), m.__dict__); m.G = tmp; d0 = m.drawings
    def drawings():
        e, f, s, j = d0(); ink = (70, 40, 34)
        e.pen([(302.5, 284.6), (300, 287), (297.6, 288.6)], ink, (1.1, .8, .2)); e.pen([(308.5, 286), (306.6, 288.6), (304.4, 290.4)], ink, (1., .7, .2)) # two lower lashes at the outer corner
        lip = (206, 104, 98); f.fill([(256, 343.6), (263, 341.4), (268.6, 339.7), (273, 341), (277.4, 339.7), (283, 341.3), (290, 343.2), (273, 344.6)], lip, .30, .62); f.fill([(258.5, 344.3), (273, 344.6), (287.5, 344), (283, 348.6), (277.4, 351), (273, 351.4), (268.4, 351), (262.8, 348.8)], (216, 118, 110), .30, .58)
        f.fill([(268, 347.6), (273, 347), (279, 347.4), (277, 348.8), (270, 348.9)], (246, 190, 178), .25, .70)
        f.pen([(252.6, 342.6), (255, 343.4), (262, 344), (273, 344.4), (284, 343.6), (291, 343), (293.4, 342)], (96, 40, 34), (.9, 1.05, .8, .8, .8, 1.0, .7), (1, 1, .8, .7, .8, 1, 1)); return e, f, s, j
    m.drawings = drawings; m.skin(); m.shade(); m.eyes()
    for f in ('face', 'eyes', 'faceshade'): shutil.copy(tmp + f + '_b.png', G + f + '_g.png')
    shutil.rmtree(tmp); print('face done')
if __name__ == '__main__':
    for x in sys.argv[1:] or ['body', 'face']: globals()[x]()
