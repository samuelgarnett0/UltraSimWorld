"""Townsfolk clothes cut like the lead's: pattern pieces with placed folds, seams, pockets and inked creases.
One drawing per garment (R second colour, G shade, B third colour) shared by both sexes. python tailor.py [names]"""
import sys, os; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); sys.path.insert(0, HERE + '/hero')
import numpy as np
from geo import ss, g, sp, cat, lerpk
from cloth2 import strokes, nrm, away, metric
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
from scipy.ndimage import gaussian_filter, map_coordinates, gaussian_filter1d
R = lambda *v: np.array(v, float); PI = np.pi; OUT = '/home/user/art/out/'; FONT = '/home/user/art/fonts/anton.ttf'; S = 1024
A, B2, WHITE, DARK, METAL, LG, SK = 0, 1, 2, 3, 4, 5, 9
BN = ["hips", "spine", "chest", "neck", "head", "ua_r", "fa_r", "ha_r", "ua_l", "fa_l", "ha_l", "th_r", "sh_r", "ft_r", "th_l", "sh_l", "ft_l", "cl_r", "cl_l", "f1_r", "f2_r", "t1_r", "t2_r", "f1_l", "f2_l", "t1_l", "t2_l", "to_r", "to_l"]; IX = {b: i for i, b in enumerate(BN)}
CORE = dict(male=dict(
        x=[(.50, .150), (.80, .150), (.88, .149), (.95, .142), (1.02, .128), (1.10, .117), (1.18, .122), (1.26, .136), (1.34, .147), (1.385, .150), (1.415, .145), (1.440, .121), (1.462, .083), (1.490, .054)],
        f=[(.50, .100), (.80, .106), (.88, .114), (.95, .121), (1.02, .115), (1.10, .108), (1.18, .107), (1.26, .111), (1.33, .106), (1.39, .086), (1.425, .070), (1.455, .060), (1.490, .052)],
        b=[(.50, .070), (.80, .074), (.88, .085), (.95, .083), (1.02, .064), (1.10, .060), (1.18, .074), (1.26, .087), (1.34, .097), (1.40, .092), (1.44, .080), (1.465, .064), (1.490, .048)]),
    female=dict(
        x=[(.50, .160), (.80, .160), (.88, .159), (.95, .153), (1.02, .138), (1.10, .113), (1.16, .103), (1.24, .110), (1.32, .123), (1.385, .131), (1.415, .126), (1.440, .102), (1.462, .071), (1.490, .047)],
        f=[(.50, .100), (.80, .102), (.88, .104), (.95, .109), (1.02, .110), (1.10, .107), (1.18, .116), (1.26, .127), (1.32, .119), (1.38, .091), (1.42, .072), (1.45, .060), (1.490, .054)],
        b=[(.50, .070), (.80, .078), (.88, .099), (.95, .104), (1.02, .080), (1.10, .056), (1.18, .052), (1.26, .064), (1.34, .077), (1.40, .078), (1.44, .070), (1.465, .060), (1.490, .046)]))
JO = dict(male=(.1556, 1.408, .004, .083, .086, .088), female=(.1288, 1.408, .004, .081, .085, .086)); ABD = np.radians(42.)
class Fig:
    def __init__(s, sex): s.sex = sex; s.c = CORE[sex]; s.j = JO[sex]; s.fem = sex == 'female'
    def arm(s, k): # shoulder, elbow, wrist in the cutting pose
        x, y, z = s.j[:3]; d = R(k * np.sin(ABD), -np.cos(ABD), 0); return R(k * x, y, z), R(k * x, y, z) + d * .262, R(k * x, y, z) + d * .512
    def shell(s, ease=.012, hang=.5, y0=.45, extra=None): # how the cloth stands off the body at each height
        ys = np.linspace(1.49, y0, 240); o = {}
        for d in 'xfb':
            c = lerpk(ys, s.c[d]); e = ease if np.isscalar(ease) else lerpk(ys, ease); t = c + e * (1. if d != 'f' else .75); m = ys < 1.30; r = t.copy(); r[m] = np.maximum.accumulate(np.r_[t[~m][-1:] if d != 'x' else [0], t[m]])[1:]; t = t + (r - t) * hang; t = np.maximum(t, c + .006)
            if extra and d in extra: t = t + lerpk(ys, extra[d])
            o[d] = gaussian_filter1d(t, 3)
        return Shell(ys, o)
class Shell:
    def __init__(s, ys, o): s.ys = ys; s.o = o; s.e = .88
    def __call__(s, y, d): return np.interp(-np.asarray(y, float), -s.ys, s.o[d])
    def at(s, y, th, off=0.): # th 0 = front centre, +pi/2 = the wearer's right
        y, th = np.broadcast_arrays(np.asarray(y, float), np.asarray(th, float)); sn, c = np.sin(th), np.cos(th); x = (s(y, 'x') + off) * sp(sn, s.e); z = np.where(c > 0, -(s(y, 'f') + off), s(y, 'b') + off) * np.abs(c) ** s.e; return np.stack([x, y, z], -1)
class Cv: # R second colour, G shade, B third colour, H height; metres on the cloth
    def __init__(s, w, h, ppm=1500):
        s.w, s.h, s.k = w, h, ppm * 1.5; s.sz = (max(8, int(w * s.k)), max(8, int(h * s.k))); s.c = [Image.new('L', s.sz, v) for v in (0, 128, 0)]; s.d = [ImageDraw.Draw(i) for i in s.c]; s.H = Image.new('F', s.sz, 0.); s.dh = ImageDraw.Draw(s.H); s.soft_ = []
    def P(s, p, sm=0): p = np.asarray(p, float); p = cat(np.c_[p, 0 * p[:, 0]], sm)[:, :2] if sm else p; return [(float(x * s.k), float(y * s.k)) for x, y in p]
    def fill(s, p, col=1, h=None, sm=0, sh=None): # col 0 base, 1 second, 2 third
        q = s.P(p, sm); s.d[0].polygon(q, fill=255 if col == 1 else 0); s.d[2].polygon(q, fill=255 if col == 2 else 0)
        if sh is not None: s.d[1].polygon(q, fill=sh)
        if h is not None: s.dh.polygon(q, fill=float(h))
    def tone(s, p, v, sm=0): s.d[1].polygon(s.P(p, sm), fill=v) # flat drawn shade
    def soft(s, p, v, blur=.012, sm=0): s.soft_.append((s.P(p, sm), v, blur)) # shade with a faded edge
    def ink(s, p, w=.0016, v=14, sm=0, h=None): q = s.P(p, sm); s.d[1].line(q, fill=v, width=max(1, round(w * s.k)), joint='curve'); h is not None and s.dh.line(q, fill=float(h), width=max(1, round(w * 1.6 * s.k)))
    def band(s, p, w, col=1, sm=0, h=None): # ribbon of colour with inked edges
        q = s.P(p, sm); s.d[1].line(q, fill=14, width=max(1, round((w + .0030) * s.k)), joint='curve'); s.d[1].line(q, fill=128, width=max(1, round(w * s.k)), joint='curve'); [s.d[c].line(q, fill=255 if col == i + 1 else 0, width=max(1, round(w * s.k)), joint='curve') for i, c in enumerate((0, 2))]; h is not None and s.dh.line(q, fill=float(h), width=max(1, round(w * s.k)))
    def seam(s, p, off=.0055, w=.0013, sm=0, two=False): # a seam with its row of stitching beside it
        s.ink(p, w, 26, sm); s.stitch(shift(p, off, sm)); two and s.stitch(shift(p, -off, sm))
    def stitch(s, p, w=.0011, on=.0042, off=.0026, v=70, sm=0):
        p = np.asarray(cat(np.c_[np.asarray(p, float), 0 * np.asarray(p, float)[:, 0]], sm)[:, :2] if sm else p, float); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; x = 0
        while x < L[-1] - on: s.d[1].line([(float(np.interp(u, L, p[:, 0]) * s.k), float(np.interp(u, L, p[:, 1]) * s.k)) for u in (x, x + on)], fill=v, width=max(1, round(w * s.k))); x += on + off
    def button(s, x, y, r=.0058, col=2, v=128): e = lambda q: [(x + np.cos(t) * q, y + np.sin(t) * q) for t in np.linspace(0, 6.283, 22)]; s.tone(e(r * 1.28), 14); s.fill(e(r), col, .0022, sh=v); s.tone(e(r * .42), 60)
    def pocket(s, p, h=.0016, col=0, st=.0055): s.fill(p, col, h); s.ink(list(p) + [p[0]], .0015, 18); c = np.mean(p, 0); q = [tuple(c + (np.array(a) - c) * (1 - st / np.linalg.norm(np.array(a) - c))) for a in p]; s.stitch(q + [q[0]])
    def ribs(s, x0, x1, y0, y1, p=.0065, v=74, h=.0009): # knitted rib, running along the cloth
        s.ink([(x0, y0), (x1, y0)], .0014, 34); x = x0
        while x < x1: s.d[1].line(s.P([(x, y0), (x, y1)]), fill=v, width=max(1, round(p * .34 * s.k))); s.dh.line(s.P([(x + p / 2, y0), (x + p / 2, y1)]), fill=float(h), width=max(1, round(p * .5 * s.k))); x += p
    def text(s, x, y, t, sz, col=2, rot=0, sq=1.15, flip=True):
        f = ImageFont.truetype(FONT, max(6, int(sz * s.k))); b = f.getbbox(t); im = Image.new('L', (b[2] - b[0] + 6, b[3] - b[1] + 6)); ImageDraw.Draw(im).text((3 - b[0], 3 - b[1]), t, font=f, fill=255); im = im.resize((max(1, int(im.width * sq)), im.height), Image.LANCZOS).rotate(rot, expand=True); im = im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im; o = (int(x * s.k - im.width / 2), int(y * s.k - im.height / 2)); [s.c[c].paste(255 if col == i + 1 else 0, (*o, o[0] + im.width, o[1] + im.height), im) for i, c in enumerate((0, 2))]
    def relief(s, X, Y): H = gaussian_filter(np.asarray(s.H), .0011 * s.k); return map_coordinates(H, [np.clip(Y * s.k, 0, s.sz[1] - 1), np.clip(X * s.k, 0, s.sz[0] - 1)], order=1)
def shift(p, d, sm=0): p = np.asarray(p, float); p = cat(np.c_[p, 0 * p[:, 0]], sm)[:, :2] if sm else p; t = np.gradient(p, axis=0); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9); return np.c_[p[:, 0] - t[:, 1] * d, p[:, 1] + t[:, 0] * d]
class Cloth: # one pattern piece
    def __init__(s, P, wrap, cen, ppm=1500): s.P = np.asarray(P, float); s.wrap = wrap; s.cen = cen; s.X, s.Y, s.Lx, s.Ly = metric(s.P, False); s.cv = Cv(s.Lx, s.Ly, ppm); s.S = []; s.D = 0; s.k = 1.; s.amp = 1.; s.line = 1.
    def nn(s): Q = s.P[:, :-1] if s.wrap else s.P; n = away(Q, nrm(Q, s.wrap), s.cen[:, :-1] if s.wrap else s.cen); return np.concatenate([n, n[:, :1]], 1) if s.wrap else n
    def finish(s):
        D = strokes(s.X, s.Y, s.S, s.Lx if s.wrap else None) * s.k * GEO if s.S else np.zeros(s.X.shape)
        if s.wrap: D[:, -1] = D[:, 0]
        D = D + s.cv.relief(s.X, s.Y) + s.D; s.P = s.P + s.nn() * (D * s.amp)[..., None]; s.N = s.nn(); return s
    def art(s): # the drawing, with every fold inked along its sharp side and shaded in its valley
        cv = s.cv; w, h = cv.sz
        if s.S:
            gx, gy = np.meshgrid(np.linspace(0, cv.w, max(8, int(cv.w / .0028))), np.linspace(0, cv.h, max(8, int(cv.h / .0028)))); D = strokes(gx, gy, s.S, s.Lx if s.wrap else None) * s.k; V = gaussian_filter(D, 3.4, mode=('nearest', 'wrap' if s.wrap else 'nearest')) - D; sh = np.clip(V / .0042, 0, 1) ** 1.1 * 52; hi = np.clip(-V / .0050, 0, 1) * 9; m = Image.fromarray((sh - hi).astype('f4')).resize((w, h), Image.BICUBIC); G = np.asarray(cv.c[1]).astype('f4'); cv.c[1] = Image.fromarray(np.clip(G - np.asarray(m) * np.clip(G / 128, 0, 1), 0, 255).astype('u1')); d = ImageDraw.Draw(cv.c[1])
            for q in s.S:
                p, W, H = q[:3]; sd = q[3] if len(q) > 3 else 1; H = H * s.k
                if H < .0055: continue
                C = cat([(a, b, 0) for a, b in p], 40)[:, :2]; C = C[4:31]; C = shift(C, -sd * W * .62); t = np.linspace(0, 1, len(C)); ww = np.sin(PI * np.clip(t * .86 + .10, 0, 1)) ** .8 * min(H / .012, 1.15) * .0021 * s.line
                for off in ((0,) if not s.wrap else (-s.Lx, 0, s.Lx)):
                    for (x, y), r in zip(cat(np.c_[C, 0 * t], 150)[:, :2], np.interp(np.linspace(0, 1, 150), t, ww)): r_ = r * cv.k / 2; x_ = (x + off) * cv.k; r_ > .25 and d.ellipse([x_ - r_, y * cv.k - r_, x_ + r_, y * cv.k + r_], fill=30)
        for q, v, b in cv.soft_: m = Image.new('L', (w, h), 0); ImageDraw.Draw(m).polygon(q, fill=255); m = m.resize((w // 4 + 1, h // 4 + 1)).filter(ImageFilter.GaussianBlur(b * cv.k / 4)).resize((w, h)); cv.c[1] = Image.composite(Image.eval(cv.c[1], lambda x: x * v // 128), cv.c[1], m)
        return Image.merge('RGB', cv.c)
# ------------------------------------------------------------------ weights: the lead's, on these joints
def W0(n): return np.zeros((n, len(BN)), 'f4')
def torso(F, P):
    w = W0(len(P)); y = P[:, 1]; a = ss(.98, 1.07, y); b = ss(1.12, 1.22, y); w[:, 0] = 1 - a; w[:, 1] = a * (1 - b); w[:, 2] = b; wd = F.j[0] / .158
    for s, k in (('r', 1), ('l', -1)): Sh = F.arm(k)[0]; u = (P - Sh) @ R(k * np.sin(ABD), -np.cos(ABD), 0); x = P[:, 0] * k / wd; f = ss(-.06, .085, u) * ss(1.258, 1.393, y) * ss(.09, .155, x); c = ss(.03, .12, x) * ss(1.32, 1.43, y) * .45 * (1 - f); w *= (1 - f - c)[:, None]; w[:, IX['ua_' + s]] += f; w[:, IX['cl_' + s]] += c
    return w
def hang(F, P, w, top=.93, low=.72, q=.80): # cloth below the hips goes with the thighs
    y = P[:, 1]; t = ss(top, low, y) * q; r = ss(-.055, .055, P[:, 0]); w = w * (1 - t[:, None]); w[:, IX['th_r']] += t * r; w[:, IX['th_l']] += t * (1 - r); return w
def armw(F, P, k, t=None):
    s = 'r' if k > 0 else 'l'; w = W0(len(P)); Sh, E, H = F.arm(k); d = (H - E) / np.linalg.norm(H - E); f = ss(-.045, .045, (P - E) @ d); w[:, IX['ua_' + s]] = 1 - f; w[:, IX['fa_' + s]] = f
    if t is not None: a = ss(0, .20, t)[:, None]; w = torso(F, P) * (1 - a) + w * a
    return w
def legw(P, k):
    s = 'r' if k > 0 else 'l'; w = W0(len(P)); y = P[:, 1]; h = ss(.835, .975, y); m = ss(.045, .0, P[:, 0] * k) * ss(.77, .85, y); h = np.maximum(h, m * .75); b = 1 - ss(.445, .545, y); f = (1 - ss(.09, .130, y)) * .5; w[:, 0] = h; w[:, IX['th_' + s]] = (1 - h) * (1 - b); w[:, IX['sh_' + s]] = (1 - h) * b * (1 - f); w[:, IX['ft_' + s]] = (1 - h) * b * f; return w
def one(P, **k): w = W0(len(P)); [w.__setitem__((slice(None), IX[b]), v) for b, v in k.items()]; return w
# ------------------------------------------------------------------ pieces
class Garment:
    def __init__(s, F): s.F = F; s.parts = []; s.shared = {}
    def add(s, c, wf, slots=(A, B2, WHITE), kind=0, uvof=None, roll=(), cols=2, rows=2, ao=1., deep=.030, ride=0.): # roll: which ends turn inwards. ride: lies on whatever is already there, this far off it
        c.finish(); ride and s.over(c, ride); s.parts.append(dict(c=c, wf=wf, sl=slots, kind=kind, uvof=uvof, roll=roll, st=(rows, cols), ao=ao, deep=deep)); return c
    def over(s, c, gap): # a lapel or collar never sinks into the cloth below it
        import trimesh; from scipy.ndimage import gaussian_filter, maximum_filter; V, T, n0 = [], [], 0
        for p in s.parts:
            if p['kind'] == 5: continue
            q = p['c'].P; r, m = q.shape[:2]; i = np.arange(r * m).reshape(r, m); a, b, e, d = i[:-1, :-1].ravel(), i[:-1, 1:].ravel(), i[1:, 1:].ravel(), i[1:, :-1].ravel(); V.append(q.reshape(-1, 3)); T.append(np.r_[np.c_[a, b, e], np.c_[a, e, d]] + n0); n0 += r * m
        if not V: return
        M = trimesh.Trimesh(np.concatenate(V), np.concatenate(T), process=False); P = c.P.reshape(-1, 3); N = c.N.reshape(-1, 3); N = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); O = P - N * .012; loc, ir, _ = M.ray.intersects_location(O, N, multiple_hits=True); t = np.full(len(P), -1.); h = np.einsum('ij,ij->i', loc - O[ir], N[ir]) if len(loc) else np.zeros(0); ok = h < .034; np.maximum.at(t, ir[ok], h[ok]); up = np.where(t >= 0, np.maximum(t - .012 + gap, 0), 0).reshape(c.P.shape[:2]); up = np.maximum(gaussian_filter(maximum_filter(up, 5), 1.6, mode='nearest'), up * .9); c.P = c.P + c.N * up[..., None]
    def mesh(s, rects):
        o = dict(V=[], N=[], UV=[], W=[], T=[], a=[], b=[], c=[], ao=[], kind=[]); n0 = 0; i = 0
        for p in s.parts:
            c = p['c']; x, y, w, h = rects[p['uvof'] if p['uvof'] is not None else p['id']]; r, m = c.P.shape[:2]; I = np.unique(np.r_[np.arange(0, r, p['st'][0]), r - 1]); J = np.unique(np.r_[np.arange(0, m, p['st'][1]), m - 1]); V, N = c.P[np.ix_(I, J)], c.N[np.ix_(I, J)]; U = np.stack([(x + .5 + c.X[np.ix_(I, J)] / c.Lx * (w - 1)) / S, (y + .5 + c.Y[np.ix_(I, J)] / c.Ly * (h - 1)) / S], -1); q = np.full(V.shape[:2], float(p['ao'])); W = p['wf'](c.P[np.ix_(I, J)].reshape(-1, 3), np.repeat(I / (r - 1), len(J))).reshape(len(I), len(J), -1)
            for e in p['roll']: # turned hem: the edge goes round and back up inside
                a, b = (0, 1) if e == 't' else (-1, -2); d = V[a] - V[b]; d /= np.maximum(np.linalg.norm(d, axis=-1, keepdims=True), 1e-9); n = N[a]; dp = p['deep']; X = [V[a] + d * .0025 - n * .0030, V[a] - n * .0065, V[a] - n * .0095 - d * dp]; M = [(d * .8 + n * .4), -n, -n]; f = (lambda Z, z: np.concatenate([z[::-1], Z])) if e == 't' else (lambda Z, z: np.concatenate([Z, z])); V = f(V, np.array(X)); N = f(N, np.array(M)); U = f(U, np.repeat(U[a][None], 3, 0)); W = f(W, np.repeat(W[a][None], 3, 0)); q = f(q, np.repeat(R(.85, .5, .12)[:, None], len(J), 1))
            r_, m_ = V.shape[:2]; id_ = np.arange(r_ * m_).reshape(r_, m_); a_, b_, c_, d_ = id_[:-1, :-1].ravel(), id_[:-1, 1:].ravel(), id_[1:, 1:].ravel(), id_[1:, :-1].ravel(); T = np.r_[np.c_[a_, b_, c_], np.c_[a_, c_, d_]]; V = V.reshape(-1, 3); N = N.reshape(-1, 3); fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); T = T[np.linalg.norm(fn, axis=1) > 1e-10]; fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); T = T if (fn * N[T].sum(1)).sum() > 0 else T[:, ::-1]
            k = len(V); o['V'].append(V); o['N'].append(N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)); o['UV'].append(U.reshape(-1, 2)); o['W'].append(W.reshape(k, -1)); o['T'].append(T + n0); n0 += k; [o[z].append(np.full(k, v)) for z, v in zip('abc', p['sl'])]; o['ao'].append(q.ravel()); o['kind'].append(np.full(k, p['kind']))
        return {k: np.concatenate(v) for k, v in o.items()}
def sheet(gm, name): # shelf-packs the drawings into one square
    own = [(i, p) for i, p in enumerate(gm.parts) if p['uvof'] is None]
    for i, p in enumerate(gm.parts): p['id'] = i
    sz = {i: (p['c'].Lx, p['c'].Ly) for i, p in own}; ppm = 1500.
    while True:
        x = y = 3; row = 0; rc = {}; ok = True
        for i in sorted(sz, key=lambda i: -sz[i][1]):
            w, h = [max(4, round(v * ppm)) for v in sz[i]]
            if w > S - 6: ok = False; break
            if x + w + 3 > S: x = 3; y += row + 6; row = 0
            if y + h + 3 > S: ok = False; break
            rc[i] = (x, y, w, h); x += w + 6; row = max(row, h)
        if ok: break
        ppm *= .97
    im = Image.new('RGB', (S, S), (0, 128, 0))
    for i, p in own:
        x, y, w, h = rc[i]; t = np.asarray(p['c'].art().resize((w, h), Image.BOX)); im.paste(Image.fromarray(np.pad(t, ((3, 3), (3, 3), (0, 0)), 'edge')), (x - 3, y - 3))
    return rc, im, ppm
JIT = np.random.default_rng(3)
def trunk(F, sh, hem, top=1.476, op=None, m=176, n=None, drop=0., dip=0., ppm=1500, hemf=None): # front in the middle of the cloth when closed; opens down the front when op is given
    n = n or int((top - hem) / .0052); ys = np.linspace(top, hem, n); P = np.zeros((n, m, 3)); TH = np.zeros((n, m))
    for i, y in enumerate(ys):
        th = np.linspace(-PI, PI, m) if op is None else np.linspace(op(y), 2 * PI - op(y), m); TH[i] = th; Y = y - drop * ss(top - .10, top, y) * np.cos(th).clip(0, 1) ** 1.6 + dip * ss(top - .08, top, y) * (-np.cos(th)).clip(0, 1); Y = Y + (hemf(th) * ss(hem + .16, hem, y) if hemf else 0); P[i] = sh.at(Y, th)
    c = Cloth(P, op is None, np.broadcast_to(R(0, 0, -.01), P.shape) * [1, 0, 1] + P * [0, 1, 0], ppm); c.ys = ys; c.op = op; c.sh = sh
    def xy(pts, k=1): # (angle from the front centre, height) -> cloth metres; k -1 mirrors
        o = []
        for t, y in pts:
            t = t * k; i = float(np.interp(-y, -ys, np.arange(n)))
            if op is None: u = (t + PI) / (2 * PI)
            else: t = t if t > 0 else t + 2 * PI; a = op(y); u = np.clip((t - a) / (2 * PI - 2 * a), 0, 1)
            o.append((float(np.interp(u * (m - 1), np.arange(m), c.X[0])), float(np.interp(i, np.arange(n), c.Y[:, 0]))))
        return o
    c.xy = xy; c.hem = hem; return c
TUCK = [(.94, .000), (1.00, .001), (1.035, .012), (1.10, .018), (1.3, .014), (1.49, .012)] # shirts that go inside the waistband
def folds_soft(c, k=1., seed=0, waist=1.0, tuck=False): # tees, jumpers, shirts: pulls from the armpit, slack at the waist
    r = np.random.default_rng(seed); j = lambda v, a=.10: v * r.uniform(1 - a, 1 + a); h = c.hem; E = 2.2e9
    for s in (1, -1):
        q = lambda p: c.xy([(t, max(y, h + .004) if y < 1.2 else y) for t, y in p], s); d = -s; z = (0 if s > 0 else .012)
        F = [([(1.20, 1.330 - z), (.92, 1.268), (.62, 1.205), (.34, 1.160)], .0140, .0105, d), ([(1.26, 1.285 + z), (1.02, 1.215), (.74, 1.150)], .0135, .0092, d), ([(1.95, 1.325 + z), (2.24, 1.262), (2.58, 1.205)], .0140, .0100, -d), ([(1.86, 1.270 - z), (2.08, 1.190), (2.30, 1.125)], .0130, .0085, -d),
             ([(1.40, 1.120 + z), (1.05, 1.088), (.66, 1.074), (.30, 1.082)], .0115, .0088 * waist, d), ([(1.52, 1.074), (1.14, 1.046 + z), (.74, 1.040), (.40, 1.056)], .0115, .0095 * waist, d), ([(1.72, 1.112 - z), (2.10, 1.082), (2.52, 1.074)], .0115, .0090 * waist, -d), ([(1.62, 1.054), (2.02, 1.030 + z), (2.44, 1.040)], .0110, .0085 * waist, -d)]
        if h < .95: F += [([(1.28, 1.010), (1.20, .955), (1.12, h - .02)], .0120, .0080, d, .020), ([(.70, .995 - z), (.74, .950), (.78, h - .02)], .0115, .0062, -d, .018), ([(1.90, 1.005), (1.98, .950), (2.06, h - .02)], .0125, .0080, -d, .021), ([(2.60, .990), (2.62, .945), (2.66, h - .02)], .0115, .0060, d, .018)]
        c.S += [(q(p[0]), j(p[1]), j(p[2], .16) * k, *p[3:]) for p in F]
    c.S += [(c.xy([(2.62 * s, 1.36), (2.84 * s, 1.27), (2.98 * s, 1.17)]), .015, .0052 * k, s) for s in (1, -1)]
def folds_coat(c, k=1., seed=0): # heavier cloth, longer lines
    r = np.random.default_rng(seed); j = lambda v, a=.10: v * r.uniform(1 - a, 1 + a); h = c.hem; long_ = h < .75
    for s in (1, -1):
        z = 0 if s > 0 else .010; q = lambda p: c.xy([(t, max(y, h + .004)) for t, y in p], s); d = s if c.op else -s
        F = [([(1.38, 1.330 - z), (1.10, 1.268), (.84, 1.196), (.66, 1.140)], .0145, .0125, d), ([(1.46, 1.292), (1.24, 1.208 + z), (1.04, 1.110)], .0140, .0105, d), ([(1.72, 1.330 + z), (2.02, 1.268), (2.36, 1.208), (2.62, 1.172)], .0150, .0125, -d), ([(1.64, 1.288), (1.86, 1.194), (2.06, 1.094 - z)], .0140, .0108, -d),
             ([(.86, 1.112), (1.14, 1.084 + z), (1.50, 1.080), (1.80, 1.104)], .0110, .0092, d), ([(1.24, 1.052 - z), (1.62, 1.032), (2.02, 1.042), (2.30, 1.070)], .0115, .0096, d), ([(1.88, 1.130), (2.26, 1.106 + z), (2.68, 1.110)], .0110, .0084, -d)]
        e = h - .03; F += [([(1.10, 1.045), (1.06, (1.045 + e) / 2), (1.02, e)], .0145, .0115, d, .036 if long_ else .030), ([(1.52, 1.025), (1.50, (1.02 + e) / 2), (1.47, e)], .0145, .0125, d, .038 if long_ else .032), ([(1.95, 1.035), (2.02, (1.03 + e) / 2), (2.08, e)], .0145, .0130, -d, .040 if long_ else .034), ([(2.42, 1.050), (2.50, (1.05 + e) / 2), (2.56, e)], .0140, .0112, -d, .034)]
        c.S += [(q(p[0]), j(p[1]), j(p[2], .16) * k, *p[3:]) for p in F]
    c.S += [(c.xy([(2.60 * s, 1.35), (2.82 * s, 1.25), (2.96 * s, 1.14)]), .016, .0055 * k, s) for s in (1, -1)]
SLV = dict(slim=(.0470, .0525, .0400, .0375, .0300, .0310), mid=(.0495, .0560, .0435, .0430, .0350, .0360), loose=(.0535, .0605, .0490, .0480, .0390, .0400), bulk=(.0600, .0675, .0585, .0575, .0465, .0475))
GEO = .42 # folds are mostly drawn; only this much of their height is really there
def sleeve(gm, sh, k=1, L=.985, fit='mid', cuff=None, puff=0., ppm=1500, amp=1., n=None, m=61, seed=0, flare=0.): # 0 outside, 90 front, 180 inside
    F = gm.F; fm = .90 if F.fem else 1.; n = n or max(28, int(L * 108)); Sh, E, W = F.arm(k); d = (W - Sh) / np.linalg.norm(W - Sh); C = cat([Sh - d * .012, (Sh + E) / 2 + R(0, 0, .002), E + R(0, 0, .006), (E + W) / 2 + R(0, 0, .001), W - d * .004], 200); C = np.stack([np.interp(np.linspace(0, L, n), np.linspace(0, 1, 200), C[:, i]) for i in range(3)], 1); t = np.linspace(0, L, n); D_ = np.gradient(C, axis=0); D_ /= np.linalg.norm(D_, axis=1, keepdims=True); f = np.tile(R(0, 0, -1.), (n, 1)); f -= D_ * (f * D_).sum(1, keepdims=True); f /= np.linalg.norm(f, axis=1, keepdims=True); o = np.cross(D_, f); o *= np.sign(o[0] @ R(k, 0, 0))
    a0, b0, a1, b1, a2, b2 = [v * fm for v in SLV[fit]]; ph = np.linspace(0, 2 * PI, m); a = lerpk(t, [(0, a0), (.14, a0), (.35, (a0 + a1) / 2), (.50, a1), (.64, a1 * 1.01), (.80, (a1 + a2) / 2), (1, a2)]) + flare * ss(L * .5, L, t); b = lerpk(t, [(0, b0), (.14, b0 * .97), (.35, (b0 + b1) / 2), (.50, b1), (.64, b1 * 1.02), (.80, (b1 + b2) / 2), (1, b2)]) + flare * ss(L * .5, L, t)
    if puff: q = ss(L - .22, L - .06, t) * (1 - ss(L - .055, L - .012, t)); a = a + puff * q; b = b + puff * q; q2 = ss(L - .035, L - .010, t); a = a * (1 - q2) + .0335 * fm * q2; b = b * (1 - q2) + .0345 * fm * q2
    P = C[:, None] + o[:, None] * (np.cos(ph)[None, :, None] * a[:, None, None]) + f[:, None] * (np.sin(ph)[None, :, None] * b[:, None, None])
    ce = R(k * (.118 if F.fem else .143), 1.360, .0); y = ce[1] + (.074 if F.fem else .080) * np.cos(ph); z = ce[2] - (.060 if F.fem else .068) * np.sin(ph); Q = np.zeros((m, 3)) # set into the armhole
    for i in range(m): X0, Fz, Bz = sh(y[i], 'x'), sh(y[i], 'f'), sh(y[i], 'b'); r_ = min(abs(z[i]) / (Fz if z[i] < 0 else Bz), .98); Q[i] = [k * X0 * max(1 - r_ ** (2 / sh.e), 0) ** (sh.e / 2) * .985, y[i], z[i]]
    w = ss(0, .24, t)[:, None, None]; P = Q[None] * (1 - w) + P * w; P[..., 0] += k * (.009 * np.sin(PI * np.clip(t / .28, 0, 1)))[:, None] * np.clip(np.cos(ph) * .6 + .4, 0, 1)[None]; P[:, -1] = P[:, 0]
    c = Cloth(P, True, np.broadcast_to(C[:, None], P.shape), ppm); c.amp = ss(.015, .10, t)[:, None]; q = lambda pts: [(d_ / 360 * c.Lx, min(u / L, 1.) * c.Ly) for d_, u in pts]; c.q = q; c.C = C; c.L = L; c.k = amp; c.o, c.f, c.a, c.b, c.t = o, f, a, b, t
    H = [([(176, .045), (132, .105), (84, .190), (48, .260)], .0130, .0105, -1), ([(190, .050), (236, .115), (284, .205), (316, .270)], .0130, .0105, 1), ([(150, .200), (196, .262), (246, .335)], .0110, .0070, 1)]
    if L > .6: H += [([(188, .490), (140, .458), (88, .415), (40, .385)], .0110, .0125, -1), ([(180, .512), (130, .514), (74, .504), (24, .512)], .0110, .0118, -1), ([(188, .537), (142, .574), (92, .614), (46, .642)], .0115, .0122, 1), ([(182, .492), (226, .454), (276, .407), (318, .384)], .0110, .0112, 1), ([(186, .517), (236, .524), (290, .517), (338, .522)], .0105, .0100, 1), ([(178, .542), (222, .582), (272, .624), (310, .647)], .0115, .0112, -1),
                 ([(120, .700), (70, .735), (20, .745), (-20, .735)], .0100, .0085, -1), ([(300, .690), (250, .722), (200, .738), (160, .728)], .0100, .0085, 1), ([(60, .800), (10, .815), (-46, .805)], .0085, .0078, -1), ([(230, .785), (180, .805), (130, .797)], .0085, .0078, 1)]
    else: H += [([(120, L * .70), (110, L * .85), (104, L * 1.02)], .0110, .0065, 1), ([(262, L * .66), (270, L * .85), (276, L * 1.02)], .0110, .0065, -1)]
    r = np.random.default_rng(seed + (7 if k < 0 else 0)); c.S = [(q([(d_, u) for d_, u in p]), w_, h_ * r.uniform(.82, 1.12), s_) for p, w_, h_, s_ in H if min(u for _, u in p) < L]; return c
def sleeves(gm, sh, art=None, slots=(A, B2, WHITE), kind=0, roll=('b',), rows=2, **kw): # both arms share one drawing
    a = sleeve(gm, sh, 1, **kw); art and art(a); gm.add(a, lambda P, t: armw(gm.F, P, 1, t * a.L), slots, kind, roll=roll, rows=rows); i = len(gm.parts) - 1; b = sleeve(gm, sh, -1, **kw); b.cv.H = a.cv.H; b.D = a.D; gm.add(b, lambda P, t: armw(gm.F, P, -1, t * b.L), slots, kind, uvof=i, roll=roll, rows=rows); return a, b
def neckline(gm, c, wd=.020, th=.0050, rib=True, slots=(A, B2, WHITE), col=0, up=.35, kind=0): # rib band round the neck opening of a closed top
    e = c.P[0]; n = c.nn()[0]; m = len(e); inn = R(0, 0, -.005) - e; inn[:, 1] = 0; inn /= np.linalg.norm(inn, axis=1, keepdims=True); u = inn * (1 - up) + R(0, 1, 0) * up; u /= np.linalg.norm(u, axis=1, keepdims=True); o = np.cross(np.gradient(e, axis=0), u); o /= np.maximum(np.linalg.norm(o, axis=1, keepdims=True), 1e-9); o *= np.sign((o * (n + R(0, .6, 0))).sum(1).mean())
    pr = [(-.16, .15), (-.05, .85), (.20, 1.05), (.60, 1.05), (.90, .85), (1.02, .25), (.96, -.4), (.6, -.6)]; P = np.stack([e + u * (a * wd) + o * (b * th) for a, b in pr[::-1]]); q = Cloth(P, True, np.broadcast_to((e + u * wd * .4 - o * .01)[None], P.shape), 2000); q.wrapn = True
    if col: q.cv.fill([(0, 0), (q.Lx, 0), (q.Lx, q.Ly), (0, q.Ly)], col)
    if rib: q.cv.ribs(0, q.Lx, 0, q.Ly, .0060, 80, 0)
    q.cv.ink([(0, q.Ly - .0012), (q.Lx, q.Ly - .0012)], .0018, 20); gm.add(q, lambda P, t: one(P, chest=.85, neck=.15), slots, kind, rows=1, cols=2); return q
def collar(gm, sh, y0=1.492, gap=.10, fall=.042, pt=.030, out=.0085, slots=(A, B2, WHITE), kind=0, stand=.014, art=None, spread=.10): # shirt collar: rolls over and lies on the shoulders
    m = 96; n = 13; u = np.linspace(-1, 1, m); th = PI + u * (PI - gap); au = np.abs(u); P = np.zeros((n, m, 3)); fr = ss(.62, 1., au)
    for i in range(n):
        v = i / (n - 1); y = y0 + stand * (np.sin(PI * min(v * 2.6, 1) * .5)) * (1 - .30 * fr) - (fall + pt * fr) * max(v - .16, 0) / .84; r = .0010 + out * (np.sin(PI * min(v / .30, 1) * .5)) + .006 * v; t2 = PI + u * (PI - gap - spread * fr * max(v - .34, 0) / .66); yy = y - .022 * fr - .004 * (1 - np.cos((u) * PI)) * 0; P[i] = sh.at(np.minimum(yy, 1.488), t2, r); P[i][:, 1] = yy
    c = Cloth(P, False, np.broadcast_to(R(0, 0, -.005), P.shape) * [1, 0, 1] + P * [0, 1, 0] - [0, .03, 0], 1900); e = .0045; c.cv.stitch([(e, c.Ly - e * 1.2), (c.Lx - e, c.Ly - e * 1.2)]); [c.cv.stitch([(x, .02), (x, c.Ly - e)]) for x in (e, c.Lx - e)]; art and art(c); gm.add(c, lambda P, t: one(P, chest=.86, neck=.14), slots, kind, rows=1, cols=2, roll=('b',), deep=.006, ride=.0040); return c
def stand(gm, sh, y0=1.462, h=.040, gap=.10, flare=.010, slots=(A, B2, WHITE), art=None, roll=.004, th=.0045): # upright collar
    m = 100; n = 12; u = np.linspace(-1, 1, m); t = PI + u * (PI - gap); au = np.abs(u); P = np.zeros((n, m, 3)); fr = ss(.55, 1., au)
    for i in range(n): v = 1 - i / (n - 1); y = y0 - .020 * fr + h * v * (1 - .10 * fr); q = sh.at(np.full(m, y0 - .020 * fr), t, .003 + flare * v ** 1.3 + roll * np.sin(PI * v)); P[i] = q; P[i][:, 1] = y
    c = Cloth(P, False, np.broadcast_to(R(0, 0, -.005), P.shape) * [1, 0, 1] + P * [0, 1, 0], 1700); art and art(c); c.cv.stitch([(0, .005), (c.Lx, .005)]); c.cv.ink([(0, c.Ly - .0015), (c.Lx, c.Ly - .0015)], .0018, 20); gm.add(c, lambda P, t: one(P, chest=.82, neck=.18), slots, 0, rows=1, cols=2, roll=('t',), deep=h * .8); return c
def hood(gm, sh, slots=(A, B2, WHITE), size=1., y0=1.470, gap=.42, art=None, kind=0): # lying down the back
    m = 90; u = np.linspace(-1, 1, m); th = PI + u * (PI - gap); b = np.clip(-np.cos(th), 0, 1) ** 1.2 * (1 - ss(.75, 1, np.abs(u)) * .3); K = [(0., .0), (.10, .62), (.42, 1.05), (.82, .72), (1.0, .02), (.98, -.70), (.74, -1.18), (.34, -1.28), (.10, -1.10)]; n = 26; pr = cat([(a, c, 0) for a, c in K], n)[:, :2]; P = np.zeros((n, m, 3)); w = (.020 + .070 * b) * size; hh = (.018 + .040 * b) * size; dn = (.030 + .072 * b) * size; base = sh.at(np.full(m, y0) - .034 * ss(.6, 1, np.abs(u)), th, .004); o = np.stack([np.sin(th), 0 * th, -np.cos(th)], 1)
    for i, (a, c) in enumerate(pr): P[i] = base + o * (a * w)[:, None]; P[i][:, 1] += np.where(c > 0, c * hh, c * dn)
    P[:, :, 1] += (.006 * np.sin(u * 7) * b)[None] * np.linspace(0, 1, n)[:, None]; cen = np.stack([base + o * (w * .5)[:, None] - R(0, 1, 0) * (dn * .2)[:, None]] * n); c = Cloth(P, False, cen, 1300); L_, H_ = c.Lx, c.Ly
    c.S = [([(L_ * .30, H_ * .15), (L_ * .36, H_ * .45), (L_ * .43, H_ * .72)], .011, .0075, 1), ([(L_ * .70, H_ * .15), (L_ * .64, H_ * .45), (L_ * .57, H_ * .72)], .011, .0075, -1), ([(L_ * .22, H_ * .3), (L_ * .27, H_ * .55), (L_ * .30, H_ * .8)], .010, .0060, 1), ([(L_ * .78, H_ * .3), (L_ * .73, H_ * .55), (L_ * .70, H_ * .8)], .010, .0060, -1), ([(L_ * .40, H_ * .50), (L_ * .50, H_ * .58), (L_ * .60, H_ * .50)], .011, .0070, 1)]; c.cv.seam([(L_ * .5, 0), (L_ * .5, H_)], two=True); c.cv.stitch([(0, .010), (L_, .010)]); art and art(c); gm.add(c, lambda P, t: one(P, chest=.90, neck=.10), slots, kind, rows=1, cols=1); return c
def leg(gm, k=1, hem=.070, fit='slim', ppm=1200, amp=1., top=1.010, seed=0, turn=0.): # each half: outer cloth round the hip, inner cloth between the legs
    F = gm.F; n = int((top - hem) / .0060); mo, mi = 57, 18; m = mo + mi + 1; ys = np.linspace(top, hem, n); _, _, _, hx, kx, fx = F.j; H, K, An = R(k * hx, .92, 0), R(k * kx, .50, .002), R(k * fx, .085, .012); C = cat([H + R(0, .11, 0), H + R(k * .002, -.09, -.006), (H + K) / 2 + R(0, -.02, -.012), K + R(0, 0, .004), (K + An) / 2 + R(0, .02, .018), An + R(0, 0, .004), An + R(0, -.05, .004)], 400); C = np.stack([np.interp(-ys, -C[:, 1], C[:, 0]), ys, np.interp(-ys, -C[:, 1], C[:, 2])], 1); f1 = 1.03 if F.fem else 1.
    T = dict(skin=([(.04, .036), (.12, .038), (.20, .040), (.32, .052), (.42, .054), (.505, .051), (.62, .060), (.75, .073), (.86, .084), (1.03, .090)], .000), slim=([(.04, .047), (.12, .0455), (.20, .0475), (.32, .0555), (.42, .0580), (.505, .0565), (.62, .0650), (.75, .0790), (.86, .0890), (1.03, .094)], .003), straight=([(.04, .066), (.12, .0655), (.20, .0655), (.32, .0655), (.42, .0660), (.505, .0670), (.62, .0720), (.75, .0830), (.86, .0915), (1.03, .095)], .004), loose=([(.04, .074), (.12, .0740), (.20, .0755), (.32, .0770), (.42, .0775), (.505, .0770), (.62, .0800), (.75, .0885), (.86, .0945), (1.03, .097)], .006), wide=([(.04, .104), (.12, .102), (.20, .099), (.32, .094), (.42, .090), (.505, .087), (.62, .087), (.75, .0915), (.86, .0955), (1.03, .097)], .006), jog=([(.04, .046), (.085, .046), (.115, .062), (.20, .070), (.32, .071), (.42, .072), (.505, .0715), (.62, .077), (.75, .0870), (.86, .0940), (1.03, .097)], .006))[fit]
    a = lerpk(ys, T[0]) * f1; e = T[1]; fr = a * lerpk(ys, [(.04, 1.10), (.505, 1.10), (.75, 1.10), (1.03, 1.02)]); bk = a * lerpk(ys, [(.04, 1.08), (.16, 1.08), (.33, 1.16), (.505, 1.02), (.75, 1.06), (1.03, 1.0)]); c_ = F.c; ho, hf, hb = lerpk(ys, c_['x']) + .010 + e, lerpk(ys, c_['f']) + .004 + e * .5, lerpk(ys, c_['b']) + .010 + e; e0 = np.radians(-52); an = np.r_[np.linspace(e0, PI - e0, mo), np.linspace(PI - e0, 2 * PI + e0, mi + 2)[1:]]; P = np.zeros((n, m, 3))
    for i, y in enumerate(ys):
        L = np.stack([C[i, 0] + k * np.sin(an) * a[i], np.full(m, y), C[i, 2] + np.where(np.cos(an) > 0, -fr[i], bk[i]) * np.abs(np.cos(an))], 1); th = np.linspace(0, PI, mo); hp = np.stack([k * ho[i] * sp(np.sin(th), .90), 0 * th + y, np.where(np.cos(th) > 0, -hf[i], hb[i]) * np.abs(np.cos(th)) ** .90], 1); iz = np.linspace(hp[-1, 2], hp[0, 2], mi + 2)[1:]; hp = np.r_[hp, np.stack([0 * iz, 0 * iz + y, iz], 1)]; q = ss(.895, .770, y); P[i] = hp * (1 - q) + L * q; P[i][:, 0] = k * np.maximum(P[i][:, 0] * k, .0 if y > .855 else .002)
    c = Cloth(P, True, np.broadcast_to(np.stack([np.where(ys > .86, k * .072, C[:, 0]), ys, C[:, 2]], 1)[:, None], P.shape), ppm); xo = c.X[0]; c.xo, c.mo = xo, mo; c.hem = hem; c.ys = ys; cx = lambda u: float(np.interp(u, np.linspace(0, 1, mo), xo[:mo])) if u <= 1 else float(np.interp(u - 1, np.linspace(0, 1, mi + 2), xo[mo - 1:])); q = lambda pts: [(cx(u), float(np.interp(-y, -ys, c.Y[:, 0]))) for u, y in pts]; c.q = q; w = dict(skin=.25, slim=1., straight=1.05, loose=1.15, wide=1.0, jog=1.15)[fit]; brk = dict(skin=0, slim=1, straight=1.15, loose=1.2, wide=.4, jog=.9)[fit] # u: 0 front seam, .5 outside, 1 back
    H = [([(.02, .862), (.16, .886), (.32, .924), (.44, .958)], .0125, .0118, 1), ([(.03, .838), (.18, .835), (.36, .855), (.52, .885)], .0130, .0118, 1), ([(.05, .808), (.18, .778), (.34, .762)], .0125, .0090, 1), ([(.98, .842), (.84, .828), (.68, .838), (.56, .862)], .0135, .0125, -1), ([(.97, .808), (.84, .772), (.70, .757)], .0130, .0100, -1), ([(1.0, .530), (.84, .547), (.66, .575), (.52, .607)], .0115, .0120, -1), ([(1.0, .500), (.82, .495), (.62, .501), (.46, .520)], .0110, .0120, -1), ([(1.0, .470), (.84, .447), (.68, .420), (.56, .387)], .0115, .0115, 1), ([(.02, .540), (.16, .555), (.30, .585)], .0115, .0088, 1), ([(.04, .457), (.18, .443), (.32, .415)], .0115, .0085, -1), ([(.60, .735), (.62, .655), (.58, .595)], .013, .006, 1), ([(.30, .73), (.28, .64), (.30, .57)], .014, .005, -1)]
    H = [h_ for h_ in H if min(y for _, y in h_[0]) > hem - .01] ; b0 = hem
    if hem < .2: H += [([(u, b0 + y) for u, y in p], w_, h_ * brk, s_) for p, w_, h_, s_ in [([(.10, .098), (.32, .078), (.56, .080), (.78, .102)], .0100, .0118, 1), ([(.90, .070), (.68, .054), (.42, .050), (.18, .062)], .0098, .0120, -1), ([(.02, .042), (.26, .028), (.52, .030), (.72, .040)], .0088, .0095, 1), ([(.96, .140), (.74, .122), (.52, .124)], .0105, .0088, -1), ([(1.10, .080), (1.45, .060), (1.85, .078)], .0100, .0095, 1)] if brk]
    r = np.random.default_rng(seed + (5 if k < 0 else 0)); c.S = [(q(p), w_, h_ * w * r.uniform(.82, 1.14), s_) for p, w_, h_, s_ in H]; ax = np.abs(P[..., 0]); c.line = .62; c.amp = (1 - ss(top - .03, top, ys))[:, None] * np.where(P[..., 1] > .80, ss(.0, .012, ax), 1.); c.k = amp; return c
def legs(gm, art, slots=(LG, B2, WHITE), kind=0, roll=('b',), **kw):
    a = leg(gm, 1, **kw); art and art(a); gm.add(a, lambda P, t: legw(P, 1), slots, kind, roll=roll); i = len(gm.parts) - 1; b = leg(gm, -1, **kw); b.cv.H = a.cv.H; b.D = a.D; gm.add(b, lambda P, t: legw(P, -1), slots, kind, uvof=i, roll=roll)
    for c in (a, b): z = np.abs(c.P[..., 0]) < .0015; c.N[z, 0] = 0; c.N /= np.maximum(np.linalg.norm(c.N, axis=-1, keepdims=True), 1e-9)
    return a, b
def ring(gm, sh, y, h, th=.006, off=.004, slots=(A, B2, WHITE), art=None, wf=None, kind=0, n=8, m=100, wob=None): # belt or waistband
    t = np.linspace(-PI, PI, m); P = []
    for v, d in ((1.02, -.3), (1., .5), (.86, 1.), (.5, 1.08), (.14, 1.), (0, .5), (-.02, -.3)): Y = y + (v - .5) * h + (wob(t) if wob else 0); P.append(sh.at(Y, t, off + d * th))
    c = Cloth(np.array(P), True, np.array(P) * [0, 1, 0], 1500); c.th = lambda a: (a + PI) / (2 * PI) * c.Lx; art and art(c); gm.add(c, wf or (lambda P, t: torso(gm.F, P)), slots, kind, rows=1, cols=2); return c
from garments import *
if __name__ == '__main__':
    import time; want = [a for a in sys.argv[1:] if not a.startswith('-')] or list(TOPS2) + list(LEGS2)
    for nm in want:
        t0 = time.time(); fn = TOPS2.get(nm) or LEGS2[nm]; rc = None
        for sex in ('male', 'female'):
            gm = Garment(Fig(sex)); fn(gm)
            if rc is None: rc, im, ppm = sheet(gm, nm); im.save(f'{OUT}t_{nm}.png')
            else: [p.__setitem__('id', i) for i, p in enumerate(gm.parts)]
            o = gm.mesh(rc); o['ppm'] = np.array([ppm]); np.savez(f'{OUT}t_{nm}_{sex}.npz', **o)
        print('OK', nm, 'verts', len(o['V']), 'tris', len(o['T']), 'ppm', round(ppm), round(time.time() - t0, 1), 's', flush=True)
