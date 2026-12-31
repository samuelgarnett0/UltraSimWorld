"""Gull Court: the tired deck-access council block Aethel starts in, plus the rough bits that get stuck on the houses round it.
python court.py -> assets/street/court.bin   (street side is -z, wall face at z=0, first deck at y=3)"""
import sys, numpy as np; from parts import *; from shops import glass, finish, WH, IRON
import backs
K = {}
def part(f): K[f.__name__] = f; return f
LOD = 0
R0, R1, BR, CON, GAL, RUST = 'a89d8b', 'b1a591', '96705c', '9c968a', '9aa3a8', '8a5a3c'
W, DP = 34., 9.
# ------------------------------------------------------------------ paint and dirt
def cr(P, n=6): # a smooth line through the points
    P = np.array(P, float); Q = np.r_[[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]; o = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for t in np.linspace(0, 1, n, endpoint=False): o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(o + [P[-1]])
def ribbon(m, P, w, col, z): # a flat stroke of paint with round ends
    P = np.array(P, float); T = np.gradient(P, axis=0); T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9); S = np.c_[-T[:, 1], T[:, 0]] * w / 2; V = []; F = []
    for p, s in zip(P, S): V += [(p[0] - s[0], p[1] - s[1], z), (p[0] + s[0], p[1] + s[1], z)]
    for i in range(len(P) - 1): a = i * 2; F += [(a, a + 2, a + 3), (a, a + 3, a + 1)]
    for p in (P[0], P[-1]): k = len(V); V.append((*p, z)); V += [(p[0] + np.cos(t) * w / 2, p[1] + np.sin(t) * w / 2, z) for t in np.arange(9) * 2 * np.pi / 9]; F += [(k, k + 1 + i, k + 1 + (i + 1) % 9) for i in range(9)]
    V = np.array(V); F = np.array(F); g = V[F]; f = np.cross(g[:, 1] - g[:, 0], g[:, 2] - g[:, 0])[:, 2] < 0; F[f] = F[f][:, ::-1]; m.add(V, F, col, np.tile([0, 0, -1.], (len(V), 1)))
# seen from the street x runs right to left, so words start at x and head towards -x
LET = {'V': [[(0, 1), (.45, 0), (.95, 1.02)]], 'E': [[(.9, .98), (.15, .9), (.05, .5), (.1, .08), (.95, .05)], [(.08, .52), (.7, .55)]], 'X': [[(0, 1), (.95, 0)], [(.95, 1), (0, 0)]], 'O': [[(.5, 1), (.05, .7), (.08, .2), (.5, 0), (.92, .25), (.9, .75), (.5, 1)]],
       'S': [[(.9, .85), (.5, 1), (.08, .75), (.45, .52), (.88, .28), (.5, 0), (.05, .15)]], 'K': [[(.08, 1), (.08, 0)], [(.9, 1), (.12, .48), (.92, 0)]], 'G': [[(.9, .82), (.5, 1), (.06, .6), (.2, .08), (.7, .02), (.92, .4), (.55, .42)]], 'Z': [[(.05, .95), (.92, .95), (.05, .05), (.95, .05)]], 'U': [[(.05, 1), (.08, .25), (.5, 0), (.9, .25), (.92, 1)]], 'R': [[(.08, 0), (.08, 1), (.75, .95), (.8, .6), (.12, .5), (.9, 0)]], 'D': [[(.08, 0), (.08, 1), (.7, .85), (.9, .5), (.7, .12), (.08, 0)]], 'A': [[(0, 0), (.45, 1), (.95, 0)], [(.2, .38), (.75, .38)]], 'T': [[(0, .95), (.95, 1)], [(.5, .97), (.45, 0)]], 'N': [[(.08, 0), (.05, 1), (.85, 0), (.92, 1)]]}
SM = set('OSGURDE')
def scrawl(m, txt, x, y, h, col, w=.05, z=-.012, sk=.0, asp=.72, edge=None, hi=None, gap=1.18): # x = left as you read it
    for q, (c, k, dz) in enumerate(((edge, 1.55, 0), (col, 1., -.003), (hi, .22, -.006))):
        if c is None: continue
        for i, l in enumerate(txt):
            r = np.random.default_rng(ord(l) * 7 + i); dy = r.uniform(-.06, .06) * h
            for s in LET.get(l, []):
                P = np.array(s, float); P = cr(P, 5) if l in SM else np.array([P[0] + (P[-1] - P[0]) * 0, *P[1:]]) if len(P) > 2 else np.linspace(P[0], P[1], 4)
                px = (P[:, 0] * asp + i * asp * gap) * h + P[:, 1] * sk * h; py = P[:, 1] * h + dy; e = np.array([.02, .025]) * h if q == 2 else np.zeros(2)
                ribbon(m, np.c_[x - px + e[0], y + py + e[1]], w * k, c, z + dz)
def streak(m, x, y, w, l, col, z=-.004, kind=2, u=.3): # dirt that has run down a wall: (wall colour, how dark) or (wall, stain); fades out at the sides and the bottom
    base, k = col; a = rgb(base); d = rgb(k) if isinstance(k, str) else a * k; V, C, F = [], [], []; w *= 1.5
    for j, (t, f) in enumerate(((0, .92), (.22, .85), (.6, .45), (1., 0.))):
        for i, (q, g) in enumerate(((-.5, 0), (-.16, .85), (.12, 1.), (.5, 0))): V.append((x + q * w * (1 - .45 * t), y - l * t * (1 - .08 * i % 2 * .1), z)); C.append(a + (d - a) * f * g)
    for j in range(3):
        for i in range(3): p = j * 4 + i; F += [(p, p + 5, p + 1), (p, p + 4, p + 5)]
    o = m.kind; m.kind = kind; V = np.array(V); m.add(V, F, np.array(C), np.tile([0, 0, -1.], (len(V), 1)), V[:, :2] + [u, 0]); m.kind = o
def blob(m, x, y, rx, ry, col, kind, seed, z=-.005, n=13): # a ragged patch: bare brick where the render has come away
    q = np.random.default_rng(seed); a = np.arange(n) * 2 * np.pi / n; r = q.uniform(.68, 1.12, n); P = [(x, y, z)] + [(x + np.cos(t) * rx * s, y + np.sin(t) * ry * s, z) for t, s in zip(a, r)]; k = m.kind; m.kind = kind
    m.add(P, [(0, i, i % n + 1) for i in range(1, n + 1)], col, np.tile([0, 0, -1.], (n + 1, 1)), [(p[0], p[1]) for p in P]); m.kind = k
def patch(m, x, y, rx, ry, seed, br=BR): blob(m, x, y, rx * 1.08, ry * 1.10, sh(R0, .74), 9, seed, -.003); blob(m, x, y, rx, ry, br, 1, seed, -.006)
# ------------------------------------------------------------------ windows and doors
def cas(m, x, y, w, h, wall, st=0, n=2): # tired casement, recessed; st 1 boarded, 2 steel screen, 3 sheet pinned up inside
    if LOD: glass(m, x - w / 2, x + w / 2, y, y + h, -.004, m.rng.random()) if st in (0, 3) else m.box((x, y + h / 2, -.02), (w, h, .04), 'a88a60' if st == 1 else '8f999d', 0, '+z', 8 if st == 1 else 10); return
    fc = 'cfcdc4'; d = .10
    for a, b in (((x - w / 2, y), (x - w / 2, y + h)), ((x + w / 2, y + h), (x + w / 2, y)), ((x - w / 2, y + h), (x + w / 2, y + h))): m.quad((*a, d), (*a, 0), (*b, 0), (*b, d), sh(wall, .80))
    if st == 1:
        m.box((x, y + h / 2, -.012), (w + .10, h + .08, .025), 'ab8c62', 0, '+z', 8); m.box((x + w * .02, y + h / 2, -.030), (.012, h, .008), '7a6244', 0, '+z', 8); [m.box((x + sx * (w / 2 - .02), y + sy, -.028), (.02, .02, .006), '5d5a55', 0) for sx in (-1, 1) for sy in (.08, h / 2, h - .08)]; streak(m, x + w * .3, y - .02, .16, .7, (wall, .80)); return
    if st == 2:
        m.box((x, y + h / 2, -.03), (w + .16, h + .16, .05), '98a2a6', .008, '+z', 10); [m.box((x, y + h * (i + .5) / 9, -.058), (w - .06, .035, .004), '5f686c', 0, '+z') for i in range(9)]; [m.box((x + s * (w / 2 + .04), y + h / 2, -.062), (.03, h, .01), 'b2babd', 0, '+z', 10) for s in (-1, 1)]; streak(m, x - w * .4, y - .08, .10, .5, (CON, RUST)); return
    glass(m, x - w / 2 + .04, x + w / 2 - .04, y + .04, y + h - .04, .075, m.rng.random()); t = .06
    for cx, cy, a, b in ((x, y + h - t / 2, w, t), (x, y + t / 2, w, t), (x - w / 2 + t / 2, y + h / 2, t, h - 2 * t), (x + w / 2 - t / 2, y + h / 2, t, h - 2 * t)): m.box((cx, cy, .055), (a, b, .06), fc, 0, '+z')
    for i in range(1, n): m.box((x - w / 2 + w * i / n, y + h / 2, .06), (.055, h - 2 * t, .05), fc, 0, '+z')
    if n > 1: m.box((x - w / 2 + w * .5 / n, y + h * .72, .058), (w / n - .04, .05, .05), fc, 0, '+z')
    if st == 3: m.quad((x - w / 2 + .1, y + .08, .07), (x + w / 2 - .1, y + .22, .07), (x + w / 2 - .08, y + h - .08, .07), (x - w / 2 + .08, y + h - .06, .07), 'b7a9b4')
    m.box((x, y - .04, -.045), (w + .16, .08, .13), CON, .01, '+z', 9); [streak(m, x + s * w * .44, y - .08, .09 + .05 * m.rng.random(), .35 + .5 * m.rng.random(), (wall, .82)) for s in (-1, 1)]
def door(m, x, y, c, wall, st=0, lamp=True, meter=True): # flush council door: letterbox, spyhole, wired top light; st 1 steel gate, 2 screened off
    if LOD: m.box((x, y + 1.03, -.01), (1.0, 2.06, .02), c if st != 2 else '8f999d', 0, '+z'); return
    d = .09; [m.quad((*a, d), (*a, 0), (*b, 0), (*b, d), sh(wall, .78)) for a, b in (((x - .52, y), (x - .52, y + 2.42)), ((x + .52, y + 2.42), (x + .52, y)), ((x - .52, y + 2.42), (x + .52, y + 2.42)))]
    if st == 2:
        m.box((x, y + 1.2, -.03), (1.14, 2.42, .05), '98a2a6', .008, '+z', 10); [m.box((x, y + .16 + i * .16, -.058), (.96, .05, .004), '6b7478', 0, '+z') for i in range(14)]; m.box((x + .40, y + 1.05, -.07), (.10, .18, .03), '4a5054', .005); return
    fr = 'c9c5b9'; [m.box((x + s * .485, y + 1.21, .05), (.07, 2.42, .09), fr, 0, '+z') for s in (-1, 1)]; m.box((x, y + 2.385, .05), (1.04, .07, .09), fr, 0, '+z'); m.box((x, y + 2.07, .05), (.92, .06, .09), fr, 0, '+z'); glass(m, x - .44, x + .44, y + 2.10, y + 2.35, .07, m.rng.random())
    m.box((x, y + 1.02, .065), (.90, 2.04, .05), c, 0, '+z'); m.box((x, y + 1.02, .038), (.74, 1.84, .012), sh(c, 1.07), .005, '+z'); m.box((x, y + .13, .036), (.86, .22, .012), sh(c, .72), 0, '+z'); m.box((x, y + 1.02, .026), (.28, .065, .02), 'b9a36a', .004, '+z', 10); m.box((x, y + 1.02, .014), (.21, .025, .004), '3a352c', 0, '+z'); m.box((x - .37, y + 1.05, .025), (.05, .13, .02), GAL, .004, '+z', 10); m.box((x - .37, y + 1.05, -.0), (.028, .028, .05), GAL, .004, '', 10); m.lathe([(.02, -.012), (.014, -.02), (0, -.022)], 'b9a36a', 8, (x, y + 1.52, .02), True, 2)
    for i in range(3): m.box((x + [-.2, .15, .28][i], y + [.35, .62, .28][i], .031), ([.16, .10, .08][i], .012, .004), sh(c, .66), 0, '+z')
    if y > 2: glass(m, x - .30, x + .30, y + .95, y + 1.85, .024, m.rng.random()); [m.box((x + q, y + 1.40, .018), (.03, .94, .012), sh(c, 1.15), 0, '+z') for q in (-.31, 0, .31)]
    m.box((x, y + .02, -.02), (1.04, .05, .20), CON, 0, '', 9); m.box((x, y + .012, -.42), (.74, .02, .42), '4d4338', 0, '-y')
    if st == 1:
        [m.box((x + q, y + 1.03, -.03), (.02, 2.02, .02), '2f3438', 0) for q in np.linspace(-.46, .46, 9)]; [m.box((x, y + q, -.03), (1.0, .05, .03), '2f3438', 0) for q in (.06, 1.03, 2.03)]; m.box((x + .38, y + 1.03, -.045), (.14, .20, .05), '3b4246', .005)
    if meter: m.box((x + .82, y + .55, -.03), (.42, .62, .06), 'c2bcae', .01, '+z'); m.box((x + .82, y + .55, -.064), (.34, .54, .006), 'b4ad9e', 0, '+z')
    # bulkhead lamp
    m.lathe([(.0, -.005), (.13, -.01), (.135, -.05), (.12, -.055)], '3f4448', 12, (x - .82, y + 2.12, 0), True, 2); m.kind = 11 if lamp else 0; m.aux = .55 if lamp else 0; m.lathe([(.115, -.05), (.10, -.085), (.05, -.105), (0, -.11)], 'f6dfae' if lamp else '77756c', 12, (x - .82, y + 2.12, 0), True, 2); m.kind = 0; m.aux = 0
def dish(m, x, y, a=30): # satellite dish
    if LOD: return
    m.tube([(x, y, 0), (x, y, -.16), (x, y + .10, -.22)], .018, GAL, 6); m.push(x, y + .12, -.24, a, 24); P = [(0, .05)] + [(r, .05 - r * r * .55) for r in np.linspace(.06, .30, 6)]; m.lathe([(r, y_) for r, y_ in P], 'c3c4bf', 18, (0, 0, 0), True, 2); m.lathe([(r, y_ + .006) for r, y_ in P][::-1], '9fa19c', 18, (0, 0, 0), True, 2); m.tube([(0, -.26, .02), (0, -.12, -.24)], .010, GAL, 5); m.box((0, -.11, -.26), (.05, .06, .09), '5a5f63', .008); m.pop()
def cloth(m, x, y, w, l, col, z, seed, stripe=None): # something hung over the rail to dry
    q = np.random.default_rng(seed); n = 9; xs = np.linspace(-w / 2, w / 2, n); wv = lambda t, k: np.sin(t * 7 / w + seed) * .025 * k
    for sg, L in ((-1, l), (1, l * .55)):
        rows = [0, .35, .7, 1.]; V = [(x + a, y + .012 - L * r + (.02 * np.sin(a * 9 + seed) if r == 1 else 0), z + sg * (.030 + .02 * r) + wv(a, r)) for r in rows for a in xs]; F = []
        for j in range(3):
            for i in range(n - 1): p = j * n + i; t = [(p, p + n + 1, p + 1), (p, p + n, p + n + 1)]; F += t if sg < 0 else [k[::-1] for k in t]
        c = np.array([rgb(stripe) if stripe and (i // 2) % 2 else rgb(col) for _ in rows for i in range(n)]); N = np.array([(-np.cos(a * 7 / w + seed) * .35, 0, sg) for _ in rows for a in xs], float); m.add(V, F, c, N)
def airer(m, x, y, z, ry=0): m.push(x, y, z, ry); [m.tube([(s * .30, 0, t * .22), (s * .30, .95, -t * .22)], .010, 'c9cdd0', 4) for s in (-1, 1) for t in (-1, 1)]; [m.tube([(-.30, h, t), (.30, h, t)], .007, 'c9cdd0', 4) for h, t in ((.95, .22), (.95, -.22), (.95, 0), (.60, .1), (.60, -.1))]; [cloth(m, a, .95, .22, .5, c, t, i) for i, (a, t, c) in enumerate(((-.15, .22, '6d7f95'), (.13, .22, 'c9c2b4'), (-.05, -.22, '4b4f5e'), (.10, 0, '9a5b5e')))]; m.pop()
# ------------------------------------------------------------------ the block
def rail(m, x0, x1, y, col, seed, odd): # posts, rusty panels, handrail along a deck
    n = max(1, round((x1 - x0) / 1.7)); z = -1.84; q = np.random.default_rng(seed)
    if LOD: m.box(((x0 + x1) / 2, y + .55, z), (x1 - x0, .82, .03), col, 0); m.box(((x0 + x1) / 2, y + 1.10, z), (x1 - x0, .05, .06), '5d6470', 0); return
    for i in range(n + 1): x = x0 + (x1 - x0) * i / n; m.box((x, y + .55, z), (.05, 1.10, .05), '5d6470', 0); m.box((x, y + .01, z), (.13, .02, .11), '6a5a4c', 0); streak(m, x, y - .02, .07, .22 + .3 * q.random(), (CON, RUST), z - .075, 9) if q.random() < .6 else None
    m.box(((x0 + x1) / 2, y + 1.11, z), (x1 - x0 + .05, .05, .07), '6a717c', .012)
    for i in range(n):
        a = x0 + (x1 - x0) * i / n + .045; b = x0 + (x1 - x0) * (i + 1) / n - .045; s = odd.get(i, 0); c = (a + b) / 2
        if s == 1: m.push(c, y + .52, z - .035, 0, 0, 2.5); m.box((0, 0, 0), (b - a + .12, .78, .02), 'a98b62', 0, '', 8); m.pop(); continue
        if s == 2: [m.box((c, y + h, z), (b - a, .09, .03), 'b59a6c', 0, '', 8) for h in (.35, .75)]; continue
        m.box((c, y + .55, z), (b - a, .80, .022), sh(col, .93 + .12 * q.random()), 0); m.box((c, y + .15, z), (b - a, .03, .035), '5d6470', 0); m.box((c, y + .95, z), (b - a, .03, .035), '5d6470', 0)
        for _ in range(2): w = q.uniform(.08, .28); xx = q.uniform(a + .15, b - .15); blob(m, xx, y + q.choice([.20, .90]), w, w * .30, RUST, 9, int(q.integers(999)), z - .0135, 9)
@part
def court(m):
    q = np.random.default_rng(5); H = 9.; stat = {(0, 2): 1, (0, 4): 2, (2, 1): 2, (1, 3): 1}; holes = [[], [], []]; todo = []; D = [['3f5f57', '4a4f68', '6d4a55', '74604a', '4f5d70'], ['56665a', 'a5464b', '4a5068', '6a5a52', '3f5a66'], ['7a6a52', '4d5a58', '64465a', '3f4a63', '5a6a5a']]
    for fl in range(3):
        for i in range(5):
            x = 14. - i * 6.8; y = fl * 3.; st = stat.get((fl, i), 0); w0 = 1 if (st == 2 or (fl, i) in ((0, 1), (2, 3))) else 3 if (fl, i) in ((1, 0), (2, 4), (0, 3)) else 0
            todo.append((fl, i, x, y, st, w0)); holes[fl] += [(x - .52, x + .52, y, y + 2.42), (x + 1.10, x + 2.80, y + .95, y + 2.25), (x - 2.55, x - 1.25, y + 1.05, y + 2.25), (x - 3.35, x - 2.85, y + 1.45, y + 2.25)]
    P = [(BR, 1), (R1, 2), (R0, 2)]
    for fl in range(3): c, k = P[fl]; m.wall(-W / 2, W / 2, fl * 3., fl * 3. + 3., holes[fl] if not LOD else [], c, k, .3 + fl, .9 if not LOD else 40)
    for fl, i, x, y, st, w0 in todo:
        c = P[fl][0]; s2 = 2 if st == 2 else 0; door(m, x, y, D[fl][i], c, st, (fl, i) not in ((0, 1), (1, 0), (2, 3), (1, 4)), not (fl == 1 and i == 1)); cas(m, x + 1.95, y + .95, 1.70, 1.30, c, 2 if s2 else w0, 2); cas(m, x - 1.90, y + 1.05, 1.30, 1.20, c, 2 if s2 else (1 if (fl, i) == (1, 4) else 0), 2); cas(m, x - 3.10, y + 1.45, .50, .80, c, s2, 1)
    if not LOD:
        for x, y, a, b, s in ((9.9, 5.1, .52, .34, 3), (-3.4, 3.45, .62, .36, 5), (-10.0, 5.3, .40, .42, 8), (3.7, 8.3, .55, .30, 11), (-15.9, 6.6, .48, .55, 13), (-9.6, 6.5, .36, .24, 17)): patch(m, x, y, a, b, s)
        for x, y in ((12.3, 5.75), (5.0, 5.7), (-1.2, 5.72), (-8.1, 5.75), (11.2, 8.9), (-2.6, 8.9), (-12.0, 8.9), (4.4, 8.85)): [streak(m, x + d, y, w, l, (R0, .76)) for d, w, l in ((0, .22, 1.4), (.24, .12, .8), (-.2, .10, 1.0))]
        # pipes, a broken one weeping green
        for x in (16.7, 3.05, -10.55): m.tube([(x, 9.0, -.07), (x, .1, -.07)], .05, '6e7478', 7); [m.box((x, y, -.05), (.17, .05, .10), '5a6064', 0) for y in (.8, 2.4, 3.9, 5.4, 6.9, 8.4)]
        streak(m, 3.05, 5.6, .5, 2.5, (R1, '7f8668'), -.0045); streak(m, 16.7, 2.4, .42, 2.3, (BR, '6f7a58'), -.0045, 1)
        for x, y, a in ((12.9, 5.05, 28), (6.4 - .5, 8.2, 24), (-4.75, 5.15, 30), (-15.0, 8.1, 34), (-1.7, 8.3, 26), (15.4, 8.35, 30)): dish(m, x, y, a)
        scrawl(m, 'VEX', -.95, .16, .66, '1d1f26', .05, -.012, .12); scrawl(m, 'KOZ', 9.9, .24, .50, 'b8553f', .035, -.012, .1); scrawl(m, 'SKUG', -10.5, 3.22, .46, '2b3d6a', .03, -.012, .08)
    # decks, columns, rails
    for y in (3., 6.):
        m.box((0, y - .11, -.95), (W, .22, 1.94), CON, .0, '', 9); m.box((0, y - .24, -.95), (W, .05, 1.70), sh(CON, .72), 0, '+y', 9)
        if not LOD:
            for x in (-14.2, -5.1, 1.2, 8.8, 13.1): blob(m, x, y - .12, .30, .075, RUST, 9, int(x * 10) % 97 + 3, -1.925, 9)
    for f, y in ((0, 0.), (1, 3.)):
        for i in range(6): x = [-16.85, -10.2, -3.4, 3.4, 10.2, 16.85][i]; m.box((x, y + (2.76 if not y else 2.76) / 2, -1.74), (.26, 2.78, .26), sh(CON, .96), .02 if not LOD else 0, '+y -y', 9)
    rail(m, -17., 17., 3., '4d8480', 4, {3: 1, 11: 2}); rail(m, -17., 17., 6., '9a6a4c', 9, {7: 1, 15: 1})
    m.box((-17.0, 3.55, -.95), (.06, 1.10, 1.8), '5d6470', 0); m.box((-17.0, 6.55, -.95), (.06, 1.10, 1.8), '5d6470', 0); m.box((17.0, 3.55, -.95), (.06, 1.10, 1.8), '5d6470', 0); [m.box((x, y + .95, -.92), (.05, 1.86, 1.76), sh(CON, .97), 0, '', 9) for y in (3., 6.) for x in (10.6, 3.8, -3., -9.8)]; m.box((17.0, 6.55, -.95), (.06, 1.10, 1.8), '5d6470', 0)
    if not LOD:
        # life on the decks
        cloth(m, 10.9, 4.14, 1.15, .95, '8a9bb0', -1.84, 2, 'c9c6ba'); cloth(m, -6.8, 4.14, .8, .7, 'b06a62', -1.84, 5); cloth(m, 1.9, 7.14, 1.3, 1.0, 'b9b093', -1.84, 3); cloth(m, -11.9, 7.14, .7, .75, '6f7f6a', -1.84, 6, 'd2cdbd'); airer(m, -1.7, 3.0, -.55, 90); airer(m, 12.0 - 2.4, 6.0, -.50, 90)
        m.push(-9.4, 3.0, -.45, 20); backs.K['crates'](m); m.pop(); m.push(15.9, 6.0, -.45, 60); backs.K['binbags'](m); m.pop(); m.push(-15.8, 3.0, -.5, 200); backs.K['binbags'](m); m.pop()
        for x, y in ((5.75, 3.), (-7.6, 6.), (0 - 1.1, 0.)): m.lathe([(.0, 0), (.11, 0), (.15, .24), (.16, .25), (.14, .25), (.13, .22), (0, .22)], '9a5a42', 10, (x, y, -.28)); [m.tube([(x, y + .2, -.28), (x + .06 * np.cos(a), y + .42, -.28 + .06 * np.sin(a)), (x + .16 * np.cos(a), y + .46, -.28 + .16 * np.sin(a))], .008, '8d7a4e', 4) for a in (0, 1.4, 2.9, 4.3)]
    # flat roof: felt edge, tank room, aerials
    m.box((0, 9.22, DP / 2 - .12), (W + .3, .46, DP + .55), '6f6a62', .02 if not LOD else 0, '', 9); m.quad((-W / 2, 9.46, -.2), (W / 2, 9.46, -.2), (W / 2, 9.46, DP), (-W / 2, 9.46, DP), '57595b'); m.box((4.0, 10.3, 5.2), (4.2, 1.7, 2.8), sh(BR, .95), 0, '-y', 1); m.box((4.0, 11.2, 5.2), (4.6, .14, 3.2), '6f6a62', 0, '', 9)
    for x, z, h in ((-12., 3., 2.6), (-4., 2.4, 2.1), (9.2, 3.2, 2.9), (14., 2.6, 2.2)):
        m.tube([(x, 9.4, z), (x, 9.4 + h, z)], .022 if not LOD else .03, '7d858a', 5 if not LOD else 3); a = np.array([.8, 0, .35]); p = np.array([x, 9.3 + h, z]); m.tube([p - a, p + a], .012, '7d858a', 4 if not LOD else 3)
        if not LOD: [m.tube([p + a * t - [-.12, 0, .28], p + a * t + [-.12, 0, .28]], .007, '7d858a', 4) for t in np.linspace(-.9, .9, 8)]
    if not LOD: [m.lathe([(.10, 9.4), (.10, 9.95), (.17, 9.97), (.17, 10.05), (0, 10.09)], GAL, 9, (x, 0, z)) for x, z in ((-8, 5), (-1.2, 6), (11.5, 5.4))]
    # back and gables
    m.push(0, 0, DP, 180); hb = [(x - .85, x + .85, y + .95, y + 2.2) for y in (0, 3, 6) for x in np.linspace(-14.6, 14.6, 9)]; m.wall(-W / 2, W / 2, 0, 9, hb if not LOD else [], R0, 2, 7., 1.4 if not LOD else 40)
    for j, (a, b, c, d) in enumerate(hb): cas(m, (a + b) / 2, c, b - a, d - c, R0, {4: 1, 11: 2, 20: 3, 25: 1}.get(j, 0), 2)
    if not LOD: [m.tube([(x, 9.1, -.08), (x, .1, -.08)], .055, '5f6569', 7) for x in (-12.8, -5.5, 1.8, 9.1)]; [streak(m, x, 9., .4, 2.6, (R0, .78)) for x in (-10, -2, 6, 13)]
    m.pop()
    for s in (-1, 1):
        m.push(s * W / 2, 0, DP / 2, -90 * s); m.wall(-DP / 2, DP / 2, 0, 9, [], R0 if s > 0 else BR, 2 if s > 0 else 1, 3. + s, 1.2 if not LOD else 40)
        if not LOD and s > 0: patch(m, 1.5, 5.6, .8, .6, 21); [streak(m, x, 9., .35, l, (R0, .76)) for x, l in ((-3.2, 3.6), (-1., 2.2), (2.6, 4.2))]
        m.pop()
    # lift tower
    m.push(-19., 0, .5)
    for a, b, ry, w in ((0, 0, 0, 4.), (0, 5., 180, 4.), (-2., 2.5, 90, 5.), (2., 2.5, -90, 5.)): m.push(a, 0, b, ry); m.wall(-w / 2, w / 2, 0, 10.8, [(-1.3, -.2, 0, 2.2)] if (b == 0 and not LOD) else [], BR, 1, a + b, 1.2 if not LOD else 40); m.pop()
    m.box((0, 10.95, 2.5), (4.3, .30, 5.3), CON, .02 if not LOD else 0, '-y', 9)
    if not LOD:
        m.box((-.75, 1.1, .06), (1.1, 2.2, .06), '3c5563', 0, '+z'); m.box((-.75, 1.55, .024), (.62, .85, .01), '6f8791', 0, '+z', 10); [m.box((-.75 + a, 1.55, .016), (.006, .85, .004), '46585f', 0, '+z') for a in np.linspace(-.25, .25, 6)]; [m.box((-.75, 1.55 + a, .016), (.62, .006, .004), '46585f', 0, '+z') for a in np.linspace(-.35, .35, 8)]; m.box((-.36, 1.02, .0), (.04, .30, .05), GAL, .01, '', 10)
        [m.box((.9, y, -.004), (.34, 1.5, .02), '55676f', 0, '+z', 10) for y in (4.2, 6.6)]; [m.box((.9, y - .80, -.03), (.5, .08, .10), CON, 0, '+z', 9) for y in (4.2, 6.6)]; m.box((.55, 1.75, -.02), (.62, .46, .03), 'c9c5b6', .006, '+z'); m.box((.55, 1.75, -.037), (.54, .38, .004), '2d4250', 0, '+z'); [m.box((.55, 1.84 - i * .09, -.041), ([.40, .30, .36][i], .03, .003), 'd9d6c8', 0, '+z') for i in range(3)]
        m.quad((-1.02, 1.32, .010), (-.56, 1.30, .010), (-.55, 1.62, .010), (-1.01, 1.64, .010), 'e9e5d6'); streak(m, 1.6, 10.8, .4, 3.4, (BR, .74), -.004, 1, 0); streak(m, -1.6, 10.8, .3, 2.2, (BR, .74), -.004, 1, 0)
    m.pop()
    binstore(m)
    if not LOD: porch(m)
    # the slab out front: cracked, oil-stained, weeds in the joints
    for x0, x1, z0, z1 in ((-21.5, 23., -1.5, 0), (-21.5, -20.95, -3, -1.5), (-18.55, 23., -3, -1.5)): m.box(((x0 + x1) / 2, -.005, (z0 + z1) / 2), (x1 - x0, .06, z1 - z0), 'a29c90', 0, '-y', 9) # with a gap where the steps come up (built in town.gd, to suit the slope)
    if not LOD:
        for i in range(17): m.box((-20 + i * 2.95, .026, -1.5 if i else -.75), (.03, .004, 3.0 if i else 1.5), '77736a', 0, '-y')
        for x, z in ((-12.5, -2.2), (3.8, -2.4), (14.9, -2.0), (21.0, -2.5)):
            r = np.random.default_rng(int(x * 7) + 200)
            for _ in range(9): a = r.uniform(0, 6.28); b = r.uniform(.10, .26); p = np.array([x + r.normal(0, .12), .02, z + r.normal(0, .12)]); m.tube([p, p + [np.cos(a) * b * .4, b * .8, np.sin(a) * b * .4], p + [np.cos(a) * b * .9, b, np.sin(a) * b * .9]], [.008, .006, .002], ['7f8d55', '94955c'][_ % 2], 3)
def porch(m): # the way in, at the foot of the tower: a slab over the door, a lamp and the entry panel
    m.box((-19., 2.72, -.12), (3.7, .20, 1.25), CON, .02, '', 9); m.box((-19., 2.72, -.755), (3.7, .24, .04), '3f6f7f', .006); [m.tube([(x, 2.64, -.68), (x, 0, -.68)], .045, '6a737a', 8) for x in (-20.7, -17.3)]
    m.lathe([(.0, 2.60), (.15, 2.60), (.15, 2.56), (.13, 2.55)], '3f4448', 12, (-19.75, 0, -.15)); m.kind = 11; m.aux = .7; m.lathe([(.12, 2.55), (.10, 2.50), (0, 2.48)], 'f6dfae', 12, (-19.75, 0, -.15)); m.kind = 0; m.aux = 0
    m.box((-19.02, 1.36, .485), (.24, .46, .04), 'a9b1b4', .008, '+z', 10); [m.box((-19.02 + (i - 1) * .06, 1.48 - j * .052, .462), (.030, .026, .008), '4b5357' if (i, j) != (0, 2) else 'c9a24a', 0, '+z') for i in range(3) for j in range(5)]; [m.box((-19.02, 1.205 - i * .018, .463), (.13, .006, .004), '3a4145', 0, '+z') for i in range(3)]
    m.box((-19.75, .03, .10), (1.5, .06, .8), 'b4ada0', .01, '-y', 9)
def binstore(m): # brick box for the bins where the outside stairs used to be
    m.push(21., 0, 0)
    for c, d in (((-2.2, .8, 1.0), (.2, 1.6, 2.2)), ((2.2, .8, 1.0), (.2, 1.6, 2.2)), ((0, .8, 2.0), (4.6, 1.6, .2)), ((0, .8, -.02), (.24, 1.6, .2))): m.box(c, d, BR, 0, '-y', 1)
    m.box((0, 1.66, 1.0), (4.8, .12, 2.5), CON, .012 if not LOD else 0, '', 9)
    for a in (-1, 1): # slatted doors, one that no longer shuts
        m.push(a * 1.1 - .93, 0, -.04, 0 if a < 0 else 16); [m.box((.93, .12 + i * .17, 0), (1.84, .13, .03), sh('6f7f72', .94 + .02 * (i % 3)), 0, '', 8) for i in range(9)] if not LOD else m.box((.93, .8, 0), (1.84, 1.45, .03), '6f7f72', 0); [m.box((x, .8, .03), (.08, 1.5, .03), '5a675c', 0, '', 8) for x in (.12, 1.74)]; m.pop()
    if not LOD:
        m.push(-1.4, 0, -.65, 20); backs.K['binbags'](m); m.pop(); m.push(1.7, 0, -.55, 0, 74); backs.K['mattress'](m) if 'mattress' in backs.K else None; m.pop(); m.push(0, 0, -.13); scrawl(m, 'DUX', .9, .55, .42, 'd8d6cc', .035, -.012, .15) if 0 else None; m.pop()
        streak(m, 2.0, 1.6, .3, .8, (BR, .74), -.13, 1, 0)
    m.pop()
# ------------------------------------------------------------------ rough bits for the streets round about (1 m square ones are stretched to the window)
@part
def ply(m): m.kind = 8; [m.box((x, 0, -.012 - .004 * i), (w, 1, .024), c, 0, '+z') for i, (x, w, c) in enumerate(((-.17, .66, 'ab8c62'), (.33, .34, '9d7f58')))]; m.kind = 0; [m.box((x, y, -.030), (.022, .018, .008), '5d5a55', 0, '+z') for x in (-.46, .10, .20, .46) for y in (-.46, 0, .46)]; streak(m, .2, .5, .3, .7, (rgb_hex('9d7f58'), .72), -.026, 8)
@part
def ply_t(m): K['ply'](m); scrawl(m, 'KOZ', .36, -.22, .38, '20222a', .05, -.032, .1, .60)
@part
def screen(m): m.box((0, 0, -.03), (1, 1, .06), '98a2a6', .01, '+z', 10); [m.box((0, -.5 + (i + .5) / 9, -.062), (.93, .03, .004), '5f686c', 0, '+z') for i in range(9)]; [m.box((s * .47, 0, -.066), (.03, .98, .01), 'b2babd', 0, '+z', 10) for s in (-1, 1)]
@part
def doorsteel(m): m.box((0, 1.10, -.05), (1.12, 2.20, .05), '98a2a6', .008, '+z', 10); [m.box((0, .16 + i * .16, -.078), (.94, .05, .004), '6b7478', 0, '+z') for i in range(13)]; m.box((.38, 1.05, -.09), (.10, .18, .03), '4a5054', .005); m.box((-.1, 1.5, -.082), (.28, .20, .004), 'd8c24a', 0, '+z'); [m.box((-.1, 1.55 - i * .05, -.086), (.20, .016, .002), '2a2c30', 0, '+z') for i in range(3)]
@part
def doorply(m): m.kind = 8; m.box((0, 1.08, -.05), (1.10, 2.16, .03), 'a4855d', 0, '+z'); m.kind = 0; [m.box((x, y, -.069), (.022, .018, .008), '5d5a55', 0, '+z') for x in (-.5, .5) for y in (.1, .8, 1.5, 2.1)]; scrawl(m, 'VEX', .40, .95, .34, 'b8553f', .035, -.070, .1)
@part
def dish2(m): dish(m, 0, 0, 28); m.tube([(0, 0, -.02), (.05, -.4, -.02), (-.02, -.9, -.02), (.03, -1.5, -.02)], .008, '2a2c30', 4)
@part
def tag1(m): scrawl(m, 'VEX', .75, 0, .62, '1d1f26', .048, -.012, .12)
@part
def tag2(m): scrawl(m, 'KOZ', .60, 0, .50, 'b8553f', .035, -.012, .10)
@part
def tag3(m): scrawl(m, 'DUX', .60, 0, .48, 'd8d6cc', .035, -.012, .15)
@part
def tag4(m): scrawl(m, 'NORA', .55, 0, .30, '2b3d6a', .024, -.012, .10)
@part
def throw1(m): scrawl(m, 'SKUG', 2.0, 0, 1.12, 'c97f9a', .20, -.012, .10, .78, '23242c', 'f3e6ea', 1.02)
@part
def throw2(m): scrawl(m, 'RENT', 2.0, 0, 1.10, '6fa6b0', .19, -.012, .08, .80, '1f2430', 'e6f2f2', 1.04)
@part
def throw3(m): scrawl(m, 'DUKES', 2.3, 0, 1.0, 'cfae57', .17, -.012, .10, .76, '2a2320', 'f6ecd0', 1.04)
@part
def gutter_b(m): # a length of gutter that has let go at one end
    m.push(0, 0, -.12, 0, 0, -17); m.lathe([(.06, -.95), (.06, .95), (.05, .95), (.05, -.95)], '4c5257', 8, (0, 0, 0), True, 0); m.pop(); m.box((.86, .20, -.06), (.03, .12, .12), '4c5257', 0)
def weed(m, x, z, h, seed, n=9, cols=('7f8d55', '94955c')):
    r = np.random.default_rng(seed)
    for i in range(n): a = r.uniform(0, 6.28); b = h * r.uniform(.45, 1.); p = np.array([x + r.normal(0, .06), 0, z + r.normal(0, .06)]); m.tube([p, p + [np.cos(a) * b * .25, b * .8, np.sin(a) * b * .25], p + [np.cos(a) * b * .7, b, np.sin(a) * b * .7]], [.009, .007, .002], cols[i % 2], 3)
@part
def weeds(m): [weed(m, x, z, h, i) for i, (x, z, h) in enumerate(((-.7, 0, .26), (-.35, .06, .18), (.0, -.03, .34), (.4, .04, .22), (.75, 0, .28)))]; [m.box((x, .008, z), (.10, .012, .07), c, 0) for x, z, c in ((-.5, -.12, 'c9c2b4'), (.2, -.16, 'a8544a'), (.6, -.10, '6f8a94'))]
@part
def budd(m): # buddleia: grows out of any neglected wall
    r = np.random.default_rng(4)
    for i in range(9):
        a = r.uniform(0, np.pi) + np.pi; L = r.uniform(.5, 1.0); p = np.zeros(3); q = np.array([np.cos(a) * .35 * L, .75 * L, np.sin(a) * .30 * L]); e = q + [np.cos(a) * .35 * L, .10 * L, np.sin(a) * .25 * L]; m.tube([p, q, e], [.014, .010, .004], '7a6a4e', 4)
        for t in np.linspace(.25, 1, 7): c = p + (q - p) * min(t * 1.5, 1) + (e - q) * max(t * 1.5 - 1, 0); m.kind = 7; m.aux = 1.; [leafb(m, c, (np.cos(a + s * 1.3), .25, np.sin(a + s * 1.3)), (0, 1, -.4), .16, .05, ['6f8a5a', '7d9566'][int(s > 0)], True, .3) for s in (-1, 1)]; m.kind = 0; m.aux = 0
        if i % 2: m.lathe([(0, 0), (.035, .04), (.03, .12), (.012, .22), (0, .25)], '8a6aa8', 6, tuple(e))
@part
def flytip(m): # what somebody left on the corner
    m.push(-.75, 0, .1, 8); backs.K['mattress'](m); m.pop(); m.push(.45, 0, -.15, 30, 0, 0, .9); backs.K['binbags'](m); m.pop(); m.push(1.35, 0, .05, -24); m.box((0, .27, 0), (.70, .52, .50), '33363b', .03); m.box((0, .29, -.255), (.56, .40, .01), '15181c', .0); m.quad((-.10, .20, -.262), (.12, .16, -.262), (.18, .36, -.262), (-.04, .40, -.262), '3d454c'); m.pop(); m.push(.2, .03, -.62, 14); m.box((0, 0, 0), (.62, .03, .42), 'c79a63', 0); m.pop(); m.push(.95, 0, .30, 0, 12); m.box((0, .55, 0), (.75, 1.1, .03), 'd8d3c6', 0); m.pop()
@part
def rubble(m):
    r = np.random.default_rng(8); m.kind = 0
    for i in range(16): a = r.uniform(0, 6.28); d = abs(r.normal(0, .35)); m.push(np.cos(a) * d * 1.5, .03 + max(0, .22 - d * .5) * r.random(), np.sin(a) * d, r.uniform(0, 180), r.uniform(-25, 25), r.uniform(-25, 25)); m.box((0, 0, 0), (.215, .065, .10), ['96705c', '8a6552', 'a57e69', 'a9a294'][i % 4], .004); m.pop()
def flat(m, P, y, col, kind=9): c = np.mean(P, 0); V = [(c[0], y, c[1])] + [(x, y, z) for x, z in P]; n = len(P); k = m.kind; m.kind = kind; F = np.array([(0, i, i % n + 1) for i in range(1, n + 1)]); V = np.array(V); g = V[F]; f = np.cross(g[:, 2] - g[:, 0], g[:, 1] - g[:, 0])[:, 1] < 0; F[f] = F[f][:, ::-1]; m.add(V, F, col, np.tile([0, 1., 0], (len(V), 1)), V[:, [0, 2]]); m.kind = k
def ring(seed, rx, rz, n=13, lo=.72): q = np.random.default_rng(seed); return [(np.cos(t) * rx * s, np.sin(t) * rz * s) for t, s in zip(np.arange(n) * 2 * np.pi / n, q.uniform(lo, 1.1, n))]
@part
def pothole(m): P = np.array(ring(5, .62, .46)); flat(m, P * 1.16, .012, '5d5c60'); flat(m, P, .016, '3c3b40'); flat(m, P * .72 + [.04, .02], .020, '4b4640'); r = np.random.default_rng(2); [m.box((x, .03, z), (.05, .03, .04), '6d6c70', 0) for x, z in r.normal(0, .42, (9, 2))]
@part
def puddle(m): P = np.array(ring(9, .70, .50)); flat(m, P * 1.12, .012, '55545a'); flat(m, P, .016, '7f94a2', 10)
@part
def tarpatch(m): flat(m, [(-1.1, -.7), (1.0, -.74), (1.06, .68), (-1.04, .72)], .012, '55545a'); [flat(m, [(a, b), (a + w, b), (a + w, b + d), (a, b + d)], .015, '3f3e44') for a, b, w, d in ((-1.1, -.74, 2.1, .04), (-1.1, .69, 2.1, .04), (-1.1, -.7, .04, 1.4), (1.0, -.7, .04, 1.4))]
@part
def cracks(m):
    r = np.random.default_rng(7)
    for _ in range(4):
        p = np.array([r.uniform(-.4, .4), r.uniform(-.4, .4)]); a = r.uniform(0, 6.28); P = [p]
        for _ in range(7): a += r.normal(0, .55); p = p + np.array([np.cos(a), np.sin(a)]) * .24; P.append(p)
        P = np.array(P); T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); S = np.c_[-T[:, 1], T[:, 0]] * np.linspace(.022, .004, len(P))[:, None]
        for i in range(len(P) - 1): flat(m, [P[i] - S[i], P[i] + S[i], P[i + 1] + S[i + 1], P[i + 1] - S[i + 1]], .012, '3a393e')
def rgb_hex(c): return c
def make(n):
    global LOD; o = {}
    if n != 'court': LOD = 0; backs.LOD = 0; m = Mesh(3); K[n](m); return n, {sf + '0': d for sf, d in finish(m, Mesh(1), 0).items()}
    for l in (0, 1): LOD = l; backs.LOD = l; m = Mesh(3); K[n](m); o.update({sf + str(l): d for sf, d in finish(m, Mesh(1), l).items()})
    return n, o
if __name__ == '__main__':
    R = dict(map(make, sys.argv[1:] or list(K))); pack(R, H + '/../../../assets/street/court.bin'); print({k: [len(o['a%d' % l][6]) for l in (0, 1) if 'a%d' % l in o] for k, o in R.items()})
