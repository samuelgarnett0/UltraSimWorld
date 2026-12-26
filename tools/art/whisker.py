"""Beards and moustaches, laid in locks like the hair: 2 goatee, 3 full beard, 4 moustache.  python whisker.py -> art/out/w_beard*.npz (then pack.py)"""
import mane as M; from mane import *; import pack as K; from mathutils import Vector; from mathutils.bvhtree import BVHTree
def beard(i, sex):
    d = np.load(f'{OUT}/folk_{sex}.npz'); tr = BVHTree.FromPolygons([Vector(v) for v in d['V']], [tuple(t) for t in d['T'] if d['P'][t[0]] == 0]); s = Mane(40 + i); u = s.u; off0 = R(0, s.chin, 0); ym = d['ym']; Y = lambda y: float(np.interp(y, ym[:, 0], ym[:, 1])) if ym[0, 0] <= y <= ym[-1, 0] else (y - ym[0, 0] + ym[0, 1] if y < ym[0, 0] else y - ym[-1, 0] + ym[-1, 1])
    def P(az, y, h): # on the face at this direction and height, h out from it
        y = Y(y); c = R(0, y, .012); v = R(np.sin(np.radians(az)), 0, -np.cos(np.radians(az))); q = tr.ray_cast(Vector(c + v * .3), Vector(-v)); p = np.array(q[0]) if q[0] is not None else c + v * .030; return p + v * h - off0
    def lk(pts, w, layer, tint=None, seg=8, **k): Q = cat(np.array(pts), seg); D = un((Q + off0) * R(1, .35, 1) - R(0, -.030, .012)); s.lock(Q, D, w / s.k, layer=layer, tint=u() if tint is None else tint, th=k.pop('th', .16), **k)
    top = lambda a: float(np.interp(abs(a), [0, 9, 15, 27, 36, 50, 64, 76, 90], [-.0800, -.0805, -.0810, -.0640, -.0610, -.0560, -.0410, -.0190, .0060])); jaw = lambda a: float(np.interp(abs(a), [0, 20, 40, 60, 76, 90], [-.1125, -.1100, -.1030, -.0880, -.0640, -.0300]))
    if i == 3:
        A = np.linspace(-90, 90, 61); F = np.linspace(0, 1.0, 7); V = np.array([[P(a, top(a) + (jaw(a) - top(a)) * f, .0016 * min(1, f * 6 + .15)) for a in A] for f in F]); n, m = len(F), len(A); q, j = np.meshgrid(np.arange(n - 1), np.arange(m - 1), indexing='ij'); a = q * m + j; s.V.append(V.reshape(-1, 3)); N = un((V + off0) * R(1, .3, 1) - R(0, -.03, .012)).reshape(-1, 3); s.N.append(N); s.U.append(np.tile([0., .3], (n * m, 1))); s.D.append(np.tile([.62, .5, .2, 0.], (n * m, 1))); s.T += [np.c_[a.ravel(), a.ravel() + 1, a.ravel() + m + 1], np.c_[a.ravel(), a.ravel() + m + 1, a.ravel() + m]]; s.n += n * m
        for n_, f0, f1, h, w, l in ((25, .02, .62, .0022, .0088, .84), (21, .30, .95, .0034, .0094, .92), (17, .58, 1.10, .0044, .0098, 1.)):
            for a in np.linspace(-84, 84, n_):
                if abs(a) < 17 and f0 < .1: continue
                a = a + u(-2, 2); y = lambda f: top(a) + (jaw(a) - top(a)) * f; b = a * (.93 if abs(a) > 14 else .8); e = f1 * u(.94, 1.06); lk([P(a, y(f0), .0010), P(a * .99, y((f0 * 2 + e) / 3), h), P((a + b) / 2, y((f0 + 2 * e) / 3), h * 1.15), P(b, y(min(e, 1.0)), h * .8) + R(0, -max(0, e - 1.0) * .05, 0)], w * u(.9, 1.1), l, bulge=.42, root=.35)
    if i == 2:
        for n_, y0, y1, h, w, l in ((7, -.0830, -.1090, .0030, .0070, .82), (6, -.0900, -.1170, .0046, .0072, .92), (5, -.0970, -.1240, .0056, .0070, 1.)):
            for a in np.linspace(-21, 21, n_): a = a + u(-1, 1); k = 1 - (abs(a) / 34) ** 2; lk([P(a, y0 - .003 * (1 - k), .0008), P(a * .96, (y0 * 2 + y1) / 3, h), P(a * .8, max(-.1085, (y0 + 2 * y1) / 3), h), P(a * .45, max(-.1085, y1), h * .7) + R(0, min(0, y1 + .1085) * k, 0)], w, l, bulge=.45, root=.45)
    t_ = .0046 if i == 4 else .0036; e_ = 29 if i == 4 else 27
    for g in (1, -1): # two locks a side, from under the nose to past the corner of the mouth
        lk([P(g * 1.5, -.0585, .0016), P(g * 8, -.0580, .0034), P(g * 17, -.0600, .0036), P(g * e_, -.0675 if i != 4 else -.0660, .0024)], t_, .92, .3, 9, bulge=.40, root=.55, th=.26); lk([P(g * 2.5, -.0615, .0014), P(g * 9, -.0618, .0030), P(g * 16, -.0640, .0030), P(g * (e_ - 6), -.0690, .0018)], t_ * .8, .84, .7, 9, bulge=.40, root=.5, th=.24)
    V, N, U, D, T = s.arrays(); n = len(V); W = K.one('head', n); al = np.where(D[:, 3] < .01, 0, .10 + .90 * np.clip(D[:, 2], 0, 1)); f = lambda x: np.broadcast_to(np.asarray(x, float), (n,)).copy()
    np.savez(f'{OUT}/w_beard{i}_{sex}.npz', V=V + off0 + K.EYE_, N=N, UV=np.c_[U[:, 0], np.full(n, -.5)], W=W, T=T, P=V + off0 + K.EYE_, a=f(K.HR), b=D[:, 1] * 255, c=al * 255, kind=f(2), lay=f(K.LAYER['hair']), ol=f(0), ao=np.where(D[:, 3] < .01, .62, D[:, 0])); print('OK beard', i, sex, n, len(T))
if __name__ == '__main__': [beard(i, sex) for i in (2, 3, 4) for sex in ('male', 'female')]
