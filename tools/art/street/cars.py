"""Cars. Smooth lofted bodies (front = -Z), painted shut lines, lamps and glass in one sheet per model, wheels and cabin as real parts.
python cars.py -> assets/cars/cars.bin, <type>.png (paint overlay), <type>_m.png (glass, head lamp, tail lamp). All designs and names are our own."""
import sys, os, json, zlib, struct, numpy as np; from parts import *; from PIL import Image, ImageDraw, ImageFont; from scipy.interpolate import PchipInterpolator as PC
OUT = H + '/../../../assets/cars/'; FN = '/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf'
# q = metres back from the nose. low: bonnet, waist and boot height. roof: windscreen foot over the top to the tail.
D = dict(
 hatch=dict(L=4.02, W=1.78, H=1.46, fo=.80, wb=2.56, r=.315, sill=.21, low=[(0, .64), (.05, .72), (.18, .80), (.50, .885), (.98, .955), (2.0, .965), (3.2, 1.01), (3.85, 1.04), (4.02, 1.0)], roof=[(.86, .93), (1.25, 1.17), (1.66, 1.375), (2.10, 1.455), (2.8, 1.45), (3.35, 1.385), (3.72, 1.20), (3.97, 1.02)], tum=.80, doors=(1.22, 2.36, 3.22), rail=0),
 city=dict(L=3.50, W=1.64, H=1.53, fo=.62, wb=2.36, r=.295, sill=.20, low=[(0, .70), (.05, .79), (.16, .87), (.38, .935), (.74, .985), (1.8, .99), (2.9, 1.02), (3.36, 1.03), (3.50, .98)], roof=[(.60, .96), (.98, 1.23), (1.36, 1.44), (1.78, 1.525), (2.5, 1.515), (2.98, 1.43), (3.28, 1.20), (3.46, 1.0)], tum=.82, doors=(.96, 2.16, 2.9), rail=0),
 saloon=dict(L=4.66, W=1.83, H=1.435, fo=.86, wb=2.80, r=.330, sill=.20, low=[(0, .62), (.05, .70), (.20, .785), (.60, .87), (1.28, .955), (2.5, .965), (3.6, 1.02), (4.15, 1.065), (4.58, 1.055), (4.66, 1.0)], roof=[(1.14, .93), (1.60, 1.17), (2.05, 1.365), (2.52, 1.435), (3.05, 1.42), (3.60, 1.29), (4.02, 1.13), (4.24, 1.05)], tum=.78, doors=(1.50, 2.62, 3.56), rail=0),
 estate=dict(L=4.72, W=1.84, H=1.47, fo=.86, wb=2.80, r=.330, sill=.21, low=[(0, .64), (.05, .72), (.20, .80), (.60, .885), (1.26, .965), (2.5, .975), (3.6, 1.02), (4.45, 1.05), (4.72, 1.0)], roof=[(1.12, .94), (1.58, 1.19), (2.02, 1.39), (2.50, 1.465), (3.3, 1.46), (4.05, 1.405), (4.46, 1.21), (4.68, 1.02)], tum=.80, doors=(1.48, 2.60, 3.52), rail=1),
 sport=dict(L=4.42, W=1.90, H=1.245, fo=.86, wb=2.60, r=.340, sill=.15, low=[(0, .50), (.05, .57), (.22, .67), (.65, .785), (1.0, .815), (1.42, .835), (2.4, .845), (3.3, .915), (3.95, .985), (4.30, .985), (4.42, .93)], roof=[(1.28, .79), (1.78, 1.02), (2.18, 1.175), (2.58, 1.243), (2.98, 1.225), (3.45, 1.12), (3.92, .995), (4.10, .96)], tum=.72, doors=(1.62, 2.98, None), rail=0),
 suv=dict(L=4.68, W=1.94, H=1.72, fo=.86, wb=2.78, r=.375, sill=.30, low=[(0, .80), (.05, .90), (.16, .985), (.50, 1.055), (1.12, 1.105), (2.5, 1.115), (3.8, 1.15), (4.50, 1.165), (4.68, 1.12)], roof=[(.98, 1.08), (1.38, 1.33), (1.76, 1.58), (2.20, 1.705), (3.3, 1.70), (4.05, 1.65), (4.42, 1.42), (4.63, 1.15)], tum=.83, doors=(1.34, 2.48, 3.42), rail=1, clad=1),
 van=dict(L=5.28, W=2.02, H=2.28, fo=.90, wb=3.10, r=.345, sill=.25, low=[(0, .84), (.05, .94), (.18, 1.03), (.45, 1.12), (.86, 1.20), (1.6, 1.22), (5.10, 1.22), (5.28, 1.20)], roof=[(.74, 1.17), (1.12, 1.56), (1.50, 1.95), (1.92, 2.22), (2.45, 2.28), (5.0, 2.27), (5.24, 2.24)], tum=.92, doors=(1.10, 2.10, None), rail=0, box=1))
D['camper'] = dict(D['van'], camper=1); D['police'] = dict(D['estate'], livery='police'); D['taxi'] = dict(D['saloon'], livery='taxi')
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
class Body:
    def __init__(s, n, d):
        s.n, s.d = 'van' if d.get('camper') else n, d; s.camper = d.get('camper', 0); s.__dict__.update({k: d[k] for k in ('L', 'W', 'H', 'fo', 'wb', 'r', 'sill', 'tum')}); s.low = PC(*zip(*d['low'])); s.roof = PC(*zip(*d['roof'])); s.q0, s.q1 = d['roof'][0][0], d['roof'][-1][0]; s.box = d.get('box', 0); s.ax = (s.fo, s.fo + s.wb); s.ra = s.r + (.062 if not d.get('clad') else .075)
        t = np.linspace(s.q0, s.q1, 600); s.aq = t; s.al = np.r_[0, np.cumsum(np.hypot(np.diff(t), np.diff(s.roof(t))))]
    def w(s, q): L = s.L; f = 1 - .165 * (1 - np.clip(q / .75, 0, 1)) ** 2.4; b = 1 - (.115 if not s.box else .03) * (1 - np.clip((L - q) / .62, 0, 1)) ** 2.4; return s.W / 2 * f * b
    def wg(s, q): return s.w(q) * (.965 - (0 if s.box else .105) * smooth(s.q1 - .42, s.q1, q) - .075 * (1 - smooth(s.q0, s.q0 + .45, q))) # the glasshouse draws in towards the tail
    def sl(s, q): return s.sill + .10 * (1 - np.clip(q / .20, 0, 1)) ** 2 + .13 * (1 - np.clip((s.L - q) / .24, 0, 1)) ** 2
    def arc(s, q): return np.interp(q, s.aq, s.al)
    def sect(s, q, m): # lower shell half section, bottom to centre top
        W, T, S = s.w(q), float(s.low(q)), s.sl(q); ym = S + (T - S) * .55; a = np.linspace(0, 1, 6)[:-1]; y = S + (ym - S) * a; x = W * (1 - .075 * (1 - a) ** 2.0); n = 3.6 + 2.6 * smooth(.6, 1.5, q) * smooth(.1, .8, s.L - q); th = np.linspace(0, 1, m) ** .9 * np.pi / 2; c, k = np.cos(th), np.sin(th); return np.r_[np.c_[x, y], np.c_[W * np.maximum(c, 0) ** (2 / n), ym + (T - ym) * k ** (2 / n)]]
    def gsect(s, q, m):
        b = float(s.low(q)) - .012; h = max(float(s.roof(q)) - b, .0); n = 7.; th = np.linspace(0, 1, m) * np.pi / 2; c, k = np.maximum(np.cos(th), 0) ** (2 / n), np.sin(th) ** (2 / n); Y = h * k; hb = s.wg(q); ht = s.W / 2 * s.tum; X = (hb + (ht - hb) * np.clip(Y / (s.H - b), 0, 1)) * c; cu = .13 * (1 - smooth(s.q0, s.q0 + 1.0, q)) - (.09 if not s.box else 0) * smooth(s.q1 - .9, s.q1, q); o = np.c_[X, b + Y, q + cu * (X / hb) ** 2]; e = float(smooth(.0, .30, min(q - s.q0, s.q1 - q)))
        if (not s.box and q > s.q1 - .75) or q < s.q0 + .5: sh = s.sect(q, 24)[5:]; dr = np.clip(b + .012 - np.interp(-np.minimum(o[:, 0], sh[0, 0]), -sh[:, 0], sh[:, 1]), 0, .2); o[:, 1] -= dr * (1 - smooth(.02, .16, Y)) * (smooth(s.q1 - .75, s.q1 - .35, q) if q > s.q0 + .5 else 1 - smooth(s.q0 + .2, s.q0 + .5, q)) # sits down on the rounded shoulder
        return np.r_[[[hb * (.90 + .095 * e), b - .02 - .15 * e, o[0, 2]]], o]
class Sheet: # charts share one sheet; everything mirrored left to right, so half of each end is enough
    def __init__(s, b):
        L, W, HH = b.L + .06, b.W / 2 + .03, b.H + .04; ar = b.al[-1] + .04
        for k in range(420, 150, -5):
            need = [('side', L, HH), ('roof', ar, W), ('front', 1.02, W), ('hood', b.q0 + .35, W), ('boot', max(.2, b.L - b.q1 + .45), W), ('rear', HH if b.box else 1.16, W)]; x = y = 0; row = 0; s.R = {}; ok = True
            for n, a, c in need:
                pw, ph = int(np.ceil(a * k)) + 6, int(np.ceil(c * k)) + 6
                if x + pw > 2048: x = 0; y += row; row = 0
                if x + pw > 2048 or y + ph > 1024 - 100: ok = False; break
                s.R[n] = (x + 3, y + 3); x += pw; row = max(row, ph)
            if ok: break
        s.k = k; s.S = 2; s.c = Image.new('RGBA', (4096, 2048), (0, 0, 0, 0)); s.m = Image.new('RGB', (4096, 2048)); s.dc, s.dm = ImageDraw.Draw(s.c), ImageDraw.Draw(s.m)
    def uv(s, ch, a, c): x, y = s.R[ch]; return np.stack([(x + np.asarray(a) * s.k) / 2048, (y + np.asarray(c) * s.k) / 1024], -1)
    def px(s, ch, P): return [tuple(p) for p in (s.uv(ch, np.array(P)[:, 0], np.array(P)[:, 1]) * [4096, 2048])]
    def poly(s, ch, P, col, mask=None, a=255): # P in chart metres
        p = s.px(ch, P); s.dc.polygon(p, fill=(*[int(v * 255) for v in rgb(col)], a)) if col else None; s.dm.polygon(p, fill=mask) if mask is not None else None
    def line(s, ch, P, w=.006, col='0c0d10', a=225): s.dc.line(s.px(ch, P), fill=(*[int(v * 255) for v in rgb(col)], a), width=max(2, int(w * s.k * 2)), joint='curve')
def rnd(P, r=.04, n=6): # round a polygon's corners
    P = np.array(P, float); P = P[np.linalg.norm(P - np.roll(P, 1, 0), axis=1) > 1e-4]; o = []
    for i in range(len(P)):
        a, b, c = P[i - 1], P[i], P[(i + 1) % len(P)]; u, v = a - b, c - b; lu, lv = np.linalg.norm(u), np.linalg.norm(v); k = min(r, lu * .45, lv * .45); p, q = b + u / lu * k, b + v / lv * k; t = np.linspace(0, 1, n)[:, None]; o.extend((1 - t) ** 2 * p + 2 * t * (1 - t) * b + t * t * q)
    return np.array(o)
def grow(P, d): # push a smooth outline outwards
    P = np.array(P, float); T = np.roll(P, -1, 0) - np.roll(P, 1, 0); N = np.c_[T[:, 1], -T[:, 0]]; N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); ar = np.sum(P[:, 0] * np.roll(P[:, 1], -1) - np.roll(P[:, 0], -1) * P[:, 1]); return P + N * d * (1 if ar > 0 else -1)
BLK = '1a1c20'; TRIM = '26282d'
def paint(b, s):
    d, L, W = b.d, b.L, b.W / 2; HH = b.H + .04; T = lambda q: float(b.low(q)); SY = lambda P: [(q, HH - y) for q, y in P]; da, db, dc = d['doors']; clad = d.get('clad', 0); t = lambda a, c, n=24: np.linspace(a, c, n)
    lv = d.get('livery'); up = .09
    if lv == 'police':
        n = 12; q0, q1 = .55, L - .25; y0, y1 = .50, .78
        for i in range(n):
            for j in (0, 1): a, c = q0 + (q1 - q0) * i / n, q0 + (q1 - q0) * (i + 1) / n; ya, yb = y0 + (y1 - y0) * j / 2, y0 + (y1 - y0) * (j + 1) / 2; s.poly('side', SY([(a, ya), (c, ya), (c, yb), (a, yb)]), '2456a8' if (i + j) % 2 else 'dfe45a')
    # skirt, crease and shading on the flanks
    ys = b.sill + (.14 if clad else .065); s.poly('side', SY([(q, 0) for q in (0, L)] + [(q, ys) for q in (L, 0)]), TRIM)
    if clad: [s.poly('side', SY([(c + np.cos(a) * (b.ra + .05), b.r + np.sin(a) * (b.ra + .05)) for a in t(0, np.pi)]), TRIM) for c in b.ax]
    sy = lambda q, k: b.sl(q) + (T(q) - b.sl(q)) * k; Q = t(.42, L - .22, 40)
    for i in range(7): s.line('side', SY([(q, sy(q, .765) - .004 - i * .006) for q in Q]), .008, '000000', 34 - i * 4)
    s.line('side', SY([(q, sy(q, .775) + .003) for q in Q]), .007, 'ffffff', 80); Q2 = t(b.ax[0] + b.ra + .10, b.ax[1] - b.ra - .10, 30); [s.line('side', SY([(q, sy(q, .27) + .035 * ((q - Q2[0]) / (Q2[-1] - Q2[0])) + i * .006) for q in Q2]), .008, '000000', 30 - i * 5) for i in range(5)]
    # doors
    yb = ys + .035; xs = [x for x in (da, db, dc) if x]; aw = lambda q: b.ax[1] - b.ra - .03
    for i, x in enumerate(xs):
        bot = yb; P = [(x, T(x) - .005), (x + (.02 if i == 0 else 0), bot + .05)]
        if i == len(xs) - 1 and x > aw(0): cx, cy = b.ax[1], b.r; R = b.ra + .035; a0 = np.arccos(np.clip((aw(0) - cx) / R, -1, 1)); P = [(x, T(x) - .005), (x, max(cy + R * .98, T(x) - .30))] + [(cx + np.cos(a) * R, cy + np.sin(a) * R) for a in t(np.pi / 2 + .02, np.pi, 14) if cx + np.cos(a) * R < x] + [(aw(0), bot + .04)]
        s.line('side', SY(P), .0065)
    s.line('side', SY([(xs[0] + .02, yb + .05), (xs[0] + .06, yb), (min(xs[-1], aw(0)) - .04 if len(xs) > 2 else xs[-1] - .03, yb), (min(xs[-1], aw(0)) if len(xs) > 2 else xs[-1], yb + .04)]), .0065)
    for x in xs[1:]: hy = T(x) - .165; s.poly('side', SY(rnd([(x - .235, hy - .016), (x - .065, hy - .016), (x - .065, hy + .016), (x - .235, hy + .016)], .015)), '0c0d10', None, 90); s.line('side', SY([(x - .235, hy + .010), (x - .07, hy + .010)]), .020, 'e6e9ec', 90)
    fx = L - .62 if not b.box else 2.35; s.line('side', SY([(fx + np.cos(a) * .075, T(fx) - .23 + np.sin(a) * .075) for a in t(0, 2 * np.pi, 30)]), .005)
    if b.box: s.line('side', SY([(2.18, 1.55), (4.9, 1.55)]), .010, '000000', 120); s.line('side', SY([(3.45, 2.12), (3.45, yb + .02)]), .0065); s.line('side', SY([(2.16, 2.12), (3.45, 2.12)]), .0065); [s.line('side', SY([(a, 1.30), (c, 1.30), (c, 2.06), (a, 2.06), (a, 1.30)]), .012, '000000', 60) for a, c in ((2.32, 3.30), (3.62, 5.0))]
    if b.camper: # cream above, a stripe that dips at the front, and proper windows with curtains
        CR = 'efe6d0'; s.poly('side', SY([(2.08, 1.24), (L + .02, 1.24), (L + .02, 2.40), (2.08, 2.40)]), CR); s.poly('side', SY([(.95, 1.02), (2.08, 1.13), (L + .02, 1.13), (L + .02, 1.20), (2.08, 1.20), (.95, 1.09)]), CR)
        for a, c in ((2.36, 3.28), (3.66, 4.94)):
            s.poly('side', SY(rnd([(a - .05, 1.33), (c + .05, 1.33), (c + .05, 2.05), (a - .05, 2.05)], .09)), '1b2127'); s.poly('side', SY(rnd([(a, 1.38), (c, 1.38), (c, 2.00), (a, 2.00)], .06)), '4d6675')
            [s.poly('side', SY([(x0, 1.39), (x1, 1.39), (x1 + .02 * k, 1.99), (x0, 1.99)]), 'd98a5a') for x0, x1, k in ((a + .02, a + .17, 1), (c - .17, c - .02, -1))]; s.poly('side', SY([(a + .30, 1.39), (a + .40, 1.39), (a + .62, 1.99), (a + .52, 1.99)]), '87a3b2')
        s.line('side', SY([(3.45, 2.16), (3.45, .60)]), .0065)
    # bumper joints
    for a, c in ((.0, b.ax[0] - b.ra - .02), (b.ax[1] + b.ra + .02, L)): s.line('side', SY([(max(a, .20) if a == 0 else a, .60 + .06 * clad), (c if a == 0 else c - .16, .60 + .06 * clad + (0 if a == 0 else .04))]), .0055)
    # side glass: one daylight opening cut by pillars
    top = lambda q: min(float(b.roof(q)), b.H) - .062; bel = lambda q: T(q) + .030; ga = b.q0 + .30; gb = (b.q1 - .20) if not b.box else 2.02
    qa = ga + (.0 if b.n != 'van' else .02)
    while top(qa) - bel(qa) < .05: qa += .01
    qb = gb
    while top(qb) - bel(qb) < .05: qb -= .01
    Qg = t(qa, qb, 50); G = rnd([(q, bel(q)) for q in Qg[::7]] + [(qb, bel(qb))] + [(q, top(q)) for q in Qg[::-1]], .03, 3); G = np.array(G); s.poly('side', SY(grow(G, .020)), BLK); s.poly('side', SY(G), '1c2630', (255, 0, 0))
    s.line('side', SY([(q, bel(q) - .024) for q in Qg]), .010, 'c9ced3' if b.n in ('saloon', 'estate', 'suv', 'taxi') else BLK, 255)
    for x, wd in [(db, .10), (dc, .085)] if dc else ([(db, .10)] if not b.box else []):
        if x < qb: x2 = x + (.0 if b.n != 'sport' else .0); s.poly('side', SY([(x2 - wd / 2, bel(x2) - .02), (x2 + wd / 2, bel(x2) - .02), (x2 + wd / 2 - .03, top(x2) + .02), (x2 - wd / 2 - .03, top(x2) + .02)]), BLK, (0, 0, 0))
    s.poly('side', SY([(qa - .05, bel(qa)), (qa + .20, bel(qa)), (qa + .13, bel(qa) + .10)]), BLK, (0, 0, 0)) if not b.box else None
    # lamps wrap round the corners
    hl = {'hatch': (.60, .74), 'city': (.62, .80), 'saloon': (.60, .705), 'estate': (.62, .72), 'sport': (.50, .585), 'suv': (.80, .905), 'van': (.76, .97), 'police': (.62, .72), 'taxi': (.60, .705)}[b.n]; tl = {'hatch': (.80, .99), 'city': (.78, .98), 'saloon': (.86, .99), 'estate': (.82, .99), 'sport': (.80, .89), 'suv': (.90, 1.10), 'van': (.72, 1.22), 'police': (.82, .99), 'taxi': (.86, .99)}[b.n]
    s.tl = tl; s.hl = hl
    e = .42 if b.n not in ('city', 'van') else .30; s.poly('side', SY(rnd([(0, hl[0]), (.20, hl[0] + .02), (e, hl[1] + .035), (.10, hl[1] + .02), (0, hl[1])], .02)), '101216'); s.poly('side', SY(rnd([(0, hl[0] + .025), (.18, hl[0] + .04), (e - .07, hl[1] + .02), (.10, hl[1]), (0, hl[1] - .012)], .02)), 'dfe8ee', (0, 255, 0))
    te = L - (.30 if not b.box else .10); s.poly('side', SY(rnd([(L + .02, tl[0]), (te + .05, tl[0] + .02), (te, tl[1]), (L + .02, tl[1] + .01)], .02)), 'a3232b', (0, 0, 255)); s.line('side', SY([(L, (tl[0] + tl[1]) / 2), (te + .05, (tl[0] + tl[1]) / 2 + .01)]), .010, 'ff8a80', 170)
    F = lambda P: [(HF - y, x) for x, y in P]; HF = 1.0; ti = d['low'][0][1]
    # nose: chart is (1 - y, |x|)
    s.poly('front', F([(0, 0), (W + .03, 0), (W + .03, b.sill + .11), (0, b.sill + .11)]), TRIM); iw = W * (.60 if b.n != 'sport' else .74); s.poly('front', F(rnd([(0, b.sill + .14), (iw * .92, b.sill + .14), (iw, hl[0] - .10), (0, hl[0] - .09)], .03)), '121418'); [s.line('front', F([(0, y), (iw * .95, y)]), .008, '3a3e46', 255) for y in np.arange(b.sill + .18, hl[0] - .11, .045)]
    if b.n not in ('sport',): s.poly('front', F(rnd([(0, hl[0] + .005), (W * .46, hl[0] + .012), (W * .50, hl[1] - .012), (0, hl[1])], .02)), '121418'); s.line('front', F([(0, hl[1] - .006), (W * .5, hl[1] - .012)]), .010, 'd5dade', 255); s.line('front', F([(0, (hl[0] + hl[1]) / 2), (W * .47, (hl[0] + hl[1]) / 2)]), .012, '5b616a', 255)
    x0 = W * .50; s.poly('front', F(rnd([(x0, hl[0]), (W + .03, hl[0] - .005), (W + .03, hl[1] + .03), (x0 + .02, hl[1] + .005)], .025)), '101216'); s.poly('front', F(rnd([(x0 + .03, hl[0] + .025), (W + .03, hl[0] + .02), (W + .03, hl[1] + .008), (x0 + .045, hl[1] - .012)], .02)), 'dfe8ee', (0, 255, 0)); s.line('front', F([(x0 + .05, hl[0] + .035), (W + .02, hl[0] + .032)]), .012, 'ffffff', 255)
    for fc in (W * .78,): s.poly('front', F([(fc + np.cos(a) * .055, b.sill + .20 + np.sin(a) * .055) for a in t(0, 2 * np.pi, 24)]), '14161a'); s.poly('front', F([(fc + np.cos(a) * .036, b.sill + .20 + np.sin(a) * .036) for a in t(0, 2 * np.pi, 24)]), 'cfd8de', (0, 120, 0))
    s.poly('front', F([(np.cos(a) * .042, (hl[0] + hl[1]) / 2 + .006 + np.sin(a) * .042) for a in t(0, np.pi, 24)] + [(np.cos(a) * .042, (hl[0] + hl[1]) / 2 + .006 + np.sin(a) * .042) for a in t(np.pi, 2 * np.pi, 24)]), 'cdd3d8')
    # bonnet: (q, |x|)
    hw = lambda q: b.w(q) * .80; Q3 = t(.10, b.q0 + .10, 20); s.line('hood', [(q, hw(q) - .02 * (q < .14)) for q in Q3], .0065); s.line('hood', [(.10, 0), (.10, hw(.10) - .02)], .0065); [s.line('hood', [(q, hw(q) * (.52 + .16 * (q - .1)) + i * .006) for q in Q3[1:]], .008, '000000' if i > 0 else 'ffffff', 60 - 9 * abs(i)) for i in range(0, 5)]
    s.poly('hood', [(b.q0 - .03, 0), (b.q0 + .4, 0), (b.q0 + .4, W + .04), (b.q0 + .10, W + .04), (b.q0 + .02, W * .7)], BLK)
    if lv == 'police': pass
    # roof chart: (arc, |x|)
    A = b.arc; hb = lambda q: (b.wg(q) + (b.W / 2 * b.tum - b.wg(q)) * np.clip((float(b.roof(q)) - T(q)) / (b.H - T(q)), 0, 1))
    qs = b.q0 + .045; qe = b.q0
    while float(b.roof(qe)) < b.H - (.035 if not b.box else .30): qe += .01
    Q = t(qs, qe, 24); ws = [(A(q), hb(q) - .055 - .02 * (q - qs)) for q in Q]; s.poly('roof', [(0, 0), (A(qe) + .055, 0), (A(qe) + .055, hb(qe) - .06)] + [(A(q), hb(q) - .02 if q > qs + .55 else W) for q in Q[::-1]] + [(0, W)], BLK); s.poly('roof', [(A(qs) + .02, 0), (A(qe), 0)] + ws[::-1], '1c2630', (255, 0, 0)); [s.line('roof', [(A(qs) + .05 + o, a), (A(qs) + .10 + o, c)], .016, '0c0d10', 255) for a, c, o in ((.02, W * .50, 0), (W * .54, W * .16, .03))]
    if not b.box:
        qe2 = b.q1 - .035; qs2 = b.q1
        while float(b.roof(qs2)) < b.H - (.10 if b.n != 'suv' else .07): qs2 -= .01
        Q = t(qs2, qe2, 24); tk = lambda q: .27 * float(smooth(b.q1 - .30, b.q1 - .06, q)); s.poly('roof', [(A(qs2) - .03, 0)] + [(A(q), hb(q) - .035 - tk(q)) for q in Q] + [(A(b.q1) + .03, hb(qe2) - .36), (A(b.q1) + .03, 0)], BLK); s.poly('roof', [(A(qs2) + .02, 0)] + [(A(q), hb(q) - .085 - tk(q)) for q in t(qs2 + .02, qe2 - .02, 20)] + [(A(qe2 - .02), 0)], '1c2630', (255, 0, 0)); [s.line('roof', [(A(q), 0), (A(q), hb(q) - .10)], .004, '000000', 120) for q in t(qs2 + .08, qe2 - .06, 9)]
        s.line('roof', [(A(q), hb(q) - .045) for q in t(qe + .02, qs2 - .02, 20)], .012, '000000', 130)
        if b.n in ('sport', 'city'): s.poly('roof', [(A(qe) + .05, 0), (A(qs2) - .03, 0)] + [(A(q), hb(q) - .05) for q in t(qs2 - .02, qe + .05, 12)], BLK)
    else: [s.line('roof', [(A(qe) + .25, x), (A(b.q1) - .1, x)], .014, '000000', 60) for x in (.18, .42, .66)]
    # boot and tail: tail chart is (top - y, |x|)
    HR = HH if b.box else 1.14; R_ = lambda P: [(HR - y, x) for x, y in P]
    if not b.box and L - b.q1 > .2: s.line('boot', [(q - (b.q1 - .45), b.w(q) * .80) for q in t(b.q1 - .05, L - .05, 12)], .0065)
    s.poly('rear', R_([(0, 0), (W + .03, 0), (W + .03, .47 if clad else .38), (0, .47 if clad else .38)]), TRIM); s.line('rear', R_([(0, .60), (W + .03, .61)]), .0055); bw = W * (.80 if not b.box else .97)
    if not b.box: s.line('rear', R_([(bw, 1.14), (bw, .64), (bw - .03, .615), (0, .612)]), .0065)
    else: s.line('rear', R_([(0, .52), (0, 2.2)]), .012); s.line('rear', R_([(bw, .52), (bw, 2.14), (0, 2.14)]), .0065); s.line('rear', R_([(0, .52), (bw, .52)]), .0065); s.poly('rear', R_(rnd([(.07, 1.36), (bw - .10, 1.36), (bw - .14, 2.0), (.07, 2.0)], .05)), BLK); s.poly('rear', R_(rnd([(.10, 1.39), (bw - .13, 1.39), (bw - .165, 1.97), (.10, 1.97)], .04)), '1c2630'); s.line('rear', R_([(.03, 1.05), (.03, 1.18)]), .03, '0c0d10')
    xl = W * (.52 if not b.box else .86); s.poly('rear', R_(rnd([(xl, tl[0]), (W + .03, tl[0] - .005), (W + .03, tl[1] + .03), (xl + .16, tl[1] + .03), (xl + .03, tl[1])], .025)), '16080a'); s.poly('rear', R_(rnd([(xl + .02, tl[0] + .018), (W + .03, tl[0] + .012), (W + .03, tl[1] + .04), (xl + .14, tl[1] + .04), (xl + .045, tl[1] - .016)], .02)), 'a3232b', (0, 0, 255)); s.line('rear', R_([(xl + .05, (tl[0] + tl[1]) / 2 + .012), (W + .02, (tl[0] + tl[1]) / 2 + .008)]), .012, 'ff8a80', 200); s.line('rear', R_([(0, tl[1] - .012), (xl + .02, tl[1] - .012)]), .012, 'c9ced3' if b.n not in ('sport', 'city') else '7d2027', 255) if not b.box else None
    s.poly('rear', R_(rnd([(0, tl[0] - .165 if not b.box else .64), (.30, tl[0] - .165 if not b.box else .64), (.32, tl[0] - .02 if not b.box else .79), (0, tl[0] - .02 if not b.box else .79)], .02)), '000000', None, 70); s.poly('rear', R_([(np.cos(a) * .036, tl[1] - .055 + np.sin(a) * .036) for a in t(0, 2 * np.pi, 24)]), 'cdd3d8') if not b.box else None
    # lettering
    f = ImageFont.truetype(FN, 150); s.word = {}; x = 0
    for k, tx, bg, fg in {'police': [('w', 'POLICE', '2456a8', 'f4f6f8')], 'taxi': [('w', 'HARBOUR CABS', '22262c', 'f0c64a')], 'van': [('w', 'COASTLINE JOINERY', '2f5673', 'f2f1ec')]}.get(b.n if not b.camper else '', []):
        wd = int(s.dc.textlength(tx, font=f)) + 70; s.dc.rectangle([x, 2048 - 190, x + wd, 2047], fill=(*[int(v * 255) for v in rgb(bg)], 255)); s.dc.text((x + 35, 2048 - 178), tx, font=f, fill=(*[int(v * 255) for v in rgb(fg)], 255)); s.word = (x / 4096, (2048 - 188) / 2048, wd / 4096, 186 / 2048, wd / 190); x += wd + 10
def shell(b, s, lod): # returns V, N, UV, F with chart uvs
    nq, m, gq, gm = ((52, 13, 34, 13), (16, 5, 11, 5))[lod]; L = b.L; V, F, U = [], [], []
    def grid(P, chart): # P: rows x cols x 3 (x >= 0 half). chart(row faces centre normal, points) -> uv
        R, C = P.shape[:2]; N = np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0)); N /= np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-12); return P, N
    out = []
    e = np.linspace(0, 1, nq); q = L * (.5 - .5 * np.cos(np.pi * e)) * .45 + L * e * .55; q = np.unique(np.r_[q, .012, .035, .075, L - .012, L - .035, L - .075]) if not lod else q; P = np.array([np.c_[b.sect(x, m), np.full(m + 5, x)] for x in q])
    # noses bulge
    for k, (row, sg) in enumerate(((P[0], -1), (P[-1], 1))):
        row = np.r_[[[0, row[0, 1], row[0, 2]]], row]
        c = np.array([0, (row[0, 1] + row[-1, 1]) / 2, row[0, 2]]); rings = np.array([[(p - c) * [r, r, 0] + c + [0, 0, sg * (.055 if not b.box or sg < 0 else .012) * (1 - r ** 2.2)] for p in row] for r in ((1, .93, .8, .6, .35, 0) if not lod else (1, .6, 0))]); out.append(('cap', rings if sg > 0 else rings[::-1]))
    out.append(('low', P)); e = np.linspace(0, 1, gq); q = b.q0 + (b.q1 - b.q0) * (e * .5 + .5 * (.5 - .5 * np.cos(np.pi * e))); G = np.array([b.gsect(x, gm) for x in q]); out.append(('top', G))
    if b.box: row = G[-1]; c = np.array([0, float(b.low(b.q1)) + .5, row[0, 2]]); base = np.r_[row, [[0, row[0, 1], row[0, 2]]], row[:1]]; out.append(('back', np.array([base, np.c_[base[:, 0] * .5, base[:, 1] * .5 + (row[0, 1] + .55) * .5, base[:, 2] + .01], np.repeat([[0, row[0, 1] + .55, row[0, 2] + .012]], len(base), 0)])))
    Vs, Ns, Us, Fs, Gs, n0 = [], [], [], [], [], 0
    for kind, P in out:
        R, C = P.shape[:2]; idx = np.arange(R * C).reshape(R, C); T = np.array([t for i in range(R - 1) for j in range(C - 1) for t in ((idx[i, j], idx[i, j + 1], idx[i + 1, j + 1]), (idx[i, j], idx[i + 1, j + 1], idx[i + 1, j]))]); X = P.reshape(-1, 3)
        fn = np.cross(X[T[:, 2]] - X[T[:, 0]], X[T[:, 1]] - X[T[:, 0]]); ar = np.linalg.norm(fn, axis=1); ok = ar > 1e-8; T, fn = T[ok], fn[ok]; cen = X[T].mean(1); ref = cen - [0, .72 if kind != 'top' else .9, 0]; ref[:, 2] = np.where(cen[:, 2] < b.L * .5, np.minimum(cen[:, 2] - b.L * .35, 0), np.maximum(cen[:, 2] - b.L * .65, 0)); fl = (fn * ref).sum(1) < 0
        if kind == 'low': up = (np.abs(fn[:, 1]) > np.linalg.norm(fn, axis=1) * .55) & (cen[:, 1] > .60); fl[up] = fn[up, 1] < 0 # anything lying flat up there faces the sky
        if kind == 'back' or (kind == 'cap'): sgn = np.sign(cen[:, 2] - b.L / 2); fl = fn[:, 2] * sgn < 0
        T[fl] = T[fl][:, ::-1]; fn[fl] *= -1; VN = np.zeros_like(X); [np.add.at(VN, T[:, k], fn) for k in range(3)]; ctr = np.abs(X[:, 0]) < 1e-6; VN[ctr, 0] = 0; VN /= np.maximum(np.linalg.norm(VN, axis=1, keepdims=True), 1e-12); fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-12)
        if kind == 'low': c = X[T].mean(1); keep = ~((c[:, 2] > b.q0 + .16) & (c[:, 2] < b.q1 - (.10 if b.box else .20)) & (c[:, 0] < b.wg(c[:, 2]) * .958 - .012 - (0 if b.box else .10) * smooth(b.q1 - .5, b.q1 - .2, c[:, 2])) & (c[:, 1] > b.low(c[:, 2]) - .10)); T, fn = T[keep], fn[keep]
        a = np.abs(fn) * [1.12, 1, 1]; dom = a.argmax(1); HF, HR = 1.0, (b.H + .04 if b.box else 1.14); c = X[T].mean(1); ch = np.where(dom == 0, 0, np.where(dom == 1, np.where(c[:, 2] < b.L / 2, 1, 2), np.where(c[:, 2] < b.L / 2, 3, 4)))
        if kind == 'low': tp = s.tl[1] + .015; cn = (lod == 0) & (ch == 2) & (fn[:, 1] < .86) & (c[:, 2] > b.L - .45) & (c[:, 1] < tp) & (np.abs(c[:, 0]) > b.W / 2 * (.50 if not b.box else .84)); ch = np.where(cn, np.where(np.abs(fn[:, 0]) > np.abs(fn[:, 2]), 0, 4), ch); cn = (lod == 0) & (ch == 1) & (c[:, 2] < .42) & (c[:, 1] < s.hl[1] + .075) & (np.abs(c[:, 0]) > b.W / 2 * .50); ch = np.where(cn, np.where(np.abs(fn[:, 0]) > np.abs(fn[:, 2]), 0, 3), ch) # the lamps go right round the corner
        if kind == 'low' and lod: ch = np.where((ch >= 3) & (fn[:, 1] > .22), ch - 2, ch) # big far-away triangles: keep the ledge out of the lamp paint
        if kind == 'top': ch = np.where((T % C).min(1) < 1 + (gm - 1) / 2, 0, 5)
        if kind == 'cap': ch = np.where(c[:, 2] < b.L / 2, 3, 4)
        if kind == 'back': ch = np.full(len(T), 4)
        for k in np.unique(ch):
            t = T[ch == k]; u, inv = np.unique(t, return_inverse=True); x = X[u]; w = np.abs(x[:, 0]); uv = [lambda: s.uv('side', x[:, 2], b.H + .04 - x[:, 1]), lambda: s.uv('hood', x[:, 2], w), lambda: s.uv('boot', x[:, 2] - (b.q1 - .45), w), lambda: s.uv('front', HF - x[:, 1], w), lambda: s.uv('rear', HR - x[:, 1], w), lambda: s.uv('roof', b.arc(np.repeat(q, gm + 1)[u]) if kind == 'top' else x[:, 2], w)][k](); t = inv.reshape(-1, 3)
            for sg in (1, -1): Vs.append(x * [sg, 1, 1] - [0, 0, b.L / 2]); Ns.append(VN[u] * [sg, 1, 1]); Us.append(uv); Fs.append((t if sg > 0 else t[:, ::-1]) + n0); n0 += len(u)
            if kind == 'top': Gs += [Fs[-2], Fs[-1]]
    return np.concatenate(Vs), np.concatenate(Ns), np.concatenate(Us), np.concatenate(Fs), np.concatenate(Gs)
# part kinds: 1 body paint, 2 plain colour, 3 bright metal, 4 rubber, 5 head lamp, 6 tail lamp, 7 number plate, 8 lettering
def top_at(b, x, q): P = b.sect(np.clip(q, .02, b.L - .02), 24)[5:]; return float(np.interp(-min(abs(x), P[0, 0]), -P[:, 0], P[:, 1]))
def parts(b, s, lod):
    m = Mesh(3); Z = lambda q: q - b.L / 2; W = b.W / 2; clad = b.d.get('clad', 0); k0 = '1b1d21'
    for c in b.ax: # wheel wells, and the lip round them
        n = 14 if not lod else 7; a = np.linspace(-.18, np.pi + .18, n); R = b.ra + .012; m.kind = 2
        for sg in (1, -1):
            xo = sg * (b.w(c) - .02); xi = sg * (W - .40); V = [(x, min(b.r + np.sin(t) * R, top_at(b, x, c + np.cos(t) * R) - .03), Z(c) + np.cos(t) * R) for x in (xo, xi) for t in a]; F = [q for i in range(n - 1) for q in ((i, i + 1, n + i + 1), (i, n + i + 1, n + i))]; F += [q[::-1] for q in F]; m.add(V, F, '15161a'); m.add([(xi, b.r, Z(c))] + V[n:], [q for i in range(1, n) for q in ((0, i, i + 1), (0, i + 1, i))], '121316')
            if not lod: m.kind = 2 if clad else 1; P = [(sg * (np.interp(b.r + np.sin(t) * (b.ra - .004), *zip(*[(y, x) for x, y in b.sect(np.clip(c + np.cos(t) * (b.ra - .004), .02, b.L - .02), 13)[:12]])) + .002), b.r + np.sin(t) * (b.ra - .004), Z(c) + np.cos(t) * (b.ra - .004)) for t in np.linspace(-.12, np.pi + .12, 24)]; m.tube(P, .013 if not clad else .020, TRIM, 6); m.kind = 2
    m.kind = 2; y = b.sill + .035; m.quad((-W + .08, y, Z(.25)), (W - .08, y, Z(.25)), (W - .08, y, Z(b.L - .25)), (-W + .08, y, Z(b.L - .25)), '121316'); m.quad((-W + .08, y, Z(b.L - .25)), (W - .08, y, Z(b.L - .25)), (W - .08, y, Z(.25)), (-W + .08, y, Z(.25)), '1f2126')
    zm = b.q0 + (.42 if not b.box else .40); ym = float(b.low(zm)) + (.075 if not b.box else .16)
    for sg in (1, -1): # mirrors
        x = b.w(zm); m.kind = 2; m.tube([(sg * (x - .06), ym - .055, Z(zm) + .02), (sg * (x + .07), ym - .03, Z(zm))], .016, k0, 5); m.kind = 1; m.box((sg * (x + .125), ym + .02, Z(zm)), (.175, .115 if not b.box else .24, .085), k0, .035); m.kind = 3; m.quad(*[(sg * (x + .125) + dx * (1 if sg < 0 else 1), ym + .02 + dy, Z(zm) + .0435) for dx, dy in (((-.065, -.040), (.065, -.040), (.065, .040), (-.065, .040)))][::-1], '8fa3b0'); m.kind = 2
    pw, ph = .52, .111; m.kind = 7; yf = b.sill + .235; rl = {'hatch': .725, 'city': .705, 'saloon': .775, 'estate': .735, 'sport': .715, 'suv': .815, 'van': .715, 'police': .735, 'taxi': .775}[b.n]
    m.quad((pw / 2, yf - ph / 2, Z(-.068)), (-pw / 2, yf - ph / 2, Z(-.068)), (-pw / 2, yf + ph / 2, Z(-.068)), (pw / 2, yf + ph / 2, Z(-.068)), 'f1f1ea', [(0, 1), (1, 1), (1, 0), (0, 0)]); zr = b.L + (.062 if not b.box else .022); m.quad((-pw / 2, rl - ph / 2, Z(zr)), (pw / 2, rl - ph / 2, Z(zr)), (pw / 2, rl + ph / 2, Z(zr)), (-pw / 2, rl + ph / 2, Z(zr)), 'f0c93a', [(0, 1), (1, 1), (1, 0), (0, 0)])
    if s.word: # lettering on both doors reads the right way round
        u, v, uw, vh, asp = s.word; q0, y0, hh, off = {'police': (2.02, .885, .085, .02), 'taxi': (2.02, .62, .115, .022), 'van': (3.55, 1.74, .20, .02)}[b.n]; m.kind = 8; ww = hh * asp
        for sg in (1, -1): x = sg * (b.w(q0) + (.004 if b.n != 'van' else -.035)); dz = ww / 2 * sg; m.quad((x, y0 - hh / 2, Z(q0) + dz), (x, y0 - hh / 2, Z(q0) - dz), (x, y0 + hh / 2, Z(q0) - dz), (x, y0 + hh / 2, Z(q0) + dz), 'ffffff', [(u, v + vh), (u + uw, v + vh), (u + uw, v), (u, v)])
    if b.n == 'police': ty = b.H + .015; m.kind = 2; m.box((0, ty + .012, Z(2.45)), (1.16, .03, .24), '22252b', .012); m.kind = 9; m.box((0, ty + .062, Z(2.45)), (1.12, .072, .21), '2f6fe0', .025); m.kind = 2
    if b.n == 'taxi': m.kind = 5; m.box((0, b.H + .085, Z(2.45)), (.46, .13, .15), 'f0c64a', .03); m.kind = 2; m.box((0, b.H + .01, Z(2.45)), (.36, .03, .10), '22252b', 0)
    if b.d.get('rail'): m.kind = 3; [m.tube([(sg * W * b.tum * .90, float(b.roof(q)) + (.035 if 0 < i < 8 else -.01), Z(q)) for i, q in enumerate(np.linspace(2.15, b.q1 - .62, 9))], .013, 'b7bdc4', 5) for sg in (1, -1)]; m.kind = 2
    if lod: # wheels stay put in the distance
        for c in b.ax:
            for sg in (1, -1): m.kind = 4; m.lathe([(.0, -.10), (b.r, -.10), (b.r, .10), (.0, .10)], '1b1c1f', 12, (sg * (b.w(c) - .125), b.r, Z(c)), False, 0); m.kind = 3; m.lathe([(b.r * .66, .101 if sg > 0 else -.101), (0, .108 if sg > 0 else -.108)][::1 if sg > 0 else -1], '9aa2aa', 10, (sg * (b.w(c) - .125), b.r, Z(c)), False, 0)
        return m
    m.kind = 3; [m.lathe([(.0, 0), (.030, 0), (.034, .01), (.030, .09), (.024, .09), (.024, .02), (0, .02)], '8d949b', 10, (sg * W * .62, b.sill + .10, Z(b.L - .02)), True, 2) for sg in ((1, -1) if b.n == 'sport' else (1,))]; m.kind = 2
    m.box((0, b.H - .01, Z(b.q1 - (.95 if not b.box else 3.0))), (.035, .05, .15), k0, .015) if b.n not in ('van',) else None
    # cabin: seats, dash, wheel on the right
    f = b.sill + .06; dq = b.q0 + (.62 if not b.box else .52); wy = float(b.low(dq)) - .06; sc, sd = '33383f', '3f464f'; fs = b.q0 + (1.30 if b.n != 'sport' else 1.22) - (.25 if b.box else 0); sy = f + (.22 if b.n != 'sport' else .13) + (.30 if b.box else .10 if clad else 0)
    m.box((0, wy - .10, Z(dq)), (b.W * .82, .26, .34), '24272d', .06); m.box((W * .42, wy + .045, Z(dq + .06)), (.34, .06, .16), '1b1d21', .025); m.box((0, wy + .02, Z(dq + .175)), (.26, .13, .012), '101a22', .01); m.kind = 5; m.quad((.11, wy - .025, Z(dq + .194)), (-.11, wy - .025, Z(dq + .194)), (-.11, wy + .065, Z(dq + .194)), (.11, wy + .065, Z(dq + .194)), '2e6f8f'); m.quad((-.11, wy - .025, Z(dq + .194)), (.11, wy - .025, Z(dq + .194)), (.11, wy + .065, Z(dq + .194)), (-.11, wy + .065, Z(dq + .194)), '2e6f8f'); m.kind = 2
    c = np.array([W * .42, wy + .045, Z(dq + .30)]); tl = np.radians(24); a = np.linspace(0, 2 * np.pi, 19)[:-1]; m.tube([c + [np.cos(t) * .185, np.sin(t) * .185 * np.cos(tl), np.sin(t) * .185 * -np.sin(tl)] for t in a], .0145, '17181b', 6, True); m.box(c + [0, -.005, -.01], (.13, .10, .03), '202227', .015); [m.tube([c, c + [np.cos(t) * .18, np.sin(t) * .18 * np.cos(tl), -np.sin(t) * .18 * np.sin(tl)]], .010, '2a2d33', 4) for t in (0, np.pi, -np.pi / 2)]; m.tube([c + [0, 0, -.02], c + [0, -.08, -.18]], .025, '202227', 5)
    def seat(x, q, w): m.box((x, sy + .05, Z(q)), (w, .17, .50), sc, .05); m.push(x, sy + .40, Z(q + .27), 0, 14); m.box((0, 0, 0), (w, .60, .14), sc, .05); m.box((0, 0, -.055), (w * .60, .50, .07), sd, .03); m.box((0, .385, .0), (w * .46 if w < .7 else .24, .16, .09), sc, .035); m.pop()
    [seat(sg * W * .42, fs, .50) for sg in (1, -1)]
    if not b.box and b.n != 'sport': q2 = min(fs + .92, b.ax[1] + .02); m.box((0, sy + .05, Z(q2)), (b.W * .72, .17, .48), sc, .05); m.push(0, sy + .36, Z(q2 + .28), 0, 18); m.box((0, 0, 0), (b.W * .72, .56, .13), sc, .05); [m.box((x, .33, 0), (.24, .13, .08), sc, .03) for x in (-.42, 0, .42)]; m.pop(); m.box((0, float(min(b.low(b.q1 - .05), b.low(b.q1 - .45))) - .085, Z(b.q1 - .32)), (b.W * .66, .03, .36), '24272d', .01)
    if b.box: m.box((0, 1.18, Z(2.12)), (b.W * .84, 1.8, .05), '2a2d33', 0)
    if b.camper: # pop-up roof, awning rolled on the side, a ladder and a spare wheel on the back
        m.kind = 2; m.box((0, b.H + .07, Z(3.35)), (1.52, .15, 2.55), 'efe6d0', .05); m.box((0, b.H + .02, Z(3.35)), (1.60, .05, 2.66), '2a2d33', .01); m.box((0, b.H + .17, Z(3.9)), (.52, .06, .52), '9fb2bc', .02); m.tube([(-b.W / 2 + .02, 2.17, Z(2.25)), (-b.W / 2 + .02, 2.17, Z(4.95))], .055, 'd9d4c8', 7)
        zb = Z(b.L) + .05 * np.sign(Z(b.L)); [m.tube([(x, .75, zb), (x, 2.20, zb)], .016, 'a9b0b5', 5) for x in (.46, .76)]; [m.tube([(.46, y, zb), (.76, y, zb)], .012, 'a9b0b5', 4) for y in (.9, 1.2, 1.5, 1.8, 2.1)]; m.lathe([(0, -.09), (.22, -.09), (.31, -.06), (.31, .06), (.22, .09), (0, .09)], '2b2d30', 18, (-.38, 1.22, zb + .06 * np.sign(zb)), True, 2)
    return m
def wheel(kind, lod=0): # radius 1 m scaled later: tyre .33, axle along X, outside +X
    m = Mesh(4); R = .33; n = 28; w = .105; m.kind = 4; rim = {'steel': .205, 'alloy': .225, 'sport': .245, 'tall': .225, 'van': .205}[kind]
    m.lathe([(rim, -w * .82), (rim + .035, -w * .98), (R - .030, -w), (R - .008, -w * .86), (R, -w * .62), (R, w * .62), (R - .008, w * .86), (R - .030, w), (rim + .035, w * .98), (rim, w * .82)], '1d1e21', n, (0, 0, 0), True, 0); [m.lathe([(R + .0004, x - .006), (R + .0004, x + .006)], '0b0b0d', n, (0, 0, 0), True, 0) for x in (-.035, 0, .035)]
    m.kind = 3; c = 'b9bfc6' if kind != 'steel' else '8e959c'; m.lathe([(rim - .012, -w * .80), (rim - .020, -.02), (rim - .016, w * .55), (rim, w * .84), (rim + .004, w * .88), (rim - .010, w * .86)][::-1], c, n, (0, 0, 0), True, 0); m.kind = 2; m.lathe([(rim - .018, .0), (.0, .0)], '17181b', n, (0, 0, 0), True, 0); m.kind = 3; m.lathe([(rim * .70, .008), (rim * .70, .016), (.05, .016)], '6f757c', 20, (0, 0, 0), False, 0)
    if kind in ('steel', 'van'):
        m.kind = 2 if kind == 'van' else 3; m.lathe([(rim - .012, w * .50), (rim * .80, w * .72), (rim * .55, w * .60), (rim * .34, w * .66), (rim * .30, w * .84), (0, w * .88)], 'a5abb2' if kind == 'steel' else '3a3d43', n, (0, 0, 0), True, 0); m.kind = 2; [m.box((w * .72, np.sin(a) * rim * .70, np.cos(a) * rim * .70), (.012, .030, .030), '17181b', 0) for a in np.arange(10 if kind == 'steel' else 8) * 2 * np.pi / (10 if kind == 'steel' else 8)]
    else:
        k = {'alloy': 5, 'sport': 10, 'tall': 6}[kind]
        for i in range(k):
            a = 2 * np.pi * i / k; tw = {'alloy': (.055,), 'sport': (.0,), 'tall': (.0,)}[kind]; twin = [(-1, tw[0]), (1, tw[0])] if kind == 'alloy' else [(0, 0)]
            for sg, o in twin:
                hw = {'alloy': .011, 'sport': .010, 'tall': .024}[kind]; P = []
                for r_, x_, ww in ((.030, .070, hw * 1.3), (rim * .55, .080, hw), (rim - .008, .074, hw * 1.25)): t = a + sg * o * (.45 + .75 * r_ / rim) * (1.0 if r_ > .05 else 2.2); d = np.array([0, np.sin(t), np.cos(t)]); e = np.array([0, np.cos(t), -np.sin(t)]); P.append([d * r_ + e * ww * z + [x_ - dx, 0, 0] for z, dx in ((-1, .022), (-.7, 0), (.7, 0), (1, .022))])
                P = np.array(P).reshape(-1, 3); F = [t for i_ in range(2) for j in range(3) for t in ((i_ * 4 + j, i_ * 4 + j + 1, i_ * 4 + j + 5), (i_ * 4 + j, i_ * 4 + j + 5, i_ * 4 + j + 4))]; F = np.array(F); fn = np.cross(P[F[:, 2]] - P[F[:, 0]], P[F[:, 1]] - P[F[:, 0]]); F[fn[:, 0] < -1e-9] = F[fn[:, 0] < -1e-9][:, ::-1]; m.add(P, F, c if kind != 'sport' else '3a3f47')
        m.lathe([(.052, .058), (.050, .080), (.030, .086), (0, .088)], c if kind != 'sport' else '3a3f47', 16, (0, 0, 0), True, 0); m.kind = 2; [m.lathe([(.007, .084), (.006, .090), (0, .091)], '26282d', 6, (0, np.sin(a) * .038, np.cos(a) * .038), True, 0) for a in np.arange(5) * 2 * np.pi / 5]
    return m
def build(n):
    b = Body(n, D[n]); s = Sheet(b); paint(b, s); s.c.resize((2048, 1024), Image.LANCZOS).save(OUT + n + '.png'); s.m.resize((1024, 512), Image.LANCZOS).save(OUT + n + '_m.png'); o = {}
    for lod in (0, 1):
        V, N, U, F, G = shell(b, s, lod); m = parts(b, s, lod); pV, pN, pC, pU, pK, pF = m.arrays(); nv = len(V); AV, AN = np.r_[V, pV], np.r_[N, pN]; AF = np.r_[F, pF + nv]; A = shade(AV, AN, AF, None, 30 if not lod else 16, 1.0); A = .18 + .82 * A; A[:nv] = np.maximum(A[:nv], .42)
        o['a%d' % lod] = (AV, AN, np.r_[np.ones((nv, 3)), pC], A, np.r_[U, pU], np.r_[np.zeros((nv, 2)), pK], AF)
        if not lod: u, inv = np.unique(G, return_inverse=True); o['g0'] = (V[u], N[u], np.ones((len(u), 3)), np.ones(len(u)), U[u], np.zeros((len(u), 2)), inv.reshape(-1, 3))
    print('OK', n, 'px/m', s.k, 'tris', len(F), len(pF), flush=True); d = D[n]; return n, o, dict(L=b.L, W=b.W, H=b.H, r=b.r, ra=b.ra, f=b.ax[0] - b.L / 2, b=b.ax[1] - b.L / 2, tw=float(b.w(b.ax[0])) - .125, seat=[b.W / 2 * .42, b.sill + .06 + (.22 if n != 'sport' else .13) + (.30 if b.box else .10 if d.get('clad') else 0) + .14, b.q0 + (1.30 if n != 'sport' else 1.22) - (.25 if b.box else 0) - b.L / 2])
def wb(k):
    o = {}; m = wheel(k); V, N, C, U, K, F = m.arrays(); o['a0'] = (V, N, C, np.clip(.55 + .45 * np.hypot(V[:, 1], V[:, 2]) / .33, 0, 1), U, K, F); return 'wheel_' + k, o, None
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); from concurrent.futures import ProcessPoolExecutor
    if len(sys.argv) > 1: [build(n) for n in sys.argv[1:]]; sys.exit()
    with ProcessPoolExecutor(3) as ex: R = list(ex.map(build, list(D))) + list(ex.map(wb, ['steel', 'alloy', 'sport', 'tall', 'van']))
    f = ImageFont.truetype(FN, 58); g = Image.new('L', (36 * 40, 64)); dd = ImageDraw.Draw(g); [dd.text((i * 40 + 20 - dd.textlength(c, font=f) / 2, 0), c, font=f, fill=255) for i, c in enumerate('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789')]; g.save(OUT + 'glyphs.png')
    pack({n: o for n, o, _ in R}, H + '/../../../assets/street/cars.bin'); json.dump({n: i for n, _, i in R if i}, open(OUT + 'cars.json', 'w'))
