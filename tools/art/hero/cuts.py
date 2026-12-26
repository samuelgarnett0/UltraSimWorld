"""Aethel at the barber's: every cut in short, medium and long, and what becomes of him if he never goes.
python cuts.py [cut_length ...] -> /home/user/art/cuts/*.npz, then cutpack.py puts them in the game. Working space: chin at y 0, eyes at y .1055, face to -Z, x to his right."""
import sys, os, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(1, HERE); sys.path.insert(1, HERE + '/..')
from mane import Mane, BIG; from hair3 import Hair3, un, R; from hairdo import Scalp, dirv, slerp, azel; from geo import ss, cat; from scipy.spatial import cKDTree; from scipy.ndimage import gaussian_filter, gaussian_filter1d, maximum_filter, map_coordinates
LINE = [[0, 30, 46, 56, 64, 71, 77, 84, 94, 100, 108, 120, 150, 180], [25, 24, 19, 11, 0, -10, -13, 1, 3, -16, -34, -42, -47, -50]] # hairline by direction round the head; the dip at 77 is the sideburn
OUT = '/home/user/art/cuts/'; NC = .012 # where the neck stands
_b = None
def base():
    global _b
    if _b is None:
        z = np.load('/home/user/art/cache/head.npz'); skin = z['skin']; import hairpatch as P; J, raw = P.read(); p = 0; o = []
        for e in J['parts']:
            if e['name'] in ('cloth', 'skin'): V = np.frombuffer(raw, '<f4', e['nv'] * 3, p).reshape(-1, 3) - P.at_; o.append(V[(V[:, 1] < .07) & (V[:, 1] > -.42)])
            p += P.size(e)
        V = np.concatenate(o); V = V[np.abs(V[:, 0]) < .235]; r = np.hypot(V[:, 0], V[:, 2] - NC); a = np.degrees(np.arctan2(V[:, 0], -(V[:, 2] - NC))); M = np.zeros((98, 72)) + .045; np.maximum.at(M, (np.clip((V[:, 1] + .42) / .005, 0, 97).astype(int), ((a + 180) % 360 / 5).astype(int)), r); M = maximum_filter(M, (3, 3), mode=('nearest', 'wrap')); M = gaussian_filter(M, (1.2, 1.0), mode=('nearest', 'wrap')); sc = Scalp(skin, skin[:, 1].max()); q = sc.T; w = ss(62, 84, np.arange(-60, 91, 5.))[:, None]; q[:] = q * (1 - w) + q[24:].mean() * w; _b = (sc, skin, z['eye'], M)
    return _b
def clear(P): # how far from the neck the clothes stand at these points
    M = base()[3]; a = np.degrees(np.arctan2(P[:, 0], -(P[:, 2] - NC))); return np.where(P[:, 1] < .068, map_coordinates(M, [np.clip((P[:, 1] + .42) / .005, 0, 97), (a + 180) % 360 / 5], order=1, mode='grid-wrap'), 0)
class Cut(Mane):
    def __init__(s, seed, big={}, line={}):
        s.sc, skin, s.eye, _ = base(); s.k = s.sc.k; s.C = s.sc.C; s.chin = 0; s.V, s.N, s.U, s.D, s.T, s.n = [], [], [], [], [], 0; s.S = []; s.G = []; s.Z = []; s.rg = np.random.default_rng(seed); s.u = s.rg.uniform; s.id = 0; s.lod = 0; s.lean = .5; s.fr = skin[skin[:, 2] < -.02]; s.kd = cKDTree(s.fr[:, :2]); s.grp = 0
        s.big = list(BIG); s.big[0:4] = [.1215, .1400, .151, .117]; nm = ('ax', 'ay', 'zf', 'zb', 'p', 'mn', 'nape', 'f0', 'f1'); [s.big.__setitem__(nm.index(q), v) for q, v in big.items()]; L = dict(zip(*LINE)); L.update(line); q = sorted(L); from scipy.interpolate import PchipInterpolator; pc = PchipInterpolator(q, [L[i] for i in q]); s.ln = lambda a: float(pc(abs((a + 180) % 360 - 180)))
    def lock(s, P, D0, w, **k): # broad and seven points across; every row remembers the middle of its lock, which is what the physics holds on to
        k.setdefault('m', 7); k.pop('end', 0); m = k['m']; Hair3.lock(s, P, D0, w, **k); n = len(P); s.S.append(np.r_[np.repeat(P, m, 0), P]); s.G.append(np.full(n * (m + 1), s.grp)); q = P[int(n * s.lean)]; s.Z.append(np.full(n * (m + 1), np.degrees(np.arctan2(q[0], -(q[2] - .008)))))
    def still(s, b0): V = np.concatenate(s.V)[b0:]; s.S.append(V.copy()); s.G.append(np.full(len(V), -1)); s.Z.append(np.zeros(len(V))) # part of the head: never swings
    def cap(s, **k): b0 = s.n; k.setdefault('n', 96); k.setdefault('m', 22); Mane.cap(s, **k); s.still(b0)
    def shaved(s, h=.0024): # clippered: C.y runs up from the hairline, U.x 3 tells the shader it is skin with hair through it
        b0 = s.n; s.cap(n=144, m=30, h=h, shade=.92); n = s.n - b0; s.U[-1] = np.tile([3., .3], (n, 1)); s.D[-1][:, 2] = np.repeat(np.arange(31) / 30., 144)
    def ball(s, *a, **k): b0 = s.n; Mane.ball(s, *a, **k); s.still(b0)
    def fall(s, a, y1, w, d0=None, a1=None, el=-4, up=0., out=0., flip=0., wave=0., turns=1., ph=0., bow=0., rise=1., gap=.004, inx=.0, back=0., **k):
        """Over the head, then down under its own weight to height y1, clear of collar and shoulders. a: direction as it leaves the head, a1: direction it ends up hanging in (kept off the points of the shoulders)."""
        if a1 is None: g = np.sign(a) or 1; b = abs((a + 180) % 360 - 180); a1 = a if y1 > -.045 or not 58 < b < 124 else g * (56 if b < 87 else 126)
        a1 = a + ((a1 - a + 180) % 360 - 180); d1 = dirv(a, el); d0 = un(slerp(dirv(192, 78), dirv(a, 44), .10)) if d0 is None else un(np.asarray(d0, float)); ax = un(np.cross(d0, d1)); q = s.k; t = np.linspace(0, 1, 64); arc = np.arccos(np.clip(d0 @ d1, -1, 1)) * .135; p1 = s.at(d1[None], s.vol(d1[None]) * rise + up)[0]; share = float(np.clip(arc / (arc + max(p1[1] - y1 * q, .01)), .2, .9))
        def path(t, off=0.):
            t = np.asarray(t, float); off = np.broadcast_to(off, t.shape); g_ = np.clip(t / share, 0, 1); D = un(np.array([slerp(d0, d1, v) for v in g_]) + ax * (bow * np.sin(np.pi * g_) + off)[:, None]); P = s.at(D, s.vol(D) * rise + up); v = np.clip((t - share) / (1 - share), 0, 1)
            c = R(0, 0, NC); H = P - c; r0 = np.hypot(H[:, 0], H[:, 2]); az = np.arctan2(H[:, 0], -H[:, 2]); e = ss(.05, .85, v); az = az + np.radians(a1 - a) * e; y = P[:, 1] + (y1 * q - P[:, 1]) * v; wv = wave * ss(0, .3, v); an = ph + v * turns * 6.283
            r = r0 * (1 - .16 * ss(0, .6, v)) + (out * np.sin(np.pi * v * .62) + flip * v ** 3 + wv * .75 * np.cos(an)) * q; Q = np.c_[np.sin(az) * r, y, NC - np.cos(az) * r + back * v]; Q[:, 0] -= np.sign(Q[:, 0]) * inx * v * v; cl = clear(Q) + (gap + max(up, 0) * .9 + .004) * ss(0, .1, v); r2 = np.hypot(Q[:, 0], Q[:, 2] - NC); need = np.maximum(cl - r2, 0) * (v > 0)
            if len(t) > 5: need = np.maximum(gaussian_filter1d(maximum_filter(need, 5), 1.6), need)
            H_ = un(np.c_[Q[:, 0], np.zeros(len(Q)), Q[:, 2] - NC]); tn = np.cross(R(0, 1, 0), H_); Q = Q + H_ * need[:, None] + tn * (wv * np.sin(an) * q)[:, None]; f = ss(0, .3, v)[:, None]; return Q, un(D * (1 - f) + (H_ + tn * (wv * 24 * np.sin(an))[:, None] + R(0, .12, 0)) * f)
        k.setdefault('seg', int(np.clip(16 + (p1[1] - y1) * 60, 16, 34))); s.lean = share * .8; s.strand(path, w, **k); s.lean = .5
    def nape(s, y=.0, n=(8, 6)): # down the back of the neck, starting well up under the layers above so no root ever shows
        k, u = s.k, s.u; neck = lambda a, y_, h: R(np.sin(np.radians(a)) * (.0545 + h) * k, y_ * k, .024 * k - np.cos(np.radians(a)) * (.0580 + h) * k)
        for as_, yb, h, w, l in ((np.linspace(118, 242, n[0]), .014, .0035, .0150, .50), (np.linspace(128, 232, n[1]), .034, .0070, .0155, .64)):
            for a in as_: a2 = a + u(-4, 4); y1 = yb + y + u(-.008, .010) + .030 * (abs(a - 180) / 56) ** 2; s.free(np.array([s.at(dirv(a, 26), .001), s.at(dirv(a, 6), .005 + h), s.at(dirv(a, -14), .0075 + h), s.at(dirv(a * .98 + 3.6, -30), .0055 + h), neck(a2, .058, .0055 + h), neck(a2, (.058 + y1) / 2, .003 + h), neck(a2 + u(-5, 5), y1, .003 + h)]), w, layer=l, bulge=.45, root=.35, points=3, seg=18, spread=1.2)
    def temples(s, e=0., pt=None, up=.0, sg=(1, -1), bow=.10, curl=-.04): # closes the space between fringe and sides
        for g in sg:
            for a, el, w, l, h, tip in ((42, -10, .0150, .80, -.0030, .0085), (50, -15, .0155, .80, -.0030, .0090), (58, -20, .0155, .80, -.0030, .0095), (66, -24, .0155, .80, -.0025, .0100), (74, -27, .0150, .80, -.0020, .0105), (46, -8, .0165, .90, .0015, .0115), (56, -14, .0170, .92, .0020, .0125), (67, -18, .0170, .94, .0025, .0140), (77, -20, .0165, .94, .0030, .0150)): s.lay(dirv(g * a, el + e + s.u(-4, 4)), w * s.u(.92, 1.1), pt, bow=g * bow * s.u(.6, 1.3), curl=g * curl, up=h + up, tip=tip, points=3 if l > .85 else 2, layer=l, frm=.60, spread=1.2)
    def mark(s, g): s.grp = g # which loose piece the next locks belong to (0: the head of hair itself)
    def finish(s):
        V, N, U, D, T = s.arrays(); S = np.concatenate(s.S); G = np.concatenate(s.G); assert len(S) == len(V), (len(S), len(V)); q = V - s.C; rr = np.linalg.norm(q, axis=1); dn = q / rr[:, None]; e = np.degrees(np.arcsin(np.clip(dn[:, 1], -1, 1))); low = V[:, 1] < s.C[1] - .115 * s.k
        kt = cKDTree(dn); tp = np.array([np.percentile(rr[i], 88) for i in kt.query_ball_point(dn, .07, workers=4)]); D[:, 0] = np.where(low, D[:, 0], (.55 + .45 * D[:, 0]) * (1 - .55 * ss(.004, .022, tp - rr))); V = V * R(.985, 1, 1); S = S * R(.985, 1, 1); return dict(V=V, N=N, U=np.c_[U[:, 0], e / 90], C=D, T=T, S=S, G=G, Z=np.concatenate(s.Z))
exec(open(HERE + '/barber.py').read())
def job(k):
    c, l = [int(x) for x in k.split('_')]; o = cut(c, l); np.savez(OUT + k, **{q: v.astype('f4' if q not in ('T', 'G') else 'i4') for q, v in o.items()}); return k, len(o['V']), len(o['T'])
if __name__ == '__main__':
    from multiprocessing import Pool; todo = sys.argv[1:] or [f'{c}_{l}' for c in range(12) for l in range(3)] + ['12_0']
    with Pool(4) as p:
        for r in p.imap_unordered(job, todo): print(*r, flush=True)
