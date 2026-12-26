"""Eighteen hairstyles built from flowing, tapered clumps. python hair.py -> art/out/hair.npz-style files, one per style and 'under a hat' variant."""
import sys, numpy as np
OUT = '/home/user/art/out'
C, R_ = np.array([0, .020, .003]), np.array([.0755, .108, .0955])
rad = np.radians
_tab = None
def table(): # true distance from C to the skin in every direction, the larger of the two heads
    global _tab
    if _tab is None:
        from scipy.interpolate import LinearNDInterpolator, NearestNDInterpolator
        ga, ge = np.meshgrid(np.arange(-180, 181, 4.), np.arange(-60, 91, 3.)); best = 0
        for sex in ('male', 'female'):
            h = np.load(f'{OUT}/folk_{sex}.npz'); V = h['V'][h['P'] < 3] - C; r = np.linalg.norm(V, axis=1); az = np.degrees(np.arctan2(V[:, 0], -V[:, 2])); el = np.degrees(np.arcsin(V[:, 1] / r)); a3 = np.r_[az - 360, az, az + 360]; e3 = np.tile(el, 3); r3 = np.tile(r, 3); q = LinearNDInterpolator(np.c_[a3, e3], r3)(ga, ge); m = np.isnan(q); q[m] = NearestNDInterpolator(np.c_[a3, e3], r3)(ga, ge)[m]; best = np.maximum(best, q)
        best[-1] = best[-1].mean(); _tab = best
    return _tab
def dirv(az, el): a, e = rad(az), rad(el); return np.array([np.sin(a) * np.cos(e), np.sin(e), -np.cos(a) * np.cos(e)])
def on(az, el, h=0.0): # point on the scalp. az 0 = face, +90 = game right (+X)
    if el > 90: el = 180 - el; az += 180
    T = table(); a = (az + 180) % 360 / 4; e = np.clip((el + 60) / 3, 0, 49.999); i, j = int(a), int(e); u, v = a - i, e - j; i2 = min(i + 1, 90); r = (T[j, i] * (1 - u) + T[j, i2] * u) * (1 - v) + (T[j + 1, i] * (1 - u) + T[j + 1, i2] * u) * v; d = dirv(az, el); return C + d * r + nrm(C + d * r) * h
def nrm(p): n = (p - C) / R_ ** 2; return n / np.linalg.norm(n)
def cat(P, n): # smooth path through points
    P = np.array(P, float); m = len(P); Q = np.r_[[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]; o = []
    for t in np.linspace(0, m - 1, n):
        i = min(int(t), m - 2); u = t - i; a, b, c, d = Q[i:i + 4]; o.append(.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    return np.array(o)
class Style:
    def __init__(s, seed): s.V, s.N, s.UV, s.C, s.T, s.n = [], [], [], [], [], 0; s.r = np.random.default_rng(seed); s.lod = 0; s.hat = None
    def lock(s, P, w, th=.30, tip=.06, root=.55, side=None, shade=1.0, seg=9, bulge=.42, sph=.55, flat_root=True):
        """P: path. w: widest half width. The section is a soft wedge, so clumps catch light along their ridge."""
        if s.lod: seg = max(4, seg // 2)
        P = cat(P, seg)
        if s.hat is not None: # squash whatever a hat would cover
            for i in range(seg):
                y = P[i][1] - s.hat - .22 * (P[i][2])
                if y > -.004: d = P[i] - C; q = np.sqrt(((d / R_) ** 2).sum()); k = np.clip((y + .004) / .012, 0, 1); a_ = np.degrees(np.arctan2(d[0], -d[2])); e_ = np.degrees(np.arcsin(np.clip(d[1] / np.linalg.norm(d), -1, 1))); P[i] = P[i] * (1 - k) + (C + (on(a_, e_, -.006) - C)) * k
        t = np.linspace(0, 1, seg); W = w * np.where(t < bulge, root + (1 - root) * np.sin(t / bulge * np.pi / 2), tip + (1 - tip) * np.cos((t - bulge) / (1 - bulge) * np.pi / 2) ** .85); D = np.gradient(P, axis=0); D /= np.maximum(np.linalg.norm(D, axis=1, keepdims=True), 1e-9); tint = s.r.uniform(.0, 1.0); n0 = s.n; prev = None
        prof = [(-1, 0), (-.55, .75), (0, 1), (.55, .75), (1, 0), (0, -.35)] if not s.lod else [(-1, 0), (0, 1), (1, 0)]
        for i in range(seg):
            n = nrm(P[i]) if side is None else np.asarray(side, float); n = n - D[i] * (n @ D[i])
            if prev is not None: n = n / max(np.linalg.norm(n), 1e-6) * .6 + prev * .4; n -= D[i] * (n @ D[i])
            n /= max(np.linalg.norm(n), 1e-6); prev = n; x = np.cross(D[i], n); g = nrm(P[i])
            for a, b in prof:
                s.V.append(P[i] + x * a * W[i] + n * b * W[i] * th * 2); q = x * a * .75 + n * (.35 + .65 * max(b, 0)) if b >= 0 else -n; q = q / np.linalg.norm(q) * (1 - sph) + g * sph; s.N.append(q / np.linalg.norm(q)); s.UV.append((a * .5 + .5, t[i])); s.C.append((tint, shade * (.62 + .38 * min(1, t[i] * 2.2)) * (1 if b > 0 else (.86 if b == 0 else .5))))
        m = len(prof)
        for i in range(seg - 1):
            for k in range(m if not s.lod else m - 1): a, b, c, d = n0 + i * m + k, n0 + i * m + (k + 1) % m, n0 + (i + 1) * m + (k + 1) % m, n0 + (i + 1) * m + k; s.T += [(a, b, c), (a, c, d)]
        s.n += seg * m
    def j(s, a): return s.r.uniform(-a, a)
    def ball(s, c, r, nu=12, nv=8, shade=1.0, swirl=0): # buns, afro puffs
        if s.lod: nu, nv = 8, 5
        n0 = s.n; c, r = np.array(c, float), np.broadcast_to(r, 3); tint = s.r.uniform()
        for j in range(nv + 1):
            for i in range(nu): a, e = 2 * np.pi * i / nu, np.pi * (j / nv - .5); d = np.array([np.cos(a) * np.cos(e), np.sin(e), np.sin(a) * np.cos(e)]); s.V.append(c + d * r * (1 + .05 * np.sin(a * 5 + e * swirl))); s.N.append(d); s.UV.append((i / nu, j / nv)); s.C.append((tint, shade))
        for j in range(nv):
            for i in range(nu): a, b, cc, d = n0 + j * nu + i, n0 + j * nu + (i + 1) % nu, n0 + (j + 1) * nu + (i + 1) % nu, n0 + (j + 1) * nu + i; s.T += [(a, cc, b), (a, d, cc)]
        s.n += nu * (nv + 1)
    def cap(s, h, line, shade=.62, n=40, m=18, vol=None): # shell under the clumps so no scalp shows through
        if s.lod: n, m = 24, 10
        n0 = s.n; ok = {}
        for j in range(m + 1):
            for i in range(n):
                az = 360 * i / n; az = az - 360 if az > 180 else az; lo = line(az); el = lo + (90 - lo) * (j / m) ** .9; q = h * min(1, .15 + j / m * 6) + (vol(az, el) if vol else 0)
                if s.hat is not None: q = min(q, .0015)
                p = on(az, el, q); s.V.append(p); s.N.append(nrm(p)); s.UV.append((i / n * 14 % 1, j / m)); s.C.append((.35, shade * (.8 + .2 * min(1, j / m * 4))))
        for j in range(m):
            for i in range(n): a, b, c, d = n0 + j * n + i, n0 + j * n + (i + 1) % n, n0 + (j + 1) * n + (i + 1) % n, n0 + (j + 1) * n + i; s.T += [(a, c, b), (a, d, c)]
        s.n += n * (m + 1)
def hl(front=31, temple=23, burn=-12, nape=-34): # hairline height by angle round the head
    def f(az):
        a = abs(az); pts = [(0, front - 1), (16, front), (36, front + 3), (48, front), (58, temple), (68, temple - 8), (74, burn), (84, burn), (90, 12), (112, 12), (122, -14), (140, nape), (180, nape)]; x, y = zip(*pts); return float(np.interp(a, x, y))
    return f
def on2(az, el, h): return on(az, el, h + .010 * max(0, np.sin(rad(el))) ** 2)
def path(s, a0, e0, a1, e1, h0=.006, hm=.016, h1=.006, k=4, bow=0.0):
    return [on2(a0 + (a1 - a0) * t + bow * np.sin(np.pi * t), e0 + (e1 - e0) * t, h0 * (1 - t) ** 2 + 2 * hm * t * (1 - t) * 1.0 + h1 * t * t + hm * .3 * np.sin(np.pi * t)) for t in np.linspace(0, 1, k)]
def crown(s, rows, a0=68, a1=292, swirl=14, w=.019, vol=1.0, flick=0.0, shade=1.0, th=.30):
    """Rows of clumps falling from the crown. rows: (root el, tip el, count, lift)"""
    for q, (e0, e1, n, h) in enumerate(rows):
        n = n if not s.lod else max(5, int(n * .6))
        for i in range(n):
            t = (i + .5) / n; az = a0 + (a1 - a0) * t + s.j(5); tip = e1 + s.j(6); P = path(s, az - swirl * (1 if q % 2 else .6), e0 + s.j(3), az + s.j(6), tip, .004, h * vol, .004 + abs(s.j(.004)))
            if flick: P[-1] = P[-1] + nrm(P[-1]) * flick * s.r.uniform(.5, 1.2)
            s.lock(P, w * s.r.uniform(.88, 1.15), shade=shade * (.86 + .14 * q / max(1, len(rows) - 1)), th=th)
def fringe(s, spec, w=.015, h=.016, lift=.010, th=.26):
    """spec: (root az, root el, tip x, tip y), tip on the face plane in metres. Roots fan out across the front of the crown."""
    for (a0, e0, x, y) in spec:
        if s.hat is not None and abs(x) < .052: continue # tucked up under the hat
        ax = np.degrees(np.arctan2(x, .080)); a0 = ax * .85; e0 = 88 - abs(ax) * .10 + s.j(2); r = on(a0, e0, .015); m1 = on(ax * .95, 62, h + .004 + lift * .45); z = -.0950 - lift * .45 + 6.2 * x * x + 0; tip = np.array([x, y, z]); m2 = on(ax, 38, .010 + lift * .5); m3 = (m2 + tip) / 2 + np.array([0, .002, -.004]); s.lock([r, m1, m2, m3, tip], w * s.r.uniform(.92, 1.14), root=.75, tip=.03, bulge=.38, th=th, seg=10)
def free(s, a0, e0, pts, w, **k): s.lock([on(a0, e0, .004)] + [np.array(p, float) for p in pts], w, **k)
def hang(s, az, y_end, spread=1.0, e0=62, h=.014, wave=0.0, w=.019, ph=0.0, tipw=.12, back=0.0, inx=0.0, **k):
    """From the crown over the head, then straight down past the shoulders."""
    P = [on2(az, e0, .006), on2(az, 34, h), on(az, 6, h)]; b = P[-1].copy(); d = nrm(b) * [1, 0, 1]; y = b[1]; n = max(2, int((y - y_end) / .05))
    for i in range(1, n + 1): t = i / n; p = b + d * (.004 + .010 * spread * t) + np.array([wave * np.sin(ph + t * 7), 0, wave * np.cos(ph + t * 6) + back * t]); p[1] = y + (y_end - y) * t; p[0] -= inx * t * np.sign(p[0]); P.append(p)
    s.lock(P, w, seg=13, tip=tipw, bulge=.5, **k)
DOME = lambda a, e: .013 * max(0, np.sin(rad(e))) ** 2
def make(i, lod=0, hat=None):
    s = Style(100 + i); s.lod = lod; s.hat = hat; L = hl(); J = s.j; U = s.r.uniform
    if i == 0: return s
    if i == 1: s.cap(.0035, hl(44, 32, -8), shade=.9); return s
    if i == 2: # messy
        s.cap(.007, L, vol=DOME); crown(s, [(34, -38, 17, .012), (56, -30, 16, .018), (74, -16, 15, .023), (86, 4, 13, .025)], flick=.012, w=.0195, vol=1.05)
        fringe(s, [(0, 0, x, y) for x, y in ((-.073, -.020), (-.059, .006), (-.042, .024), (-.026, -.004), (-.006, .020), (.012, .004), (.030, .026), (.047, .000), (.060, .018), (.073, -.018))], w=.0180)
        for k in range(8 if not lod else 4): a = U(0, 360); s.lock([on(a, 70, .008), on(a + 20, 62, .026), on(a + 42, 50, .034 + U(0, .010))], .010, tip=.02)
    if i == 3: # quiff
        s.cap(.004, hl(44, 34, -10)); crown(s, [(36, -35, 18, .005), (56, -22, 17, .008), (72, -4, 15, .011)], w=.0165, th=.18, a0=74, a1=286)
        for r in range(3):
            for k in range(7): x = (k - 3) / 3; a = x * 40 + J(3); s.lock([on(a, 44 + r * 10, .004), on(a * .95, 52 + r * 9, .030 - r * .004) + [0, .010, -.012 + r * .004], on(a * .85 + 8, 72 + r * 5, .046 - r * .009) + [.004, .004, .006], on(a * .6 + 12, 96 + r * 6, .026 - r * .006)], .0165, tip=.10, root=.8, th=.30)
    if i == 4: # curtains
        s.cap(.007, L, vol=DOME); crown(s, [(34, -36, 16, .010), (56, -26, 16, .015), (74, -10, 15, .019)], w=.0195, a0=80, a1=280)
        for q in (1, -1):
            for k in range(6): a = q * (5 + k * 13); s.lock([on2(q * 2 + a * .12, 86 - k * 2, .010), on2(q * 8 + a * .7, 64, .022), on(q * 16 + a * .75, 44, .026), np.array([q * (.050 + k * .0052), .028 - k * .009, -.094 + k * .0085]), np.array([q * (.066 + k * .0030), -.004 - k * .010, -.080 + k * .0095])], .0165, tip=.05, root=.6)
    if i == 5: # afro
        s.cap(.034, hl(37, 27, -2, -26), shade=.72, n=48, m=22, vol=lambda a, e: .006 * np.sin(a * .16) * np.sin(e * .2))
        n = 130 if not lod else 46
        for k in range(n):
            y = 1 - (k + .5) / n * 1.32; a = (k * 137.508) % 360; a = a - 360 if a > 180 else a; e = np.degrees(np.arcsin(np.clip(y, -1, 1)))
            if e < L(a) + 6: continue
            s.ball(on(a, e, .032 + J(.003)) if hat is None or on(a, e)[1] < hat - .01 else on(a, e, 0), .0175 if not lod else .024, 7, 5, U(.86, 1.05))
    if i == 6: # dreads
        s.cap(.007, L, vol=DOME)
        for r, (e0, n, y) in enumerate([(24, 15, -.110), (44, 15, -.098), (64, 13, -.070), (82, 9, -.040)]):
            for k in range(n if not lod else n // 2 + 2): a = 62 + 236 * (k + .5) / n + J(4); hang(s, a, y + J(.018), e0=e0, h=.010 + r * .006, w=.0085, tipw=.75, wave=.004, ph=U(0, 6), th=.5, sph=.25, root=.9)
        fringe(s, [(0, 0, -.066, .006), (0, 0, -.052, .030), (0, 0, -.036, .034), (0, 0, .040, .032), (0, 0, .054, .024), (0, 0, .067, .002)], w=.008, th=.5)
    if i in (7, 17): # long; side shave
        s.cap(.006, L if i == 7 else hl(43, 30, -12))
        for r, (e0, n, y, h) in enumerate([(26, 13, -.285, .008), (52, 13, -.275, .014), (76, 12, -.255, .019)]):
            for k in range(n if not lod else n * 2 // 3):
                a = 76 + 208 * (k + .5) / n + J(3)
                if i == 17 and a < 165: continue
                hang(s, a, y + J(.018), e0=e0, h=h, w=.0195 if not lod else .027, wave=.0025, ph=k, tipw=.10, back=.012, spread=.6)
        if i == 7:
            fringe(s, [(0, 0, x, y) for x, y in ((-.070, -.020), (-.056, .004), (-.040, .017), (-.022, .010), (-.004, .021), (.014, .012), (.032, .020), (.050, .008), (.068, -.018))], w=.0185)
            for q in (1, -1): free(s, q * 56, 66, [on(q * 60, 38, .020), [q * .082, .0, -.058], [q * .086, -.07, -.056], [q * .080, -.150, -.062]], .0135, seg=12, tip=.06)
        else:
            for k in range(8): a = 26 - k * 13; free(s, 38 - k * 4, 84 - k, [on(a - 14, 62, .026), on(a - 38, 38, .030), [-.074 + k * .004, -.02 - k * .004, -.078 + k * .012], [-.082 - k * .001, -.10 - k * .010, -.055 + k * .012], [-.078, -.165 - k * .008, -.048 + k * .013]], .0165, seg=13, tip=.06)
            crown(s, [(30, -30, 6, .003), (44, -6, 6, .003)], a0=78, a1=160, w=.013, th=.12)
    if i == 8: # bob
        s.cap(.009, L, vol=DOME)
        for r, (e0, n, h) in enumerate([(30, 15, .012), (56, 15, .019), (80, 13, .024)]):
            for k in range(n if not lod else n * 2 // 3): a = 62 + 236 * (k + .5) / n; P = [on2(a, e0, .008), on2(a, 28, h), on(a, -4, h + .004), on(a, -30, h + .002), on(a, -47 + J(3), .002 + h * .2) + [0, -.012, 0]]; s.lock(P, .0205 if not lod else .029, seg=11, tip=.28, bulge=.55)
        fringe(s, [(0, 0, x, y) for x, y in ((-.070, -.004), (-.054, .012), (-.035, .020), (-.014, .014), (.008, .021), (.030, .015), (.050, .019), (.069, -.002))], w=.0195)
        for q in (1, -1): free(s, q * 58, 62, [on(q * 62, 34, .022), [q * .081, -.012, -.064], [q * .080, -.062, -.064], [q * .066, -.090, -.070]], .0135, tip=.10, seg=10)
    if i in (9, 10, 11): # tied back: ponytail, bun, twin braids
        s.cap(.007, L, vol=DOME); tie = np.array([0, .062, .112]) if i == 9 else np.array([0, .098, .082])
        if i != 11:
            for k in range(22 if not lod else 13): a = 52 + 256 * (k + .5) / (22 if not lod else 13); lo = L(a if a <= 180 else a - 360); s.lock([on(a, lo + 2, .003), on(a + (180 - a) * .30, lo + (45 - lo) * .45, .010), on(a + (180 - a) * .72, 40, .012), tie], .0165 if not lod else .024, root=.9, tip=.35, th=.16)
            for k in range(8): a = -44 + 88 * (k + .5) / 8; s.lock([on(a, 44, .003), on(a * .9, 62, .013), on(a * .5 + 0, 88, .014), tie], .0165, root=.9, tip=.35, th=.18)
        else:
            for q in (1, -1):
                for k in range(11 if not lod else 7): a = q * (4 + 172 * (k + .5) / (11 if not lod else 7)); lo = max(L(a), -30); s.lock([on(q * 1.5 + a * .15 if abs(a) < 90 else q * 178 - q * (180 - abs(a)) * .1, 86 if abs(a) < 90 else 60 - (abs(a) - 90) * .9, .005), on(a, 44 if abs(a) < 90 else 20, .014), on(q * (abs(a) * .5 + 58), -2, .012), np.array([q * .080, -.030, .030])], .0165, root=.8, tip=.4, th=.18)
        if i == 9:
            s.ball(tie, (.0155, .0155, .012), 10, 6)
            for k in range(12 if not lod else 7): x = J(.022); s.lock([tie, tie + [x * .5, .018 + J(.006), .028], tie + [x * 1.2, -.030, .056 + J(.010)], tie + [x * 1.4, -.120, .050 + J(.010)], tie + [x + J(.012), -.215 + J(.025), .030]], .0155, seg=13, side=(x * 12, .2, 1), tip=.05, sph=.2)
        if i == 10:
            for k in range(9 if not lod else 5): a = k * 40; c = tie + [0, .012, .006]; f = lambda t: c + np.array([np.cos(rad(a + t)) * .030, np.sin(rad(k * 53 + t)) * .020, np.sin(rad(a + t)) * .030]); s.lock([f(0), f(55), f(110), f(165)], .016, tip=.3, root=.5, sph=0, side=None)
            s.ball(tie + [0, .012, .006], .031, 12, 8)
        if i == 11:
            for q in (1, -1):
                for k in range(11):
                    y = -.034 - k * .0205; z = .026 - min(k, 5) * .013; x = q * (.080 + min(k, 4) * .0035)
                    for m in (1, -1): s.lock([[x + m * .013, y + .012, z], [x + m * .012, y - .002, z - .010], [x - m * .004, y - .016, z - .004], [x - m * .008, y - .024, z + .004]], .0118 * (1 - k * .028), tip=.35, root=.6, th=.55, sph=0, side=(q * .5, 0, -1), seg=6)
                s.lock([[q * .094, -.262, -.040], [q * .096, -.285, -.040], [q * .092, -.312, -.036]], .011, sph=0, side=(0, 0, -1), th=.5)
        sp = {9: [(0, 0, x, y) for x, y in ((-.070, -.016), (-.058, .010), (-.044, .024), (-.028, .014), (-.013, .026), (.034, .027), (.050, .014), (.066, -.010))], 10: [(0, 0, x, y) for x, y in ((-.070, -.024), (-.058, .006), (-.044, .026), (.046, .026), (.060, .002), (.071, -.028))], 11: [(0, 0, x, y) for x, y in ((-.070, -.012), (-.054, .010), (-.036, .021), (-.016, .012), (.004, .022), (.024, .013), (.044, .021), (.062, .002))]}[i]; fringe(s, sp, w=.0170)
        for q in (1, -1): free(s, q * 60, 52, [on(q * 66, 28, .012), [q * .078, -.022, -.050], [q * .076, -.075 - .01 * (i == 9), -.050]], .0085, tip=.03, seg=9)
    if i == 12: # big curls
        s.cap(.018, L, vol=lambda a, e: .004)
        for r, (e0, n, y, h) in enumerate([(14, 14, -.125, .018), (36, 14, -.105, .026), (58, 13, -.070, .031), (80, 11, -.01, .032)]):
            for k in range(n if not lod else n * 2 // 3):
                a = (64 + 232 * (k + .5) / n if r < 3 else 360 * k / n) + J(5); b = on(a, e0, h * .6); d = nrm(b); P = [on(a, e0, .004)]; m = 7
                for t in range(1, m + 1): q = b + d * (.010 + .003 * t) * [1, .4, 1] + [0, -(b[1] - y) * t / m, 0]; q = q + np.array([np.cos(t * 2.1 + k), .2, np.sin(t * 2.1 + k)]) * .0085; P.append(q)
                s.lock(P, .0150 if not lod else .021, seg=17, tip=.25, th=.5, bulge=.5, sph=.35)
        fringe(s, [(0, 0, x, y) for x, y in ((-.070, .0), (-.058, .022), (-.042, .034), (-.024, .038), (-.004, .034), (.016, .040), (.036, .032), (.054, .020), (.070, -.004))], w=.0145, th=.45, lift=.016)
    if i == 13: # mohawk
        s.cap(.0025, hl(44, 32, -8), shade=.5); n = 15 if not lod else 9
        for k in range(n):
            t = k / (n - 1); a, e = (0, 46 + t * 88) if t < .5 else (180, 134 - t * 88 * 1.0 - 0); e = 46 + t * 176; az, el = (0, e) if e <= 90 else (180, 180 - e)
            if el < -26: continue
            for q in (-1, 0, 1): b = on(az, el, .0); n_ = nrm(b); H = .085 * np.sin(np.pi * (.18 + .72 * t)) + .012; s.lock([b + [q * .010, 0, 0], b + n_ * H * .45 + [q * .011, 0, 0], b + n_ * H * .85 + [q * .006, 0, .010], b + n_ * H + [q * .001, 0, .022]], .0145, side=(q or .3, 0, 0), sph=.0, tip=.04, root=.9)
    if i == 14: # broccoli: tight sides, curly mop
        s.cap(.003, hl(46, 34, -8), shade=.62)
        for r, (e0, n) in enumerate([(50, 15), (62, 14), (74, 11), (86, 6)]):
            for k in range(n if not lod else n * 2 // 3):
                a = (-100 if r == 0 else -180) + (200 if r == 0 else 360) * (k + .5) / n + J(6); b = on(a, e0 + J(3), .014 + r * .003); d = nrm(b); T_ = np.cross(d, [0, 1, 0]); T_ /= max(np.linalg.norm(T_), 1e-6); Q = np.cross(T_, d); ph = U(0, 6); P = [on(a, e0, .002)] + [b + d * .010 * t / 5 + (T_ * np.cos(ph + t * 1.5) + Q * np.sin(ph + t * 1.5)) * .0125 + (np.array([0, -.004, -.006]) * t if r == 0 and abs(a) < 60 else 0) for t in range(1, 6)]; s.lock(P, .0105, seg=11, tip=.3, th=.6, sph=.4)
    if i == 15: # slick back
        s.cap(.006, hl(45, 34, -10), shade=.8)
        for k in range(15 if not lod else 9): a = -58 + 116 * (k + .5) / (15 if not lod else 9); s.lock([on(a, 45 - abs(a) * .12, .003), on(a * 1.05, 66, .016), on(a * 1.6 if abs(a) > 20 else a * 3, 84, .015), on(180 - a * .8, 48, .010), on(180 - a * .8, 8, .006)], .0135 if not lod else .020, root=.9, tip=.25, seg=12, th=.2, bulge=.3)
        crown(s, [(34, -34, 16, .005), (50, -20, 15, .007)], w=.0165, th=.15, swirl=-16)
    if i == 16: # mullet
        s.cap(.007, L, vol=DOME); crown(s, [(36, -14, 15, .009), (58, -8, 15, .015), (78, 6, 14, .020)], w=.0185, a0=66, a1=294, flick=.006)
        for k in range(12 if not lod else 8): a = 118 + 124 * (k + .5) / (12 if not lod else 8); hang(s, a, -.165 + J(.02), e0=40, h=.012, w=.0175, wave=.004, ph=k, back=.018, tipw=.05)
        fringe(s, [(0, 0, x, y) for x, y in ((-.066, .012), (-.048, .030), (-.028, .016), (-.006, .034), (.016, .020), (.038, .032), (.060, .010))], w=.0190)
    return s
def save(s, f): np.savez(f, V=np.array(s.V).reshape(-1, 3), N=np.array(s.N).reshape(-1, 3), UV=np.array(s.UV).reshape(-1, 2), C=np.array(s.C).reshape(-1, 2), T=np.array(s.T, int).reshape(-1, 3))
if __name__ == '__main__':
    tot = []
    for i in range(18):
        for l in (0, 1):
            save(make(i, l), f'{OUT}/hair{i}_{l}.npz'); save(make(i, l, .046), f'{OUT}/hair{i}_{l}h.npz')
        tot.append((len(np.load(f'{OUT}/hair{i}_0.npz')['T']), len(np.load(f'{OUT}/hair{i}_1.npz')['T'])))
    print('OK hair tris', tot)
