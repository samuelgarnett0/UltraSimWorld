"""The railway station, car parks, the square and painted end walls. python rail.py -> assets/street/rail.bin
Pieces stand on y=0 and face -Z. Trains and platforms run along X; for the train and track y=0 is the bottom of the trench (1.2 m below the platform)."""
import sys, numpy as np; from parts import *; import shops as S; from shops import finish, crate
from backs import hut, leafy, IR, GAL, W0, W1, W2
K = {}
def part(f): K[f.__name__] = f; return f
NAVY = '1f3a5c'; DEEP = '27476e'; CYAN = '49b4cc'; PALE = 'e6ecee'; BRK = 'a3604a'; STN = 'cbbfa8'; GLS = '26343f'
def loft(m, secs, cols, caps=(False, False)): # skin over a row of cross-sections (each the same number of points); cols[j] colours the strip between points j and j+1
    P = np.array(secs, float); n, k = P.shape[:2]; du = np.gradient(P, axis=0); dv = np.gradient(P, axis=1); N = np.cross(dv, du); N /= np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9); ctr = P.mean((0, 1)); 
    if np.sum(N * (P - ctr)) < 0: N = -N
    for j in range(k - 1):
        c = cols[j]
        if c is None: continue
        V = np.r_[P[:, j], P[:, j + 1]]; Q = np.r_[N[:, j], N[:, j + 1]]; F = []
        for i in range(n - 1): F += [(i, i + 1, n + i + 1), (i, n + i + 1, n + i)]
        m.add(V, face(V, Q, F), c, Q)
def wheel(m, x, z): m.lathe([(0, -.07), (.40, -.07), (.42, -.04), (.42, .04), (.47, .05), (.47, .07), (0, .07)][::1 if z > 0 else -1] if False else [(0, -.07), (.42, -.07), (.42, .07), (0, .07)], '4a4f55', 16, (x, .42, z), False, 2)
def bogie(m, x):
    m.push(x, .32, 0)
    for s in (-1, 1): [wheel(m, dx, s * .75) for dx in (-1.15, 1.15)]; m.box((0, .52, s * .92), (3.1, .18, .10), '33383e', .02); [m.box((dx, .42, s * .95), (.34, .34, .14), '2b2f34', .03) for dx in (-1.15, 1.15)]; m.lathe([(.14, -.16), (.14, .16)], '6d757c', 8, (0, .62, s * 1.0))
    m.box((0, .45, 0), (2.4, .24, 1.5), '26292e', 0); m.pop()
# half of a carriage's outline, z and height above the rail, bottom to top
OUT = [(1.30, .98), (1.38, 1.12), (1.41, 1.45), (1.41, 2.02), (1.40, 2.10), (1.36, 2.92), (1.33, 3.02), (1.20, 3.30), (.92, 3.52), (.45, 3.64), (0, 3.67)]
BAND = [DEEP, DEEP, DEEP, CYAN, DEEP, DEEP, PALE, 'cfd8dc', 'b9c4ca', 'b9c4ca']
def carriage(m, x0, x1, doors, wins):
    Y = .32
    for s in (-1, 1):
        secs = [[(x, y + Y, s * z) for z, y in OUT] for x in np.linspace(x0, x1, 2)]; loft(m, secs, BAND)
        for x, w in wins: # one long dark pane with thin bars
            m.kind = 10; m.push(x, 2.52 + Y, s * 1.385, 0, 0); m.box((0, 0, 0), (w, .74, .05), GLS, .02); m.kind = 0; [m.box((-w / 2 + w * i / round(w / 1.3), 0, s * .028), (.05, .74, .012), '14191f', 0) for i in range(1, round(w / 1.3))]; m.box((0, .27, s * .030), (w, .03, .012), '14191f', 0); m.pop()
        for x in doors:
            m.box((x, 2.02 + Y, s * 1.405), (1.42, 1.98, .05), '16202c', .01); [m.box((x + d * .335, 2.02 + Y, s * 1.425), (.63, 1.88, .05), 'e9b949', .02) for d in (-1, 1)]; m.kind = 10; [m.box((x + d * .335, 2.42 + Y, s * 1.455), (.40, .86, .012), GLS, 0) for d in (-1, 1)]; m.kind = 0; m.box((x, 1.02 + Y, s * 1.46), (1.4, .05, .10), '5d666e', 0); m.kind = 11; m.aux = .5; m.box((x + .86, 2.1 + Y, s * 1.42), (.08, .08, .03), '7ff0d0', 0); m.kind = 0; m.aux = 0.
        m.box(((x0 + x1) / 2, .84 + Y, s * 1.18), (abs(x1 - x0) - 6.6 if abs(x1 - x0) > 10 else 3, .46, .10), '3a4148', .02)
    m.box(((x0 + x1) / 2, 1.0 + Y, 0), (x1 - x0, .10, 2.5), '2b2f34', 0); [m.box((x, .72 + Y, 0), (w, .5, 2.1), c, .03) for x, w, c in ((-2.2, 1.8, '3f464d'), (.2, 1.5, '4a5159'), (2.4, 1.6, '363c43'))]; [bogie(m, x) for x in (x0 + 2.6, x1 - 2.6)]
    [m.box((x, 3.70 + Y, 0), (2.4, .20, 1.5), 'a5b0b6', .06) or [m.box((x + d * .55, 3.805 + Y, 0), (.8, .02, .8), '5d666e', 0) for d in (-1, 1)] for x in (x0 + 4.4, x1 - 4.4)]
def gangway(m, x, s): Y = .32; m.box((x + s * .02, 2.1 + Y, 0), (.10, 2.3, 2.6), '20272f', 0); m.box((x + s * .22, 2.05 + Y, 0), (.42, 2.05, 1.2), '2b2f34', .04); m.box((x + s * .1, 1.05 + Y, 0), (.5, .16, .3), '3a4148', 0)
@part
def train_mid(m): # 18 m between couplings
    carriage(m, -8.8, 8.8, (-4.3, 4.3), ((-6.9, 2.6), (0, 6.2), (6.9, 2.6))); gangway(m, -8.8, -1); gangway(m, 8.8, 1); [m.sign('r_co', 0, 1.62 + .32, 2.2, s * -1.425, None, None, 0 if s > 0 else 180) for s in (1, -1)]
@part
def train_cab(m): # the driver's end faces -X
    Y = .32; carriage(m, -6.4, 8.8, (-2.6, 4.6), ((-4.95, 2.3), (1.0, 5.0), (7.0, 2.4))); gangway(m, 8.8, 1); m.sign('r_co', 1.0, 1.94, 2.2, -1.425); m.sign('r_co', 1.0, 1.94, 2.2, 1.425, None, None, 180)
    T = [(-6.4, 1., 1., 0.), (-7.1, .995, .995, 0.), (-7.7, .97, .97, .01), (-8.2, .92, .92, .02), (-8.55, .85, .84, .03), (-8.8, .75, .73, .05), (-8.95, .60, .60, .10)] # x, width, height of the crown, lift of the sill
    for s in (-1, 1):
        secs = []
        for x, w, ht, l in T:
            top = .98 + (3.67 - .98) * ht; secs.append([(x - max(0, (2.2 - y)) * .10 * (1 - w) * 2 + max(0, y - 2.0) * (1 - ht) * .9, .98 + l + (y - .98) * (top - .98 - l) / (3.67 - .98) + Y, s * z * w) for z, y in OUT])
        loft(m, secs, [DEEP, DEEP, DEEP, CYAN, DEEP, DEEP, PALE, 'cfd8dc', 'b9c4ca', 'b9c4ca'])
    e = secs[-1]; C = [(x, y, abs(z)) for x, y, z in e]; L = [(x, y, -z) for x, y, z in C]; ring_ = L + C[::-1]; V = np.array(ring_); c0 = V.mean(0) + [-.06, 0, 0]
    for i in range(len(ring_)): a, b = np.array(ring_[i]), np.array(ring_[(i + 1) % len(ring_)]); m.add([c0, a, b], [(0, 1, 2), (0, 2, 1)], 'f0b84a' if (a[1] + b[1]) / 2 < 2.15 else '18212b')
    m.kind = 10; m.quad((-9.02, 2.05, -.66), (-9.02, 2.05, .66), (-8.80, 2.68, .60), (-8.80, 2.68, -.60), GLS); m.quad((-9.02, 2.05, .66), (-9.02, 2.05, -.66), (-8.80, 2.68, -.60), (-8.80, 2.68, .60), GLS); m.kind = 0
    [m.push(-7.55, 2.72, s * 1.36, 0, 0) or setattr(m, 'kind', 10) or m.box((0, 0, 0), (.9, .62, .05), GLS, .02) or setattr(m, 'kind', 0) or m.pop() for s in (-1, 1)]
    m.kind = 11; m.aux = .8; [m.box((-9.03, 1.62, s * .62), (.05, .12, .26), 'fff2cf', 0) for s in (-1, 1)]; [m.box((-9.03, 1.42, s * .62), (.05, .08, .20), 'e2463c', 0) for s in (-1, 1)]; m.box((-8.86, 2.86, 0), (.05, .14, .80), 'ffb545', 0); m.kind = 0; m.aux = 0.
    m.box((-9.10, 1.02, 0), (.44, .24, .30), '33383e', .03); m.box((-8.7, .70, 0), (.5, .42, 1.9), '2b2f34', .04); m.box((-8.98, .78, 0), (.06, .30, 1.7), 'f0b84a', 0); [m.box((-9.0, 1.12, s * .5), (.12, .10, .24), '1d2024', 0) for s in (-1, 1)]
    m.box((-8.95, 3.02, .0), (.02, .02, 1.2), '14191f', 0)
@part
def track(m): # 4 m
    q = np.random.default_rng(3); m.kind = 9; m.prof([(-1.25, .22), (-1.75, .02)], -2, 2, '8b8378', False); m.prof([(1.75, .02), (1.25, .22)], -2, 2, '8b8378', False); m.quad((-2, .20, -1.25), (2, .20, -1.25), (2, .20, 1.25), (-2, .20, 1.25), '857d73'); [m.box((q.uniform(-2, 2), q.uniform(.20, .23), q.uniform(-1.3, 1.3)), (.09, .05, .07), sh('8f877c', q.uniform(.8, 1.15)), 0) for _ in range(60)]
    [m.box((-1.67 + i * .667, .245, 0), (.25, .10, 2.5), sh('b3aea3', q.uniform(.94, 1.04)), .02) for i in range(6)]; m.kind = 0
    for s in (-1, 1): m.box((0, .31, s * .75), (4, .03, .14), '6b4a36', 0); m.box((0, .36, s * .75), (4, .10, .03), '6b4a36', 0); m.box((0, .41, s * .75), (4, .04, .07), 'c3ccd2', 0)
    m.box((0, .40, 1.20), (4, .07, .08), '8a5a40', 0); [m.box((x, .32, 1.20), (.12, .14, .14), 'e4e0d4', 0) for x in (-1.3, .7)]
@part
def buffer(m): # stands across the end of the line, trains come from -Z
    [m.box((s * .75, .75, .1), (.12, 1.1, .14), 'b03a36', .01) for s in (-1, 1)]; [m.tube([(s * .75, 1.2, .1), (s * .75, .3, 1.5)], .06, 'b03a36', 5) for s in (-1, 1)]; m.box((0, 1.18, -.02), (2.4, .34, .22), 'b03a36', .02); [m.box((x, 1.18, -.135), (.22, .34, .01), 'f1efe6', 0) for x in (-.9, -.3, .3, .9)]; [m.lathe([(0, -.42), (.20, -.42), (.20, -.36), (.07, -.34), (.07, 0)], '33383e', 12, (s * .86, 1.18, -.14), True, 2) for s in (-1, 1)]; m.kind = 11; m.aux = .7; m.ball((0, 1.48, -.02), .07, 'ff4a3a', 8, 5); m.kind = 0; m.aux = 0.
@part
def platform(m): # 4 m of edge, the drop on the -Z side; top at y=0
    q = np.random.default_rng(6); m.kind = 2; m.quad((-2, -1.24, 0), (2, -1.24, 0), (2, -.12, 0), (-2, -.12, 0), '8f6a58', [(-2, 0), (2, 0), (2, 1.1), (-2, 1.1)]); m.kind = 9; [m.box((-1.5 + i, -.055, .22), (.985, .13, .62), sh('cfc7b6', q.uniform(.96, 1.04)), .015) for i in range(4)]; m.kind = 0
    m.box((0, .013, .06), (4, .006, .12), 'f4f3ec', 0); m.box((0, .014, .98), (4, .008, .10), 'e8b43a', 0); m.box((0, .012, .72), (4, .014, .40), 'cdb98a', 0); [m.box((-1.9 + i * .2, .022, .59 + j * .13), (.05, .012, .05), 'b9a473', 0) for i in range(20) for j in range(3)]
@part
def canopy(m): # one 6 m bay, 4.8 deep, on a single iron column
    I = '2f5f86'; m.lathe([(.24, 0), (.24, .18), (.15, .30), (.11, .42), (.095, 2.5), (.14, 2.62), (.10, 2.72), (.10, 3.3)], I, 12); m.lathe([(.125, .95), (.145, .98), (.125, 1.01)], 'd9b25c', 12); m.lathe([(.12, 2.44), (.16, 2.5), (.12, 2.56)], 'd9b25c', 12)
    for ry in (0, 90, 180, 270): # curled brackets
        m.push(0, 0, 0, ry); A = np.linspace(0, np.pi / 2, 9); r = 1.5 if ry % 180 else 1.25; m.tube([(.08 + r * (1 - np.cos(a)), 2.0 + r * .82 * np.sin(a), 0) for a in A], .035, I, 5); m.tube([(.08, 2.75, 0), (.08 + r * .55, 3.12, 0)], .022, I, 4); m.lathe([(.16, -.015), (.20, 0), (.16, .015)], I, 14, (.50, 2.83, 0), True, 2); m.pop()
    m.box((0, 3.32, 0), (6, .16, .14), I, 0); [m.box((x, 3.32, 0), (.10, .14, 4.7), I, 0) for x in (-2.95, 0, 2.95)]
    for s in (-1, 1):
        V = [(-3, 3.40, s * 2.4), (3, 3.40, s * 2.4), (3, 3.86, 0), (-3, 3.86, 0)]; m.quad(*V[::1 if s < 0 else -1], '6d7f8a'); m.quad(*[(x, y - .05, z) for x, y, z in V][::-1 if s < 0 else 1], 'e7e3d6'); [m.box((-2.75 + i * .5, 3.64 + .02, s * 1.2), (.05, .05, .02), '5c6d77', 0) for i in range(0)]
        for i in range(12): x = -3 + (i + .5) * .5; m.poly([(x - .24, 3.42), (x + .24, 3.42), (x + .24, 3.10), (x, 2.92), (x - .24, 3.10)], s * 2.42 - .015, s * 2.42 + .015, 'f1ede0' if i % 2 else '7fb0c4', True, True)
        m.box((0, 3.44, s * 2.43), (6, .10, .08), I, .01)
    m.kind = 11; m.aux = .55; [m.box((x, 3.26, s * 1.3), (1.3, .05, .14), 'fff0cf', 0) for x in (-1.5, 1.5) for s in (-1, 1)]; m.kind = 0; m.aux = 0.
@part
def nameboard(m): # the big one, readable both ways
    [m.lathe([(.05, 0), (.045, 1.9), (0, 1.94)], NAVY, 8, (x, 0, 0)) for x in (-1.12, 1.12)]; m.sign('r_name', 0, 1.62, 2.4, -.03, None, .02); m.sign('r_name', 0, 1.62, 2.4, .03, None, .02, 180)
@part
def departures(m): # hanging pair of screens on a post
    m.lathe([(.16, 0), (.16, .04), (.06, .08), (.05, 2.9), (0, 2.92)], NAVY, 10); m.box((0, 2.42, 0), (2.06, 1.10, .16), '20262d', .02); m.sign('r_dep', 0, 2.42, 1.9, -.09); m.sign('r_dep', 0, 2.42, 1.9, .09, None, None, 180); [m.box((s * .7, 1.80, 0), (.05, .16, .05), NAVY, 0) for s in (-1, 1)]
def _num(k):
    def f(m): m.lathe([(.05, 0), (.04, 2.55), (0, 2.6)], NAVY, 8); m.sign(k, 0, 2.28, .52, -.05, None, .03); m.sign(k, 0, 2.28, .52, .05, None, .03, 180); m.sign('r_way', 0, 1.86, 1.0, -.05, None, .03); m.sign('r_way', 0, 1.86, 1.0, .05, None, .03, 180)
    return f
K['plat1'] = _num('r_p1'); K['plat2'] = _num('r_p2'); K['plat3'] = _num('r_p3')
@part
def platlamp(m): m.lathe([(.12, 0), (.12, .14), (.06, .26), (.045, 3.5), (.07, 3.56), (.03, 3.62)], '2f5f86', 10); m.tube([(-.75, 3.62, 0), (-.4, 3.86, 0), (0, 3.60, 0), (.4, 3.86, 0), (.75, 3.62, 0)], .025, '2f5f86', 5); [m.lathe([(.05, 3.60), (.17, 3.50), (.17, 3.47)], '2f5f86', 10, (x, 0, 0)) for x in (-.75, .75)]; m.kind = 11; m.aux = .5; [m.ball((x, 3.44, 0), (.12, .11, .12), 'fff0cf', 10, 6) for x in (-.75, .75)]; m.kind = 0; m.aux = 0.
@part
def gates(m): # four ticket gates, 4.6 m across
    for i in range(5):
        x = -2.1 + i * 1.05; m.box((x, .52, 0), (.24, 1.04, 1.7), 'c5ccd0', .04); m.box((x, 1.05, 0), (.25, .03, 1.6), '3a4148', .01); m.kind = 11; m.aux = .8; m.box((x, .86, -.856), (.12, .12, .01), '7ff0d0' if i % 3 else 'ff6a5a', 0); m.box((x, 1.07, -.62), (.14, .01, .16), CYAN, 0); m.kind = 0; m.aux = 0.
        if i < 4: m.kind = 10; [m.box((x + .525 + d * .20, .72, 0), (.36, .84, .03), '9cc3cf', .01) for d in (-1, 1)]; m.kind = 0
@part
def ticketm(m): c = DEEP; m.box((0, .86, 0), (.80, 1.72, .56), c, .04); m.box((0, 1.80, -.02), (.80, .22, .60), NAVY, .02); m.sign('r_tix', 0, 1.80, .72, -.325, .17); m.kind = 11; m.aux = .8; m.box((-.08, 1.32, -.285), (.42, .34, .01), 'bfe8f0', 0); m.kind = 0; m.aux = 0.; m.box((.28, 1.30, -.287), (.12, .20, .01), '20262d', 0); m.box((.28, 1.02, -.287), (.12, .06, .02), 'e8b43a', 0); m.box((-.05, .52, -.287), (.44, .18, .02), '14191f', .01); [m.box((-.24 + i * .10, 1.40 - (i % 2) * .10, -.292), (.07, .06, .003), '2f6f94', 0) for i in range(4)]
@part
def vending(m):
    m.box((0, .92, 0), (.92, 1.84, .78), 'b8403c', .03); m.kind = 11; m.aux = .35; m.box((-.10, 1.10, -.392), (.62, 1.28, .01), 'dfe9ec', 0); m.kind = 0; m.aux = 0.; q = np.random.default_rng(2)
    for r in range(5): m.box((-.10, .56 + r * .25, -.40), (.62, .02, .02), '5d666e', 0); [m.box((-.34 + i * .115, .66 + r * .25, -.41), (.075, .16, .03), ['d8453f', 'e8b43a', '2f8fb0', '6fae5a', 'f1ede0', '7d5aa0'][q.integers(6)], .01) for i in range(5)]
    m.box((.33, 1.25, -.395), (.14, .30, .02), '20262d', .01); m.box((-.10, .30, -.395), (.60, .16, .02), '20262d', .01)
@part
def railbench(m): # back to back, armrests
    I = '2f5f86'; [m.tube([(x, 0, z * .30), (x, .42, z * .10), (x, .42, z * .50)], .025, I, 5) for x in (-1.1, 0, 1.1) for z in (-1, 1)]
    for s in (-1, 1): [m.box((0, .45, s * (.14 + i * .12)), (2.4, .03, .095), W0, .01, '', 8) for i in range(4)]; [m.box((0, .62 + i * .13, s * (.07 - i * .012)), (2.4, .095, .025), W0, .01, '', 8) for i in range(3)]; [m.tube([(x, .46, s * .50), (x, .66, s * .46), (x, .66, s * .10)], .02, I, 5) for x in (-1.15, 0, 1.15)]
@part
def clockpost(m): c = '2f5f86'; m.lathe([(.18, 0), (.18, .20), (.08, .38), (.06, 2.9), (.10, 3.0), (0, 3.05)], c, 10); m.lathe([(.46, -.12), (.50, -.10), (.50, .10), (.46, .12), (0, .12)], c, 20, (0, 3.42, 0), True, 2); [m.push(0, 3.42, 0, ry) and (setattr(m, 'kind', 11), setattr(m, 'aux', .7), m.lathe([(.43, 0), (.43, .02), (0, .02)], 'f4f0e2', 20, (0, 0, -.13), True, 2), setattr(m, 'kind', 0), setattr(m, 'aux', 0.), [m.box((np.sin(a) * .35, np.cos(a) * .35, -.155), (.03, .03, .005), '20242a', 0) for a in np.linspace(0, 6.283, 13)[:-1]], m.box((.06, .10, -.158), (.03, .26, .004), '20242a', 0), m.box((-.10, -.04, -.158), (.26, .025, .004), '20242a', 0)) and m.pop() for ry in (0, 180)]; m.ball((0, 3.98, 0), .06, 'd9b25c', 8, 6)
@part
def luggage(m): m.box((0, .20, 0), (1.2, .06, .65), GAL, 0); [m.lathe([(.09, -.03), (.09, .03)], '26292e', 8, (x, .09, z), True, 2) for x in (-.45, .45) for z in (-.25, .25)]; m.tube([(-.6, .2, -.28), (-.68, 1.05, -.28), (-.68, 1.05, .28), (-.6, .2, .28)], .02, GAL, 5); m.box((-.2, .42, .02), (.62, .38, .46), '2f6f94', .05); m.box((.34, .40, -.05), (.38, .34, .5), 'b8503f', .05); m.box((-.15, .70, 0), (.5, .18, .36), '4a5159', .05); m.box((-.2, .62, .02), (.16, .05, .06), '20242a', 0)
@part
def portal(m): # tunnel mouths: 18 wide, two arches, track level y=-1.2, looks out along -Z
    B = '8f5f4c'; X = [-3.75, 3.75]; r = 2.55; sp = 2.2; top = 5.5; m.kind = 2
    def arch(cx, z): return [(cx + r * np.cos(a), sp + r * np.sin(a)) for a in np.linspace(0, np.pi, 17)]
    for cx in X:
        L = [(cx - r, -1.2), (cx - r, sp)] ; A = arch(cx, 0)
        x0, x1 = (-9, 0) if cx < 0 else (0, 9); uv = lambda P: [(p[0], p[1]) for p in P]
        P = [(x0, -1.2, 0), (cx - r, -1.2, 0), (cx - r, sp, 0), (x0, sp, 0)]; m.quad(*P, B, uv(P)); P = [(cx + r, -1.2, 0), (x1, -1.2, 0), (x1, sp, 0), (cx + r, sp, 0)]; m.quad(*P, B, uv(P)); P = [(x0, sp, 0), (cx - r, sp, 0), (cx - r, top, 0), (x0, top, 0)]; m.quad(*P, B, uv(P)); P = [(cx + r, sp, 0), (x1, sp, 0), (x1, top, 0), (cx + r, top, 0)]; m.quad(*P, B, uv(P))
        for i in range(16): (xa, ya), (xb, yb) = A[i], A[i + 1]; P = [(xb, yb, 0), (xa, ya, 0), (xa, top, 0), (xb, top, 0)]; m.quad(*P, B, uv(P))
        m.kind = 9
        for i in range(17): a = np.pi * i / 16; m.push(cx + (r + .16) * np.cos(a), sp + (r + .16) * np.sin(a), -.06, 0, 0, np.degrees(a)); m.box((0, 0, 0), (.42, .47, .16), sh('b9a98c', .95 + .08 * (i % 2)), .02); m.pop()
        m.box((cx, sp + r + .30, -.12), (.42, .62, .24), 'c9b99a', .03); m.kind = 0
        for i in range(16): (xa, ya), (xb, yb) = A[i], A[i + 1]; m.quad((xa, ya, 0), (xb, yb, 0), (xb, yb, 5.6), (xa, ya, 5.6), '1b1d22' if i % 2 else '17191e')
        [m.quad(*[(cx + s * r, -1.2, 0), (cx + s * r, -1.2, 5.6), (cx + s * r, sp, 5.6), (cx + s * r, sp, 0)][::s], '1d1f25') for s in (-1, 1)]; m.quad((cx - r, -1.2, 5.6), (cx + r, -1.2, 5.6), (cx + r, sp + r, 5.6), (cx - r, sp + r, 5.6), '08090b'); m.kind = 2
    m.kind = 9; m.box((0, top + .10, -.06), (18.1, .24, .5), 'b9a98c', .03); m.box((0, top + 1.18, -.02), (18.1, .16, .5), 'b9a98c', .03); m.kind = 2; m.box((0, top + .66, .05), (18.0, .92, .34), B, 0); m.box((0, 2.1, -.06), (.9, 6.8, .22), B, 0); m.kind = 0; m.kind = 9; m.lathe([(.50, 0), (.50, .06), (0, .06)], 'c9b99a', 20, (0, 4.3, -.20), True, 2); m.kind = 0; m.box((0, 4.3, -.21), (.62, .12, .02), '4a4036', 0); m.kind = 9; m.box((0, 5.42, 3.3), (18, .10, 6.4), '857d73', 0); m.kind = 0
def _archunit(k): # 6 m of viaduct seen from the street, with what is under it
    def f(m):
        B = '8f5f4c'; r = 2.1; sp = 1.9; top = 5.4; m.kind = 2; uv = lambda P: [(p[0] + k * 6, p[1]) for p in P]; A = [(r * np.cos(a), sp + r * np.sin(a)) for a in np.linspace(0, np.pi, 17)]
        for P in ([(-3, 0, 0), (-r, 0, 0), (-r, sp, 0), (-3, sp, 0)], [(r, 0, 0), (3, 0, 0), (3, sp, 0), (r, sp, 0)], [(-3, sp, 0), (-r, sp, 0), (-r, top, 0), (-3, top, 0)], [(r, sp, 0), (3, sp, 0), (3, top, 0), (r, top, 0)]): m.quad(*P, B, uv(P))
        for i in range(16): (xa, ya), (xb, yb) = A[i], A[i + 1]; P = [(xb, yb, 0), (xa, ya, 0), (xa, top, 0), (xb, top, 0)]; m.quad(*P, B, uv(P)); m.quad((xa, ya, 0), (xb, yb, 0), (xb, yb, .5), (xa, ya, .5), sh(B, .7))
        [m.quad(*[(s * r, 0, 0), (s * r, 0, .5), (s * r, sp, .5), (s * r, sp, 0)][::s], sh(B, .7)) for s in (-1, 1)]; m.kind = 9
        for i in range(17): a = np.pi * i / 16; m.push((r + .14) * np.cos(a), sp + (r + .14) * np.sin(a), -.04, 0, 0, np.degrees(a)); m.box((0, 0, 0), (.34, .39, .12), sh('b9a98c', .95 + .08 * (i % 2)), .02); m.pop()
        m.box((0, top + .10, -.04), (6.0, .22, .4), 'b9a98c', 0); m.box((0, top + 1.06, .0), (6.0, .16, .5), 'b9a98c', 0); m.kind = 2; m.box((0, top + .6, .06), (6.0, .82, .30), B, 0); m.box((-3, 2.7, -.05), (.5, 5.4, .16), B, 0); m.kind = 0
        D = [('3f6a86', '33586f'), ('5f7a5c', '4d654b'), ('a8573f', '8a4634'), ('4a5159', '3a4047')][k]; P = [(-r, 0)] + [(r, 0)] + [(r * np.cos(a), sp + r * np.sin(a)) for a in np.linspace(0, np.pi, 13)]; m.poly(P, .34, .36, D[1])
        if k in (0, 3): # roller shutter
            m.box((0, 1.35, .30), (3.2, 2.7, .08), D[0], 0); [m.box((0, .1 + i * .17, .25), (3.2, .02, .03), sh(D[0], .8), 0) for i in range(16)]; m.box((0, 2.82, .24), (3.5, .30, .22), sh(D[0], .7), .02); m.box((0, .5, .24), (.4, .06, .04), GAL, 0)
        else: # big timber doors with a wicket
            [m.box((s * .95, 1.4, .28), (1.86, 2.8, .10), D[0], .01, '', 8) for s in (-1, 1)]; [m.box((s * .95, y, .22), (1.7, .14, .04), sh(D[0], .85), 0) for s in (-1, 1) for y in (.4, 1.5, 2.5)]; m.box((-.95, 1.0, .20), (.8, 1.9, .03), sh(D[0], 1.12), .01); m.ball((-.65, 1.0, .17), .04, 'd9b25c', 6, 4); m.kind = 10; m.poly([(r * .8 * np.cos(a), sp + 1.05 + r * .42 * np.sin(a)) for a in np.linspace(0, np.pi, 9)], .27, .30, GLS); m.kind = 0
        m.lathe([(.02, 0), (.16, .10), (.17, .13)][::-1], NAVY, 10, (0, 4.42, -.32)); m.tube([(0, 4.55, -.02), (0, 4.62, -.2), (0, 4.52, -.32)], .02, NAVY, 5); m.kind = 11; m.aux = .4; m.ball((0, 4.40, -.32), .07, 'ffe9b0', 8, 5); m.kind = 0; m.aux = 0.
    return f
for i_ in range(4): K['arch%d' % i_] = _archunit(i_)
@part
def vside(m): B = '8f5f4c'; P = [(-3.4, 0, 0), (3.4, 0, 0), (3.4, 6.4, 0), (-3.4, 6.4, 0)]; m.kind = 2; m.quad(*P, B, [(p[0], p[1]) for p in P]); [m.box((x, 2.7, -.05), (.5, 5.4, .16), B, 0) for x in (-3.1, 3.1)]; m.kind = 9; m.box((0, 5.5, -.04), (6.8, .22, .4), 'b9a98c', 0); m.box((0, 6.46, 0), (6.8, .16, .5), 'b9a98c', 0); m.kind = 0
@part
def steam(m): # a little preserved saddle tank, polished to within an inch of its life. Runs along X, chimney at -X
    c = '2a5f8a'; k = '20242a'; g = 'd9b25c'; Y = .32
    m.box((0, .92 + Y, 0), (6.6, .16, 2.3), k, .01); [m.box((x, .78 + Y, 0), (.14, .44, 2.3), 'b8403c', .01) for x in (-3.35, 3.35)]; [m.lathe([(0, -.36), (.18, -.36), (.18, -.31), (.06, -.29), (.06, 0)], '4a5159', 12, (sx * 3.45, .84 + Y, s * .85), True, 0) if sx < 0 else m.push(3.45, .84 + Y, s * .85, 180) and (m.lathe([(0, -.36), (.18, -.36), (.18, -.31), (.06, -.29), (.06, 0)], '4a5159', 12, (0, 0, 0), True, 0) or 1) and m.pop() for s in (-1, 1) for sx in (-1, 1)]
    for x in (-1.7, -.2, 1.3): [m.lathe([(0, -.06), (.46, -.06), (.52, -.06), (.52, .06), (.46, .06), (0, .06)], 'b8403c', 18, (x, .52 + Y, s * .80), False, 2) or m.lathe([(.48, -.07), (.53, -.07), (.53, .07), (.48, .07)], 'c3ccd2', 18, (x, .52 + Y, s * .80), False, 2) or [m.box((x + np.cos(a) * .26, .52 + Y + np.sin(a) * .26, s * .87), (.05 + .34 * abs(np.cos(a)), .05 + .34 * abs(np.sin(a)), .02), sh('b8403c', .8), 0) for a in (0, np.pi / 2)] for s in (-1, 1)]
    [m.box((-.2, .38 + Y, s * .92), (3.2, .10, .05), 'c3ccd2', .01) for s in (-1, 1)]; [m.box((-2.75, .62 + Y, s * .95), (.95, .46, .40), c, .03) or m.tube([(-2.3, .60 + Y, s * .98), (-.2, .42 + Y, s * .98)], .035, 'c3ccd2', 6) for s in (-1, 1)]
    m.lathe([(0, -3.05), (.60, -3.05), (.66, -3.0), (.66, -2.3), (.62, -2.28), (.62, 1.4)], k, 20, (0, 1.72 + Y, 0), True, 0); m.lathe([(0, -3.10), (.12, -3.10), (.44, -3.07), (.50, -3.04)], '33383e', 16, (0, 1.72 + Y, 0), True, 0)
    P = [(.80 * np.cos(a), .80 * np.sin(a)) for a in np.linspace(-.5, np.pi + .5, 17)]; V = np.array([(x, 1.72 + Y + y, z) for z, y in P for x in (-2.25, 1.35)]); N = np.array([(0, y, z) for z, y in P for _ in (0, 1)]); F = [t for i in range(16) for t in ((2 * i, 2 * i + 1, 2 * i + 3), (2 * i, 2 * i + 3, 2 * i + 2))]; m.add(V, face(V, N, F), c, N)
    for x in (-2.25, 1.35): O = np.array([(x, 1.72 + Y, 0)] + [(x, 1.72 + Y + y, z) for z, y in P]); m.add(O, [t for i in range(1, 17) for t in ((0, i, i + 1), (0, i + 1, i))], sh(c, .85))
    [m.lathe([(.805, -.03), (.815, 0), (.805, .03)], g, 24, (x, 1.72 + Y, 0), True, 0) for x in (-1.9, -.45, 1.0)]; m.lathe([(.20, .6), (.15, .72), (.13, 1.25), (.20, 1.36), (.20, 1.42), (.12, 1.42)], k, 14, (-2.65, 1.72 + Y, 0)); m.lathe([(.205, 1.34), (.215, 1.37), (.205, 1.40)], 'c77b4a', 14, (-2.65, 1.72 + Y, 0)); m.lathe([(.26, .74), (.24, .86), (.22, 1.08), (.12, 1.20), (0, 1.22)], g, 14, (-.2, 1.72 + Y, 0)); [m.lathe([(.05, .76), (.05, .98), (.02, 1.02)], g, 8, (.75, 1.72 + Y, z)) for z in (-.10, .10)]
    [m.box((2.35, 1.62 + Y, s * 1.10), (1.75, 1.36, .06), c, .01) for s in (-1, 1)]; [m.box((x, 2.75 + Y, s * 1.10), (.12, .95, .06), c, 0) for s in (-1, 1) for x in (1.53, 3.17)]; m.box((1.50, 2.05 + Y, 0), (.06, 2.2, 2.2), c, .01); [m.box((1.46, 2.82 + Y, s * .62), (.02, .44, .44), GLS, 0, '', 10) for s in (-1, 1)]; m.box((3.20, 1.55 + Y, 0), (.06, 1.25, 2.2), c, .01)
    A = np.linspace(-1, 1, 9); R_ = [(z * 1.25, 3.24 + Y + .22 * (1 - z * z)) for z in A]
    for (z0, y0), (z1, y1) in zip(R_[:-1], R_[1:]): W = [(1.35, y0, z0), (3.45, y0, z0), (3.45, y1, z1), (1.35, y1, z1)]; m.quad(*W, k); m.quad(*W[::-1], k); m.quad((1.35, y0 - .05, z0), (1.35, y0, z0), (1.35, y1, z1), (1.35, y1 - .05, z1), '3a4148')
    m.box((2.35, 1.72 + Y, -1.135), (.78, .20, .01), g, 0); m.box((2.35, 1.72 + Y, -1.142), (.70, .13, .006), 'b8403c', 0); m.box((2.35, 1.72 + Y, 1.135), (.78, .20, .01), g, 0); [m.lathe([(0, -.02), (.10, -.02), (.10, .10), (0, .10)], k, 8, (-3.42, 1.22 + Y, z), True, 0) for z in (-.7, .7)]
@part
def goodsvan(m): # planked van behind it
    Y = .32; c = '6f5a48'; m.box((0, .92 + Y, 0), (6.0, .18, 2.3), '20242a', .01); m.box((0, 2.1 + Y, 0), (5.7, 2.2, 2.3), c, .01, '', 8); [m.box((x, 2.1 + Y, s * 1.17), (.09, 2.2, .05), sh(c, .75), 0) for x in (-2.8, -1.0, 1.0, 2.8) for s in (-1, 1)]; [m.box((0, 2.0 + Y, s * 1.19), (1.8, 2.0, .06), sh(c, 1.1), .01, '', 8) for s in (-1, 1)]; [m.tube([(-.8 * k, 1.15 + Y, s * 1.23), (.8 * k, 2.9 + Y, s * 1.23)], .03, sh(c, .7), 4) for s in (-1, 1) for k in (1, -1)]
    A = np.linspace(-1, 1, 9); R_ = [(z * 1.28, 3.16 + Y + .26 * (1 - z * z)) for z in A]
    for (z0, y0), (z1, y1) in zip(R_[:-1], R_[1:]): W = [(-3.0, y0, z0), (3.0, y0, z0), (3.0, y1, z1), (-3.0, y1, z1)]; m.quad(*W, '9aa3a8'); m.quad(*W[::-1], '9aa3a8'); [m.quad(*[(x, 3.16 + Y, z0), (x, y0, z0), (x, y1, z1), (x, 3.16 + Y, z1)][::o], c) for x in (-2.86, 2.86) for o in (1, -1)]
    [wheel(m, x, z) for x in (-1.7, 1.7) for z in (-.78, .78)]; [m.box((x, .60 + Y, s * .95), (1.0, .10, .08), '33383e', .02) for x in (-1.7, 1.7) for s in (-1, 1)]
@part
def poster_a(m): m.box((0, 0, 0), (.74, 1.04, .05), NAVY, .01); m.sign('r_post1', 0, 0, .62, -.03)
@part
def poster_b(m): m.box((0, 0, 0), (.74, 1.04, .05), NAVY, .01); m.sign('r_post2', 0, 0, .62, -.03)
@part
def signalbox(m): # brick below, all windows above, slate roof, steps up the side
    m.kind = 2; m.box((0, 1.2, 0), (5.0, 2.4, 3.4), BRK, 0); m.kind = 0; m.box((0, 2.48, 0), (5.3, .16, 3.7), 'e7e3d6', .02); m.box((0, 2.85, 0), (4.9, .6, 3.3), '7fb0c4', 0, '', 8); m.kind = 10; m.box((0, 3.72, 0), (4.8, 1.16, 3.2), GLS, 0); m.kind = 0
    for ry, w, d in ((0, 4.9, 1.65), (180, 4.9, 1.65), (90, 3.3, 2.45), (270, 3.3, 2.45)): m.push(0, 0, 0, ry); n = round(w / .62); [m.box((-w / 2 + w * i / n, 3.72, -d), (.06 if i % 2 else .10, 1.2, .06), 'f1ede0', 0) for i in range(n + 1)]; [m.box((0, y, -d), (w, .06, .06), 'f1ede0', 0) for y in (3.14, 3.86, 4.30)]; m.pop()
    m.kind = 3
    for s in (-1, 1): V = [(-2.8, 4.35, s * 2.0), (2.8, 4.35, s * 2.0), (2.2, 5.45, 0), (-2.2, 5.45, 0)]; m.quad(*V[::1 if s < 0 else -1], '5f6b73', [(0, 0), (5.6, 0), (5, 2.3), (.6, 2.3)][::1 if s < 0 else -1]); T_ = [(s * 2.8, 4.35, 2.0), (s * 2.8, 4.35, -2.0), (s * 2.2, 5.45, 0)]; m.add(T_ if s < 0 else T_[::-1], [(0, 1, 2)], '5f6b73', None, [(0, 0), (4, 0), (2, 1.3)])
    m.kind = 0; m.box((0, 5.47, 0), (4.5, .10, .16), '4a5359', .02); m.box((0, 4.36, 0), (5.6, .06, 4.0), 'f1ede0', 0); m.sign('r_name', 0, 2.86, 2.0, -1.70); [m.box((2.9, .12 + i * .24, 1.4 - i * .26), (.8, .05, .28), W0, 0, '', 8) for i in range(10)]; [m.tube([(2.9 + s * .4, 1.0, 1.5), (2.9 + s * .4, 3.4, -1.0)], .02, 'f1ede0', 4) for s in (-1, 1)]; m.box((2.9, 2.5, -1.35), (.9, .08, .8), W0, 0, '', 8); m.box((1.6, 5.7, .4), (.3, .7, .3), BRK, .01, kind=2)
@part
def semaphore(m): m.lathe([(.10, 0), (.075, 6.4), (.10, 6.5), (0, 6.8)], 'e9e6dc', 8); m.push(-.05, 5.7, -.12, 0, 0, 0); m.poly([(0, -.13), (-1.4, -.17), (-1.4, .17), (0, .13)], -.02, .02, 'b8403c', True, True); m.box((-1.1, 0, -.03), (.14, .31, .01), 'f1ede0', 0); m.pop(); [m.box((.16, .4 + i * .32, 0), (.30, .02, .03), '3a4148', 0) for i in range(18)]; m.tube([(.30, 0, 0), (.30, 6.0, 0)], .015, '3a4148', 4); m.kind = 11; m.aux = .8; m.ball((.12, 5.66, -.14), .07, '7ff0a0', 8, 5); m.kind = 0; m.aux = 0.
@part
def sleepers(m): q = np.random.default_rng(4); [m.box((q.uniform(-.05, .05), .08 + r * .15, -.75 + i * .30), (2.5, .13, .24), sh(W1, q.uniform(.8, 1.0)), .01, '', 8) for r in range(4) for i in range(6 - r)]
@part
def drum(m): m.lathe([(.62, -.40), (.62, -.32), (.30, -.32), (.30, .32), (.62, .32), (.62, .40)], W0, 16, (0, .62, 0), False, 2); m.lathe([(.44, -.31), (.46, 0), (.44, .31)], '2f5f86', 14, (0, .62, 0), True, 2); [m.lathe([(0, s * .405), (.62, s * .405)][::-s], W0, 16, (0, .62, 0), False, 2) for s in (-1, 1)]
@part
def taxisign(m): m.lathe([(.04, 0), (.035, 2.5), (0, 2.54)], '4b4f54', 8); m.sign('s_taxi', 0, 2.25, .80, -.05, None, .03); m.sign('s_taxi', 0, 2.25, .80, .05, None, .03, 180)
@part
def bikeshed(m): # curved clear roof over a rack, 4 m
    c = '2f5f86'; A = np.linspace(-.35, 1.75, 9); R_ = [(1.55 - 1.9 * np.sin(a) * .9 - .1, 1.25 + 1.05 * np.cos(a - .55)) for a in A]
    for x in (-2, 0, 2): m.tube([(x, 0, .95), (x, 1.9, .95), (x, 2.2, .55), (x, 2.28, 0), (x, 2.18, -.75)], .035, c, 5)
    Z = [(.95, 1.0), (.95, 1.9), (.80, 2.12), (.45, 2.26), (0, 2.31), (-.45, 2.28), (-.85, 2.18)]; m.kind = 10
    for (z0, y0), (z1, y1) in zip(Z[:-1], Z[1:]): V = [(-2.05, y0, z0), (2.05, y0, z0), (2.05, y1, z1), (-2.05, y1, z1)]; m.quad(*V, 'a9ccd6'); m.quad(*V[::-1], 'c4dde4')
    m.kind = 0; [m.tube([(x, 0, .5), (x, .75, .45), (x, .75, -.25), (x, 0, -.3)], .022, GAL, 5) for x in (-1.6, -.8, 0, .8, 1.6)]
@part
def bikerow(m): # four locked up
    import backs
    for i, (x, r) in enumerate(((-1.4, 86), (-.6, 94), (.25, 88), (1.15, 91))): m.push(x, 0, .1 * (i % 2), r); backs.bike(m) if hasattr(backs, 'bike') else None; m.pop()
# ------------------------------------------------------------------ car parks
@part
def paym(m): m.box((0, .06, 0), (.6, .12, .6), 'a5a196', .01, kind=9); m.box((0, .86, 0), (.40, 1.5, .34), '26415f', .04); m.box((0, 1.66, 0), (.42, .12, .38), '2f63a8', .02); m.kind = 11; m.aux = .6; m.box((0, 1.40, -.175), (.24, .12, .01), 'b8f0d8', 0); m.kind = 0; m.aux = 0.; m.box((.08, 1.18, -.175), (.10, .14, .01), 'c5ccd0', 0); m.box((-.08, 1.16, -.175), (.08, .05, .01), 'e8b43a', 0); m.box((0, .84, -.175), (.22, .12, .015), '14191f', .01); m.lathe([(.03, 1.7), (.03, 2.35)], '4b4f54', 6); m.sign('c_p', 0, 2.55, .44, -.03, None, .02); m.sign('c_p', 0, 2.55, .44, .03, None, .02, 180)
@part
def tariff(m): [m.lathe([(.04, 0), (.04, 2.2), (0, 2.24)], '4b4f54', 7, (x, 0, .03)) for x in (-.38, .38)]; m.sign('c_tariff', 0, 1.55, .9, -.02, None, .03); m.box((0, 1.55, .02), (.92, 1.22, .02), '4b4f54', 0)
@part
def evc(m): m.box((0, .05, 0), (.5, .10, .4), 'a5a196', 0, kind=9); m.box((0, .80, 0), (.34, 1.44, .24), 'e9eef0', .05); m.box((0, 1.20, -.122), (.24, .30, .01), '14191f', .01); m.kind = 11; m.aux = .9; m.box((0, 1.24, -.130), (.18, .14, .004), CYAN, 0); m.box((0, 1.545, 0), (.35, .03, .25), CYAN, 0); m.kind = 0; m.aux = 0.; m.sign('c_ev', 0, .92, .20, -.126); m.tube([(.17, .95, 0), (.34, .60, -.10), (.28, .30, -.05), (.20, .55, 0)], .018, '20242a', 5); m.box((.19, .95, -.03), (.05, .16, .07), '20242a', .01)
@part
def trolleybay(m): # 2.4 x 4.6 clear shelter with two nests of trolleys
    import bits; c = 'd8453f'; [m.tube([(x, 0, z), (x, 2.0, z), (x * .6, 2.32, z), (0, 2.40, z)], .035, c, 5) for x in (-1.2, 1.2) for z in (-2.2, 0, 2.2)]; m.kind = 10
    for s in (-1, 1): [m.quad(*V[::o], 'b4d2da') for V in ([(s * 1.2, 2.0, -2.3), (s * 1.2, 2.0, 2.3), (0, 2.40, 2.3), (0, 2.40, -2.3)], [(s * 1.2, .7, -2.3), (s * 1.2, .7, 2.3), (s * 1.2, 1.9, 2.3), (s * 1.2, 1.9, -2.3)]) for o in (1, -1)]
    m.kind = 0; [m.tube([(s * 1.12, .35, -2.3), (s * 1.12, .35, 2.3)], .03, GAL, 5) for s in (-1, 1)]; m.sign('c_trol', 0, 2.62, 1.5, -2.25, None, .03)
    for x in (-.52, .52): m.push(x, 0, .1); bits.trolleys(m); m.pop()
@part
def bank(m): # bottle banks
    for i, c in enumerate(('4f8a5f', 'dfe3e0', '8a5f3f', '2f6f94')): x = -2.1 + i * 1.4; m.lathe([(.55, 0), (.62, .12), (.64, .75), (.60, 1.15), (.42, 1.42), (.18, 1.52), (0, 1.54)], c, 16, (x, 0, 0)); [m.lathe([(.11, 0), (.11, .05), (0, .05)][::1], '14191f', 10, (x + dx, 1.12, -.60), True, 2) for dx in (-.2, .2)]; m.box((x, .72, -.635), (.42, .34, .02), 'f1ede0', 0); m.box((x, .72, -.65), (.30, .05, .01), c if c != 'dfe3e0' else '4a5159', 0); m.lathe([(.04, 1.5), (.09, 1.62), (.04, 1.7)], GAL, 8, (x, 0, 0))
@part
def flood(m): m.lathe([(.20, 0), (.20, .5), (.10, .6), (.07, 7.6), (0, 7.65)], '6d757c', 10); m.box((0, 7.6, 0), (1.9, .08, .08), '6d757c', 0); [m.push(x, 7.55, z, 0 if z < 0 else 180, 24) and (m.box((0, 0, -.18), (.50, .09, .42), '4a5159', .02), setattr(m, 'kind', 11), setattr(m, 'aux', .25), m.box((0, -.05, -.18), (.40, .01, .32), 'fff2d6', 0), setattr(m, 'kind', 0), setattr(m, 'aux', 0.)) and m.pop() for x in (-.7, .7) for z in (-.05, .05)]
@part
def pricecar(m, k=0): m.sign('c_price%d' % k, 0, 0, .70, 0, None, .012)
for i_ in range(1, 4): K['pricecar%d' % i_] = (lambda k: lambda m: pricecar(m, k))(i_)
@part
def dealerflags(m): # 6 m: tall feather flags with a string of pennants between
    for x, c in ((-3, '2f63a8'), (3, 'd8453f')): m.tube([(x, 0, 0), (x, 3.6, 0), (x + .16, 4.2, 0), (x + .45, 4.5, 0)], .03, 'c5ccd0', 6); [m.add([(x + .03, .9, 0), (x + .62, 1.1, .03), (x + .72, 3.6, .02), (x + .45, 4.45, 0), (x + .03, 3.7, 0)], [f[::o] for f in ((0, 1, 2), (0, 2, 3), (0, 3, 4))], c) for o in (1, -1)]
    L = [(-3 + .6 * i, 3.6 - .75 * (1 - ((i - 5) / 5) ** 2), 0) for i in range(11)]; m.tube(L, .008, '20242a', 3); m.kind = 7; [m.add([(a[0] + .06, a[1], 0), (b[0] - .06, b[1], 0), ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - .34, 0)], [(0, 1, 2), (0, 2, 1)], ['f0b84a', '49b4cc', 'f4f3ec', 'd8453f'][i % 4]) for i, (a, b) in enumerate(zip(L[:-1], L[1:]))]; m.kind = 0
@part
def dealerboard(m): [m.box((x, .5, 0), (.08, 1.0, .08), '4b4f54', 0) for x in (-.6, .6)]; m.sign('c_dealer', 0, 1.25, 1.5, -.05, None, .05)
@part
def driveboard(m): [m.box((x, 1.3, .06), (.12, 2.6, .12), '4b4f54', 0) for x in (-1.3, 1.3)]; m.sign('c_drive', 0, 2.5, 3.0, -.03, None, .06)
@part
def gardengate(m): # way into the garden centre
    [m.box((s * 1.75, 1.45, 0), (.18, 2.9, .18), W1, .01, '', 8) for s in (-1, 1)]; m.box((0, 2.82, 0), (4.4, .16, .24), W1, .01, '', 8); m.sign('c_garden', 0, 3.2, 3.2, -.05, None, .06); [leafy(m, (s * 1.75, y, -.05), .26, ['5c8a4c', '6f9f56', '87b060'], 6, int(y * 9) + (3 if s > 0 else 0)) for s in (-1, 1) for y in (.6, 1.2, 1.8, 2.4)]
@part
def gdisplay(m): # tiered bench of bedding plants
    q = np.random.default_rng(8)
    for t in range(3): m.box((0, .28 + t * .26, -.45 + t * .42), (2.4, .05, .44), W0, 0, '', 8); [m.lathe([(.055, 0), (.075, .11)], 'a8573f', 6, (-1.08 + i * .24, .31 + t * .26, -.45 + t * .42)) or plant(m, (-1.08 + i * .24, .45 + t * .26, -.45 + t * .42), .115, ['5c8a4c', '6f9f56', '4c7a42'], t * 40 + i, 9, [['d8453f', 'f0b84a', 'e07aa0'], ['f1ede0', '7d5aa0', '49b4cc'], ['f0b84a', 'd8453f', 'f1ede0']][t][i // 4 % 3:][:1], 4, (1, .8, 1), .60, .042) for i in range(10)]
    [m.box((x, .3 + z * .3, z), (.05, .6 + z * .6, .05), W1, 0) for x in (-1.15, 1.15) for z in (-.4, .4)]
@part
def compbags(m): [m.box((x, .07, 0), (.10, .14, 1.0), W1, 0, '', 8) for x in (-.5, 0, .5)]; m.box((0, .16, 0), (1.2, .03, 1.0), W0, 0, '', 8); [m.box((-.3 + (i % 2) * .6, .26 + (i // 2) * .15, -.02 + .03 * (i % 3)), (.56, .14, .9), ['4f8a5f', '4f8a5f', '3f6f94', 'b8503f'][(i // 4) % 4], .05) for i in range(10)]
@part
def treepots(m): q = np.random.default_rng(5); [(m.lathe([(.16, 0), (.22, .30), (.20, .30)], '3a4148', 9, (x, 0, z)), m.tube([(x, .3, z), (x, h_, z)], .02, W1, 4), leafy(m, (x, h_ + .15, z), .30, [['5c8a4c', '6f9f56', '87b060'], ['4c7a42', '5c8a4c', '6f9f56'], ['e6a8b8', 'f0c8d0', 'd98fa5']][i % 3], 8, 7 + i, (1, 1.5, 1))) for i, (x, z, h_) in enumerate(((-1.0, 0, 1.1), (-.35, .3, 1.35), (.35, -.05, 1.0), (1.0, .28, 1.25)))]
# ------------------------------------------------------------------ the square
def _truck(k, c, c2, r): # food truck, hatch on the -Z side, 5.6 m
    def f(m):
        m.box((.35, 1.62, .99), (4.3, 2.2, .12), c, .03); m.box((-1.40, 1.62, -.03), (.80, 2.2, 2.04), c, .06); m.box((2.20, 1.62, -.03), (.60, 2.2, 2.04), c, .06); m.box((.35, 2.60, 0), (4.3, .24, 2.1), c, .06); m.box((.45, .945, -1.01), (2.9, .85, .08), c); m.box((.45, .52, 0), (2.9, .04, 1.96), '4a4f55') # a real hatch with a kitchen behind it
        m.quad((-1.0, .54, .92), (1.9, .54, .92), (1.9, 2.48, .92), (-1.0, 2.48, .92), 'cfc6b2'); [m.quad((x, .54, z0), (x, .54, z1), (x, 2.48, z1), (x, 2.48, z0), 'b9b09c') for x, z0, z1 in ((-.995, -.96, .92), (1.895, .92, -.96))]; [m.box((.45, y, .80), (2.7, .03, .22), GAL) for y in (1.55, 1.95)]; m.box((.45, .90, .66), (2.7, .72, .50), '9aa3a8', .01); m.box((-.35, 1.30, .66), (.62, .10, .44), '2b2f34', .01)
        u = np.random.default_rng(ord(k[1]) + 3); [m.lathe([(.05, y + .015), (.055, y + .15), (.04, y + .19)], ['d8453f', 'f0b84a', 'e9e2cf', '5f8a5a', '8a5f42'][u.integers(5)], 7, (-.75 + i * .22 + u.uniform(-.03, .03), 0, .80)) for y in (1.55, 1.95) for i in range(12) if u.uniform() > .15]; m.kind = 11; m.aux = .6; m.box((.45, 2.45, .1), (2.2, .03, .12), 'ffe8bc'); m.kind = 0; m.aux = 0.
        m.box((.35, .98, 0), (4.32, .30, 2.12), c2, .03); m.poly([(-1.82, .55), (-2.75, .55), (-2.80, 1.35), (-2.42, 2.35), (-1.82, 2.45)], -1.0, 1.0, c, True, True); m.kind = 10; m.quad((-2.80, 1.38, .85), (-2.80, 1.38, -.85), (-2.46, 2.26, -.85), (-2.46, 2.26, .85), GLS); [m.quad(*[(-2.66, 1.40, s * 1.012), (-1.95, 1.40, s * 1.012), (-1.95, 2.20, s * 1.012), (-2.38, 2.20, s * 1.012)][::-s], GLS) for s in (-1, 1)]; m.kind = 0
        [m.lathe([(0, -.12), (.20, -.12), (.35, -.10), (.35, .10), (.20, .12), (0, .12)], '26292e', 16, (x, .35, s * .92), True, 2) for x in (-2.05, 1.6) for s in (-1, 1)]; [m.lathe([(0, 0), (.17, 0), (.17, .015), (0, .015)], GAL, 12, (x, .35, -1.05), True, 2) for x in (-2.05, 1.6)]; m.box((-.2, .50, 0), (5.0, .14, 1.9), '33383e', 0)
        m.kind = 11; m.aux = .55; m.box((.45, 2.38, -1.03), (2.7, .10, .06), 'ffe2a8', 0); m.kind = 0; m.aux = 0.; m.box((.45, 1.36, -1.22), (3.1, .05, .40), GAL, .01)
        q = np.random.default_rng(ord(k[2])); [m.lathe([(.035, 0), (.035, .12), (.015, .16), (.015, .19)], ['d8453f', 'f0b84a', 'f1ede0'][i % 3], 6, (-.7 + i * .13, 1.39, -1.26)) for i in range(3)]; [m.box((.4 + i * .28, 1.42, -1.24), (.20, .07, .16), ['f1ede0', 'd9a566'][i % 2], .02) for i in range(4)]
        V = [(-1.05, 2.52, -1.06), (1.95, 2.52, -1.06), (1.95, 2.86, -2.0), (-1.05, 2.86, -2.0)]; m.quad(*V, c2); m.quad(*V[::-1], c2); [m.tube([(x, 1.95, -1.06), (x, 2.80, -1.85)], .015, GAL, 4) for x in (-1.0, 1.9)]; m.sign('q_' + k, .45, 3.02, 2.6, -.98, None, .06); m.box((1.6, 2.85, .4), (.5, .26, .5), GAL, .03); m.lathe([(.10, 2.7), (.10, 3.2), (.16, 3.22), (.16, 3.28)], GAL, 8, (.6, 0, .5))
        m.kind = 11; m.aux = .6; [m.box((-2.79, .82, s * .72), (.05, .16, .24), 'fff2cf', 0) for s in (-1, 1)]; [m.ball((-1.0 + i * .5, 2.82 - .05 * (i % 2), -1.98), .04, 'ffd89a', 6, 4) for i in range(7)]; m.kind = 0; m.aux = 0.
    return f
K['truck_a'] = _truck('crepe', '4f8fae', 'e9eef0', 'e9eef0'); K['truck_b'] = _truck('bao', '2f343b', 'f0b84a', 'b8403c'); K['truck_c'] = _truck('burg', 'c9604c', 'f4ecd8', '26343f')
@part
def icevan(m): # pink and cream, a big cone on the roof
    c = 'f6dfe0'; m.box((.3, 1.42, 0), (3.6, 1.9, 1.9), c, .12); m.box((.3, .82, 0), (3.62, .34, 1.92), '7fc0d0', .04); m.poly([(-1.5, .48), (-2.35, .48), (-2.42, 1.10), (-1.95, 1.95), (-1.5, 2.05)], -.92, .92, c, True, True); m.kind = 10; m.quad((-2.42, 1.14, .80), (-2.42, 1.14, -.80), (-1.99, 1.88, -.80), (-1.99, 1.88, .80), GLS); [m.quad(*[(-2.25, 1.16, s * .932), (-1.62, 1.16, s * .932), (-1.62, 1.86, s * .932), (-1.92, 1.86, s * .932)][::-s], GLS) for s in (-1, 1)]; m.box((.45, 1.72, -.96), (1.5, .84, .02), GLS, 0); m.kind = 0
    [m.lathe([(0, -.10), (.18, -.10), (.31, -.08), (.31, .08), (.18, .10), (0, .10)], '26292e', 14, (x, .31, s * .84), True, 2) for x in (-1.75, 1.35) for s in (-1, 1)]; m.box((-.1, .44, 0), (4.0, .12, 1.7), '33383e', 0); m.box((.45, 1.27, -1.02), (1.6, .04, .18), 'f4f3ec', 0); m.sign('q_ice', .45, 2.60, 1.7, -.78, None, .06); m.sign('q_menu', 1.72, 1.70, .52, -.965)
    m.lathe([(.02, 2.35), (.16, 2.85), (.18, 2.88)], 'd9a566', 10, (-1.0, 0, 0)); [m.ball((-1.0, 2.98 + i * .13, 0), (.24 - i * .07, .12, .24 - i * .07), 'fbf6ea', 10, 6) for i in range(3)]; m.box((-.85, 3.15, 0), (.05, .36, .05), '6b4a34', 0); [m.box((-.2 + i * .30, 2.40, -.95), (.28, .14, .02), ['e07aa0', 'f4f3ec'][i % 2], 0) for i in range(6)]
@part
def stage(m): # low stage with a truss and two speakers
    m.box((0, .28, 0), (6.0, .10, 3.6), '3a4148', 0); m.box((0, .12, -1.78), (6.0, .24, .03), NAVY, 0); [m.box((s * 2.98, .12, 0), (.03, .24, 3.56), NAVY, 0) for s in (-1, 1)]; m.box((0, .10, -2.05), (1.4, .16, .5), '4a5159', .01)
    for x in (-2.85, 2.85): [m.tube([(x + a * .12, .33, 1.5 + b * .12), (x + a * .12, 3.6, 1.5 + b * .12)], .02, GAL, 4) for a in (-1, 1) for b in (-1, 1)]; [m.tube([(x - .12, .5 + i * .5, 1.38), (x + .12, .75 + i * .5, 1.38)], .012, GAL, 3) for i in range(6)]
    [m.tube([(-2.95, y, 1.5 + z), (2.95, y, 1.5 + z)], .02, GAL, 4) for y in (3.4, 3.65) for z in (-.12, .12)]; [m.tube([(-2.7 + i * .5, 3.4, 1.38), (-2.45 + i * .5, 3.65, 1.38)], .012, GAL, 3) for i in range(11)]; m.box((0, 1.85, 1.62), (5.4, 3.0, .03), '1b2430', 0); m.sign('q_live', 0, 2.35, 3.6, 1.59, None); 
    for s in (-1, 1): m.box((s * 2.35, .95, -.9), (.6, 1.24, .55), '1d2126', .03); [m.lathe([(r, 0), (r * .5, .05), (0, .05)], '3a4148', 14, (s * 2.35, y, -1.18), True, 2) for y, r in ((.72, .22), (1.28, .16))]
    [m.push(-1.8 + i * .9, 3.36, 1.25, 0, 35) and (m.lathe([(.05, .10), (.10, -.12), (.10, -.14)], '20262d', 8, (0, 0, 0), True, 2), setattr(m, 'kind', 11), setattr(m, 'aux', .5), m.lathe([(.085, 0), (0, 0.001)], ['49b4cc', 'f0b84a', 'e07aa0', '49b4cc', 'f0b84a'][i], 8, (0, 0, -.13), True, 2), setattr(m, 'kind', 0), setattr(m, 'aux', 0.)) and m.pop() for i in range(5)]
    m.lathe([(.12, .33), (.02, .36), (.012, 1.5)], '20262d', 8, (0, 0, -.7)); m.ball((0, 1.56, -.72), .045, '3a4148', 7, 5); m.box((-1.0, .52, -1.3), (.5, .36, .34), '20262d', .03); m.box((-1.0, .56, -1.475), (.42, .22, .01), '5a4a3a', 0)
@part
def cafeset(m): # round table, two chairs, parasol
    m.lathe([(.26, 0), (.26, .03), (.03, .06), (.03, .72), (.36, .74), (.38, .76), (0, .77)], '3a4148', 14); m.lathe([(.02, .7), (.02, 2.35)], 'c9a878', 6); n = 8; c = ['2f6f94', 'f1ede0']
    for i in range(n): a, b = 2 * np.pi * i / n, 2 * np.pi * (i + 1) / n; P = lambda t, r, y: (np.cos(t) * r, y, np.sin(t) * r); [m.add([P(a, 1.35, 2.05), P(b, 1.35, 2.05), (0, 2.5, 0)], [f], c[i % 2]) for f in ((0, 1, 2), (0, 2, 1))]; [m.quad(*V[::o], c[(i + 1) % 2]) for V in ([P(a, 1.35, 2.05), P(b, 1.35, 2.05), P(b, 1.36, 1.90), P(a, 1.36, 1.90)],) for o in (1, -1)]
    for s, ry in ((-1, 12), (1, 190)): m.push(0, 0, s * .82, 180 + ry if s > 0 else ry); m.push(0, 0, 0, 0 if s > 0 else 180); m.box((0, .45, 0), (.42, .03, .42), W0, .01, '', 8); [m.tube([(x, 0, z), (x * .9, .45, z * .9)], .015, '3a4148', 4) for x in (-.18, .18) for z in (-.18, .18)]; [m.box((0, .62 + j * .12, .20), (.40, .06, .02), W0, 0, '', 8) for j in range(3)]; [m.tube([(x, .45, .2), (x, .92, .22)], .015, '3a4148', 4) for x in (-.19, .19)]; m.pop(); m.pop()
    m.lathe([(.03, .77), (.04, .85), (.035, .85)], 'f1ede0', 8, (.12, 0, .1)); m.lathe([(.03, .77), (.04, .85), (.035, .85)], 'f1ede0', 8, (-.14, 0, -.08))
@part
def chess(m): # giant board, 4 x 4 m, a game half played
    [m.box((-1.75 + i * .5, .012, -1.75 + j * .5), (.5, .024, .5), ['26343f', 'e9e4d4'][(i + j) % 2], 0) for i in range(8) for j in range(8)]; m.box((0, .008, 0), (4.3, .016, 4.3), '4a5159', 0)
    H_ = dict(p=[(.15, 0), (.15, .05), (.08, .12), (.06, .34), (.11, .38), (.04, .41), (.10, .50), (.07, .58), (0, .60)], r=[(.17, 0), (.17, .06), (.11, .14), (.10, .52), (.15, .56), (.15, .70), (0, .70)], q=[(.18, 0), (.18, .06), (.10, .18), (.07, .66), (.14, .72), (.07, .76), (.13, .92), (.05, .94), (.05, 1.02), (0, 1.04)], k=[(.18, 0), (.18, .06), (.11, .18), (.08, .70), (.15, .76), (.08, .80), (.13, .98), (0, 1.0)], b=[(.16, 0), (.16, .06), (.08, .16), (.06, .54), (.12, .58), (.05, .62), (.10, .74), (.02, .88), (0, .90)])
    for i, j, t, c in ((0, 0, 'r', 0), (3, 0, 'q', 0), (4, 0, 'k', 0), (5, 0, 'b', 0), (7, 0, 'r', 0), (0, 1, 'p', 0), (1, 1, 'p', 0), (2, 2, 'p', 0), (4, 3, 'p', 0), (6, 1, 'p', 0), (7, 1, 'p', 0), (0, 7, 'r', 1), (2, 7, 'b', 1), (4, 7, 'k', 1), (5, 5, 'q', 1), (7, 7, 'r', 1), (0, 6, 'p', 1), (1, 6, 'p', 1), (3, 4, 'p', 1), (5, 6, 'p', 1), (6, 6, 'p', 1), (7, 5, 'p', 1)): x, z = -1.75 + i * .5, -1.75 + j * .5; col = ['e9e4d4', '2a3138'][c]; m.lathe(H_[t], col, 10, (x, .024, z)); (m.box((x, 1.09, z), (.03, .16, .03), col, 0), m.box((x, 1.10, z), (.10, .03, .03), col, 0)) if t == 'k' else None
@part
def planterb(m): # square raised bed you can sit on, room for a tree
    m.kind = 9; [m.push(0, 0, 0, ry) and (m.box((0, .24, -1.25), (2.9, .48, .36), 'cfc7b6', .02), m.box((0, .50, -1.25), (2.96, .05, .44), 'b9b0a0', .01)) and m.pop() for ry in (0, 90, 180, 270)]; m.kind = 0; m.quad((-1.1, .42, -1.1), (1.1, .42, -1.1), (1.1, .42, 1.1), (-1.1, .42, 1.1), '5a4636'); q = np.random.default_rng(9)
    [plant(m, (x, .47, z), .27, ['5c8a4c', '6f9f56', '4c7a42'], int(x * 20 + z * 90) + 400, 22, ['f0b84a', 'f1ede0', 'e07aa0', '7fb0e0'], 6, (1, .75, 1), .50, .048) for x in np.linspace(-.9, .9, 5) for z in np.linspace(-.9, .9, 5) if abs(x) > .3 or abs(z) > .3]; [m.push(0, 0, 0, ry) and m.box((0, .545, -1.27), (1.7, .04, .34), W0, .01, '', 8) and m.pop() for ry in (0, 90, 180, 270)]
@part
def statue(m): # a bronze trawlerman looking out to sea. Somebody has put a traffic cone on him again.
    m.kind = 9; m.box((0, .15, 0), (2.6, .30, 2.6), 'b9b0a0', .03); m.box((0, .38, 0), (2.0, .20, 2.0), 'c5bcab', .03); m.box((0, 1.15, 0), (1.2, 1.40, 1.2), 'cfc7b6', .03); m.box((0, 1.90, 0), (1.4, .14, 1.4), 'c5bcab', .03); m.kind = 0; m.box((0, 1.25, -.61), (.8, .50, .02), '5f6f62', .01); [m.box((0, 1.38 - i * .10, -.625), (.6 - .1 * (i % 2), .03, .005), 'c9b27a', 0) for i in range(4)]
    b, b2 = '5f7f74', '4d6a60'; Y = 1.97; [m.lathe([(.13, 0), (.13, .16), (.11, .20), (.12, .70), (.13, .86)], b2, 9, (s * .16, Y, 0)) or m.box((s * .16, Y + .05, -.10), (.17, .10, .34), b2, .04) for s in (-1, 1)]; m.lathe([(.32, .66), (.29, .9), (.24, 1.15), (.29, 1.42), (.24, 1.58), (.10, 1.66)], b, 12, (0, Y, 0)); m.tube([(.27, Y + 1.50, 0), (.42, Y + 1.24, -.10), (.36, Y + 1.12, -.36)], [.095, .085, .07], b, 7); m.tube([(-.27, Y + 1.50, 0), (-.44, Y + 1.66, -.22), (-.20, Y + 1.88, -.36)], [.095, .085, .07], b, 7)
    m.ball((0, Y + 1.83, -.02), (.12, .15, .13), b, 10, 8); m.ball((0, Y + 1.74, -.07), (.10, .10, .09), b2, 8, 6); m.lathe([(.28, 1.90), (.25, 1.92), (.13, 1.94), (.12, 2.03), (.04, 2.06)], b2, 12, (0, Y, 0)); [m.tube([(.36 + .22 * np.cos(a), Y + .95 + .22 * np.sin(a), -.36) for a in np.linspace(0, 6.283, 15)], .03, b2, 5) for _ in (0,)]
    m.push(.02, Y + 2.0, 0, 0, 0, 6); m.box((0, .02, 0), (.38, .04, .38), 'e0693a', .01); m.lathe([(.14, .04), (.11, .20)], 'e0693a', 12); m.lathe([(.11, .20), (.08, .34)], 'f4f3ec', 12); m.lathe([(.08, .34), (.035, .54), (0, .54)], 'e0693a', 12); m.pop(); m.ball((-.46, 1.99 + .02, .3), (.10, .05, .07), 'e9eef0', 6, 4)
@part
def bunting(m): # 8 m of it between two posts' tops at 4.2 m
    L = [(-4 + .5 * i, 4.2 - .9 * (1 - ((i - 8) / 8) ** 2), 0) for i in range(17)]; m.tube(L, .008, '20242a', 3); m.kind = 7; [m.add([(a[0] + .05, a[1], 0), (b[0] - .05, b[1], 0), ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - .32, 0)], [(0, 1, 2), (0, 2, 1)], ['2f6f94', 'f4f3ec', '49b4cc', 'f0b84a'][i % 4]) for i, (a, b) in enumerate(zip(L[:-1], L[1:]))]; m.kind = 0
@part
def buntpost(m): m.lathe([(.12, 0), (.12, .10), (.045, .16), (.04, 4.2), (.07, 4.25), (0, 4.34)], NAVY, 8)
@part
def kiosk(m): # eight-sided newspaper and coffee stand
    c = '2f5f86'; m.lathe([(1.35, 0), (1.35, .12)], '4a5159', 8); m.lathe([(1.28, .12), (1.28, 1.0)], c, 8, (0, 0, 0), False); m.lathe([(1.40, 1.0), (1.40, 1.06), (0, 1.06)], W0, 8, (0, 0, 0), False); m.lathe([(1.18, 1.06), (1.18, 2.2)], '2a221e', 8, (0, 0, 0), False); m.lathe([(1.75, 2.2), (1.70, 2.32), (.9, 2.75), (.35, 3.0), (.12, 3.3), (0, 3.34)], '3f7f94', 8, (0, 0, 0), False); m.lathe([(1.75, 2.2), (0, 2.21)][::-1], 'e7e3d6', 8, (0, 0, 0), False); [m.tube([(np.cos(a) * 1.3, 1.0, np.sin(a) * 1.3), (np.cos(a) * 1.3, 2.25, np.sin(a) * 1.3)], .035, 'f1ede0', 5) for a in np.arange(8) * np.pi / 4 + np.pi / 8]; m.ball((0, 3.4, 0), .09, 'd9b25c', 8, 6)
    q = np.random.default_rng(3); [m.push(0, 0, 0, i * 45 + 22.5) and [m.box((-.36 + j * .18, 1.14, -1.16), (.14, .19, .02), ['e9e4d4', 'd8453f', '49b4cc', 'f0b84a'][q.integers(4)], 0) for j in range(5)] and m.pop() for i in range(8)]; m.sign('r_tix', 0, 2.42, .01, -1.6) if False else None; m.kind = 11; m.aux = .5; m.lathe([(1.0, 2.14), (1.0, 2.18)], 'ffe2a8', 8, (0, 0, 0), False); m.kind = 0; m.aux = 0.
# ------------------------------------------------------------------ painted end walls and hoardings, hung on a wall: centred on x, bottom at y=0
def _paint(k, w): return lambda m: m.sign(k, 0, w / SG[k][4] / 2, w, -.02)
for k_, w_ in (('m_ghost1', 4.6), ('m_ghost2', 4.6), ('m_ghost3', 4.6), ('m_wave', 6.4), ('m_fish', 5.4)): K[k_] = _paint(k_, w_)
def _bill(k): # a hoarding with its own lamps
    def f(m): m.box((0, 1.6, .0), (6.5, 3.4, .14), '3a4148', .02); m.sign(k, 0, 1.6, 6.1, -.09); [m.tube([(x, 3.3, -.02), (x, 3.62, -.30), (x, 3.62, -.62)], .02, '3a4148', 4) or m.box((x, 3.58, -.70), (.36, .07, .18), '3a4148', .02) for x in (-2, 0, 2)]; m.kind = 11; m.aux = .2; [m.box((x, 3.54, -.70), (.30, .01, .13), 'fff2d6', 0) for x in (-2, 0, 2)]; m.kind = 0; m.aux = 0.
    return f
for i_ in (1, 2, 3): K['bill%d' % i_] = _bill('m_bill%d' % i_)
# what the ends of real British rows look like: things hung flat on a blank wall, y=0 at the pavement
DK = '2f343b'; STN = 'cfc7b6'
def _patch(m, P, col, z=-.006, kind=1, seed=0.): # ragged-edged patch of brick or render
    P = np.array(P, float); c = P.mean(0); V = [(*c, z)] + [(x, y, z) for x, y in P]; n = len(P); F = [(0, i + 1, (i + 1) % n + 1) for i in range(n)]; A = sum(P[i][0] * P[(i + 1) % n][1] - P[(i + 1) % n][0] * P[i][1] for i in range(n)); F = F if A > 0 else [(a, d, b) for a, b, d in F]; k = m.kind; m.kind = kind; m.add(V, F, col, [(0, 0, -1.)] * len(V), [(v[0] + seed, v[1]) for v in V]); m.kind = k
def _rag(q, x, y, w, h, n=18, j=.16): # blobby outline
    return [(x + np.cos(a) * w * .5 * (1 + q.normal(0, j)), y + np.sin(a) * h * .5 * (1 + q.normal(0, j))) for a in np.linspace(0, 2 * np.pi, n, endpoint=False)]
def _win(m, x, y, w, h, head='flat'): S.sash(m, x, y, w, h, 1, DK, (0, 0), STN, head, 'e9e7df', -.055)
def _blind(m, x, y, w, h, col='9a5846'): # a window somebody bricked up to save the tax
    m.kind = 0; m.box((x, y - .05, -.05), (w + .22, .10, .16), STN, .01); m.box((x, y + h + .10, -.02), (w + .26, .20, .05), STN, .008); _patch(m, [(x - w / 2, y), (x + w / 2, y), (x + w / 2, y + h), (x - w / 2, y + h)], col, -.008, 1, x * 3.3)
def _tie(m, x, y, s=.26, kind='x'): # iron wall-tie plate
    m.kind = 10; m.push(x, y, -.025, 0, 0, 45 if kind == 'x' else 0); [m.box((0, 0, 0), a, DK, .006) for a in ((s * 2, .065, .035), (.065, s * 2, .035))]; m.pop(); m.lathe([(0, 0), (.055, 0), (.055, .03), (0, .05)], DK, 7, (x, y, -.065), True, 2) if False else m.box((x, y, -.045), (.10, .10, .03), DK, .01); m.kind = 0
def _vent(m, x, y, w=.24, h=.16): m.box((x, y, -.012), (w, h, .02), 'b9ab96', .004); [m.box((x, y - h * .32 + i * h * .21, -.024), (w * .84, .012, .008), '4a4038') for i in range(4)]
def _soil(m, x, y1, branches=(), col=DK, r=.055): # soil pipe with its branches and a cowl
    m.kind = 10; m.tube([(x, 0, -.10), (x, y1, -.10)], r, col, 7); [m.box((x, y, -.055), (.17, .05, .09), col) for y in np.arange(.7, y1 - .2, 1.5)]; [m.lathe([(r * 1.28, y), (r * 1.28, y + .10)], col, 7, (x, 0, -.10)) for y in np.arange(1.3, y1 - .2, 1.9)]; [m.tube([(bx, by, -.02), (bx, by, -.09), (x + (.05 if bx > x else -.05), by - abs(bx - x) * .22 - .08, -.10)], r * .72, col, 6) for bx, by in branches]; m.lathe([(r * 1.5, y1), (r * 1.3, y1 + .10), (0, y1 + .16)], col, 7, (x, 0, -.10)); m.kind = 0
def _aircon(m, x, y): m.box((x, y, -.20), (.86, .60, .30), 'dfe0da', .025); m.kind = 10; m.lathe([(0, 0), (.225, 0), (.225, .012), (0, .012)], '3b4147', 14, (x - .10, y, -.365), True, 2); m.kind = 0; [m.box((x - .10, y - .20 + i * .067, -.372), (.42, .010, .008), 'c9cbc6') for i in range(7)]; [m.box((x + s * .32, y - .33, -.18), (.05, .06, .34), DK) for s in (-1, 1)]; m.tube([(x + .40, y - .1, -.10), (x + .52, y - .2, -.05), (x + .52, y - 1.6, -.05)], .022, 'e9e7df', 5)
@part
def end_win(m): _win(m, -1.5, 3.5, .62, .95); _win(m, 1.55, 3.4, .82, 1.25); _blind(m, .0, 3.35, .85, 1.30); _vent(m, -2.4, 2.6); _vent(m, 2.55, .9); _soil(m, -2.35, 5.4, [(-1.72, 3.30)]); m.box((2.5, 4.9, -.09), (.26, .32, .14), 'd8453f', .02); m.box((2.5, 4.9, -.165), (.16, .06, .01), 'f4f3ec'); m.box((1.55, 2.9, -.035), (.10, .14, .06), 'e9e7df', .01)
@part
def end_pipes(m): _soil(m, .5, 5.7, [(-.35, 3.6), (1.35, 3.3), (1.30, 1.5)]); _win(m, -.55, 3.75, .58, .82); _win(m, 1.75, 3.45, .58, .82); m.kind = 10; m.tube([(-1.7, 1.75, 0), (-1.7, 1.75, -.22)], .065, 'dfe0da', 8); m.lathe([(.10, 0), (.10, .05), (.0, .05)], 'c9cbc6', 9, (-1.7, 1.75, -.27), True, 2); m.kind = 0; _vent(m, -1.2, 1.1, .30, .20); m.tube([(2.6, .2, -.05), (2.6, 2.2, -.05), (2.2, 2.2, -.05)], .024, 'c98a3a', 5); m.box((2.6, .75, -.10), (.46, .62, .20), 'e9e7df', .015); m.box((2.6, .75, -.203), (.36, .50, .01), 'd4d2ca', .004); m.tube([(-2.7, 5.6, -.03), (-1.4, 5.25, -.04), (.2, 5.4, -.04)], .010, '1d2025', 4)
@part
def end_duct(m): # the back of somebody's kitchen
    m.kind = 10; g = 'aeb5b9'; m.box((-.9, 2.35, -.24), (.50, .46, .48), g, .015); m.box((-.9, 4.5, -.27), (.46, 3.9, .42), g, .012); [m.box((-.9, y, -.27), (.52, .05, .48), 'c3c9cc', .006) for y in (2.62, 3.6, 4.6, 5.6)]; m.lathe([(.27, 6.45), (.27, 6.70), (.33, 6.76), (.33, 6.82), (.06, 7.0)], g, 12, (-.9, 0, -.27)); m.kind = 0; [m.box((-.9, y, -.03), (.74, .05, .07), DK) for y in (3.1, 5.1)]; _aircon(m, 1.0, 2.75); _aircon(m, 2.15, 2.75); _aircon(m, 1.0, 3.75)
    m.box((-2.2, 3.05, -.10), (.30, .20, .18), DK, .02); m.kind = 11; m.aux = .25; m.box((-2.2, 2.99, -.16), (.24, .10, .10), 'fff2d6'); m.kind = 0; m.aux = 0.; _patch(m, _rag(np.random.default_rng(4), 0, .62, 3.4, .55, 16, .12), '6e6a62', -.004, 0); _tie(m, 2.2, 5.0, .26, '+'); _tie(m, -2.3, 5.0, .26, '+')
@part
def end_scar(m): # next door came down in the sixties and nobody painted over where its roof was
    q = np.random.default_rng(21); L = [(-3.2, 3.15), (.2, 5.55), (3.2, 3.45)]; W_ = lambda t: 0
    for (x0, y0), (x1, y1) in zip(L[:-1], L[1:]):
        n = 9; [m.push(x0 + (x1 - x0) * (i + .5) / n, y0 + (y1 - y0) * (i + .5) / n, -.02, 0, 0, np.degrees(np.arctan2(y1 - y0, x1 - x0))) and m.box((0, q.uniform(-.015, .015), 0), (np.hypot(x1 - x0, y1 - y0) / n * .97, .16, .05), sh('b5aa98', q.uniform(.85, 1.06)), .006) and None or m.pop() for i in range(n)]
    _patch(m, [(-2.7, .5), (2.75, .5), (2.75, 3.25), (.2, 5.12), (-2.7, 3.05)][::1], 'c9bda6', -.004, 2); _patch(m, _rag(q, -1.2, 1.6, 1.5, 1.2), 'a05b47', -.007, 1, 2.); _patch(m, _rag(q, 1.55, 2.65, 1.0, .8), 'a05b47', -.007, 1, 7.)
    m.box((.3, 3.75, -.02), (.86, .09, .06), STN, .01); [m.box((.3 + s * .36, 3.32, -.02), (.12, .80, .05), STN, .008) for s in (-1, 1)]; m.box((.3, 3.32, -.008), (.60, .76, .01), '2a2420'); m.kind = 10; m.box((.3, 3.12, -.02), (.42, .30, .03), DK, .01); m.kind = 0; _tie(m, -2.0, 4.9); _tie(m, 2.4, 4.9)
@part
def end_brick(m): # render giving up near the ground
    q = np.random.default_rng(33); _patch(m, _rag(q, -1.4, 1.0, 2.5, 1.7, 22), 'a05b47', -.005, 1, 1.); _patch(m, _rag(q, 1.9, 4.1, 1.3, 1.0, 18), 'a05b47', -.005, 1, 5.); _patch(m, _rag(q, -.2, 5.2, .8, .5, 14), 'a05b47', -.005, 1, 9.); _tie(m, -1.8, 4.3); _tie(m, 1.0, 3.0); _vent(m, 2.5, 1.0); m.tube([(-2.8, 5.7, -.03), (-2.8, 2.9, -.04), (-1.9, 2.75, -.04), (-1.9, .3, -.04)], .012, '1d2025', 4); m.box((-1.9, 2.75, -.05), (.16, .12, .08), '3a4148', .01)
    [m.box((.35 + i * .62, 1.55 + (i % 2) * .05, -.012), (.56, .80, .012), c) for i, c in enumerate(('e9e4d4', '2f6f94', 'f0b84a'))]; [m.box((.35 + i * .62, 1.70 + (i % 2) * .05, -.020), (.40, .22, .006), c) for i, c in enumerate(('b8302f', 'f4f3ec', '20242a'))]; [m.box((.35 + i * .62, 1.40 - j * .09 + (i % 2) * .05, -.020), (.36 - .08 * j, .035, .006), '3a4148') for i in range(3) for j in range(3)]
@part
def endhi(m): _win(m, -1.3, 6.55, .60, .85); _win(m, 1.4, 6.55, .60, .85); _tie(m, 0, 6.2, .22, '+'); _vent(m, 0, 7.4)
@part
def plinth(m): m.kind = 9; m.box((0, .21, -.025), (1, .42, .05), 'a59c8c', 0, '+z -x +x'); m.poly([(-.5, .42), (.5, .42), (.5, .47), (-.5, .47)], -.065, 0, 'b9b09f'); m.kind = 0
@part
def billposts(m): [m.box((x, 1.3, .22), (.22, 2.6, .22), W1, .01, '', 8) or m.tube([(x, 2.2, .3), (x, .05, 1.5)], .06, W1, 4) for x in (-2.4, 2.4)]
@part
def drainpipe(m): m.tube([(0, 0.15, -.09), (0, 6.6, -.09)], .045, '3a4148', 6); m.tube([(0, .16, -.09), (0, .06, -.20)], .045, '3a4148', 6); [m.box((0, y, -.05), (.14, .05, .10), '3a4148', 0) for y in (.6, 2.4, 4.2, 6.0)]; m.box((0, 6.7, -.10), (.24, .22, .20), '3a4148', .02)
@part
def ivy(m):
    q = np.random.default_rng(14); H = np.linspace(0, 5.0, 26); m.kind = 7; w = lambda y: 1.25 * (1 - (y / 5.2) ** 1.7) + .16 * np.sin(y * 4.1); o = lambda y: .25 * np.sin(y * 2.3)
    V = []; F = []; [V.extend([(o(y) - w(y) * q.uniform(.80, .98), y, -.012), (o(y), y, -.05), (o(y) + w(y) * q.uniform(.80, .98), y, -.012)]) for y in H]; [F.extend([(a, a + 3, a + 1), (a + 1, a + 3, a + 4), (a + 1, a + 4, a + 2), (a + 2, a + 4, a + 5)]) for a in range(0, 3 * (len(H) - 1), 3)]; m.aux = 1.; n0 = np.array([(-.5, .1, -1), (0, .2, -1), (.5, .1, -1)] * len(H)); m.add(V, F, '34572f', n0); m.add(V, [(a, c, b) for a, b, c in F], '34572f', n0); m.kind = 0; m.aux = 0.
    ivyleaf(m, lambda q: (lambda y: (o(y) + w(y) * np.clip(q.normal(0, .55), -1.12, 1.12), y))(5.05 * q.uniform(0, 1) ** 1.1 + .04), -.03, ['4c7a42', '5c8a4c', '3f6a3a', '6f9f56'], 14, 560, .20)
@part
def satdish(m): m.lathe([(0, .10), (.20, .06), (.32, -.02), (.31, -.03)], 'cfd3d4', 12, (0, 0, -.30), True, 2); m.tube([(0, 0, -.2), (0, -.1, 0)], .02, GAL, 4); m.tube([(0, -.28, -.3), (0, -.05, -.62)], .012, GAL, 4)
def make(n):
    m = Mesh(sum(map(ord, n))); K[n](m); g = Mesh(1); return n, {sf + '0': d for sf, d in finish(m, g, 0).items()}
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    names = sys.argv[1:] or list(K)
    with ProcessPoolExecutor(3) as ex: R = dict(ex.map(make, names))
    pack(R, H + '/../../../assets/street/rail.bin'); T = {k: len(o['a0'][6]) for k, o in R.items()}; print(sum(T.values()), dict(sorted(T.items(), key=lambda q: -q[1])[:24]))
