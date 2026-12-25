"""Anime-proportioned heads. The skull, jaw and ears start from the anatomical mesh; the face is then resculpted to drawn proportions.
Local space: origin between the eyes, Y up, face towards -Z, metres."""
import sys; from wardrobe import *
from scipy.ndimage import gaussian_filter
EYE = 1.668 # height of the eye line in the rest pose
def source(sex):
    V = game(shape(sex, 'average', 'average')); o = (game(joint(shape(sex), 'l-eye')) + game(joint(shape(sex), 'r-eye'))) / 2; V = V - [0, o[1], 0]; hf = [f for f, g in zip(F, G) if g == 'body' and W[f, BN.index('head')].mean() > .25 or g in ('helper-l-eye', 'helper-r-eye')]; return V, hf
def interp(y, pts): p = np.array(pts); return np.interp(y, p[:, 0], p[:, 1])
def spline(y, pts):
    from scipy.interpolate import PchipInterpolator
    p = np.array(sorted(pts)); return PchipInterpolator(p[:, 0], p[:, 1], extrapolate=False)(np.clip(y, p[0, 0], p[-1, 0]))
# half width of the head seen from the front, by height
WID = {'male': [(-.108, .010), (-.1015, .0235), (-.091, .0335), (-.076, .0448), (-.058, .0555), (-.038, .0635), (-.015, .0688), (.01, .0712), (.035, .0745), (.06, .0745), (.085, .0685), (.105, .0545), (.118, .0365), (.1245, .0210), (.1272, .0095), (.128, .0)],
       'female': [(-.103, .008), (-.097, .0180), (-.087, .0288), (-.073, .0412), (-.057, .0530), (-.038, .0622), (-.015, .0680), (.01, .0705), (.035, .0735), (.06, .0735), (.085, .0675), (.105, .0540), (.118, .0360), (.1245, .0210), (.1272, .0095), (.128, .0)]}
# profile of the face along the centre line, nose left out: z by height
PRO = {'male': [(-.108, -.060), (-.1015, -.0755), (-.092, -.0812), (-.079, -.0800), (-.066, -.0798), (-.0555, -.0845), (-.050, -.0838), (-.043, -.0855), (-.034, -.0842), (-.015, -.0850), (.004, -.0850), (.022, -.0905), (.045, -.0915), (.07, -.084), (.095, -.064), (.113, -.040), (.1235, -.018), (.1272, -.004), (.128, .004)],
       'female': [(-.103, -.058), (-.097, -.0725), (-.089, -.0780), (-.077, -.0773), (-.066, -.0780), (-.0555, -.0838), (-.050, -.0828), (-.043, -.0850), (-.034, -.0832), (-.015, -.0835), (.004, -.0840), (.022, -.0880), (.045, -.0905), (.07, -.084), (.095, -.064), (.113, -.040), (.1235, -.018), (.1272, -.004), (.128, .004)]}
BAK = [(-.108, -.048), (-.102, -.028), (-.095, -.007), (-.086, .012), (-.075, .030), (-.063, .049), (-.049, .067), (-.034, .082), (-.01, .0925), (.02, .0975), (.05, .0955), (.075, .086), (.098, .068), (.114, .046), (.1235, .024), (.1272, .010), (.128, .004)]
def build(sex, n_az=52, n_el=46):
    V, hf = source(sex); a = np.linspace(-1, 1, n_az, endpoint=False); az = np.pi * (.60 * a + .40 * a ** 3); lo = WID[sex][0][0]
    t = np.linspace(-1, 1, n_el); t = .80 * t + .20 * t ** 3 * 1.0; t = t / t[-1]; yr = np.where(t < 0, lo * np.sin(np.minimum(-t, 1) * np.pi / 2) ** 1.0, .128 * np.sin(np.maximum(t, 0) * np.pi / 2)); yr[0] = lo; yr[-1] = .128
    y = np.repeat(yr[:, None], n_az, 1); wt = spline(y, WID[sex]); prof = spline(y, PRO[sex]); bak = spline(y, BAK); P = np.zeros((n_el, n_az, 3))
    out = np.zeros_like(P)
    for j in range(n_el):
        for i in range(n_az):
            yy = y[j, i]; w = max(wt[j, i], 1e-4); ca, sa = np.cos(az[i]), np.sin(az[i])
            zb = bak[j, i]; mid = np.clip((yy + .085) / .05, 0, 1); zc = min(.010, (prof[j, i] + zb) / 2 * (1 - mid) + .010 * mid); zf = zc - prof[j, i]; d = zf if ca > 0 else max(zb - zc, .001); e = 2.35 if ca > 0 else 2.1; k = (np.abs(sa / w) ** e + np.abs(ca / d) ** e) ** (-1 / e); out[j, i] = [sa * k, yy, zc - ca * k]
    x, y, z = out[..., 0], out[..., 1], out[..., 2]; g = lambda v, c, s: np.exp(-((v - c) / s) ** 2); f = z < 0; m = sex == 'male'
    # nose: a clean wedge with a small tip
    t = np.clip((.012 - y) / .0395, 0, 1); nh = np.where((y < .012) & (y > -.0275), (.0030 + (.0175 if m else .0140) * t ** 1.25), 0); nh = np.where(y <= -.0275, (.0205 if m else .0170) * np.clip(1 - (-.0275 - y) / .0090, 0, 1) ** 1.1, nh); nw = .0050 + .0052 * t ** 2; z -= f * nh * np.exp(-(np.abs(x) / nw) ** 1.8)
    z += f * .0042 * (g(np.abs(x), .031, .015) * g(y, .001, .013)) # eye sockets
    z -= f * .0022 * g(np.abs(x), .030, .022) * g(y, .024, .008) * (1.3 if m else .7) # brow
    z -= f * .0028 * g(np.abs(x), .040, .016) * g(y, -.030, .017) # cheeks
    z -= f * .0022 * g(x, 0, .013) * (g(y, -.0465, .0035) + 1.2 * g(y, -.0565, .0042)); z += f * .0012 * g(x, 0, .017) * g(y, -.0510, .0016) # lips
    z -= f * .0025 * g(x, 0, .012) * g(y, -.091, .009) # chin
    V_ = np.stack([x, y, z], -1).reshape(-1, 3); Fq = np.array(grid_faces(n_az, n_el, True)); N = normals(V_, Fq); 
    if (N * V_).sum() < 0: Fq = Fq[:, ::-1]; N = -N
    # drawn faces are shaded like a simple form: lean the normals towards an egg, but keep the nose
    egg = (V_ - [0, -.005, .012]) / np.array([.075, .125, .10]) ** 2; egg /= np.linalg.norm(egg, axis=1, keepdims=True); nose = np.exp(-(V_[:, 0] / .012) ** 2) * ((V_[:, 1] < .0) & (V_[:, 1] > -.042)) * (V_[:, 2] < 0); k = np.where(V_[:, 2] < .02, .72, .4)[:, None] * (1 - .75 * nose[:, None]); N = N * (1 - k) + egg * k; N /= np.linalg.norm(N, axis=1, keepdims=True)
    jawd = np.zeros_like(V_); jk = np.exp(-((V_[:, 1] + .070) / .036) ** 2) * np.clip((.03 - V_[:, 2]) / .05, 0, 1); jawd[:, 0] = V_[:, 0] * .26 * jk; jawd[:, 1] = -.004 * np.clip((-.082 - V_[:, 1]) / .02, 0, 1)
    # ears, straight from the anatomical mesh
    ef = [f_ for f_, g_ in zip(F, G) if g_ == 'body' and W[f_, BN.index('head')].mean() > .5]; S = V; ear_v = GRE(S, ef); s0 = .062 / np.abs(S[ear_v][:, 0]).min() if False else 1.0
    ids = sorted({i for f_ in ear_v for i in f_}); r_ = {v: i for i, v in enumerate(ids)}; Ev = S[ids].copy(); 
    for s in (1, -1):
        q = Ev[:, 0] * s > 0; c = Ev[q].mean(0); inner = np.percentile(np.abs(Ev[q][:, 0]), 12); L = Ev[q] - c; Ev[q] = np.c_[(np.abs(Ev[q][:, 0]) - inner) * .95 * s + s * .0665, L[:, 1] * .95 - .017, L[:, 2] * .95 + .020]
    Et = tris([[r_[i] for i in f_] for f_ in ear_v]); return V_, N, Fq, jawd, Ev, normals(Ev, Et), Et
def GRE(V, ef): # the outer ears, found through the source model's ear-size control, with the hollow filled in
    from scipy.spatial import Delaunay
    m = np.zeros(len(B)); o = []
    for s in 'lr': i, d = tgt(f'ears/{s}-ear-scale-incr'); m[i] = np.linalg.norm(d, axis=1)
    for s in (1, -1):
        r = np.array([i for i in sorted({i for f in ef for i in f}) if m[i] > .058 and V[i, 0] * s > 0]); h = Delaunay(V[r][:, 1:]); c = V[r][:, 1:].mean(0)
        cand = [f for f in ef if V[f][:, 0].mean() * s > .04 and all(h.find_simplex(c + (V[f][:, 1:] - c) * 1.0) >= 0)]; X = np.abs(V[:, 0]); lo_ = min(X[f].mean() for f in cand); top = [f for f in cand if X[f].mean() > lo_ + .010]; cc = np.mean([V[f][:, 1:].mean(0) for f in top], 0)
        o += [f for f in cand if X[f].min() > lo_ + .0055 or np.linalg.norm((V[f][:, 1:].mean(0) - cc) / [.017, .011]) < 1]
    return o
if __name__ == '__main__':
    for sex in ('male', 'female'):
        reset(); V, N, T, J, Ev, En, Et = build(sex); np.savez(f'{OUT}/head_{sex}.npz', V=V, N=N, T=T, J=J, Ev=Ev, En=En, Et=Et); print('OK head', sex, len(V), 'ears', len(Ev), V.min(0).round(3), V.max(0).round(3))
