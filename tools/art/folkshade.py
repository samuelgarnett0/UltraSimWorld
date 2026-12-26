"""Draws the shadows on the townsfolk's faces, the way hero/faceshade.py does Aethel's.
folk_shade.png   R how far round to the right the light can go (0 to 1 is 0 to 90 degrees) before this point is in shade, G the same to the left. Men's face on the left half, women's on the right.
folk_fringe.png  8 by 8 little pictures of the shade a head of hair or a hat throws on the brow, as a distance from its edge: hair 0-23 on men, 24-47 on women, then hats 1-7 on men from 48 and on women from 56.
python folkshade.py [fringe]   (fringe: only the second picture)"""
import sys, os, json, struct, zlib, numpy as np, trimesh; from PIL import Image; from scipy.ndimage import gaussian_filter, distance_transform_edt
HERE = os.path.dirname(os.path.abspath(__file__)); GAME = HERE + '/../../assets/people/'; OUT = '/home/user/art/out'
R = lambda *v: np.array(v, float); un = lambda q: q / np.maximum(np.linalg.norm(q, axis=-1, keepdims=True), 1e-9); ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((np.asarray(x, float) - a) / (b - a), 0, 1))
def raster(U, T, A, S):
    out = np.zeros((S, S, A.shape[1])); m = np.zeros((S, S), bool)
    for t in T:
        p = U[t] * S - .5; lo = np.clip(np.floor(p.min(0)).astype(int), 0, S - 1); hi = np.clip(np.ceil(p.max(0)).astype(int), 0, S - 1); x, y = np.meshgrid(np.arange(lo[0], hi[0] + 1), np.arange(lo[1], hi[1] + 1)); d = (p[1, 1] - p[2, 1]) * (p[0, 0] - p[2, 0]) + (p[2, 0] - p[1, 0]) * (p[0, 1] - p[2, 1])
        if abs(d) < 1e-12: continue
        a = ((p[1, 1] - p[2, 1]) * (x - p[2, 0]) + (p[2, 0] - p[1, 0]) * (y - p[2, 1])) / d; b = ((p[2, 1] - p[0, 1]) * (x - p[2, 0]) + (p[0, 0] - p[2, 0]) * (y - p[2, 1])) / d; c = 1 - a - b; k = (a > -.02) & (b > -.02) & (c > -.02)
        if k.any(): out[y[k], x[k]] = a[k][:, None] * A[t[0]] + b[k][:, None] * A[t[1]] + c[k][:, None] * A[t[2]]; m[y[k], x[k]] = True
    return out, m
def face(sex, S):
    z = np.load(f'{OUT}/folk_{sex}.npz'); T = z['T']; T = T[(z['P'][T] == 0).all(1)]; u = np.unique(T); r = np.zeros(len(z['V']), int); r[u] = np.arange(len(u)); T = r[T]; V, N, U = z['V'][u].astype(float), z['N'][u].astype(float), z['UV'][u].astype(float); U[:, 0] = U[:, 0] * 2 - (0 if sex == 'male' else 1)
    fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); true = np.zeros_like(V); [np.add.at(true, T[:, k], fn) for k in range(3)]; true = un(true); true = np.where(((true * N).sum(1) < 0)[:, None], -true, true)
    y = (V[:, 1] + .0907) * 1.1526; x = np.abs(V[:, 0]) * 1.1526; cen = R(0, .0065, .020); ns = un((V - cen) * R(1 / .080 ** 2, .55 / .12 ** 2, 1 / .105 ** 2)); nose = np.exp(-(x / .017) ** 2) * ss(.028, .045, y) * ss(.105, .088, y); mix = np.clip(.20 + (.62 if sex == 'male' else .52) * nose, 0, 1)[:, None]; A, m = raster(U, T, np.c_[V, un(ns * (1 - mix) + true * mix)], S); return V, T, A[..., :3], un(A[..., 3:6]), m
def turn(sex, S=512):
    V, T, P, NN, m = face(sex, S); mesh = trimesh.Trimesh(V, T, process=False); ii = np.where(m); O = P[ii] + NN[ii] * .0012; idx = distance_transform_edt(~m, return_indices=True)[1]; out = np.zeros((S, S, 2)); y = (P[ii][:, 1] + .0907) * 1.1526; near = (np.abs(P[ii][:, 0]) < .045) & (y > .02) & (y < .095)
    for ch, sg in ((0, 1), (1, -1)):
        lit = np.ones(len(O), bool); th = np.full(len(O), 1.05); prev = np.ones(len(O)) * 9
        for a in np.arange(0, 96, 6):
            e = np.radians(24); q = np.radians(a) * sg; L = R(np.sin(q) * np.cos(e), np.sin(e), -np.cos(q) * np.cos(e)); d = NN[ii] @ L; hit = np.zeros(len(O), bool)
            if a >= 18: hit[np.where(near)[0]] = mesh.ray.intersects_any(O[near] + L * .0010, np.tile(L, (near.sum(), 1)))
            lv = np.where(hit, -.2, d - .13); new = lit & (lv < 0); f = np.where(prev < 8, np.clip(prev / np.maximum(prev - lv, 1e-6), 0, 1), 0); th[new] = np.clip((a - 6 + 6 * f[new]) / 90, 0, 1.05); lit &= ~new; prev = lv
        t = np.zeros((S, S)); t[ii] = th; t = t[tuple(idx)]; sm = gaussian_filter(t, 4.7); n_ = np.exp(-(P[..., 0] / .020) ** 2); ch_ = ss(-.060, -.066, P[..., 1]) * np.exp(-(P[..., 0] / .040) ** 4); base_ = sm * (1 - n_ * .6) + gaussian_filter(t, 1.5) * n_ * .6; out[..., ch] = base_ * (1 - ch_) + gaussian_filter(np.where(P[..., 1] < -.058, np.maximum(t, gaussian_filter(t, 26)), t), 16) * ch_
    return out
def binpart(fn, names): # vertices in head space from a packed file, undoing nothing: only used for hats, which are packed in body space
    f = open(fn, 'rb'); n = struct.unpack('<I', f.read(4))[0]; J = json.loads(f.read(n))['parts']; return J, 4 + n, f
def throw(P, NN, m, V, T, S, up=(36, 42, 48)):
    ii = np.where(m); O = P[ii] + NN[ii] * .0012; mesh = trimesh.Trimesh(V, T, process=False); acc = np.zeros(len(O)); Ls = [(a, e) for a in (-9, -3, 3, 9) for e in up]
    for a, e in Ls: a, e = np.radians(a), np.radians(e); L = R(np.sin(a) * np.cos(e), np.sin(e), -np.cos(a) * np.cos(e)); acc += mesh.ray.intersects_any(O + L * .0005, np.tile(L, (len(O), 1)))
    f = np.zeros((S, S)); f[ii] = acc / len(Ls) * ss(-.060, -.035, P[ii][:, 1]); f = f[tuple(distance_transform_edt(~m, return_indices=True)[1])]; b = gaussian_filter(f, S / 240.) > .5
    if not b.any(): return np.ones((S, S))
    sd = distance_transform_edt(~b) - distance_transform_edt(b); return np.clip(.5 + gaussian_filter(sd, S / 480.) / (S * .075), 0, 1)
def _job(a):
    sex, kind, i = a; S = 384; V, T, P, NN, m = face(sex, S)
    if kind == 'hair':
        import pickle; had = pickle.load(open(f'{OUT}/manes.pkl', 'rb')); k = (i, '', 0); had = had.get(k); q = None if had is None or i in (0, 1, 13, 22) else throw(P, NN, m, np.asarray(had[0]), np.asarray(had[4]), S)
    else:
        z = np.load(f'{OUT}/w_hat{i}_{sex}.npz'); from acc import EYE_; q = throw(P, NN, m, z['V'] - EYE_, z['T'], S, (44, 50, 56)) if i != 5 else None
    if q is None: q = np.ones((S, S))
    return a, np.asarray(Image.fromarray((q * 255).astype('u1')).resize((128, 128), Image.LANCZOS))
if __name__ == '__main__':
    from multiprocessing import Pool
    if 'fringe' not in sys.argv: o = np.concatenate([turn(s) for s in ('male', 'female')], 1); Image.fromarray((np.clip(np.dstack([o, np.zeros(o.shape[:2])]), 0, 1) * 255 + .5).astype('u1')).save(GAME + 'folk_shade.png'); print('OK turn')
    at = np.full((1024, 1024), 255, 'u1'); jobs = [(s, 'hair', i) for s in ('male', 'female') for i in range(2, 24)] + [(s, 'hat', i) for s in ('male', 'female') for i in range(1, 8)]
    with Pool(3) as p:
        for (sex, kind, i), q in p.imap_unordered(_job, jobs): c = (i + (24 if sex == 'female' else 0)) if kind == 'hair' else 48 + i + (8 if sex == 'female' else 0); at[c // 8 * 128:c // 8 * 128 + 128, c % 8 * 128:c % 8 * 128 + 128] = q
    Image.fromarray(at).save(GAME + 'folk_fringe.png'); print('OK fringe')
