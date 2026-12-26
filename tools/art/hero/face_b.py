"""Aethel's second face, drawn from the user's four-view polish target: assets/hero/face_b.png, eyes_b.png, faceshade_b.png, neck_b in hero.bin.
The first face (face.png, eyes.png, faceshade.png) is left exactly as it is. Every line is traced in the picture's own pixels (target.py) and carried on to the head from there."""
import numpy as np; from PIL import Image, ImageDraw; from scipy.interpolate import CubicSpline; from scipy.ndimage import gaussian_filter, distance_transform_edt, map_coordinates
import hairpatch as H, target as TG, faceshade as FS; from geo import ss
R = lambda *v: np.array(v, float); un = FS.un; G = H.GAME; LIT = R(246, 218, 194); BR = (92, 52, 38); DBG = 0
lin = lambda c: np.where(np.asarray(c) / 255. <= .04045, np.asarray(c) / 255. / 12.92, ((np.asarray(c) / 255. + .055) / 1.055) ** 2.4); srgb = lambda c: 255 * np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - .055)
def curve(p, n=240, shut=False):
    p = np.array(p, float); p = np.r_[p, p[:1]] if shut else p; u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; return CubicSpline(u, p, bc_type='periodic' if shut else 'natural')(np.linspace(0, u[-1], n))
class Sheet: # a piece of one panel, drawn large
    def __init__(s, i, box, z): s.i, s.box, s.z = i, box, z; w, h = int((box[2] - box[0]) * z), int((box[3] - box[1]) * z); s.c = np.zeros((h, w, 3)); s.a = np.zeros((h, w))
    def q(s, p): return [((x - s.box[0]) * s.z, (y - s.box[1]) * s.z) for x, y in p]
    def lay(s, m, col, al=1.): m = m * al; s.c = s.c * (1 - m[..., None]) + R(*col) * m[..., None]; s.a = s.a + m * (1 - s.a) if False else np.maximum(s.a, m)
    def over(s, m, col): # straight alpha
        a = m + s.a * (1 - m); s.c = np.where(a[..., None] > 1e-6, (R(*col) * m[..., None] + s.c * (s.a * (1 - m))[..., None]) / np.maximum(a, 1e-6)[..., None], s.c); s.a = a
    def mask(s, p, smooth=True): im = Image.new('L', s.a.shape[::-1]); ImageDraw.Draw(im).polygon(s.q(curve(p, 400, True) if smooth else p), fill=255); return np.asarray(im) / 255.
    def fill(s, p, col, soft=.15, al=1., smooth=True): s.over(gaussian_filter(s.mask(p, smooth), soft * s.z) * al, col)
    def pen(s, p, col, w, al=None): # w, al: values spread along the stroke
        c = curve(p, 500); t = np.linspace(0, 1, 500); w = np.interp(t, np.linspace(0, 1, len(w)), w); al = np.ones(500) if al is None else np.interp(t, np.linspace(0, 1, len(al)), al); im = Image.new('L', s.a.shape[::-1]); d = ImageDraw.Draw(im)
        for k in np.argsort(al): x, y = s.q(c[k:k + 1])[0]; r = w[k] * s.z / 2; d.ellipse([x - r, y - r, x + r, y + r], fill=int(255 * al[k]))
        s.over(gaussian_filter(np.asarray(im) / 255., .13 * s.z), col)
    def take(s, P): # colour and cover at points of the head
        q = TG.put(s.i, P); x = (q[:, 0] - s.box[0]) * s.z - .5; y = (q[:, 1] - s.box[1]) * s.z - .5; f = lambda A: map_coordinates(A, [y, x], order=1, mode='constant', cval=0.); pre = np.dstack([s.c * s.a[..., None], s.a]); v = np.stack([f(pre[..., j]) for j in range(4)], -1); return v[:, :3] / np.maximum(v[:, 3:], 1e-5), v[:, 3]
def sd(s, m): return (distance_transform_edt(m < .5) - distance_transform_edt(m >= .5)) / s.z # pixels of the picture outside the shape
left = lambda P: np.c_[-np.abs(P[:, 0]), P[:, 1:]]
def drawings():
    e = Sheet(0, (283, 236, 356, 292), 14) # round his left eye; the right one is its mirror
    e.fill([(293, 257.5), (300, 252.4), (310, 249), (321, 247), (332, 246.5), (342, 249), (341, 252.6), (331, 251.8), (320, 252), (311, 252.6), (303, 254.6), (296, 258)], (228, 182, 158), .5, .55); e.pen([(292.5, 261.8), (296, 257.6), (303, 254.2), (311, 252.5), (320, 251.9), (331, 251.9), (340, 253)], (150, 92, 70), (.35, .75, .9, .9, .8, .5), (.5, .9, .95, .9, .8, .3))
    e.pen([(341, 266), (339.5, 271), (336.6, 275.8), (331.5, 281), (325, 284.4), (318, 285.8), (311.5, 286.2), (305, 285.6)], (58, 36, 30), (1.7, 1.3, 1.05, 1.0, 1.0, .8, .5, .3), (1, 1, 1, 1, .9, .5, .25, 0))
    f = Sheet(0, (244, 294, 302, 362), 14); f.pen([(265.8, 322.4), (267.6, 323.5), (269.3, 325.2)], (120, 72, 54), (.55, .85, .45), (.8, .95, .5)); f.pen([(274.9, 325.4), (277, 324.4), (279, 322.6)], (120, 72, 54), (.45, .85, .55), (.5, .95, .8))
    f.pen([(251.6, 342.6), (254, 343.6), (260, 344), (266, 344.1), (271, 344.2)], (74, 42, 30), (1.35, 1.25, 1.0, .8, .6), (1, 1, .95, .72, .35)); f.pen([(271, 344.2), (276, 343.8), (283, 343.4), (289.5, 343), (294.2, 341.9)], (74, 42, 30), (.6, .8, 1.0, 1.2, 1.35), (.35, .72, .95, 1, 1))
    f.fill([(265.4, 351.8), (272.5, 351.6), (280, 351.6), (279.6, 353.4), (276, 355.4), (272.6, 355.9), (269, 355.3), (266, 353.4)], (222, 172, 148), .25, .95, False)
    s = Sheet(2, (164, 234, 216, 332), 14); rim_ = [(182, 262.5), (181.3, 256), (182.6, 251.3), (185, 247.3), (188, 244.2), (190.6, 243.3), (193.6, 244.1), (197, 247.5), (200, 252), (202, 257.5), (203, 263), (202.3, 268.5), (200, 273.5), (196.5, 277.6), (191, 281.6), (186, 285), (183, 286.6)]; low = [(183, 286.6), (181.7, 284), (181.6, 280.5), (182.8, 276.8), (184.8, 274), (184.8, 271.6), (182.6, 269), (180.2, 266.2)]
    s.fill(curve(rim_, 200).tolist() + curve(low, 80).tolist(), (227, 178, 154), .12, 1., False); m = s.mask(curve(rim_, 200).tolist() + curve(low, 80).tolist(), False); d1 = gaussian_filter(s.mask([(182.4, 260), (186, 258.8), (190.4, 260.2), (193.6, 263.6), (195.2, 268.4), (195.4, 273), (193.4, 279.6), (186, 285.4), (182, 286.6), (181.2, 281), (184.8, 273.8), (182.4, 268.6), (180, 266), (182, 263)], False), .35 * s.z); d2 = gaussian_filter(s.mask([(182, 253), (185, 247), (190.6, 243), (195, 245.6), (196.4, 249.5), (194.6, 253.2), (191, 253.4), (187, 251.6)], False), .5 * s.z); s.over(np.maximum(d1, d2 * .85) * m, (207, 149, 125))
    s.pen([(185, 266), (183, 264.4)] + rim_, (118, 64, 44), (.6, 1.1, 1.15, 1.1, .95, .8, 1.05, 1.1), (.5, 1, 1, 1, .85, .55, .9, 1)); s.pen(low, (118, 64, 44), (1.15, 1.2, 1.2, 1.1, .8)); s.pen([(182.6, 259.6), (186, 258.5), (190.3, 259.9), (193.3, 262.8), (194.9, 267), (195, 271)], (118, 64, 44), (1.1, 1.1, 1., .8, .5), (1, 1, .9, .7, 0)); s.pen([(185, 250.8), (188.2, 251.7), (191.4, 253.6)], (118, 64, 44), (.6, 1., .5), (.5, .9, .3))
    j = Sheet(2, (90, 284, 200, 380), 10); j.pen([(181.6, 297), (181.7, 303), (181.3, 310), (180, 318), (177.4, 326)], (110, 60, 42), (1.3, 1.25, 1.1, .8, .4), (1, 1, .95, .6, 0)); j.deep = j.mask([(183.5, 284), (182.6, 297), (182.2, 303), (181.8, 310), (180.5, 318), (177, 326.5), (171, 335), (162, 343.5), (152, 351.5), (143, 359.5), (132, 368), (124, 372.5), (124, 379.5), (199, 379.5), (199, 284)], False)
    return e, f, s, j
def skin():
    V, N, U, T = FS.raw(); S = 2048; A, m = FS.raster(U, T, np.c_[V, N], S); P, NN = A[..., :3], A[..., 3:6]; ii = np.where(m); p = P[ii]; uv = np.stack([ii[1], ii[0]], -1) / S; isle = ((uv[:, 0] < .235) | (uv[:, 0] > .765)) & ((uv[:, 1] < .17) | (uv[:, 1] > .83)); e, f, s, j = drawings(); C = np.tile(LIT, (len(p), 1))
    def put(sh, q, k): c, a = sh.take(q); a = (a * k)[:, None]; C[:] = C * (1 - a) + c * a
    out_ = isle & (np.abs(p[:, 0]) > .066); put(s, left(p), out_ & (uv[:, 1] < .5)); put(j, left(p), ~isle & (np.abs(p[:, 0]) > .045)); fr = ~isle & (p[:, 2] < -.02); put(e, left(p), fr); put(f, p, fr & (np.abs(p[:, 0]) < .04))
    im = np.tile(LIT, (S, S, 1)); im[ii] = C; dm, idx = distance_transform_edt(~m, return_indices=True); im = np.where((dm < 10)[..., None], im[tuple(idx)], LIT); Image.fromarray(np.clip(srgb((lambda q: q ** (1 + (R(1.15, .84, .70) - 1) * ss(.10, .32, q[..., 1:2])) * .9)(lin(im) / lin(LIT))) + .5, 0, 255).astype('u1')).save(G + 'face_b.png'); return isle
def shade():
    S = 1024; V, N, U, T = FS.raw(); cen = R(0, .112, .020); ns = un((V - cen) * R(1 / .080 ** 2, .55 / .12 ** 2, 1 / .105 ** 2)); A, m = FS.raster(U, T, np.c_[V, ns, V[:, 0]], S); P, NN = A[..., :3], un(A[..., 3:6]); ii = np.where(m); p, n = P[ii], NN[ii]; uv = np.stack([ii[1], ii[0]], -1) / S; isle = ((uv[:, 0] < .235) | (uv[:, 0] > .765)) & ((uv[:, 1] < .17) | (uv[:, 1] > .83)); idx = distance_transform_edt(~m, return_indices=True)[1]; out = np.zeros((S, S, 3)); e, f, s, j = drawings()
    kite = f.mask([(274.4, 297.6), (277.2, 301), (281, 307.6), (284.6, 313.8), (284.9, 316.8), (282.4, 320.2), (278, 323), (274.6, 323.2), (272.5, 319.4), (271.9, 311), (272.8, 303)]); kd = sd(f, kite); fld = lambda sh, D, q, far: (lambda x: map_coordinates(D, [(x[:, 1] - sh.box[1]) * sh.z, (x[:, 0] - sh.box[0]) * sh.z], order=1, mode='constant', cval=far))(TG.put(sh.i, q))
    for ch, sg in ((0, 1), (1, -1)):
        lit = np.ones(len(p), bool); th = np.full(len(p), 1.05); prev = np.full(len(p), 9.)
        for a in np.arange(0, 96, 4): q = np.radians(a) * sg; el = np.radians(24); lv = n @ R(np.sin(q) * np.cos(el), np.sin(el), -np.cos(q) * np.cos(el)) - .13; new = lit & (lv < 0); g = np.where(prev < 8, np.clip(prev / np.maximum(prev - lv, 1e-6), 0, 1), 0); th[new] = np.clip((a - 4 + 4 * g[new]) / 90, 0, 1.05); lit &= ~new; prev = lv
        th[isle] = 1.; near = ~isle & (np.abs(p[:, 0]) < .03) & (p[:, 2] < -.06); q = p * R(sg, 1, 1); th[near] = np.minimum(th[near], .05 + .30 * np.maximum(fld(f, kd, q[near], 9.), -.3)); t = np.zeros((S, S)); t[ii] = th; t = t[tuple(idx)]; w = np.zeros((S, S)); w[ii] = np.where(near, 1., 0.); w = gaussian_filter(w, 4) * (np.abs(P[..., 0]) < .024); out[..., ch] = gaussian_filter(t, 9) * (1 - w) + gaussian_filter(t, .8) * w
    dd = sd(j, j.deep); b = np.full(len(p), 9.); k = ~isle & (np.abs(p[:, 0]) > .004); b[k] = fld(j, dd, left(p)[k], 9.); t = np.full((S, S), 1.); t[ii] = np.clip(.5 + .07 * b, 0, 1); out[..., 2] = gaussian_filter(t[tuple(idx)], 1.2); Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype('u1')).save(G + 'faceshade_b.png')
def eyes():
    J, raw = H.read(); p = 0
    for e in J['parts']:
        if e['name'] == 'eyes': break
        p += H.size(e)
    n = e['nv']; g = lambda o, c, t='<f4': np.frombuffer(raw, t, n * c, p + o * n).reshape(-1, c).astype(float); V = g(0, 3) - H.at_; U = g(24, 2); C = g(40, 4)[:, 0]; T = np.frombuffer(raw, '<i4', e['ni'], p + 88 * n).reshape(-1, 3); src = Image.open(G + 'eyes.png').convert('RGBA'); a = np.asarray(src).astype(float).copy(); Hh, Ww = a.shape[:2]
    # the irises: clean rings of colour, light pooling at the bottom, two soft glints
    x0, x1 = Ww // 4, Ww * 3 // 4; al = a[:Hh // 2, x0:x1, 3] > 128; Z = 4
    for h in (0, 1):
        q = np.zeros_like(al); q[:, h * (x1 - x0) // 2:(h + 1) * (x1 - x0) // 2] = True; yy, xx = np.where(al & q); lo = R(xx.min(), yy.min()); hi = R(xx.max() + 1, yy.max() + 1); c, r = (lo + hi) / 2, (hi - lo) / 2; Y, X = np.mgrid[int(lo[1]) - 6:int(hi[1]) + 6, int(lo[0]) - 6:int(hi[0]) + 6]; acc = 0.; cov = 0.
        for sy in range(Z):
            for sx in range(Z):
                u = (X + (sx + .5) / Z - c[0]) / r[0]; v = (Y + (sy + .5) / Z - c[1]) / r[1]; rr = np.hypot(u, v); stops = [-1, -.45, -.02, .30, .42, 1]; col = np.stack([np.interp(v + .035 * np.sin(u * 9) + .05 * u * u, stops, k) for k in ((14, 26, 38, 56, 84, 104), (66, 118, 150, 180, 212, 230), (74, 118, 146, 174, 208, 228))], -1)
                col *= (1 - .10 * ss(.75, .30, np.hypot(u * 1.1, v + .20)))[..., None]
                for (gx, gy, gr, gs, k) in ((-.60, .27, .19, .125, 1.), (.55, .27, .22, .12, .88)): w = np.exp(-(np.maximum(np.hypot((u - gx) / gr, (v - gy) / gs) - .55, 0) / .42) ** 2) * k; col = col * (1 - w[..., None]) + R(196, 255, 250) * w[..., None]
                pu = ss(1.05, .95, np.hypot(u / .255, (v + .26) / .49)); col = col * (1 - pu[..., None]) + R(10, 20, 26) * pu[..., None]; ln = ss(.885, .915, rr); col = col * (1 - ln[..., None]) + R(3, 42, 48) * ln[..., None]; k = (rr <= 1).astype(float); acc = acc + col * k[..., None]; cov = cov + k
        z = cov[..., None] / Z ** 2; o = np.where(z > 0, acc / np.maximum(cov, 1)[..., None], R(3, 42, 48)); ys, xs = slice(Y[0, 0], Y[-1, 0] + 1), slice(X[0, 0] + x0, X[0, -1] + 1 + x0); a[ys, xs, :3] = o; a[ys, xs, 3] = z[..., 0] * 255
    # the upper lashes, traced
    l = Sheet(0, (284, 246, 352, 288), 14); top = [(288.8, 268.8), (292.5, 266.4), (298, 262.4), (304.5, 259.2), (312, 257), (320, 256.1), (328, 256.2), (335, 257.3), (341.5, 259.6), (343.2, 262), (342.6, 266.5), (340.6, 272.4)]; low = [(339.2, 272), (338.6, 267), (334, 264.6), (328, 263.6), (321, 263.6), (313, 265.3), (306, 267.9), (301, 270), (297.4, 272.2), (293.4, 275.6)]; tip = [(293.4, 275.6), (295.6, 271.2), (298, 267.2)]; notch = [(298, 267.2), (294.5, 267.6), (288.8, 268.8)]
    pts = np.r_[curve(top, 200), curve(low, 160), curve(tip, 30), R(*notch)]; l.over(gaussian_filter(l.mask(pts.tolist(), False), .06 * l.z), (12, 12, 18))
    k = (C[T] == 3).all(1); q = U * R(1, 1); sz = 1024; lo = q[C == 3].min(0); UU = q.copy(); A, m = FS.raster(np.c_[UU[:, 0], UU[:, 1]], T[k], V, sz); idx = distance_transform_edt(~m, return_indices=True)[1]; Q = A[tuple(idx)].reshape(-1, 3); far = distance_transform_edt(~m).reshape(-1) > 6; cov = l.take(left(Q))[1]; cov[far] = 0; cov = cov.reshape(sz, sz); im = np.asarray(Image.fromarray((np.clip(cov, 0, 1) * 255).astype('u1')).resize((Ww, Hh), Image.BICUBIC)).astype(float); cell = np.zeros((Hh, Ww), bool); cell[Hh // 2:, :Ww // 2] = True; a[cell, :3] = R(12, 12, 18); a[cell, 3] = im[cell]
    Image.fromarray(np.clip(a, 0, 255).astype('u1')).save(G + 'eyes_b.png')
def neck(): # how far each point of the neck is inside the jaw's shadow, kept in the spare third number of its corner data
    J, raw = H.read(); raw = bytearray(raw); p = 0
    for e in J['parts']:
        if e['name'] == 'skin': break
        p += H.size(e)
    n = e['nv']; g = lambda o, c, t='<f4': np.frombuffer(bytes(raw[p + o * n:p + o * n + c * 4 * n]), t).reshape(-1, c); V = g(0, 3).astype(float) - H.at_; C = g(40, 4).copy(); T = np.frombuffer(bytes(raw[p + 88 * n:p + 88 * n + e['ni'] * 4]), '<i4').reshape(-1, 3); k = C[:, 0] == 1; nk = k & (np.arange(n) < J['skull'][0])
    # the three views do not quite agree, so this runs between them: height of the shadow's edge by the angle round the neck
    v = V[k]; az = np.degrees(np.arctan2(np.abs(v[:, 0]), -v[:, 2])); line = np.interp(az, [0, 12, 24, 36, 46, 56, 64, 70, 76, 84, 180], [-.019, -.017, -.012, -.005, .003, .012, .025, .042, .080, .150, .30]); C[k, 2] = np.clip(.5 - (v[:, 1] - line) / .08, 0, 1); C[k & (np.abs(C[:, 1] - .25) < .01) & ~nk, 2] = 0.; C[k & ~nk & (np.abs(C[:, 1] - .30) < .01), 2] = 1.; C[k & ~nk & (C[:, 1] > .9), 2] = 1.; C[:, 3] = 0; C[nk, 3] = 1; raw[p + 40 * n:p + 56 * n] = C.astype('<f4').tobytes(); U = g(24, 2).copy(); U2 = g(32, 2).copy(); U[nk] = V[nk][:, [0, 2]]; U2[nk, 0] = V[nk, 1]; raw[p + 24 * n:p + 40 * n] = U.astype('<f4').tobytes() + U2.astype('<f4').tobytes(); H.write(J, bytes(raw))
if __name__ == '__main__':
    import sys; a = sys.argv[1:] or ['skin', 'shade', 'eyes', 'neck']
    for x in a: globals()[x]()
    print('done', a)
