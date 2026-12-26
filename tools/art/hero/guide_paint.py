"""What is drawn on Aethel's hair (guide_hair.py), as distances so the edges stay sharp at any size -> assets/hero/paint.png
R torn highlights, G pen lines, B the shaded part under the zigzag; half is the edge. Across: once round the head with the face in the middle. Down: 80 degrees up to 32 down."""
import sys; sys.path.insert(0, '.'); import numpy as np, bpy; from PIL import Image, ImageDraw; from scipy.ndimage import distance_transform_edt; from scipy.interpolate import CubicSpline
import guide_hair as GH, cuts; from hair3 import un
W, H, K = 2048, 512, 4; E1, E0 = 80., -32.; s = GH.Guide(cuts.Cut(41, dict(ax=.1255, ay=.1243, zf=.147, zb=.110, mn=.010, nape=.0155, f0=.10, f1=-.66))); rg = np.random.default_rng(4)
deg = lambda D: (np.degrees(np.arctan2(D[0], -D[2])), np.degrees(np.arcsin(np.clip(D[1], -1, 1)))); X = lambda a: (np.asarray(a) + 180) / 360 * W * K; Y = lambda e: (E1 - np.asarray(e)) / (E1 - E0) * H * K
new = lambda: (lambda i: (i, ImageDraw.Draw(i)))(Image.new('L', (W * K, H * K), 0))
def poly(d, P):
    P = np.array(P, float); P[:, 0] = np.degrees(np.unwrap(np.radians(P[:, 0])))
    for o in (-360, 0, 360): d.polygon([(float(X(a + o)), float(Y(e))) for a, e in P], fill=255)
def stroke(d, D, w0=.0, w1=1.2, w2=.0, peak=.45): # a pen line through these directions, thick in the middle
    D = np.array(D); t = np.linspace(0, 1, 90); Q = un(CubicSpline(np.linspace(0, 1, len(D)), D)(t)); tan = un(np.gradient(Q, axis=0)); sd = np.cross(Q, tan); w = np.radians(np.interp(t, [0, peak, 1], [w0, w1, w2]))[:, None] * .5; poly(d, [deg(un(q)) for q in Q + sd * w] + [deg(un(q)) for q in (Q - sd * w)[::-1]])
def sdf(im, spread): m = np.asarray(im) > 127; e = distance_transform_edt(m) - distance_transform_edt(~m); v = np.clip(.5 + e / (2 * spread * K), 0, 1); v = v.reshape(H, K, W, K).mean((1, 3)); return (v * 255 + .5).astype('u1')
# ---- highlights: torn strips, points up and longer points down, leaning a little
hi, d = new()
def torn(a, e, wide, n, big, lean=.20): # a, e its middle: a thin band with splinters up, and longer ones down in different places
    c = np.cos(np.radians(e)); side = lambda m, lo, hi, sg: (lambda x, w: [q for i in range(m) for q in ((x[i] + w[i] * rg.uniform(.05, .25), sg * rg.uniform(.5, 1.5) * big), (x[i] + w[i] * rg.uniform(.4, .75), sg * rg.uniform(lo, hi) * big * (1 - .4 * abs((i + .5) / m * 2 - 1))))])(*(lambda w: (np.cumsum(np.r_[0, w])[:-1] / w.sum() * wide - wide / 2, w / w.sum() * wide))(rg.uniform(.5, 1.6, m)))
    P = [(-wide / 2, 0.)] + side(n, 3.0, 8.5, 1) + [(wide / 2, rg.uniform(-1, 1))] + side(n + 1, 4.0, 10.5, -1)[::-1]; poly(d, [(a + (x + y * lean) / c, e + y) for x, y in P])
F = lambda px, py: deg(s.f(px, py)); B = lambda px, py: deg(s.b(px, py)); S_ = lambda px, py: deg(s.d(px, py))
for v, px, py, wide, n, big in ((F, 186, 283, 17, 4, 1.15), (F, 298, 312, 9, 3, .75), (F, 420, 318, 13, 4, .85), (F, 484, 322, 5, 2, .55), (F, 543, 322, 2, 1, .5), (F, 618, 318, 7, 2, .7), (F, 688, 305, 11, 3, 1.), (F, 745, 292, 9, 2, .95),
        (S_, 300, 1330, 8, 2, .75), (S_, 432, 1322, 20, 4, 1.05), (S_, 557, 1318, 11, 3, .85), (S_, 650, 1315, 4, 1, .8), (S_, 700, 1300, 5, 2, .4), (B, 1092, 1290, 14, 3, 1.1), (B, 1156, 1322, 9, 3, .85), (B, 1237, 1330, 4, 2, .8), (B, 1332, 1338, 6, 3, .7), (B, 1384, 1342, 2, 1, .4), (B, 1463, 1335, 2, 1, .55), (B, 1536, 1338, 3, 1, .8), (B, 1580, 1326, 8, 3, .75), (B, 1662, 1292, 14, 3, 1.1)):
    a, e = v(px, py); torn(a, e, wide, n, big)
for a, e, wide, n, big in ((68, 31, 13, 3, .95), (84, 29, 18, 4, 1.05), (103, 29, 9, 3, .8), (114, 30, 4, 1, .8)): torn(a, e, wide, n, big)
# ---- lines
ln, d2 = new()
for v, P, w1, pk in ((s.f, ((468, 166), (385, 212), (292, 290), (242, 362), (222, 440), (224, 520)), 1.15, .7), (s.f, ((640, 180), (700, 250), (738, 330), (758, 420), (760, 500)), 1.15, .7), (s.f, ((546, 250), (560, 305), (567, 372)), 1.0, .8), (s.f, ((355, 378), (374, 325), (418, 268)), 1.0, .25), (s.f, ((505, 172), (525, 163), (538, 150)), 1.2, .6),
        (s.b, ((1286, 1190), (1237, 1250), (1218, 1330), (1232, 1410), (1272, 1478), (1330, 1532)), 1.3, .5), (s.b, ((1256, 1345), (1277, 1420), (1300, 1482), (1330, 1532)), 1.1, .7), (s.b, ((1396, 1180), (1452, 1216), (1486, 1282), (1480, 1362), (1450, 1440)), 1.3, .5), (s.b, ((1394, 1230), (1430, 1290), (1450, 1360), (1450, 1440)), 1.1, .7),
        (s.d, ((375, 1170), (440, 1215), (482, 1290), (505, 1380), (520, 1460)), 1.15, .6), (s.d, ((305, 1235), (345, 1300), (365, 1380), (378, 1450)), 1.0, .6), (s.d, ((590, 1160), (640, 1195), (662, 1240)), .9, .5), (s.d, ((540, 1400), (570, 1470), (620, 1525)), 1.0, .6)): stroke(d2, [v(*p) for p in P], w1=w1, peak=pk)
D = lambda P: [np.array(p) for p in P]
import hair3; dv = GH.dirv
for P in (((70, 58), (78, 44), (80, 30), (79, 16)), ((52, 46), (57, 34), (58, 20), (57, 8))): stroke(d2, [dv(*p) for p in P], w1=1.1, peak=.6) # his right side, like the left
# ---- shade: everything under a zigzag at the back, and the hollows either side of the tuft
shd, d3 = new()
def fan(T, floor=-33): # T: (degrees round, degrees up) by turns the top of a gap and the point of a lock; the sides of every point curve in
    P = []
    for i in range(len(T) - 1):
        (a0, e0), (a1, e1) = T[i], T[i + 1]; dn = e1 < e0; t = np.linspace(0, 1, 9)[:-1]; k = t ** 1.0; f = np.where(dn, np.sin(t * np.pi / 2) ** .85, 1 - np.cos(t * np.pi / 2) ** 1.0); P += [(a0 + (a1 - a0) * (t ** 1.5 if dn else 1 - (1 - t) ** 1.5), e0 + (e1 - e0) * t) for t in t]
    return P + [T[-1], (T[-1][0], floor), (T[0][0], floor)]
T = [(93, -8), (97, -20), (101, -5), (109, -21), (113, 1), (122, -19), (126, 3), (134, -16), (138, 1), (146, -19), (149, -8), (158, -25), (161, -12), (169, -26), (172, -17), (181, -30), (187, -14), (194, -24), (199, -6), (207, -24), (210, -12), (217, -21), (222, 2), (230, -17), (235, 0), (243, -20), (248, 3), (256, -21), (261, -4), (267, -9)]; poly(d3, fan(T, -33))
for v, P in ((s.f, ((368, 222), (408, 184), (462, 161), (494, 161), (458, 174), (412, 198))), (s.f, ((560, 179), (600, 176), (642, 198), (664, 236), (626, 204), (596, 190))), (s.b, ((1180, 1216), (1222, 1186), (1268, 1176), (1288, 1184), (1250, 1190))), (s.b, ((1330, 1184), (1378, 1172), (1424, 1206), (1398, 1194), (1366, 1184)))): poly(d3, [deg(v(*p)) for p in P])
o = np.dstack([sdf(hi, 5), sdf(ln, 5), sdf(shd, 6)]); Image.fromarray(o).save('/home/user/ultrasimworld/assets/hero/paint.png'); Image.fromarray(o).save('/home/user/art/out/paint.png')
