"""The town bus, inside and out. python bus.py -> assets/street/bus.bin
Front is -Z, the kerb (and the door) is on -X, y=0 is the road. The windows are open holes: the glass is put in by the game so you can see who is on board."""
import sys, os, numpy as np; from parts import *
K = {}
def part(f): K[f.__name__] = f; return f
NAVY = '1d3f66'; DEEP = '27527f'; CYAN = '45bcd6'; CREAM = 'f1ede0'; DARK = '1a2028'; TRIM = '2c343d'; WALL = 'c9d3d8'; CEIL = 'e9edec'; FLOOR = '5b6670'; YEL = 'f3c23e'; SEAT = '2a5c86'; SEAT2 = '3fb0c8'
W, L = 1.25, 5.0; DOOR = (-4.12, -2.92); AX = (-2.25, 2.75)
def outline(ins=0., r=(.42, .30)): # round the bus in plan, clockwise from above, starting at the front left. Each point: x, z
    w, l = W - ins, L - ins; o = []
    cs = [(-1, -1, r[0]), (1, -1, r[0]), (1, 1, r[1]), (-1, 1, r[1])]
    for i, (sx, sz, rr) in enumerate(cs):
        rr = max(.03, rr - ins); a0 = {0: 180, 1: 270, 2: 0, 3: 90}[i]
        for a in np.linspace(a0, a0 + 90, 7): t = np.radians(a); o.append((sx * (w - rr) + rr * np.cos(t), sz * (l - rr) + rr * np.sin(t)))
    return o
def split(P, zs, xs): # more points along the straight sides, so that a window can start and stop there
    o = []
    for i, a in enumerate(P):
        b = P[(i + 1) % len(P)]; o.append(a); d = np.subtract(b, a); q = []
        if abs(d[0]) < 1e-6 and abs(d[1]) > .5: q = [(z - a[1]) / d[1] for z in (zs[0] if a[0] < 0 else zs[1])]
        elif abs(d[1]) < 1e-6 and abs(d[0]) > .5: q = [(x - a[0]) / d[0] for x in xs]
        o += [(a[0] + d[0] * t, a[1] + d[1] * t) for t in sorted(q) if .002 < t < .998]
    return o
WIN = [(-2.62, -1.02), (-.90, .70), (.82, 2.42), (2.54, 4.10)]; OFF = [(-3.92, -2.74)] + WIN # kerb side, driver's side
ZS = ([v for w in WIN for v in w] + list(DOOR), [v for w in OFF for v in w]); XS = [-1.02, 1.02, -.80, .80]
def rake(x, y, z): # the front leans back above the bumper, the tail a touch
    k = np.clip((-z - 4.0) / .6, 0, 1); z += max(0, y - .95) * .085 * k; k2 = np.clip((z - 4.4) / .4, 0, 1); return (x, y, z - max(0, y - 1.0) * .03 * k2)
def cls(a, b): # which bit of the side this stretch is: door, window, screen or post
    mx_, mz = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    if abs(mx_) > W - .06: 
        if mx_ < 0 and DOOR[0] - .01 < mz < DOOR[1] + .01: return 'door'
        return 'win' if any(p <= mz <= q for p, q in (WIN if mx_ < 0 else OFF)) else 'post'
    if mz < -4.5: return 'screen' if abs(mx_) < 1.13 else 'post'
    if mz > 4.5: return 'back' if abs(mx_) < .80 else 'post'
    return 'post'
@part
def bus(m):
    P = split(outline(), ZS, XS); n = len(P); I = [(x * .955, z * .989) for x, z in P]
    def strip(y0, y1, col, inner, skip, P0=None, P1=None):
        A, B = P0 or P, P1 or P
        for i in range(n):
            a, b = P[i], P[(i + 1) % n]; c = cls(a, b)
            if c in skip: continue
            co = col(c, (a[1] + b[1]) / 2) if callable(col) else col; j = (i + 1) % n
            q = [rake(A[i][0], y0, A[i][1]), rake(A[j][0], y0, A[j][1]), rake(B[j][0], y1, B[j][1]), rake(B[i][0], y1, B[i][1])]
            nr = [np.array([p[0] / W * (abs(p[0]) > W - .43), 0, p[1] / L * (abs(p[1]) > L - .43)]) for p in (a, b)]
            if abs(abs(a[0]) - W) < 1e-3 and abs(abs(b[0]) - W) < 1e-3: N = [(np.sign(a[0]), 0, 0)] * 4
            elif abs(abs(a[1]) - L) < 1e-3 and abs(abs(b[1]) - L) < 1e-3: N = [(0, 0, np.sign(a[1]))] * 4
            else: 
                def nn(p): cx, cz = np.sign(p[0]) * (W - .42), np.sign(p[1]) * (L - .42 if p[1] < 0 else L - .30); cx = cx if p[1] < 0 else np.sign(p[0]) * (W - .30); v = np.array([p[0] - cx, 0, p[1] - cz]); return tuple(v / max(np.linalg.norm(v), 1e-6))
                N = [nn(a), nn(b), nn(b), nn(a)]
            m.add(q, face(np.array(q), np.array(N, float), [(0, 1, 2), (0, 2, 3)]), co, np.array(N, float))
            if inner: q2 = [rake(I[i][0], y0, I[i][1]), rake(I[j][0], y0, I[j][1]), rake(I[j][0], y1, I[j][1]), rake(I[i][0], y1, I[i][1])]; N2 = -np.array(N, float); m.add(q2, face(np.array(q2), N2, [(0, 1, 2), (0, 2, 3)]), inner, N2)
    wave = lambda c, z: NAVY
    strip(.26, .40, TRIM, None, ('door',)); strip(.40, .62, NAVY, None, ('door',)); strip(.62, .70, CYAN, None, ('door',)); strip(.70, 1.06, lambda c, z: DEEP, WALL, ('door',)); strip(.36, .72, NAVY, WALL, ('door',), I, I) if False else None
    strip(1.06, 1.14, CREAM, WALL, ('door', 'screen')); strip(1.14, 2.32, lambda c, z: DARK if abs(z) < 4.3 else CREAM, WALL, ('door', 'win', 'screen', 'back')); strip(2.32, 2.40, DARK, WALL, ('screen',)); strip(2.40, 2.74, CREAM, CEIL, ())
    # crown of the roof
    R = [(2.74, 0), (2.84, .035), (2.93, .11), (2.99, .24), (3.02, .42)]
    for (y0, i0), (y1, i1) in zip(R, R[1:]):
        A, B = split(outline(i0), ZS, XS), split(outline(i1), ZS, XS); k = min(len(A), len(B)); A, B = A[:k], B[:k]
        for i in range(k): j = (i + 1) % k; q = [rake(A[i][0], y0, A[i][1]), rake(A[j][0], y0, A[j][1]), rake(B[j][0], y1, B[j][1]), rake(B[i][0], y1, B[i][1])]; v = np.array([(A[i][0] + A[j][0]) / 2, 1.2 * (y0 - 2.5) / .3 * W, (A[i][1] + A[j][1]) / 2 * .2]); v = v / np.linalg.norm(v); m.add(q, face(np.array(q), np.array([v] * 4), [(0, 1, 2), (0, 2, 3)]), CREAM if y0 < 2.9 else 'dfe6e6', np.array([v] * 4))
    B = outline(.42); V = [rake(x, 3.02, z) for x, z in B] + [(0, 3.03, 0)]; k = len(B); m.add(V, [(i, k, (i + 1) % k) for i in range(k)], 'dfe6e6', np.array([(0, 1, 0)] * (k + 1), float)); m.add(V, [(i, (i + 1) % k, k) for i in range(k)], 'dfe6e6', np.array([(0, 1, 0)] * (k + 1), float)) if False else None
    [m.box((0, 3.05, z), (1.3, .10, 1.1), 'b9c4c8', .04) for z in (-2.6, 2.4)]
    # a cyan flash up the side, made of slanting bars, and a skirt line
    for s in (-1, 1):
        for i, w in enumerate((.30, .20, .12)):
            z = 3.35 + i * .44; x = s * (W + .004); q = [(x, .72, z), (x, .72, z + w), (x, 1.05, z + w + .22), (x, 1.05, z + .22)]; N = np.array([(s, 0, 0)] * 4, float); m.add(q, face(np.array(q), N, [(0, 1, 2), (0, 2, 3)]), CYAN, N)
        for z in AX: # arch, lip and wheel
            m.lathe([(.60, -.001), (.60, .006), (0, .006)] if s > 0 else [(0, -.006), (.60, -.006), (.60, .001)], '12161b', 26, (s * W, .50, z), True, 0); A = np.linspace(-.12, np.pi + .12, 17); m.tube([(s * (W + .008), .50 + .60 * np.sin(a), z + .60 * np.cos(a)) for a in A], .022, TRIM, 5)
        m.box((s * (W + .01), .33, .25), (.03, .06, 3.6), TRIM, .01)
        m.box((s * 1.40, 2.10, -4.72), (.20, .34, .10), DARK, .04); m.tube([(s * 1.22, 2.42, -4.62), (s * 1.38, 2.40, -4.74), (s * 1.40, 2.28, -4.72)], .018, DARK, 5); m.kind = 10; m.box((s * 1.40, 2.10, -4.668), (.16, .29, .006), '8fb3c6', 0); m.kind = 0
    # front: lamps, grille, plate, the board above the screen
    m.box((0, .50, -L - .01), (2.0, .20, .06), TRIM, .03); [m.box((0, .80 + i * .055, -L - .008), (.9, .022, .02), DARK, 0) for i in range(4)]; m.box((0, .56, -L - .045), (.52, .11, .01), 'f4f4ee', 0); m.box((0, .56, L + .012), (.52, .11, .01), 'f0c63c', 0)
    m.kind = 11; m.aux = .55
    for s in (-1, 1): m.box((s * .86, .80, -L + .015), (.30, .17, .06), 'fff6dc', .03); m.box((s * 1.03, .60, -L + .10), (.12, .08, .06), 'f6a63a', .01); [m.box((s * 1.02, y, L - .03), (.12, .16, .07), c, .02) for y, c in ((.86, 'd63a34'), (1.06, 'f6a63a'), (.70, 'f4efe4'))]
    m.aux = 0.; m.kind = 0; [m.box((s * .86, .80, -L + .035), (.36, .23, .05), DARK, .04) for s in (-1, 1)]
    m.box((0, 2.56, -L + .085), (1.86, .27, .06), '0c0f13', .02); m.box((-W - .004, 2.56, -.10), (.02, .22, 1.2), '0c0f13', 0); m.box((0, 2.56, L - .035), (.62, .24, .04), '0c0f13', .01)
    [m.tube([(s * .16, 1.14, -L - .02), (s * .16 + s * .55, 1.55, -L + .02)], .010, DARK, 4) for s in (-1, 1)]
    # ---------------------------------------------------------------- inside
    m.quad((-W + .05, .36, -4.6), (W - .05, .36, -4.6), (W - .05, .36, 4.9), (-W + .05, .36, 4.9), FLOOR); m.quad((-.26, .366, -4.2), (.26, .366, -4.2), (.26, .366, 4.2), (-.26, .366, 4.2), '78858f'); [m.box((x, .368, 0), (.03, .012, 8.4), YEL, 0) for x in (-.26, .26)]; m.quad((-W + .05, .26, 4.9), (W - .05, .26, 4.9), (W - .05, .26, -4.6), (-W + .05, .26, -4.6), DARK)
    m.quad((-1.02, 2.70, -4.5), (1.02, 2.70, -4.5), (1.02, 2.70, 4.8), (-1.02, 2.70, 4.8), CEIL); [m.quad(*([(s * 1.02, 2.70, -4.5), (s * 1.02, 2.70, 4.8), (s * 1.20, 2.52, 4.8), (s * 1.20, 2.52, -4.5)][::1 if s > 0 else -1]), 'd3dbdd') for s in (-1, 1)]
    m.kind = 11; m.aux = .7; [m.box((s * .62, 2.692, z), (.16, .02, 1.5), 'fffaf0', 0) for s in (-1, 1) for z in (-3.0, -1.0, 1.0, 3.0)]; m.kind = 0; m.aux = 0.
    for s in (-1, 1):
        [m.box((s * .98, .60, z), (.50, .50, 1.16), 'aab6bd', .05) for z in AX]
        for z0, z1 in ((WIN if s < 0 else WIN)): m.box((s * 1.195, 2.06, (z0 + z1) / 2), (.02, .03, z1 - z0), TRIM, 0) # opening lights
    def seat(x, z, back=False):
        m.push(x, .36, z)
        m.box((0, .24, .05), (.10, .46, .30), '3b454e', .02); m.box((0, .47, 0), (.43, .09, .42), SEAT, .035); m.box((0, .80, .225), (.43, .62, .08), SEAT, .035); m.box((0, .80, .275), (.41, .58, .03), '39434c', .01)
        for i in range(3): m.box((-.12 + i * .12, .77, .182), (.045, .40, .006), SEAT2 if i != 1 else CYAN, 0, ); m.box((-.12 + i * .12, .518, -.02), (.045, .006, .30), SEAT2 if i != 1 else CYAN, 0)
        m.tube([(-.18, 1.08, .225), (-.15, 1.155, .225), (.15, 1.155, .225), (.18, 1.08, .225)], .017, YEL, 6); m.pop()
    for z in (-1.35, -.55, .25, 1.05, 1.85): [seat(x, z) for x in (-.98, -.52, .98, .52)]
    [seat(x, 3.55) for x in (-.96, -.50, .50, .96)]; [seat(x, 4.40) for x in (-.96, -.48, 0, .48, .96)]
    for x, z in ((-.27, -1.05), (.27, -1.05), (-.27, .55), (.27, .55), (-.27, 2.35), (.27, 2.35), (-.72, -2.80), (.30, -2.55)): m.tube([(x, .37, z), (x, 2.69, z)], .017, YEL, 7); m.box((x, 1.32, z - .02), (.05, .08, .035), 'd8413a', .01)
    for s in (-1, 1):
        m.tube([(s * .46, 2.12, -2.5), (s * .46, 2.12, 3.6)], .015, YEL, 6); [m.tube([(s * .46, 2.12, z), (s * .46, 2.69, z)], .012, YEL, 5) for z in (-2.5, -.6, 1.4, 3.6)]
        for z in (-1.6, -1.0, .0, .6, 1.9, 2.6): m.box((s * .46, 2.03, z), (.012, .16, .03), TRIM, 0); m.tube([(s * .46, 1.95, z - .05), (s * .46, 1.86, z - .055), (s * .46, 1.86, z + .055), (s * .46, 1.95, z + .05), (s * .46, 1.95, z - .05)], .011, 'e8ecec', 5)
    # the driver's corner
    m.box((.30, .92, -3.35), (.035, 1.1, .95), 'b7c3c9', .01); m.box((.74, .92, -2.88), (.90, 1.1, .035), 'b7c3c9', .01); m.box((.74, 1.95, -2.88), (.90, .5, .02), '8fa3ad', 0); m.box((0, .92, -4.62), (2.1, .28, .34), '333c45', .06); m.box((.62, 1.08, -4.50), (.62, .14, .20), '232a31', .04)
    m.lathe([(.23, -.012), (.255, 0), (.23, .012), (.215, 0), (.23, -.012)], '15191e', 20, (.66, 1.14, -4.22), True, 1); m.tube([(.66, 1.13, -4.22), (.66, .95, -4.45)], .03, '15191e', 6); m.box((.66, 1.135, -4.22), (.42, .02, .05), '15191e', .01)
    m.push(.66, 0, -3.42); m.box((0, .62, 0), (.46, .52, .44), '313b45', .05); m.box((0, 1.20, .24), (.46, .72, .10), SEAT, .04); m.pop(); m.box((.22, 1.32, -3.90), (.20, .26, .16), '2a3138', .02); m.kind = 11; m.aux = .4; m.box((.115, 1.36, -3.90), (.01, .14, .11), '8fe3f0', 0); m.kind = 0; m.aux = 0.
@part
def leaf(m): # one half of the door, .59 wide, hung on its -Z edge; outside is -X
    w, h = .59, 2.0
    for y0, y1, z0, z1 in ((0, .16, 0, w), (h - .08, h, 0, w), (0, h, 0, .055), (0, h, w - .055, w), (.92, .97, 0, w)): m.box((0, (y0 + y1) / 2, (z0 + z1) / 2), (.045, y1 - y0, z1 - z0), DEEP, .008)
    m.tube([(.05, .55, w - .10), (.05, 1.45, w - .10)], .014, YEL, 6)
@part
def wheel(m): # outside face looks to +X
    m.lathe([(0, -.16), (.40, -.16), (.475, -.12), (.49, -.05), (.49, .07), (.47, .12), (.34, .135), (.325, .10), (.25, .055), (.10, .075), (.10, .13), (0, .14)], '20242a', 26, (0, 0, 0), True, 0); m.lathe([(.325, .102), (.25, .058), (.105, .078), (.105, .135), (0, .145)], 'b4bfc6', 26, (.001, 0, 0), True, 0); [m.lathe([(.016, 0), (.016, .03), (0, .034)], '6d777e', 6, (.075, .18 * np.sin(a), .18 * np.cos(a)), True, 0) for a in np.linspace(0, 2 * np.pi, 9)[:-1]]
@part
def flag(m): # the post at a stop, standing in the shelter's shadow: y=0 is the pavement, faces -Z
    m.lathe([(.035, 0), (.035, 2.62), (0, 2.64)], '3b4650', 8); m.box((.24, 2.36, 0), (.42, .46, .025), 'f4f2ea', .01); [m.box((.24, 2.40, s * .0145), (.42, .30, .004), DEEP, 0) for s in (-1, 1)]; m.box((.0, 1.45, -.045), (.30, .46, .03), '27323c', .01); m.box((0, 1.45, -.062), (.25, .41, .004), 'f7f5ee', 0); [m.box((-.02 + (i % 2) * .04, 1.60 - i * .045, -.0645), (.17 - (i % 3) * .02, .012, .002), '5b6872', 0) for i in range(8)]
    for s in (-1, 1): m.box((.24, 2.42, s * .018), (.20, .13, .004), 'f4f2ea', .0); m.box((.24, 2.445, s * .0205), (.16, .05, .002), DEEP, 0); [m.lathe([(.022, 0), (0, .004)], 'f4f2ea', 10, (.24 + d * .06, 2.345, s * .017), True, 2) for d in (-1, 1)]
G = None
def _shelter(post):
    def f(m): # 3.9 wide, 1.3 deep; the road is on -Z, the bus comes from +X and stops with its door past the -X end
        F = '24303d'; F2 = '33414f'; X = 1.92; Zb = .46; Zf = -.50
        for x in (-X, 0, X): m.box((x, 1.16, Zb), (.07, 2.32, .07), F, .012); m.box((x, .03, Zb), (.16, .06, .16), F2, .012)
        for x in (-X, X): m.box((x, 1.16, Zf + .12), (.07, 2.32, .07), F, .012); m.box((x, .03, Zf + .12), (.16, .06, .16), F2, .012)
        for y in (.20, 1.02, 2.10): m.box((0, y, Zb), (X * 2, .045, .04), F, .008)
        for x0, x1 in ((-X, 0), (0, X)): # back glass in two panes, with a dotted line so nobody walks into it
            G.quad((x0 + .04, .22, Zb), (x1 - .04, .22, Zb), (x1 - .04, 2.08, Zb), (x0 + .04, 2.08, Zb), 'cfe4ec')
            for i in range(11): q = x0 + .15 + i * (x1 - x0 - .3) / 10; m.box((q, 1.42, Zb - .004), (.055, .055, .006), 'e9f3f6', 0)
        G.quad((X, .22, Zb), (X, .22, Zf + .12), (X, 2.08, Zf + .12), (X, 2.08, Zb), 'cfe4ec'); [m.box((X, y, (Zb + Zf + .12) / 2), (.04, .045, Zb - Zf - .12), F, .008) for y in (.20, 2.10)]
        # roof: a shallow curve, lit underneath, with a cyan edge
        P = [(Zf - .16, 2.34), (Zf - .10, 2.40), (-.2, 2.52), (.15, 2.56), (Zb + .10, 2.52)]
        for (z0, y0), (z1, y1) in zip(P, P[1:]): m.quad((-X - .14, y0, z0), (X + .14, y0, z0), (X + .14, y1, z1), (-X - .14, y1, z1), F2)
        m.box((0, 2.33, (P[0][0] + P[-1][0]) / 2), (X * 2 + .28, .05, P[-1][0] - P[0][0]), 'dbe5e8', 0, '+y'); m.box((0, 2.42, P[0][0] - .004), (X * 2 + .30, .22, .05), DEEP, .012); m.box((0, 2.315, P[0][0] - .006), (X * 2 + .30, .025, .055), CYAN, 0)
        for s in (-1, 1): m.poly([(P[0][0], 2.32), (P[-1][0], 2.32), (P[-1][0], 2.52), (.15, 2.56), (-.2, 2.52), (Zf - .10, 2.40)], 0, 0, F, False) if False else m.box((s * (X + .145), 2.42, -.02), (.03, .22, P[-1][0] - P[0][0]), DEEP, .008)
        m.kind = 11; m.aux = .75; [m.box((x, 2.298, -.05), (1.3, .02, .10), 'fff6e0', 0) for x in (-.95, .95)]; m.kind = 0; m.aux = 0.
        # the poster box at the far end, lit from inside
        m.push(-X, 0, -.02, 90); m.box((0, 1.17, 0), (.92, 1.86, .15), F, .03); m.box((0, .13, 0), (.70, .26, .09), F2, .01)
        for r in (0, 180): m.push(0, 0, 0, r); m.box((0, 1.17, -.078), (.80, 1.70, .012), 'e9eef0', .004); m.sign(post, 0, 1.23, .74, -.088, 1.36); m.box((0, .44, -.088), (.70, .10, .004), CYAN if r else DEEP, 0); m.pop()
        m.pop()
        # a perch to lean on, three slats, and the timetable
        for i in range(3): m.box((.95, .60 + i * .012, .16 + i * .085), (1.62, .035, .07), 'c08a4e', .01)
        [m.tube([(x, .58, .14), (x, .50, .30), (x, .50, Zb)], .022, F, 6) for x in (.30, 1.60)]
        m.box((-.95, 1.38, Zb - .05), (.62, .84, .05), F, .015); m.box((-.95, 1.38, Zb - .078), (.54, .76, .006), 'f7f5ee', 0); m.box((-.95, 1.69, Zb - .083), (.54, .14, .004), DEEP, 0); m.box((-1.13, 1.69, Zb - .087), (.10, .08, .004), 'f4f2ea', 0)
        for i in range(9): [m.box((-1.13 + j * .118, 1.57 - i * .058, Zb - .083), (.075 if j else .10, .016, .003), '5b6872' if (i + j) % 5 else CYAN, 0) for j in range(4)]
        m.lathe([(.0, 0), (.13, 0), (.14, .03), (.155, .58), (.17, .60), (.165, .63), (.135, .63), (.13, .60), (0, .56)], F2, 12, (X - .02, .0, -.72 + .0)) if False else None
    return f
K['shelter'] = _shelter('p_sea'); K['shelter2'] = _shelter('p_live')
def make(n):
    global G
    from shops import finish
    m = Mesh(3); g = G = Mesh(1); K[n](m); return n, {sf + '0': d for sf, d in finish(m, g, 0).items()}
if __name__ == '__main__':
    R = dict(map(make, list(K))); pack(R, H + '/../../../assets/street/bus.bin'); print({k: len(o['a0'][6]) for k, o in R.items()})
