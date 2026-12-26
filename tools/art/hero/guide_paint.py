"""What is drawn on Aethel's hair (guide_hair.py), as distances so the edges stay sharp at any size -> assets/hero/paint.png
R torn highlights, G pen lines, B the shaded part under the zigzag; half is the edge. Across: once round the head with the face in the middle. Down: 80 degrees up to 48 down.
Highlights and the zigzag are lifted off the user's four-view picture through the cameras in target.py; lines are traced over it."""
import sys; sys.path.insert(0, '.'); import numpy as np, bpy, trimesh; from PIL import Image, ImageDraw; from scipy.ndimage import distance_transform_edt, map_coordinates, binary_opening, binary_closing, gaussian_filter, label; from scipy.interpolate import CubicSpline, RegularGridInterpolator
import guide_hair as GH, cuts, target as TG; from hair3 import un; from geo import ss
W, H, K = 2048, 584, 4; E1, E0 = 80., -48.; s = GH.Guide(cuts.Cut(41, GH.BIG)); s.yy = lambda y: y; s.sf = s.smooth(); C0 = s.c.C
X = lambda a: (np.asarray(a) + 180) / 360 * W * K; Y = lambda e: (E1 - np.asarray(e)) / (E1 - E0) * H * K
def dirs(i, P): # degrees round and up of the big shape under these pixels
    P = np.array(P, float); a, _, q = s.hits(i, P[:, 0], P[:, 1]); d = un(q - C0); return np.degrees(np.arctan2(d[:, 0], -d[:, 2])), np.degrees(np.arcsin(d[:, 1]))
new = lambda: (lambda i: (i, ImageDraw.Draw(i)))(Image.new('L', (W * K, H * K), 0))
def poly(d, P):
    P = np.array(P, float); P = P[np.isfinite(P).all(1)]; P[:, 0] = np.degrees(np.unwrap(np.radians(P[:, 0])))
    for o in (-360, 0, 360): d.polygon([(float(X(a + o)), float(Y(e))) for a, e in P], fill=255)
def stroke(d, i, P, w1=1.5, peak=.5, w0=.2, w2=.1, both=False): # a pen line through these pixels of panel i, w1 pixels thick in the middle
    P = np.array(P, float); u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; t = np.linspace(0, 1, 70); Q = CubicSpline(u / u[-1], P)(t); tan = np.gradient(Q, axis=0); tan /= np.linalg.norm(tan, axis=1, keepdims=True); sd = np.c_[-tan[:, 1], tan[:, 0]]; w = np.interp(t, [0, peak, 1], [w0, w1, w2])[:, None] / 2; a, e = dirs(i, np.r_[Q + sd * w, (Q - sd * w)[::-1]]); poly(d, np.c_[a, e])
    if both: poly(d, np.c_[-a, e])
def blob(d, i, P, both=False):
    P = np.array(P, float); P = np.r_[P, P[:1]]; u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; t = np.linspace(0, 1, 160); Q = np.stack([np.interp(t, u / u[-1], P[:, k]) for k in (0, 1)], -1); a, e = dirs(i, Q); poly(d, np.c_[a, e])
    if both: poly(d, np.c_[-a, e])
def sdf(im, spread): m = np.asarray(im) > 127; e = distance_transform_edt(m) - distance_transform_edt(~m); v = np.clip(.5 + e / (2 * spread * K), 0, 1); v = v.reshape(H, K, W, K).mean((1, 3)); return (v * 255 + .5).astype('u1')
# ---- where every point of this drawing shows in the picture
az = np.linspace(-180, 180, 361); el = np.linspace(E1, E0, 257); D = np.array([[GH.dirv(a, e) for a in az] for e in el]); fA, G, _ = s.sf; n, m = G.shape[:2]; j = (np.arange(n - 1)[:, None] * m + np.arange(m - 1)[None]).ravel(); tm = trimesh.Trimesh(G.reshape(-1, 3), np.r_[np.c_[j, j + 1, j + m + 1], np.c_[j, j + m + 1, j + m]], process=False); q = D.reshape(-1, 3); r = np.full(len(q), np.nan); P_, ray_, _ = tm.ray.intersects_location(np.tile(C0, (len(q), 1)), q, multiple_hits=False); r[ray_] = np.linalg.norm(P_ - C0, axis=1); r = r.reshape(len(el), len(az)); i_ = distance_transform_edt(np.isnan(r), return_distances=False, return_indices=True); r = r[tuple(i_)]; Pt = (C0 + D * r[..., None]) * np.array([.985, 1, 1])
S2 = K // 2; a2 = (np.arange(W * S2) + .5) / (W * S2) * 360 - 180; e2 = E1 - (np.arange(H * S2) + .5) / (H * S2) * (E1 - E0) # half the working size is plenty for these
def lift(i, img, flip=False): # a picture of panel i, unrolled on to the head
    q = Pt * (np.array([-1, 1, 1]) if flip else 1.); px = TG.put(i, q.reshape(-1, 3)).reshape(len(el), len(az), 2); gx = (a2 + 180) / 360 * 360; gy = (E1 - e2) / (E1 - E0) * 256; gy, gx = np.meshgrid(gy, gx, indexing='ij'); x = map_coordinates(px[..., 0], [gy, gx], order=1); y = map_coordinates(px[..., 1], [gy, gx], order=1); return map_coordinates(img, [y * 4, x * 4], order=1, cval=0)
def panel(i): return np.asarray(TG.panel(i).resize((2048, 2048), 3)).astype(float)
def light(i): c = panel(i); v = (c * [.3, .59, .11]).sum(-1); sat = c[..., 2] - c[..., 0]; return v, sat
back = lambda a: np.abs(a) > 128
A2 = np.broadcast_to(a2, (H * S2, W * S2)); E2 = np.broadcast_to(e2[:, None], A2.shape); hi = np.zeros(A2.shape); zz = np.zeros(A2.shape); lo = {}
for i in range(4): # highlights: the only pale slate in the hair, all of them between these heights
    v, sat = light(i); m_ = gaussian_filter(((v > 101) & (v < 190) & (sat > 24)).astype(float), 2.2); yy, xx = np.mgrid[0:2048, 0:2048] / 4.; box = [(136, 402, 138, 202), (108, 384, 138, 202), (57, 312, 118, 188), (128, 376, 118, 166)][i]; m_ = m_ * ((xx > box[0]) & (xx < box[1]) & (yy > box[2]) & (yy < box[3])); lo[i] = m_
def use(i, a, b, flip=False): k = (A2 > a) & (A2 <= b); hi[k] = lift(i, lo[i], flip)[k]
use(0, -28, 53); use(1, -58, -28); use(2, -128, -58); use(3, 128, 180); use(3, -180, -128); use(2, 53, 128, True)
b0 = hi > .43; lb, n_ = label(b0); sz = np.bincount(lb.ravel()); b0 = (sz[lb] > 110) & b0; hi_ = Image.fromarray((b0 * 255).astype('u1')).resize((W * K, H * K), 0)
for i, a, b, flip in ((3, 128, 180, False), (3, -180, -128, False), (2, -128, -88, False), (2, 88, 128, True)): # shade: the darker of the two flat tones, thin lines left out
    v, sat = light(i); k = (A2 > a) & (A2 <= b); f = binary_closing(v < 63, iterations=1); f = binary_opening(f, iterations=4); zz[k] = lift(i, gaussian_filter(f.astype(float), 3), flip)[k]
zz[E2 > 6] = 0; low = E2 < np.where(np.abs(A2) > 128, -36, -34); zz[(np.abs(A2) > 100) & low] = 1; zz[np.abs(A2) < 92] = 0; zz[(np.abs(A2) > 80) & (np.abs(A2) < 101) & (E2 < -6.5)] = 1
zb = zz > .5; lb, n_ = label(zb); sz = np.bincount(lb.ravel()); zb = zb & (sz[lb] > 14000); lb, n_ = label(~zb); sz = np.bincount(lb.ravel()); zb = zb | (~zb & (sz[lb] < 14000)); shd = Image.fromarray((zb * 255).astype('u1')).resize((W * K, H * K), 0); d3 = ImageDraw.Draw(shd)
# ---- lines
ln, d2 = new()
for i, P, w1, pk, both in ((0, ((184, 124), (167, 143), (155, 168), (148, 196), (150, 222), (158, 243)), 1.6, .6, 0), (0, ((333, 116), (349, 131), (361, 151), (368, 172)), 1.6, .55, 0),
        (2, ((117, 119), (109, 136), (104, 162), (105, 184), (107, 200)), 1.7, .6, 0), (2, ((144, 105), (163, 113), (180, 132), (192, 152), (199, 172)), 1.7, .45, 1), (2, ((196, 84), (197, 100), (201, 119)), 1.2, .4, 1), (2, ((226, 97), (240, 104), (251, 118)), 1.4, .5, 1), (2, ((137, 186), (149, 205), (160, 221)), 1.2, .6, 1),
        (2, ((255, 288), (253, 306), (258, 322)), 1.0, .5, 1),
        (3, ((214, 104), (200, 118), (190, 140), (189, 165), (197, 190), (212, 210), (226, 223)), 2.0, .55, 0), (3, ((203, 157), (209, 182), (217, 206), (226, 223)), 1.5, .6, 0), (3, ((256, 101), (274, 111), (286, 130), (288, 154), (281, 177), (271, 193)), 2.1, .5, 0), (3, ((253, 114), (265, 134), (273, 157), (273, 179), (271, 193)), 1.5, .6, 0),
        (3, ((166, 268), (178, 290), (184, 312)), 1.0, .5, 1), (3, ((188, 272), (196, 296), (198, 312)), .9, .5, 1)): stroke(d2, i, P, w1, pk, both=bool(both))
for i, P in ((0, ((277, 113), (258, 117), (241, 125), (227, 143), (238, 131), (252, 122), (266, 117))), (0, ((283, 118), (289, 111), (294, 109), (299, 114), (302, 121), (296, 116), (291, 114.5))), (0, ((305, 118), (318, 117), (331, 121), (339, 130), (343, 139), (334, 130), (320, 122))), (2, ((99, 121), (104, 119), (101, 130), (97, 144), (96, 134))), (3, ((178, 108), (192, 101), (206, 98), (216, 98.5), (204, 101))), (3, ((235, 99), (247, 97), (255, 100), (262, 107), (250, 101)))): blob(d3, i, P)
o = np.dstack([sdf(hi_, 5), sdf(ln, 5), sdf(shd, 6)]); Image.fromarray(o).save('/home/user/ultrasimworld/assets/hero/paint.png'); Image.fromarray(o).save('/home/user/art/out/paint.png')
