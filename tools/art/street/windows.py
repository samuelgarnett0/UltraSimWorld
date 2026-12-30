"""What you see through every shop window: a furnished room behind the glass, made from the same pieces as the shops you can walk into.
python windows.py [ids] -> assets/street/inside.bin + inside.json (who stands where). Street is towards -Z; seen from the street +X is on the LEFT."""
import sys, json, numpy as np; from parts import *; import shops as S, rooms as R
from rooms import bx, tb, la, ba, glow, bottle, cup, plantlet, shoe_, cake, slice_, laptop, books, IR, CH, WH, BK, pi
BOARDS = set(json.load(open(H + '/boards.json'))); BB = json.load(open(H + '/../../../assets/street/rooms.box.json')); A, B, W, P, X, D = range(6); Y0 = .10; TOP = 2.86
# the shop's own colours: cloth, second cloth, wood, painted fittings, accent, dark
PAL = dict(pub=['7a3a34', '3f5a4a', '8a5a3a', '4a3428', 'c9a24a', '3a2a22'], warm=['b5624a', 'd9b98a', 'b98a5a', 'e4dccb', '3f7f94', '5a4636'], cool=['5f7f9a', 'a9bcc6', 'c2a883', 'e6ebec', '2f8fa3', '39424c'], dark=['4a4f62', '7a6a9a', '6b5a4c', '3b4150', '4ac0cf', '23262d'], white=['c9d6da', '7fb0b8', 'd9c7a8', 'f0f1ee', '3f9a98', '4a525a'], green=['5f8a5a', 'c9a05a', 'a8794e', 'dfe6d6', 'c9594a', '4a4034'], navy=['39506e', 'b9a27a', '9a6f48', 'dcdcd2', '8a3a3a', '2f3642'], rose=['d9a0a4', 'f0dcc8', 'c9a27a', 'f4ece4', '3f8f9a', '6a4a4a'], rich=['6a4a62', '8a6a3f', '7b4f34', 'cdbb98', 'b5404a', '35261f'])
class Far(Mesh): # the further into the shop a thing stands, the fewer triangles it is built from
    def sign(s, n, *a, **k): # the street's own sign sheet and the indoor boards are two pictures, so two meshes
        if n in BOARDS: return super().sign(n, *a, **k)
        s.p = getattr(s, 'p', None) or Mesh(2); s.p.A, s.p.o = s.A, s.o; return s.p.sign(n, *a, **k)
    def z(s, c=(0, 0, 0)): return (s.A @ np.asarray(c, float) + s.o)[2]
    def k(s, c=(0, 0, 0)): z = s.z(c); return 1. if z < 1.05 else (.62 if z < 2.2 else .45)
    def box(s, c, d, col, b=0., skip='', kind=None): super().box(c, d, col, 0. if s.k(c) < 1 or max(d) < .12 else b, skip, kind)
    def lathe(s, P, col, n=10, c=(0, 0, 0), smooth=True, axis=1):
        k = s.k(c); s.deep = True
        if k < 1: n = max(5, int(np.ceil(n * k))); P = P if len(P) < 7 else [P[0]] + list(P[1:-1:2 if k < .5 else 1]) + [P[-1]]
        super().lathe(P, col, n, c, smooth, axis)
    def ball(s, c, r, col, n=8, m=6): k = s.k(c); super().ball(c, r, col, n if k == 1 else max(5, int(n * k) + 1), m if k == 1 else max(3, int(m * k) + 1))
    def tube(s, P, r, col, n=5, closed=False): k = s.k(P[0]); super().tube(P, r, col, n if k == 1 else (4 if k > .5 and n > 4 else 3), closed)
_soft = R.soft
def soft(m, c, d, q, k=1., e=.34, n=18, r=8, ry=0, rx=0, rz=0, kind=0):
    f = m.k(c) if isinstance(m, Far) else 1.
    if f < 1: n, r = max(6, int(np.ceil(n * f / 2) * 2)), max(3, int(np.ceil(r * f)))
    elif max(d) < .16: n, r = min(n, 10), min(r, 5)
    _soft(m, c, d, q, k, e, n, r, ry, rx, rz, kind)
R.soft = soft
class Room:
    def __init__(s, sp, x0, x1, dx, rec, sr, seed):
        s.m = Far(seed); s.r = s.m.rng; s.sp = sp; s.x0, s.x1 = x0, x1; s.w = x1 - x0; s.dx = dx; s.rec = rec; s.sr = sr; s.people = []; s.high = 2.62; s.dep = 4.4; s.lit = .62
        s.bays = [q for q in ((dx + .60, x1 - .06), (x0 + .06, dx - .60)) if q[1] - q[0] > .5] # left bay first, as seen from the street
    def X(s, q): return s.x1 - s.w * q
    def shell(s, wall, floor, dep=4.4, ceil='eceae2', lit=.62, tile=None, dado=None, y1=TOP):
        m, x0, x1, z0 = s.m, s.x0, s.x1, .10; s.dep = dep; s.lit = lit; y0 = Y0 - .008
        m.quad((x0, y0, dep), (x1, y0, dep), (x1, y1, dep), (x0, y1, dep), wall); m.quad((x0, y1, dep), (x1, y1, dep), (x1, y1, z0), (x0, y1, z0), ceil)
        m.quad((x1, y0, dep), (x1, y0, z0), (x1, y1, z0), (x1, y1, dep), sh(wall, .93)); m.quad((x0, y0, z0), (x0, y0, dep), (x0, y1, dep), (x0, y1, z0), sh(wall, .93))
        if tile: # chequered or boarded floor
            c2, t = tile; nx = int(np.ceil(s.w / t)); nz = int(np.ceil((dep - z0) / (t if t > .15 else dep)))
            for i in range(nx):
                a, b = x0 + i * t, min(x0 + (i + 1) * t, x1)
                for j in range(nz): c0, d0 = z0 + j * (t if t > .15 else dep), min(z0 + (j + 1) * (t if t > .15 else dep), dep); m.quad((a, y0, c0), (b, y0, c0), (b, y0, d0), (a, y0, d0), floor if (i + j) % 2 else c2)
        else: m.quad((x0, y0, z0), (x1, y0, z0), (x1, y0, dep), (x0, y0, dep), floor)
        if dado: bx(m, (s.x0 + s.w / 2, y0 + .5, dep - .012), (s.w, 1.0, .02), dado, 1., 0); bx(m, (s.x0 + s.w / 2, y0 + 1.02, dep - .025), (s.w, .05, .05), sh(dado, 1.15), 1., 0); [bx(m, (x, y0 + .5, dep / 2), (.02, 1.0, dep - .3), sh(dado, .94), 1., 0) for x in (x0 + .012, x1 - .012)]
        bx(m, (s.x0 + s.w / 2, y0 + .05, dep - .02), (s.w, .10, .03), sh(wall, .8), 1., 0); bx(m, (s.x0 + s.w / 2, y1 - .04, dep - .03), (s.w, .08, .06), sh(ceil, .96), 1., 0)
        return s
    def at(s, k, x, z, ry=0, y=0., sc=1.): s.m.push(x, Y0 + y, z, ry, 0, 0, sc); R.K[k](s.m); s.m.pop(); return s
    def q(s, k, t, z, ry=0, y=0., sc=1.): return s.at(k, s.X(t), z, ry, y, sc)
    def back(s, ks, gap=.06, z=None, a=0., b=1., y=0.): # stand things side by side along the back wall, as many as fit
        W_ = s.w * (b - a) - .1; out, t = [], 0
        for k in ks:
            q = BB[k][1] - BB[k][0]
            if t + q <= W_: out.append((k, q)); t += q + gap
        if not out: return s
        sp = (W_ - (t - gap)) / (len(out) + 1); x = s.X(a) - .05 - sp
        for k, q in out: s.at(k, x - BB[k][1], (s.dep - BB[k][4] - .03) if z is None else z, 0, y); x -= q + gap + sp
        return s
    def side(s, ks, left=True, z0=1.3, gap=.08): # along a side wall, looking into the room
        z = z0
        for k in ks:
            q = BB[k][1] - BB[k][0]
            if z + q > s.dep - .45: continue
            d = BB[k][4] + .03; s.at(k, s.x1 - d if left else s.x0 + d, z + q / 2 + (BB[k][0] + BB[k][1]) / 2 * (1 if left else -1), 90 if left else -90); z += q + gap
        return s
    def wall(s, k, t, y=0., z=None): return s.q(k, t, (s.dep - .055) if z is None else z, 0, y) # hung on the back wall
    def lights(s, k, ts, zs, y=0.):
        for t in ts:
            for z in zs: s.q(k, t, z, 0, y - (.14 if k == 'striplight' else .0))
        return s
    def who(s, t, z, rot, act, role=''): s.people.append([round(float(s.X(t)), 3), z, rot, act, role]); return s # rot: 0 looks at the street
    # ------------------------------------------ the window itself
    def bed(s, c, y=None, d=.74, front=None): # raised floor behind the glass that the display stands on
        y = s.sr - .02 if y is None else y; s.by = y
        for a, b in s.bays: bx(s.m, ((a + b) / 2, y - .02, .10 + d / 2), (b - a, .045, d), c, 1., .004); bx(s.m, ((a + b) / 2, (y + Y0) / 2, .10 + d - .02), (b - a, y - Y0, .03), sh(c, .8) if isinstance(c, str) else c, .8, 0)
        return s
    def spread(s, f, n, z=(.30, .62), pad=.16): # f(x, y, z, i) for n things along each bay, near row and far row staggered
        i = 0
        for a, b in s.bays:
            k = max(2, int(round(n * (b - a) / 1.7)))
            for j in range(k): f(b - pad - (b - a - pad * 2) * (j + .5) / k, s.by, z[j % len(z)], i); i += 1
        return s
def riser(m, x, y, z, h, r=.13, c='f0ebe0'): la(m, [(0, 0), (r * .8, 0), (r * .8, .012), (.018, .02), (.018, h - .02), (r, h - .014), (r, h), (0, h)], c, (x, y, z), 14); return y + h
def block(m, x, y, z, w, h, c): bx(m, (x, y + h / 2, z), (w, h, w), c, 1., .006); return y + h
def cover(m, x, y, z, w, h, c, c2, ry=0, seed=0): # a book or record standing face out
    m.push(x, y, z, ry, 9); bx(m, (0, h / 2, 0), (w, h, .02), c, 1., .002); q = seed % 5
    if q == 0: bx(m, (0, h * .62, -.0115), (w * .8, h * .42, .002), c2, 1., 0); bx(m, (0, h * .20, -.0115), (w * .7, h * .05, .002), WH, 1., 0)
    elif q == 1: la(m, [(0, 0), (w * .30, 0)], c2, (0, h * .55, -.012), 18, 1., 0, 2); bx(m, (0, h * .14, -.0115), (w * .6, h * .05, .002), WH, 1., 0)
    elif q == 2: [bx(m, (0, h * (.78 - i * .13), -.0115), (w * (.8 - .12 * i), h * .06, .002), c2, 1., 0) for i in range(4)]
    elif q == 3: m.poly([(-w * .36, h * .16), (w * .36, h * .16), (w * .05, h * .80)], -.013, -.012, c2, False)
    else: bx(m, (-w * .2, h * .5, -.0115), (w * .36, h * .82, .002), c2, 1., 0); [bx(m, (w * .22, h * (.8 - i * .09), -.0115), (w * .30, h * .035, .002), WH, 1., 0) for i in range(5)]
    m.pop()
def teddy(m, x, y, z, s, c, ry=0):
    m.push(x, y, z, ry, 0, 0, s); ba(m, (0, .17, .02), (.12, .14, .10), c, 1., 12, 9); ba(m, (0, .17, -.045), (.075, .09, .05), sh(c, 1.22), 1., 10, 7); ba(m, (0, .37, 0), (.10, .092, .09), c, 1., 12, 9); ba(m, (0, .345, -.08), (.042, .034, .03), sh(c, 1.22), 1., 9, 6); ba(m, (0, .358, -.108), (.014, .010, .008), BK, 1., 6, 4)
    for t in (-1, 1): ba(m, (t * .075, .445, .01), (.034, .034, .02), c, 1., 8, 6); ba(m, (t * .036, .385, -.082), .011, BK, 1., 6, 4); ba(m, (t * .125, .20, -.035), (.04, .085, .042), c, 1., 8, 6); ba(m, (t * .085, .05, -.09), (.05, .048, .095), c, 1., 9, 6); ba(m, (t * .085, .055, -.18), (.032, .032, .010), sh(c, 1.22), 1., 8, 5)
    m.pop()
def jar(m, x, y, z, h, c, r=.075, seed=0): # a sweet jar, full
    q = np.random.default_rng(seed); la(m, [(0, .004), (r * .93, .004), (r * .93, h * .72), (0, h * .75)], c, (x, y, z), 14); [ba(m, (x + np.cos(a) * r * .9, y + q.uniform(.03, h * .70), z + np.sin(a) * r * .9), r * .22, sh(c, q.uniform(.82, 1.2)), 1., 6, 4) for a in q.uniform(-pi, 0, 14)]; la(m, [(r * .8, h * .86), (r * .84, h * .86), (r * .84, h), (0, h * 1.02)], 'c9a24a', (x, y, z), 14, 1., 10); la(m, [(r * .96, 0), (r, .01), (r, h * .78), (r * .78, h * .87)], 'cfe0e6', (x, y, z), 14, 1., 10) if False else None; bx(m, (x, y + h * .40, z - r * .98), (r * 1.1, h * .24, .004), 'f6f0e0', 1., 0)
def specs(m, x, y, z, c, ry=0):
    m.push(x, y, z, ry); [tb(m, [(s * .036 + np.cos(a) * .029, np.sin(a) * .024, -.01) for a in np.arange(10) * 2 * pi / 10], .0045, c, 1., 5, 0, True) for s in (-1, 1)]; tb(m, [(-.009, .006, -.012), (0, .010, -.014), (.009, .006, -.012)], .0035, c, 1., 4); [tb(m, [(s * .065, .008, -.008), (s * .070, .008, .09), (s * .068, -.02, .12)], .0035, c, 1., 4) for s in (-1, 1)]; m.pop()
def board_(m, x, y, z, h, c, c2, ry=0, rx=8): # surfboard on its tail
    P = [(np.sin(t * pi) ** .62 * .255 * (1 - .15 * t), t * h) for t in np.linspace(0, 1, 15)]; L = [(-a, b) for a, b in P[::-1]][1:-1]; m.push(x, y, z, ry, rx); m.poly(P + L, -.022, .022, c, True, True); m.poly([(a * .32, b) for a, b in P] + [(a * .32, b) for a, b in L], -.0235, -.0232, c2, False); bx(m, (0, h * .5, -.0245), (.012, h * .94, .002), sh(c, .6), 1., 0); bx(m, (0, h * .72, -.025), (.44, .05, .001), c2, .8, 0); m.pop()
def bicycle(m, x, y, z, ry, c): # wheels, frame, bars, saddle
    m.push(x, y, z, ry); T = BK
    for q in (-.51, .53):
        tb(m, [(q + np.cos(a) * .335, .35 + np.sin(a) * .335, 0) for a in np.arange(22) * 2 * pi / 22], .017, T, 1., 6, 0, True); tb(m, [(q + np.cos(a) * .305, .35 + np.sin(a) * .305, 0) for a in np.arange(18) * 2 * pi / 18], .008, CH, 1., 4, 10, True); la(m, [(0, -.03), (.022, -.03), (.022, .03), (0, .03)], CH, (q, .35, 0), 8, 1., 10, 2); [tb(m, [(q, .35, 0), (q + np.cos(a) * .30, .35 + np.sin(a) * .30, 0)], .0022, CH, 1., 3, 10) for a in np.arange(9) * 2 * pi / 9]
    for a, b, r in (((-.03, .33, 0), (-.19, .82, 0), .016), ((-.03, .33, 0), (.37, .72, 0), .019), ((-.17, .76, 0), (.35, .80, 0), .015), ((-.51, .35, .035), (-.16, .72, .012), .009), ((-.51, .35, -.035), (-.16, .72, -.012), .009), ((-.51, .35, .03), (-.03, .33, .02), .010), ((.33, .90, 0), (.39, .66, 0), .018), ((.39, .66, 0), (.53, .35, 0), .013)): tb(m, [a, b], r, c, 1., 7)
    tb(m, [(.335, .88, 0), (.32, .97, 0)], .012, IR, 1., 6); tb(m, [(.30, .99, -.30), (.33, .98, -.22), (.33, .97, 0), (.33, .98, .22), (.30, .99, .30)], .011, IR, 1., 6); [tb(m, [(.30, .99, s * .30), (.32, .985, s * .19)], .016, '2b2e34', 1., 6) for s in (-1, 1)]; tb(m, [(-.19, .82, 0), (-.215, .90, 0)], .011, CH, 1., 6, 10); soft(m, (-.21, .925, 0), (.26, .05, .13), '2b2e34', 1., .6, 12, 6); la(m, [(0, -.045), (.085, -.045), (.085, -.038), (0, -.038)], IR, (-.03, .33, 0), 16, 1., 10, 2); tb(m, [(-.03, .33, -.05), (.05, .19, -.06), (.05, .19, -.12)], .008, CH, 1., 5, 10); m.pop()
def joint(m, x, y, z, s, seed=0): # a joint tied with string
    q = np.random.default_rng(seed); soft(m, (x, y + .06 * s, z), (.28 * s, .13 * s, .17 * s), 'b8574f', q.uniform(.92, 1.1), .7, 16, 8, q.uniform(-20, 20)); soft(m, (x, y + .105 * s, z + .01), (.25 * s, .06 * s, .13 * s), 'f0dccb', 1., .8, 14, 6); [tb(m, [(x + i * .06 * s, y + .06 * s + np.sin(a) * .074 * s, z + np.cos(a) * .094 * s) for a in np.arange(10) * 2 * pi / 10], .004, 'f6eedc', 1., 4, 0, True) for i in (-1, 0, 1)]
def tray(m, x, y, z, w, d, c='c9d2d6', rx=-12): m.push(x, y, z, 0, rx); bx(m, (0, .012, 0), (w, .02, d), c, 1., .004, 10); [bx(m, (0, .025, t * d / 2), (w, .03, .012), c, 1.05, 0, 10) for t in (-1, 1)]; return m
def scoop(m, x, y, z, c, q): m.push(x, y, z, 0, -10); bx(m, (0, .07, 0), (.25, .14, .34), CH, 1., .01, 10); r = np.random.default_rng(q); soft(m, (0, .145, 0), (.235, .10, .32), c, 1., .55, 16, 7); [ba(m, (r.uniform(-.07, .07), .175 + .02 * i, r.uniform(-.09, .09)), (.055, .04, .055), c, 1.05, 9, 6) for i in range(3)]; m.pop()
def cone_(m, x, y, z, s, c): la(m, [(0, 0), (.02 * s, 0), (.13 * s, .62 * s), (.14 * s, .66 * s), (0, .66 * s)], 'd9a45a', (x, y, z), 18); [tb(m, [(x + np.cos(a + t * k) * (.022 + .112 * t) * s, y + .62 * s * t, z + np.sin(a + t * k) * (.022 + .112 * t) * s) for t in np.linspace(0, 1, 7)], .004 * s, 'b97f3a', 1., 4) for a in np.arange(6) * pi / 3 for k in (1.4, -1.4)]; [la(m, [(0, 0), (r0 * s, 0), (r0 * s * 1.05, .06 * s), (r1 * s, .13 * s), (0, .14 * s)], c, (x, y + h * s, z), 18) for h, r0, r1 in ((.65, .15, .13), (.76, .125, .09), (.86, .085, .01))]; ba(m, (x + .03 * s, y + .99 * s, z), .03 * s, 'c43f3c', 1., 9, 6); bx(m, (x - .07 * s, y + .92 * s, z), (.035 * s, .26 * s, .035 * s), '7a4a2f', 1., .004)
def lampstand(m, x, y, z, h, c, sh_): la(m, [(0, 0), (.07, 0), (.075, .02), (.022, .05), (.04, h * .35), (.02, h * .62), (.012, h * .66)], c, (x, y, z), 14); m.kind = 11; m.aux = .9; m.lathe([(.13, h * .62), (.09, h), (0, h)], sh_, 16, (x, y, z)); m.kind = 0; m.aux = 0
SK = ['2b2b30', '7a4a2f', 'c9594a', 'e9e4d6', '3f6f8a', 'd9a441', '5a3a2a', '4a5a3f']; BKS = ['b5483f', '3f6f8a', 'd9a441', '2f3a4a', '6a4a6f', '4f7f6a', 'e4dccb', 'c9704a']
CARD = lambda s, n, cols, rows, y0=1.0, dy=.50, w=.32: [s.m.sign(n, b - .24 - (b - a - .48) * i / max(1, cols - 1), y0 + j * dy, w, .16 + .001 * j) for a, b in s.bays for i in range(cols) for j in range(rows)]
def cards(s, n, rows=3, y0=1.0, dy=.50, w=.32): # property or holiday cards hanging in rows on wires
    for a, b in s.bays:
        k = max(2, int((b - a) / .46))
        for i in range(k):
            x = b - (b - a) * (i + .5) / k; [tb(s.m, [(x + t * w * .5, y0 - .2, .17), (x + t * w * .5, 2.55, .17)], .0025, CH, 1., 3, 10) for t in (-1, 1)]; [s.m.sign(n, x, y0 + j * dy, w, .16) for j in range(rows)]
    return s
# ------------------------------------------------------------------ each kind of shop
T = {}
def theme(*n):
    def g(f): [T.__setitem__(k, f) for k in n]; return f
    return g
@theme('pub')
def _(s, id):
    s.shell('6f5440', '5a4334', 5.0, 'b9a888', .60, ('4e3a2d', .14), '4f3626'); s.back(['backbar'] if s.w > 5 else ['winer', 'shelf_bk', 'winer', 'winer'], z=4.7); s.m.push(s.X(.5), Y0, 3.55); W_ = min(s.w * .72, 4.6); m = s.m
    bx(m, (0, .54, 0), (W_, 1.08, .5), W, .8, .02); bx(m, (0, 1.10, -.04), (W_ + .1, .06, .64), W, 1.15, .02); [bx(m, (-W_ / 2 + (i + .5) * W_ / 6, .56, -.26), (W_ / 6 - .12, .72, .02), W, .95, .006) for i in range(6)]; tb(m, [(-W_ / 2, .16, -.36), (W_ / 2, .16, -.36)], .018, 'c9a24a', 1., 7, 10)
    for i in range(4): x = -.42 + i * .20; la(m, [(0, 1.13), (.035, 1.13), (.03, 1.17), (.018, 1.20), (.016, 1.34), (.024, 1.44), (.012, 1.52), (0, 1.53)], ['c9a24a', '2f3a4a', 'c9a24a', '6a2a2a'][i], (x, 0, 0), 12, 1., 10 if i % 2 == 0 else 0)
    R.pint(m, .7, 1.13, -.1); R.pint(m, .82, 1.13, -.05, .5); R.pint(m, -.9, 1.13, -.12); m.pop()
    for t, z in (((.13, 1.0), (.42, 1.25), (.87, 1.05)) if s.w > 5 else ((.14, 1.0), (.86, 1.1))): s.q('pubtable', t, z, 0) if abs(s.X(t) - s.dx) > .9 else None
    s.side(['juke', 'fire_s'] if id == 'pub' else ['darts', 'barrels'], True, 1.7); s.side(['bookp', 'coats', 'barrels'], False, 1.9); s.lights('pendant', (.2, .5, .8), (2.4,)); s.wall('pic_sea', .08); s.wall('clock', .93); s.who(.44, 4.05, 0, 'serve', 'staff').who(.60, 3.0, 180, 'idle').who(.72, 2.95, 200, 'talk')
@theme('chippy')
def _(s, id): s.shell('d6e2e4', 'b9c0c2', 4.4, lit=.72, tile=('8f9aa0', .32)); s.back(['fryer', 'fryer', 'k_sink'], z=3.98); s.q('counter', .46, 2.75); s.q('hotcab', .82, 2.72); s.q('diner', .19, .92) if s.dx < 0 else s.q('diner', .74, .95); s.q('w_m_chippy', .42, 4.30, 0, .06); s.side(['drinkf', 'icebox'], False, 1.5); s.side(['condi', 'gumball'], True, 1.6); s.lights('striplight', (.35, .75), (1.7, 3.2)); s.who(.40, 3.30, 0, 'serve', 'staff').who(.62, 1.75, 180, 'idle').who(.36, 1.8, 170, 'phone')
@theme('kebab')
def _(s, id): s.shell('e2d8c4', 'a89c90', 4.4, lit=.72, tile=('7f736a', .32), dado='9a3f35'); s.back(['spit', 'spit', 'fryer', 'k_sink'], z=3.98); s.q('counter', .52, 2.75); s.q('w_m_kebab', .5, 4.30, 0, .06); s.q('salad', .12, 2.72); s.q('diner', .74, .95) if s.dx > 0 else s.q('diner', .24, .95); s.side(['drinkf', 'drinkf'], s.dx < 0, 1.5); s.lights('striplight', (.35, .75), (1.7, 3.2)); s.who(.30, 3.32, 0, 'serve', 'staff').who(.62, 1.75, 180, 'phone')
@theme('cafe')
def _(s, id): s.shell('cbb292', '9a7a58', 4.4, lit=.62, tile=('8d6d4d', .14), dado='5a6b62'); s.back(['k_open', 'coffeem', 'fridge_o', 'k_open']); s.q('counter', .40, 2.85); s.q('cakecab', .86, 2.82); s.wall('w_m_cafe', .5, .04, 4.32); [s.at('bistro', (a + b) / 2, .82) for a, b in s.bays]; s.side(['shelfw', 'plant_l'], True, 1.6); s.side(['newsr', 'plant_m'], False, 1.7); s.lights('pendant', (.18, .5, .82), (1.0, 2.7)); s.q('hplant', .05, .42, 0, .2); s.q('hplant', .95, .42, 0, .2); s.who(.36, 3.45, 0, 'serve', 'staff').who(.62, 2.1, 180, 'idle')
@theme('curry')
def _(s, id): s.shell('a9543f', '6a3a34', 4.4, 'd9b98a', .58, dado='5a2f34'); s.back(['bookp', 'backbar', 'winer', 'bookp', 'winer']); [s.at('table_s', (a + b) / 2, 1.0) for a, b in s.bays]; s.q('table_s', .7, 2.6); s.q('table_s', .25, 2.6); [(s.at('c_plate', (a + b) / 2, 1.0, 0, .765), s.at('candles', (a + b) / 2 + .02, .82, 0, .765)) for a, b in s.bays]; s.side(['plant_l', 'pic_abs'], True, 1.9); s.side(['plant_l'], False, 1.9); s.lights('pendant', (.25, .75), (1.0, 2.6)); s.wall('pic_abs', .12); s.wall('pic_por', .9); s.who(.5, 3.4, 10, 'serve', 'staff')
@theme('pizza')
def _(s, id):
    s.shell('d9c49c', 'a65f45', 4.4, 'efe6d2', .62, ('b8745a', .30), '476a50'); s.back(['k_open', 'winer', 'k_hob', 'k_open', 'winer']); s.q('counter', .42, 2.85); s.wall('pic_sea', .2); s.wall('w_x_food', .86)
    for a, b in s.bays: c = (a + b) / 2; s.at('table_s', c, .92); la(s.m, [(0, 0), (.36, 0), (.37, .02)], 'b5404a', (c, Y0 + .772, .92), 24); s.at('c_wine', c - .1, .98, 0, .79); la(s.m, [(0, .0), (.155, 0), (.17, .018), (.15, .014), (0, .012)], 'd9a45a', (c + .14, Y0 + .795, .80), 20); la(s.m, [(0, 0), (.14, .0)], 'c9594a', (c + .14, Y0 + .811, .80), 18); [ba(s.m, (c + .14 + np.cos(k * 1.7) * .08, Y0 + .814, .80 + np.sin(k * 1.7) * .08), (.022, .006, .022), ['f3e6c4', '4f8a4a'][k % 2], 1., 7, 4) for k in range(7)]
    s.lights('pendant', (.2, .5, .8), (.95, 2.7)); s.side(['plant_l', 'winer'], True, 1.7); s.side(['plant_m', 'coats'], False, 1.7); s.who(.38, 3.45, 0, 'serve', 'staff').who(.66, 2.0, 180, 'phone')
@theme('clothes')
def _(s, id):
    s.shell('d9d4cb', 'b39a7c', 4.4, lit=.70, tile=('a88f70', .14)); s.back(['rail', 'mirror_3', 'rail', 'rail', 'rail']); s.wall('bagsw', .5, .3); s.side(['rail', 'rail'], True, 1.3); s.side(['rail', 'shoesh'], False, 1.3); s.q('shelf_t', .5, 2.5); s.bed('e4ddd0', .30)
    for a, b in s.bays: s.at('dummy', b - (b - a) * .28, .50, 12, s.by - Y0); s.at('dummy', b - (b - a) * .72, .56, -14, s.by - Y0); s.at('bagsw' if False else 'pouffe', (a + b) / 2, .52, 0, s.by - Y0, .55)
    s.lights('pendant', (.2, .8), (.6,)); s.lights('striplight', (.3, .7), (2.6,)); s.who(.72, 2.3, 60, 'browse').who(.40, 3.2, 10, 'idle', 'staff')
@theme('shoes')
def _(s, id):
    s.shell('ddd2c0', 'a87f5a', 4.2, lit=.68, tile=('9a7350', .14)); s.back(['shoesh'] * 5); s.side(['shoesh'], True, 1.5); s.side(['shoesh'], False, 1.5); s.q('bench', .5, 2.4); s.bed('e9dfcc')
    def f(x, y, z, i): t = riser(s.m, x, y, z, [.10, .34, .18, .48][i % 4], .15); ry = 58 if x > s.dx else -58; shoe_(s.m, x - .02, t, z + .055, SK[(i * 3) % 8], ry); shoe_(s.m, x + .02, t, z - .055, SK[(i * 3) % 8], ry + 14)
    s.spread(f, 6); s.lights('pendant', (.2, .8), (.6,)); s.lights('striplight', (.5,), (2.4,)); s.who(.62, 3.0, 20, 'idle', 'staff')
@theme('barber')
def _(s, id):
    s.shell('ccd6d8' if id == 'barber' else 'f0dedb', '8a9094' if id == 'barber' else 'cbb8a8', 4.2, lit=.74, tile=(('5f666a', .30) if id == 'barber' else ('bda896', .14)), dado=('37475c' if id == 'barber' else None)); s.back(['barberm'] * 4)
    n = min(3, int((s.w - .3) / 1.32))
    for i in range(n): s.q('barberc', (i + .5) / n, 2.95, 180)
    for (a, b), k in zip(s.bays, ('bench', 'plant_l')): s.at(k, (a + b) / 2, .80 if k == 'bench' else .75, 0)
    s.side(['towelst', 'coats'], True, 1.6); s.side(['shelfw', 'cooler'], False, 1.6); s.wall('w_m_barber', .5, .0, 4.12) if id == 'barber' else s.side(['hplant'], False, 3.0); s.lights('striplight', (.3, .7), (1.4, 3.0)); s.who(.5 / n + .02, 3.42, 0, 'serve', 'staff').who((n - .5) / n, 3.42, 340, 'talk', 'staff')
@theme('estate')
def _(s, id): s.shell('e2ded2', '9a8a78', 4.4, lit=.70, tile=('8d7d6b', .14)); cards(s, 'p_house', 3, 1.02, .50, .33); s.back(['filing', 'shelf_bk', 'plant_l', 'shelf_bk']); s.q('deskpc', .27, 2.5); s.q('deskpc', .76, 2.6); s.wall('w_e_homes', .5, .0, 4.32); s.side(['w_e_homes'], True, 2.0); s.side(['cooler', 'printer'], False, 1.7); s.lights('striplight', (.3, .7), (1.5, 3.1)); s.who(.27, 3.30, 0, 'type', 'staff')
@theme('travel')
def _(s, id):
    s.shell('bcd8de', '8fa0a6', 4.2, lit=.72, dado='5c86a8'); cards(s, 'p_sea', 2, 1.45, .55, .36); s.bed('e9e2cf', .52, .6); s.back(['shelf_bk', 'filing', 'shelf_bk', 'plant_l']); s.q('deskpc', .5, 2.5); s.at('globe', (s.bays[0][0] + s.bays[0][1]) / 2, .55, 0, s.by - Y0, .62)
    a, b = s.bays[-1]; c = (a + b) / 2; m = s.m; m.push(c, 1.02, .55, 35, 0, 12); la(m, [(0, -.42), (.035, -.38), (.055, -.28), (.055, .20), (.02, .40), (0, .42)], 'f3f4f2', (0, 0, 0), 14, 1., 0, 2); bx(m, (0, -.01, .02), (.86, .012, .13), 'e4e8ea', 1., .004); bx(m, (0, .08, -.36 + .02), (.012, .16, .09), 'c9594a', 1., .003); bx(m, (0, .01, -.36), (.28, .010, .07), 'e4e8ea', 1., .003); m.pop(); tb(m, [(c, s.by, .55), (c, .98, .55)], .008, IR, 1., 5); la(m, [(0, 0), (.12, 0), (.12, .015), (0, .02)], IR, (c, s.by, .55), 16)
    s.wall('w_c_map', .5, .0, 4.12); s.lights('striplight', (.5,), (1.4, 3.0)); s.who(.5, 3.30, 0, 'type', 'staff')
@theme('bank')
def _(s, id): s.shell('d9ddda', 'b9b2a6', 4.8, lit=.68, tile=('a39c90', .45), dado='8b6a4a'); s.back(['cage', 'cage'] if s.w > 6.4 else ['cage', 'filing']); s.q('ropes', .5, 3.1); s.q('deskpc', .15, 1.7) if s.w > 5 else None; [s.at('plant_l', b - .5 if i == 0 else a + .5, .70) for i, (a, b) in enumerate(s.bays)]; s.at('arm_w', s.X(.80), 1.3, 20); s.wall('clock', .5, .3); s.side(['w_m_rates'], False, 2.2); s.lights('pendant', (.25, .75), (1.5,)); s.lights('striplight', (.3, .7), (3.4,)); s.who(.33, 4.62, 0, 'serve', 'staff').who(.5, 3.4, 180, 'idle')
@theme('law')
def _(s, id): s.shell('8f7a62', '6a4a38', 4.4, 'e4dccb', .60, ('5f4232', .14), '4a3428'); s.back(['shelf_bk'] * 5); s.q('desk', .72, 2.7); s.q('arm_w', .26, 1.5, -25); s.at('c_lamp', s.X(.72) + .4, 2.75, 0, .76); s.q('bust', .06, .62); s.q('globe', .94, .70); s.q('gclock', .03, 2.9, 90); s.q('rug_f', .5, 2.0); s.lights('pendant', (.3, .72), (2.4,)); s.who(.72, 3.3, 0, 'type', 'staff')
@theme('furniture')
def _(s, id):
    s.shell('e0d4c0', 'b08a62', 4.6, lit=.70, tile=('a27c55', .14)); a, b = s.bays[0]; c = (a + b) / 2; s.at('rug_f', c, 1.2); s.at('sofa_3' if b - a > 2.2 else 'arm', c, 1.35); s.at('coffee_w', c, .55); s.at('lamp_f', b - .3, 1.9)
    if len(s.bays) > 1: a, b = s.bays[1]; c = (a + b) / 2; s.at('arm_w', c, 1.1, 14); s.at('plant_m', a + .4, 1.7)
    s.back(['shelf_cu', 'gclock', 'wardrobe', 'drawers_t', 'dresser', 'cabinet_g']); s.wall('pic_abs', .3, .3); s.side(['sideboard', 'mirror'], False, 2.0); s.q('table_m', .74, 2.9); s.lights('lamp_c', (.25, .75), (1.4, 3.0)); s.wall('w_o_sale', .62, .05, 4.52); s.who(.55, 3.3, 20, 'idle', 'staff')
@theme('tech', 'phones')
def _(s, id):
    m = s.m; s.shell('dfe6e8', 'aab2b6', 4.2, 'f4f6f6', .80, ('9da6ab', .60)); s.back(['cabinet_g', 'cabinet_g', 'filing', 'cabinet_g']) if id == 'phones' else s.back(['shelf_cu', 'shelf_cu', 'cabinet_g', 'shelf_cu']); s.q('counter', .55, 2.8); s.side(['tvwall'], True, 1.8); s.side(['tvwall', 'shelfw'], False, 1.8); s.bed('f3f4f2')
    def f(x, y, z, i):
        t = block(m, x, y, z, .26, [.12, .34, .22][i % 3], 'ffffff' if i % 2 else 'e4eaec')
        if id == 'phones' or i % 3 == 1: m.push(x, t, z, [-14, 10][i % 2], 0); tb(m, [(0, 0, .05), (0, .12, .01)], .008, CH, 1., 5, 10); m.push(0, .13, 0, 0, 10); bx(m, (0, 0, 0), (.086, .175, .009), BK, 1., .005); glow(m, (0, 0, -.0052), (.076, .162, .001), ['3f86ae', '4ac0cf', 'd98a5a', '6f5fc0'][i % 4], .8); [bx(m, (-.024 + (k % 3) * .024, .05 - (k // 3) * .026, -.0060), (.016, .016, .0005), ['f3efe4', 'e0c24a', '5fd3a0'][k % 3], 1.2, 0) for k in range(9)]; m.pop(); m.pop()
        else: laptop(m, x, t, z, [-12, 14][i % 2])
    s.spread(f, 5); s.lights('striplight', (.3, .7), (1.2, 2.9)); s.who(.5, 3.4, 0, 'use', 'staff').who(.78, 1.9, 150, 'phone')
@theme('hardware')
def _(s, id):
    m = s.m; s.shell('c9c0a8', '8f8472', 4.2, lit=.66, tile=('83786a', .14)); s.back(['toolwall', 'shelfr', 'toolwall', 'paintst', 'paintst'], .1); s.side(['shelfr'], True, 1.4); s.side(['shelfr'], False, 1.4); s.q('counter', .5, 3.0) if s.w > 5 else None; s.bed('b8905e')
    def f(x, y, z, i):
        c = ['3f86ae', 'c9594a', 'd9a441', '4f7f6a'][i % 4]
        if i % 3 == 0: [(la(m, [(0, 0), (.085, 0), (.085, .19), (.08, .20), (0, .20)], CH, (x + dx_, y + dy_, z), 16, 1., 10), la(m, [(.0862, .03), (.0862, .16)], q, (x + dx_, y + dy_, z), 16)) for dx_, dy_, q in ((-.10, 0, c), (.10, 0, 'e4dccb'), (0, .20, '7a6a9a'))]
        elif i % 3 == 1: la(m, [(0, 0), (.11, 0), (.145, .24), (.15, .25), (.135, .25), (0, .22)], c, (x, y, z), 18); tb(m, [(x - .14, y + .24, z), (x - .09, y + .38, z), (x + .09, y + .38, z), (x + .14, y + .24, z)], .006, CH, 1., 5, 10); [tb(m, [(x + k * .05, y + .1, z + .02), (x + k * .10, y + .62, z + .05)], .012, 'b98a5a', 1., 6) for k in (-1, 0, 1)]; bx(m, (x + .10, y + .64, z + .05), (.13, .05, .04), '4a525a', 1., .008); soft(m, (x - .10, y + .66, z + .05), (.09, .10, .03), 'e4d3a0', 1., .5, 8, 5)
        else: t = block(m, x, y, z, .26, .16, 'c9a06a'); m.push(x, t, z, 20); bx(m, (0, .09, 0), (.24, .07, .07), 'd9a441', 1., .02); bx(m, (-.07, .03, 0), (.05, .12, .05), '2b2e34', 1., .012); la(m, [(0, -.06), (.02, -.05), (.006, .0), (.005, .09)], CH, (.17, .09, 0), 8, 1., 10, 0) if False else tb(m, [(.12, .09, 0), (.24, .09, 0)], .007, CH, 1., 5, 10); m.pop()
    s.spread(f, 5); s.q('ladder', .97, 1.1, 90); s.lights('striplight', (.3, .7), (1.3, 3.0)); s.who(.46, 3.55, 0, 'idle', 'staff').who(.78, 1.9, 200, 'browse')
@theme('chandler')
def _(s, id):
    m = s.m; s.shell('b8c4c6', '8a6f52', 4.2, lit=.62, tile=('7d6348', .14), dado='27384c'); s.back(['shelfr', 'coats', 'telesc', 'shelfr']); s.side(['shelfr'], True, 1.4); s.side(['ropes', 'barrels'], False, 1.5); s.wall('pic_sea', .5, .3); s.bed('a5794e')
    def f(x, y, z, i):
        if i % 4 == 0: [la(m, [(.09, -.032), (.13, 0), (.09, .032), (.06, 0), (.09, -.032)], 'd9c08a', (x, y + .035 + k * .055, z), 20) for k in range(4)]
        elif i % 4 == 1: m.push(x, y + .30, z + .06, 0, 10); la(m, [(.16, -.045), (.255, -.045), (.29, 0), (.255, .045), (.16, .045), (.145, 0), (.16, -.045)], 'e4643c', (0, 0, 0), 26, 1., 0, 2); [bx(m, (np.cos(a) * .22, np.sin(a) * .22, -.052), (.11, .11, .012), WH, 1., .004) for a in (0, pi / 2, pi, 3 * pi / 2)]; m.pop()
        elif i % 4 == 2: la(m, [(0, 0), (.085, 0), (.09, .02), (.075, .05)], 'b98a3a', (x, y, z), 14, 1., 10); m.kind = 11; m.aux = .9; m.lathe([(.06, .05), (.075, .12), (.06, .20)], 'fbe3a0', 14, (x, y, z)); m.kind = 0; m.aux = 0; la(m, [(.075, .20), (.08, .22), (.04, .28), (0, .30)], 'b98a3a', (x, y, z), 14, 1., 10); tb(m, [(x - .08, y + .20, z), (x - .06, y + .36, z), (x + .06, y + .36, z), (x + .08, y + .20, z)], .005, 'b98a3a', 1., 5, 10)
        else: m.push(x, y, z, 8, 0, 0, .62); m.poly([(-.36, .06), (-.42, .20), (.46, .22), (.34, .06)], -.06, .06, '2f4a6a'); bx(m, (0, .215, 0), (.80, .012, .13), 'c9a26a', 1., 0); tb(m, [(.0, .2, 0), (.0, 1.0, 0)], .010, 'b98a5a', 1., 6); m.poly([(.03, .28), (.40, .28), (.03, .96)], -.004, .004, 'f3efe4', True, True); m.poly([(-.03, .30), (-.36, .30), (-.03, .84)], -.004, .004, 'c9594a', True, True); bx(m, (0, .03, 0), (.30, .06, .16), 'a5794e', .8, .006); m.pop()
    s.spread(f, 5); s.lights('pendant', (.25, .75), (1.0, 2.7)); s.who(.55, 3.2, 10, 'idle', 'staff')
@theme('antiques')
def _(s, id):
    m = s.m; s.shell('a08c74', '6b4a38', 4.4, 'd9cbb0', .56, dado='4a4038'); s.back(['gclock', 'cabinet_g', 'shelf_bk', 'gclock', 'dresser']); s.side(['juke', 'piano'], True, 1.6); s.side(['trunk', 'armour'], False, 1.6); s.q('rug_f', .5, 2.4); s.q('arm_w', .72, 2.4, -20); s.wall('pic_por', .3, .4); s.lights('chand', (.5,), (2.4,)); s.bed('6b4a34')
    def f(x, y, z, i):
        j = i % 6
        if j == 0: lampstand(m, x, y, z, .58, '3f7f6a', 'f0d8a0')
        elif j == 1: la(m, [(0, 0), (.06, 0), (.07, .02), (.12, .14), (.13, .24), (.07, .36), (.05, .40), (.075, .44)], '3f6f9a', (x, y, z), 18); [la(m, [(r_, h_), (r_ + .002, h_ + .02)], 'f3efe4', (x, y, z), 18) for r_, h_ in ((.127, .19), (.114, .27))]
        elif j == 2: bx(m, (x, y + .14, z), (.24, .28, .13), '7b4f34', 1., .02); la(m, [(0, -.07), (.085, -.07), (.09, -.062)], 'f6f0dc', (x, y + .17, z), 18, 1., 0, 2); bx(m, (x, y + .19, z - .072), (.006, .06, .002), BK, 1., 0); bx(m, (x + .02, y + .17, z - .072), (.045, .006, .002), BK, 1., 0); la(m, [(.09, 0), (.05, .05), (0, .07)], '7b4f34', (x, y + .28, z), 14)
        elif j == 3: s.at('globe', x, z, 30, y - Y0, .42)
        elif j == 4: [la(m, [(0, 0), (.03, 0), (.035, .01), (.008, .03), (.012, .10), (.025, .17), (.03, .18)], 'c9ced2', (x + k * .10, y, z), 12, 1., 10) for k in (-1, 0, 1)]; tb(m, [(x + k * .10, y + .18, z) for k in (-1, 0, 1)], .003, 'c9ced2', 1., 4)
        else: cover(m, x, y, z + .05, .34, .42, 'b98a3a', '5f8a7a', 0, 0); 
    s.spread(f, 6); s.who(.5, 3.3, 10, 'idle', 'staff')
@theme('pawn')
def _(s, id):
    m = s.m; s.shell('cfc6ae', '7a6a5a', 4.2, lit=.66, dado='2f4a3c'); s.back(['shelfr', 'cabinet_g', 'cabinet_g', 'shelfr'], .05); s.q('pawncase', .5, 2.9); s.side(['gtrs', 'juke'], True, 1.7); s.side(['pawncase'], False, 1.5); s.wall('w_x_cctv', .5, .1, 4.12); s.bed('3f5a4a')
    def f(x, y, z, i):
        j = i % 5
        if j == 0: s.at('guitar', x, z + .1, 10, y - Y0, .72)
        elif j == 1: t = block(m, x, y, z, .24, .14, '7a2f3a'); [la(m, [(.020, -.006), (.028, 0), (.020, .006)], 'e0b84a', (x - .07 + (k % 3) * .07, t + .012, z - .05 + (k // 3) * .08), 12, 1., 10) for k in range(6)]
        elif j == 2: bx(m, (x, y + .11, z), (.30, .19, .20), '2b2e34', 1., .012); la(m, [(0, -.13), (.06, -.13), (.07, -.10), (.07, -.02)], '4a525a', (x, y + .11, z), 18, 1., 0, 2); la(m, [(0, -.134), (.042, -.134)], '7fb0c4', (x, y + .11, z), 14, 1., 10, 2); bx(m, (x, y + .225, z), (.10, .05, .08), '2b2e34', 1., .008)
        elif j == 3: t = riser(m, x, y, z, .16, .09, '2f3a4a'); la(m, [(0, -.012), (.038, -.012), (.042, 0), (.038, .012), (0, .012)], 'e0b84a', (x, t + .06, z), 18, 1., 10, 2); la(m, [(0, -.0135), (.032, -.0135)], 'f6f0dc', (x, t + .06, z), 18, 1., 0, 2); [soft(m, (x, t + .06 + k * .07, z), (.032, .08, .010), '5a3a2a', 1., .4, 8, 4) for k in (-1, 1)]
        else: s.at('trophy', x, z + .1, 0, y - Y0 - 1.60 + .0, 1.) if False else (la(m, [(0, 0), (.06, 0), (.05, .03), (.014, .06), (.014, .13), (.07, .20), (.085, .32), (.078, .32), (.058, .21)], 'd9b04a', (x, y, z), 16, 1., 10), [tb(m, [(x + k * .078, y + .30, z), (x + k * .13, y + .27, z), (x + k * .065, y + .20, z)], .007, 'd9b04a', 1., 5, 10) for k in (-1, 1)])
    s.spread(f, 6); s.lights('striplight', (.3, .7), (1.3, 2.9)); s.who(.5, 3.5, 0, 'idle', 'staff')
@theme('toys')
def _(s, id):
    m = s.m; s.shell('9fc9cf', 'd9b57a', 4.2, 'fdf6e4', .72, ('c9a56a', .30)); s.back(['shelf_cu', 'shelfr', 'shelf_cu', 'shelf_cu'], .05); s.side(['shelfr'], True, 1.4); s.side(['shelf_cu', 'gumball'], False, 1.4); s.wall('bunt', .5, .15); s.bed('e0a04a')
    def f(x, y, z, i):
        j = i % 6
        if j == 0: teddy(m, x, y, z, 1.05, ['b98a5a', 'e0c090', '8a5a3a'][i // 6 % 3], [-14, 12][i % 2])
        elif j == 1: [(bx(m, (x + a, y + .06 + b, z), (.115, .115, .115), c, 1., .008), bx(m, (x + a, y + .06 + b, z - .0585), (.06, .06, .002), WH, 1., 0)) for a, b, c in ((-.065, 0, 'c9594a'), (.065, 0, '3f86ae'), (0, .118, 'd9a441'), (.0, .236, '4f9a6a'))]
        elif j == 2: # a tin robot
            bx(m, (x, y + .22, z), (.17, .19, .11), '7fa6b4', 1., .012, 10); bx(m, (x, y + .37, z), (.12, .10, .10), '7fa6b4', 1.05, .012, 10); [(bx(m, (x + k * .05, y + .06, z), (.055, .12, .08), 'c9594a', 1., .008), bx(m, (x + k * .115, y + .22, z), (.04, .16, .06), 'c9594a', 1., .010), ba(m, (x + k * .028, y + .385, z - .052), .013, 'fbe3a0', 1., 7, 5)) for k in (-1, 1)]; bx(m, (x, y + .345, z - .052), (.06, .012, .004), BK, 1., 0); la(m, [(0, -.058), (.03, -.058)], 'd9a441', (x, y + .23, z), 12, 1., 0, 2); tb(m, [(x, y + .42, z), (x, y + .47, z)], .004, IR, 1., 4); ba(m, (x, y + .478, z), .012, 'c9594a', 1., 7, 5)
        elif j == 3: ba(m, (x, y + .13, z), .13, 'e4643c', 1., 18, 12); [tb(m, [(x + np.cos(a) * .131 * np.cos(t), y + .13 + .131 * np.sin(t), z + np.sin(a) * .131 * np.cos(t)) for t in np.linspace(-1.4, 1.4, 9)], .010, 'f3efe4', 1., 4) for a in (-2.2, -1.2, -.4)]
        elif j == 4: [(bx(m, (x - .17 + k * .17, y + .085, z), (.14, .09, .09), c, 1., .008), [la(m, [(0, -.052), (.030, -.052), (.030, -.040), (0, -.040)], '2b2e34', (x - .17 + k * .17 + t * .04, y + .03, z), 12, 1., 0, 2) for t in (-1, 1)]) for k, c in enumerate(('3f86ae', 'd9a441', '4f9a6a'))]; la(m, [(.022, 0), (.026, .06)], '2b2e34', (x + .19, y + .13, z), 10); bx(m, (x + .12, y + .16, z), (.06, .09, .09), 'c9594a', 1., .006)
        else: teddy(m, x, y, z, .85, 'd99ab0', 8)
    s.spread(f, 6); s.lights('pendant', (.2, .8), (.7,)); s.lights('striplight', (.5,), (2.5,)); s.who(.5, 3.2, 0, 'idle', 'staff')
@theme('music')
def _(s, id):
    m = s.m; s.shell('6a5f74', '4f4650', 4.2, 'c4bccb', .60, dado='3b3140'); s.back(['record', 'gtrs', 'record', 'record', 'record']); s.wall('gtrs', .5, .35); s.side(['record', 'record'], True, 1.2); s.side(['record', 'synth'], False, 1.2); s.bed('4a3f55')
    def f(x, y, z, i):
        if i % 4 == 3: s.at('guitar', x, z + .12, -10, y - Y0, .70)
        else: h = [0, .20, .08][i % 3]; h and block(m, x, y, z + .04, .22, h, '2b2733'); cover(m, x, y + h, z, .31, .31, BKS[(i * 3) % 8], BKS[(i * 5 + 2) % 8], [-10, 8, 0][i % 3], i); la(m, [(.0, 0), (.145, 0), (.145, .004), (0, .004)], '1b1c20', (x + .09, y + h + .17, z + .035), 22, 1., 0, 2)
    s.spread(f, 6)
    for i in range(int(s.w / .62)): la(m, [(0, -.004), (.15, -.004), (.152, 0)], '1b1c20', (s.x0 + .4 + i * .62, 2.35, s.dep - .03), 24, 1., 0, 2); la(m, [(0, -.0055), (.05, -.0055)], BKS[(i * 3 + 1) % 8], (s.x0 + .4 + i * .62, 2.35, s.dep - .03), 16, 1., 0, 2)
    s.lights('pendant', (.25, .75), (.7, 2.6)); s.who(.52, 3.2, 10, 'idle', 'staff').who(.80, 2.3, 100, 'browse')
@theme('books', 'library')
def _(s, id):
    m = s.m; s.shell('c9b796', '7d5f45', 4.6, lit=.62, tile=('705340', .14)); s.back(['shelf_bk'] * 12, .02); s.side(['shelf_bk'] * 3, True, 1.2, .03); s.side(['shelf_bk'] * 3, False, 1.2, .03)
    if s.w > 8: s.q('ltable', .24, 2.4); s.q('ltable', .76, 2.4); s.q('cardcat', .5, 3.9); [s.at('arm_w', (a + b) / 2, .95, 12) for a, b in s.bays]; s.who(.5, 3.4, 0, 'type', 'staff').who(.17, 2.4, 90, 'idle')
    else:
        s.q('arm_w', .78, 2.4, -25); s.q('lamp_f', .92, 2.9); s.q('rug_r', .5, 2.4); s.bed('8a6a4a')
        def f(x, y, z, i): h = [0, .16, .30][i % 3]; h and block(m, x, y, z + .04, .19, h, '6b4f38'); cover(m, x, y + h, z, .17, .245, BKS[(i * 3) % 8], BKS[(i * 5 + 3) % 8], [-12, 10, 0][i % 3], i + 1); (i % 4 == 1) and [bx(m, (x + .16, y + .018 + k * .034, z + .06), (.17, .032, .23), BKS[(i + k * 2) % 8], 1., .004) for k in range(4)]
        s.spread(f, 8, (.28, .48, .66)); s.who(.46, 3.4, 10, 'idle', 'staff')
    s.lights('pendant', (.2, .5, .8), (2.2,))
@theme('charity')
def _(s, id):
    m = s.m; s.shell('d9ccd4', '8f8078', 4.2, lit=.66); s.back(['rail', 'shelf_bk', 'rail', 'shelfr', 'rail']); s.side(['shelf_bk', 'rail'], True, 1.3); s.side(['rail', 'shelfr'], False, 1.3); s.q('shelf_t', .5, 2.4); s.wall('w_o_sale', .5, .05, 4.12); s.bed('b9a58a', .42)
    for a, b in s.bays[:1]: s.at('dummy', b - .34, .52, 14, s.by - Y0)
    def f(x, y, z, i):
        j = i % 6
        if i == 0: return
        if j == 1: teddy(m, x, y, z, .9, 'c9a06a', 10)
        elif j == 2: lampstand(m, x, y, z, .52, 'b5644a', 'f3e2bd')
        elif j == 3: [bx(m, (x, y + .02 + k * .038, z), (.20, .036, .27), BKS[(k * 3 + i) % 8], 1., .004) for k in range(5)]; cup(m, x, y + .20, z, '7fb0b8')
        elif j == 4: la(m, [(0, 0), (.05, 0), (.09, .12), (.05, .26), (.065, .30)], '4f9a94', (x, y, z), 16); [tb(m, [(x, y + .28, z), (x + np.cos(a) * .08, y + .52, z + np.sin(a) * .06)], .004, '5f8a5a', 1., 4) for a in np.arange(5) * 1.25]; [ba(m, (x + np.cos(a) * .08, y + .53, z + np.sin(a) * .06), .034, 'e0a0b0', 1., 8, 5) for a in np.arange(5) * 1.25]
        elif j == 5: shoe_(m, x - .05, y, z, '7a4a2f', 50); shoe_(m, x + .06, y, z - .05, '7a4a2f', 66)
        else: cover(m, x, y, z, .30, .36, 'b98a5a', '7fa6b4', -8, 0)
    s.spread(f, 6); s.lights('striplight', (.3, .7), (1.3, 2.9)); s.who(.68, 2.9, 30, 'browse').who(.38, 3.3, 0, 'idle', 'staff')
@theme('cycles')
def _(s, id): s.shell('cdd2cc', '8a8d8a', 4.4, lit=.70, tile=('7d807d', .60), dado='53605c'); [bicycle(s.m, (a + b) / 2, .32, .62, [6, 174][i % 2], ['c9594a', '3f86ae'][i % 2]) or bx(s.m, ((a + b) / 2, .21, .62), (b - a - .1, .22, .62), 'd9d4c4', 1., .01) for i, (a, b) in enumerate(s.bays)]; bicycle(s.m, s.X(.26), Y0, 2.4, 20, 'd9a441'); bicycle(s.m, s.X(.72), Y0, 2.9, -16, '4f9a6a'); s.back(['toolwall', 'shelfr', 'toolwall', 'paintst']); s.side(['shelfr'], False, 1.6); s.lights('striplight', (.3, .7), (1.2, 2.9)); s.who(.5, 3.5, 0, 'use', 'staff')
@theme('surf')
def _(s, id):
    m = s.m; s.shell('d6e6e4', 'cbb084', 4.4, lit=.72, tile=('bda276', .14), dado='3b7f93'); [board_(m, s.X(t), Y0, .62 + .1 * (i % 2), h, c, c2, [8, -6, 10, -8][i], 7) for i, (t, h, c, c2) in enumerate(((.07, 2.15, 'e4643c', 'f3efe4'), (.21, 1.95, 'f0e6cf', '3f9aa8'), (.79, 2.2, '3f86ae', 'f0c14a'), (.93, 1.98, 'f0c14a', 'c9594a'))) if abs(s.X(t) - s.dx) > .85]
    s.back(['rail', 'rail', 'mirror_3', 'rail']); s.side(['rail', 'shoesh'], True, 1.6); s.side(['rail', 'rail'], False, 1.6); s.wall('bagsw', .5, .3); s.at('dummy', s.X(.36), 1.1, 10); s.q('shelf_t', .6, 2.5); s.lights('striplight', (.3, .7), (1.3, 3.0)); s.who(.68, 3.2, 20, 'idle', 'staff')
def tent_(m, x, y, z, ry, c, c2, s=1.): # a little ridge tent, door to the street
    m.push(x, y, z, ry, 0, 0, s); W_, L_, H_ = .62, .70, .92
    for q in (-1, 1):
        a, b, c0, d = (0, H_, -L_), (0, H_ * .95, L_), (q * W_, .01, L_), (q * W_, .01, -L_); m.quad(*((a, b, c0, d) if q > 0 else (b, a, d, c0)), rgb(c)); m.quad(*((b, a, d, c0) if q > 0 else (a, b, c0, d)), rgb(sh(c, .6)))
        e = (q * W_ * .50, .01, -L_ - .015); m.quad(*((a, d, e, a) if q > 0 else (a, e, d, a)), rgb(c2)); tb(m, [(q * W_ * .7, H_ * .34, -L_), (q * (W_ + .22), 0, -L_ - .10)], .004, 'ece6d4', 1., 4)
    m.quad((-W_, .01, L_), (0, H_ * .95, L_), (0, H_ * .95, L_), (W_, .01, L_), rgb(c2)); tb(m, [(0, 0, -L_), (0, H_ + .03, -L_)], .012, CH, 1., 6, 10); bx(m, (0, .05, -.05), (.42, .08, 1.1), '3f6d9a', 1., .02); bx(m, (0, .10, -.50), (.36, .06, .24), 'a9c4d6', 1., .02); m.pop()
def ruck_(m, x, y, z, c, c2, ry=0): m.push(x, y, z, ry); bx(m, (0, .27, 0), (.32, .52, .20), c, 1., .05); bx(m, (0, .55, -.01), (.33, .10, .23), c2, 1., .03); bx(m, (0, .20, -.12), (.24, .20, .07), c2, 1., .02); [bx(m, (t * .19, .20, 0), (.07, .24, .13), c2, 1., .02) for t in (-1, 1)]; [bx(m, (t * .08, .40, -.105), (.02, .30, .008), BK, 1., 0) for t in (-1, 1)]; la(m, [(0, -.17), (.06, -.17), (.065, 0), (.06, .17), (0, .17)], 'd9a441', (0, .66, 0), 12, 1., 0, 0); m.pop()
def lamp_(m, x, y, z): la(m, [(0, 0), (.06, 0), (.06, .05), (.045, .06)], 'c9423a', (x, y, z), 12); glow(m, (x, y + .11, z), (.07, .10, .07), 'ffe2a0', .8) if False else la(m, [(.045, .06), (.05, .11), (.045, .16)], 'ffe6b0', (x, y, z), 12, 1., 11); la(m, [(.055, .16), (.03, .21), (0, .215)], 'c9423a', (x, y, z), 12); tb(m, [(x - .05, y + .16, z), (x - .05, y + .27, z), (x + .05, y + .27, z), (x + .05, y + .16, z)], .004, CH, 1., 5, 10)
@theme('camping')
def _(s, id):
    m = s.m; s.shell('dfe3d2', 'b3976c', 4.4, lit=.72, tile=('a58a60', .14), dado='4d6240'); s.back(['rail', 'shelf_cu', 'hoodry', 'shelfr']); s.side(['rail', 'shoesh'], True, 1.6); s.side(['shelfr', 'rail'], False, 1.6); a, b = s.bays[0]; tent_(m, (a + b) / 2, .30, .88, 24, 'd9782f', '2f5d6e', min(1., (b - a) / 1.55)); bx(m, ((a + b) / 2, .20, .80), (b - a - .06, .20, 1.3), '6f8f56', 1., .01)
    a, b = s.bays[-1]; bx(m, ((a + b) / 2, .20, .55), (b - a - .06, .20, .80), '6f8f56', 1., .01); w = b - a; ruck_(m, a + w * .20, .30, .50, '3f7f8f', '26323c', 12); ruck_(m, a + w * .46, .30, .66, 'c9503c', '3a2a2a', -8); s.at('dummy', a + w * .80, .60, 10, .30 - Y0); lamp_(m, a + w * .33, .30, .30); lamp_(m, a + w * .62, .30, .30)
    s.q('shelf_t', .6, 2.6); s.lights('striplight', (.3, .7), (1.3, 3.0)); s.who(.68, 3.2, 20, 'idle', 'staff')
@theme('gallery')
def _(s, id):
    m = s.m; s.shell('eeeae2', 'b9a88e', 4.4, 'f6f4ee', .78, ('ad9c82', .14)); s.wall('pic_abs', .14); s.wall('pic_sea', .38, .05); s.wall('pic_3', .62); s.wall('pic_por', .86); s.at('easel', (s.bays[0][0] + s.bays[0][1]) / 2, .70, 10); a, b = s.bays[-1]; c = (a + b) / 2; block(m, c, Y0, .70, .42, .92, 'f3f1ea'); t = Y0 + .92; la(m, [(0, 0), (.10, 0), (.05, .10), (.13, .22), (.10, .36), (.03, .44), (.09, .52), (.06, .60), (0, .61)], '2f8fa3', (c, t, .70), 22); s.q('bench', .5, 2.3, 180); s.q('bust', .82, 2.9, 10); s.side(['pic_sea', 'pic_abs'], True, 1.4, .3); s.side(['pic_3', 'pic_por'], False, 1.4, .3); s.lights('lamp_c', (.25, .75), (1.0, 3.0)); s.who(.40, 3.3, 170, 'idle').who(.7, 2.3, 30, 'phone', 'staff')
@theme('optician')
def _(s, id):
    m = s.m; s.shell('e4ecee', 'aeb6b8', 4.2, 'f6f8f8', .80, ('a1aaad', .60)); s.back(['cabinet_g'] * 5); s.q('deskpc', .72, 2.5); s.side(['mirror', 'cabinet_g'], True, 1.6); s.side(['cabinet_g', 'cabinet_g'], False, 1.6); s.bed('ffffff')
    for i, y in enumerate((1.25, 1.55, 1.85)): [specs(m, s.X(.10 + k * .10), Y0 + y, s.dep - .32, SK[(i * 3 + k) % 8]) for k in range(0)]
    def f(x, y, z, i): h = [.12, .36, .24, .46][i % 4]; t = riser(m, x, y, z, h, .075, 'dfe8ea'); la(m, [(0, 0), (.028, 0), (.022, .05), (.012, .075), (0, .08)], 'f3f4f2', (x, t, z), 10); specs(m, x, t + .075, z - .012, ['2b2b30', '7a4a2f', 'c9594a', '3f6f8a', 'd9a441', '6a4a6f'][i % 6], [-12, 10, 0][i % 3])
    s.spread(f, 9, (.28, .50, .68), .10); s.lights('striplight', (.3, .7), (1.2, 2.9)); s.who(.72, 3.30, 0, 'type', 'staff').who(.30, 2.4, 200, 'idle')
@theme('vape')
def _(s, id):
    m = s.m; s.shell('6f6a84', '4a4a58', 4.2, 'b9b6cb', .62, dado='564a6e'); s.back(['vapecab'] * 4); s.q('counter', .5, 2.9); s.side(['drinkf', 'gumball'], True, 1.5); s.side(['vapecab'], False, 1.5); s.wall('w_m_vape', .5, .1, 4.12); s.bed('3b3450')
    def f(x, y, z, i): c = ['4ac0cf', 'e07ab0', '8f6be0', '5fd3a0', 'e0c24a'][i % 5]; t = block(m, x, y, z, .20, [.08, .26, .16][i % 3], '2b2733'); [(bx(m, (x + k * .055, t + .055, z), (.036, .11, .024), c if k else 'e4e6ea', 1., .008), bx(m, (x + k * .055, t + .125, z), (.018, .03, .014), BK, 1., .004)) for k in (-1, 0, 1)]; i % 2 and glow(m, (x, t + .004, z - .102), (.18, .008, .004), c, 1.)
    s.spread(f, 7, (.28, .50, .66), .12); s.lights('pendant', (.3, .7), (1.2,)); s.who(.5, 3.5, 0, 'phone', 'staff')
@theme('tattoo')
def _(s, id): m = s.m; s.shell('5a5560', '4a4246', 4.2, 'a9a4ae', .62, dado='2d2b2f'); s.back(['cabinet_g', 'desk', 'cabinet_g']); s.wall('gall', .3, .1); s.wall('neonfish', .75, .1); s.wall('poster_a', .52); s.q('barberc', .66, 2.6, 160); s.q('stool_b', .50, 2.7); s.q('lamp_a', .84, 3.1, 0); s.at('sofa_ch' if s.bays[0][1] - s.bays[0][0] > 2.3 else 'arm', (s.bays[0][0] + s.bays[0][1]) / 2, .95, 0); s.at('plant_l', (s.bays[-1][0] + s.bays[-1][1]) / 2, .75); s.side(['poster_a', 'poster_b', 'pic_por'], True, 1.4, .2); s.side(['poster_b', 'poster_a', 'pic_abs'], False, 1.4, .2); s.lights('pendant', (.3, .7), (2.3,)); s.who(.48, 3.2, 30, 'use', 'staff')
@theme('offie')
def _(s, id):
    m = s.m; s.shell('c9bda4', '8a7a68', 4.2, lit=.66, tile=('7d6e5d', .30)); s.back(['shelfr', 'winer', 'winer', 'shelfr', 'winer'], .04); s.side(['drinkf', 'drinkf', 'drinkf'], True, 1.3); s.side(['shelfr'], False, 1.3); s.q('counter', .5, 2.95); s.q('crates_b', .8, 1.6, 0); s.bed('8a5a3a')
    def f(x, y, z, i):
        c = [('2f4a34', 'c9a24a'), ('5a2030', 'c9ced2'), ('c98a2f', 'f3efe4'), ('3f6f8a', 'c9594a'), ('e4dcc0', '2f3a4a')][i % 5]; h = [0, .18, .10][i % 3]; h and block(m, x, y, z + .02, .22, h, 'a5794e'); [(bottle(m, x + k * .078, y + h, z + .03 * abs(k), .32, c[0], c[1], .036), bx(m, (x + k * .078, y + h + .09, z + .03 * abs(k) - .0365), (.045, .07, .003), 'f3efe4', 1., 0)) for k in (-1, 0, 1)]
    s.spread(f, 6); s.lights('striplight', (.3, .7), (1.3, 2.9)); s.who(.46, 3.5, 0, 'serve', 'staff').who(.80, 2.3, 200, 'browse')
@theme('news')
def _(s, id):
    m = s.m; s.shell('d9dccf', '9aa0a0', 4.2, lit=.72, tile=('8d9393', .30)); s.back(['drinkf', 'shelfr', 'drinkf', 'shelfr', 'drinkf'], .03); s.side(['magrack', 'shelfr'], True, 1.3); s.side(['shelfr', 'icebox'], False, 1.3); s.q('counter', .5, 2.95); s.q('dumpbin', .84, 1.5); s.bed('c4d4d8', .42)
    def f(x, y, z, i):
        if i % 3 == 0: [jar(m, x + k * .17, y, z + .04 * k, .26, ['e0607a', 'f0c14a', '6fb06a', '8f6bc0', 'e08a3a'][(i + k) % 5], .075, i + k) for k in (0, 1)]
        elif i % 3 == 1: [cover(m, x, y + k * .24, z + k * .06, .22, .28, BKS[(i + k * 3) % 8], BKS[(i * 2 + k + 1) % 8], 0, i + k) for k in (0, 1)]
        else: [bx(m, (x - .10 + (k % 3) * .10, y + .05 + (k // 3) * .10, z), (.095, .095, .20), ['c9594a', 'd9a441', '3f86ae', '6a4a8a'][(k + i) % 4], 1., .003) for k in range(9)]
    s.spread(f, 5); s.lights('striplight', (.3, .7), (1.3, 2.9)); s.who(.46, 3.5, 0, 'serve', 'staff').who(.70, 2.0, 170, 'idle')
@theme('sweets')
def _(s, id):
    m = s.m; s.shell('f0d8d4', 'd9c4b0', 4.0, 'fff6ee', .76, ('f3ece0', .30), 'b9cbd2'); r = s.r; C = ['e0607a', 'f0c14a', '6fb06a', '8f6bc0', 'e08a3a', '4fb0c0', 'f3a0b0', '7a3a2a']
    for j in range(4): y = .95 + j * .42; bx(m, (s.X(.5), y - .015, s.dep - .16), (s.w - .3, .03, .26), 'f6f0e4', 1., .003); n = int((s.w - .4) / .21); [jar(m, s.x0 + .28 + i * .21, y, s.dep - .16, .27, C[(i * 3 + j * 2) % 8], .082, i + j * 30) for i in range(n)]
    bx(m, (s.X(.5), Y0 + .40, s.dep - .20), (s.w - .3, .8, .36), 'b9cbd2', 1., .01); s.q('counter', .5, 2.55); s.side(['gumball', 'shelfr'], True, 1.4); s.side(['gumball', 'dumpbin'], False, 1.4); s.bed('f3c4c8')
    def f(x, y, z, i):
        if i % 3 == 0: jar(m, x, y, z, .32, C[(i * 2) % 8], .10, i)
        elif i % 3 == 1: la(m, [(0, 0), (.075, 0), (.085, .16), (.08, .16), (0, .13)], 'f6f0e4', (x, y, z), 14); [tb(m, [(x + np.cos(a) * .045, y + .10, z + np.sin(a) * .045), (x + np.cos(a) * .10, y + .44, z + np.sin(a) * .07)], .013, ['e0607a', 'f6e0e4', '4fb0c0'][k % 3], 1., 7) for k, a in enumerate(np.arange(9) * .7)]
        else: tb(m, [(x, y, z), (x, y + .40, z)], .010, 'f6f0e4', 1., 6); la(m, [(0, -.02), (.12, -.018), (.13, 0), (.12, .018), (0, .02)], 'e0607a', (x, y + .50, z), 22, 1., 0, 2); [tb(m, [(x + np.cos(t * 5.5 + q) * (.012 + .105 * t), y + .50 + np.sin(t * 5.5 + q) * (.012 + .105 * t), z - .021) for t in np.linspace(0, 1, 10)], .008, c, 1., 4) for q, c in ((0, 'f6f0e4'), (2.1, '4fb0c0'), (4.2, 'f0c14a'))]
    s.spread(f, 6); s.lights('pendant', (.22, .78), (.7, 2.4)); s.who(.46, 3.1, 0, 'serve', 'staff')
@theme('bakery')
def _(s, id):
    m = s.m; s.shell('e4d2b0', 'b98a5e', 4.2, 'fbf2e0', .72, ('ad7f54', .14)); s.back(['bakery', 'bakery', 'k_open']); s.q('counter', .60, 2.85) if s.w > 4.6 else None; s.q('cakecab', .16, 2.82); s.wall('w_w_bake', .5, .1, 4.12); s.side(['plant_m'], False, 2.6); s.bed('c99a62')
    def f(x, y, z, i):
        j = i % 5
        if j == 0: t = riser(m, x, y, z, .16, .17, 'f6f0e4'); cake(m, x, t, z, .115, ['6b4326', 'f0e2c0', 'e6b0b8'][i // 5 % 3], ['4a2c1c', 'fbf4ee', 'fbf4ee'][i // 5 % 3])
        elif j == 1: [soft(m, (x + k * .02, y + .05 + k * .085, z + (k % 2) * .03), (.36, .10, .17), ['c98a4a', 'b9783a', 'd9a45a'][k % 3], 1., .75, 16, 7, k * 14 - 8) for k in range(3)]
        elif j == 2: la(m, [(0, 0), (.15, 0), (.19, .05), (.18, .05), (.14, .012)], 'b98a5a', (x, y, z), 18); [soft(m, (x + np.cos(k * 1.9) * .08, y + .07 + .03 * (k % 2), z + np.sin(k * 1.9) * .08), (.12, .07, .08), 'd9a050', 1., .8, 10, 6, k * 40) for k in range(6)]
        elif j == 3: la(m, [(0, 0), (.09, 0), (.11, .24), (.105, .24), (0, .20)], 'b98a5a', (x, y, z), 14); [tb(m, [(x + np.cos(k * 1.3) * .04, y + .12, z + np.sin(k * 1.3) * .04), (x + np.cos(k * 1.3) * .10, y + .62, z + np.sin(k * 1.3) * .06)], [.022, .030], 'c98a4a', 1., 8) for k in range(5)]
        else: t = riser(m, x, y, z, .10, .17, 'f6f0e4'); [slice_(m, x - .08 + .15 * (k % 2), t, z - .06 + .12 * (k // 2), 'c98a4a' if k % 2 else '6b4326', 'f6efe0') for k in range(4)]
    s.spread(f, 5); s.lights('pendant', (.2, .5, .8), (.8, 2.7)); s.who(.55, 3.4, 0, 'serve', 'staff').who(.70, 1.9, 180, 'idle')
@theme('butcher')
def _(s, id):
    m = s.m; s.shell('e9ece8', 'b9bcb8', 4.2, 'f6f8f6', .78, ('8f4a48', .30), '7a3a3a'); s.back(['k_unit2', 'k_sink', 'fridge_o', 'k_unit2', 'k_unit2']); s.q('counter', .5, 2.85); tb(m, [(s.x0 + .1, 2.25, 1.9), (s.x1 - .1, 2.25, 1.9)], .015, CH, 1., 6, 10)
    for i in range(int(s.w / .55)): x = s.x0 + .4 + i * .55; tb(m, [(x, 2.26, 1.9), (x, 2.14, 1.9)], .006, CH, 1., 5, 10); (soft(m, (x, 1.84, 1.9), (.20, .56, .20), 'b8655a', 1., .8, 14, 9) if i % 2 else [soft(m, (x + k * .05, 1.90 - abs(k) * .02, 1.9), (.055, .44, .055), 'a85048', 1., .8, 8, 7, 0, 0, k * 5) for k in (-1, 0, 1)])
    s.bed('dfe6e8', .50)
    def f(x, y, z, i):
        tray(m, x, y, z, .42, .34)
        if i % 4 == 0: joint(m, 0, .02, 0, 1.15, i)
        elif i % 4 == 1: [tb(m, [(-.17 + k * .001, .04, -.12 + k * .055), (-.06, .055, -.125 + k * .055), (.06, .05, -.115 + k * .055), (.17, .04, -.12 + k * .055)], .024, 'b56a55', 1., 8) for k in range(5)]
        elif i % 4 == 2: [(soft(m, (-.10 + (k % 3) * .11, .035, -.07 + (k // 3) * .14), (.13, .035, .12), 'c0564e', 1., .7, 12, 5, 12), soft(m, (-.145 + (k % 3) * .11, .038, -.07 + (k // 3) * .14), (.03, .036, .11), 'f3dfd0', 1., .7, 8, 5, 12)) for k in range(6)]
        else: [la(m, [(0, .01), (.055, .01), (.058, .03), (0, .038)], 'a84a44', (-.12 + (k % 3) * .12, .01, -.07 + (k // 3) * .13), 14) for k in range(6)]
        [leaf_(m, t) for t in ()]; [soft(m, (-.20 + k * .10, .03, -.155), (.10, .03, .03), '4f8a4a', 1., .7, 8, 4) for k in range(5)]; m.pop()
    s.spread(f, 4, (.44,), .22); s.lights('striplight', (.3, .7), (1.2, 2.9)); s.who(.45, 3.4, 0, 'serve', 'staff').who(.70, 1.95, 180, 'idle')
@theme('grocer')
def _(s, id): s.shell('d6dcc6', 'a08c72', 4.2, lit=.72, tile=('94806a', .30), dado='4e7a4a'); VEG = [['8fae5a', '7d9f4c'], ['c9594a', 'b5403a'], ['d99a3e', 'e08a3a'], ['e0c24a', 'd9b03a'], ['5f7f3f', '7fae4a'], ['7a3a5a', '8a4a6a'], ['e9e0c8', 'd9c9a0'], ['c96a3a', 'd98a4a']]; s.bed('8f6f4a', .40, .9); [S.crate(s.m, b - .06 - (b - a - .12) * (i + .5) / 3, s.by + .02 + j * .16, .34 + j * .30, (b - a - .12) / 3 - .02, .30, VEG[(i + j * 3 + k * 4) % 8], i + j * 7 + k * 31, 0, 'a57f52') for k, (a, b) in enumerate(s.bays) for i in range(3) for j in range(3)]; s.back(['shelfr', 'stand', 'shelfr', 'stand', 'stand']); s.side(['stand', 'stand'], True, 1.6); s.side(['shelfr'], False, 1.6); s.q('counter', .55, 3.0); s.lights('striplight', (.3, .7), (1.3, 2.9)); s.who(.5, 3.5, 0, 'serve', 'staff').who(.72, 2.1, 160, 'browse')
@theme('icecream')
def _(s, id):
    m = s.m; s.shell('f3dfd8', 'd9d4c8', 4.0, 'fffaf4', .80, ('9fcdd2', .30), '86b3bd'); C = ['f6e2b0', 'e6a8b0', '7a4a34', 'b9d9b0', 'f3efe4', 'c98a5a', 'a9c4e0', 'e08a6a']; W_ = s.w * .74; c = s.X(.5); bx(m, (c, Y0 + .46, 1.55), (W_, .92, .70), 'fbf4ea', 1., .03); [bx(m, (c, Y0 + .30 + k * .22, 1.195), (W_ - .02, .05, .01), '86b3bd', 1., 0) for k in range(3)]; n = int(W_ / .285); [scoop(m, c - W_ / 2 + .17 + i * (W_ - .06) / n, Y0 + .86, 1.42, C[i % 8], i) for i in range(n)]; bx(m, (c, Y0 + 1.36, 1.50), (W_, .02, .5), CH, 1., .004, 10)
    [cone_(m, (a + b) / 2, .55, .50, 1.15, ['f6e2b0', 'e6a8b0'][i % 2]) for i, (a, b) in enumerate(s.bays)]; s.by = .55; [bx(m, ((a + b) / 2, .52, .46), (b - a, .05, .72), 'fbf4ea', 1., .004) for a, b in s.bays]; s.back(['drinkf', 'k_open', 'coffeem', 'k_open']); s.wall('w_x_food', .5, .1, 3.92); s.lights('pendant', (.2, .5, .8), (1.5,)); s.who(.46, 2.45, 0, 'serve', 'staff')
@theme('chemist')
def _(s, id):
    m = s.m; s.shell('e4eeea', 'b4bcb8', 4.2, 'f8faf8', .80, ('a7b0ac', .60)); s.back(['shelfr', 'cabinet_g', 'shelfr', 'cabinet_g'], .04); s.q('counter', .5, 2.95); s.side(['shelfr'], True, 1.4); s.side(['shelfr'], False, 1.4); bx(m, (s.X(.5), 2.32, s.dep - .06), (.50, .16, .05), '3f9a68', 1., .01); bx(m, (s.X(.5), 2.32, s.dep - .061), (.16, .50, .05), '3f9a68', 1., .01); s.bed('f3f6f4')
    def f(x, y, z, i):
        if i % 4 == 0: la(m, [(0, 0), (.09, 0), (.10, .02), (.03, .07), (.03, .10), (.10, .20), (.115, .34), (.05, .44), (.045, .50), (.06, .52)], ['3f9a68', 'c9594a', '3f86ae'][i // 4 % 3], (x, y, z), 18, 1.1, 10); ba(m, (x, y + .57, z), .05, 'cfe0e6', 1., 10, 7, 10)
        elif i % 4 == 1: [bx(m, (x - .10 + (k % 3) * .10, y + .06 + (k // 3) * .12, z), (.095, .115, .06), ['f3f6f4', '7fc0b0', 'f0d0a0'][(k + k // 3) % 3], 1., .003) for k in range(6)]; [bx(m, (x - .10 + (k % 3) * .10, y + .06 + (k // 3) * .12, z - .0305), (.07, .02, .001), '3f86ae', 1., 0) for k in range(6)]
        elif i % 4 == 2: [(la(m, [(0, 0), (.032, 0), (.032, .13), (.014, .15), (.014, .17), (0, .17)], ['e6a8b0', 'f3efe4', 'a9d3e2'][k + 1], (x + k * .085, y, z), 12), bx(m, (x + k * .085, y + .07, z - .0325), (.04, .05, .001), 'fbfaf4', 1., 0)) for k in (-1, 0, 1)]
        else: teddy(m, x, y, z, .7, 'e9e4d6', 8)
    s.spread(f, 6); s.lights('striplight', (.3, .7), (1.3, 2.9)); s.who(.44, 3.5, 0, 'serve', 'staff').who(.72, 2.0, 180, 'idle')
@theme('launderette')
def _(s, id): s.shell('cfe2e6', 'aab4b6', 4.2, 'f6faf8', .80, ('8fa6ac', .30)); n = int((s.w - .1) / .80); [s.at('washer', s.x1 - .45 - i * (s.w - .9) / max(1, n - 1), 3.80, 0) for i in range(n)]; s.side(['dryers'], True, 1.5); s.side(['washer'] * 3, False, 1.4, .02); [s.at('bench', (a + b) / 2, .85, 180) if b - a > 2 else s.at('lbasket', (a + b) / 2, .75) for a, b in s.bays]; s.q('laundry', .5, 2.3); s.q('lbasket', .30, 2.2); s.wall('w_m_wash', .5, .1, 4.12); s.lights('striplight', (.3, .7), (1.2, 2.9)); s.who(.62, 3.1, 180, 'use').who(.36, 2.5, 20, 'phone')
@theme('flowers')
def _(s, id):
    m = s.m; s.shell('dfe4d2', 'a89a80', 4.0, lit=.72, dado='55755a'); [s.q('flowers', t, z, 0, y, 1.) for t, z, y in ((.14, .52, .25), (.14, .95, .50), (.86, .52, .25), (.86, .95, .50), (.3, 2.2, 0), (.72, 2.3, 0)) if abs(s.X(t) - s.dx) > .9 or z > 1.5]
    for a, b in s.bays: c = (a + b) / 2; bx(m, (c, .22, .50), (b - a, .24, .42), 'a57f52', .95, .006, 8); bx(m, (c, .35, .94), (b - a, .50, .40), 'a57f52', .9, .006, 8)
    for a, b in s.bays: [plantlet(m, a + .2 + i * .34, .36, .36, 1.4, ['c98a5a', '7fa6b4', 'e4dccb'][i % 3]) for i in range(int((b - a - .2) / .34))]
    s.back(['shelfr', 'plant_l', 'plant_l', 'plant_m']); s.side(['plant_l', 'plant_m'], True, 1.6); s.side(['plant_l', 'plant_l'], False, 1.6); [s.q('hplant', t, 1.4, 0, .25) for t in (.1, .34, .66, .9)]; s.q('table_s', .5, 2.6); s.lights('pendant', (.3, .7), (2.0,)); s.who(.5, 3.2, 0, 'use', 'staff')
@theme('gym')
def _(s, id): s.shell('9a9ea4', '4a4d52', 5.0, 'cfd3d6', .70, ('43464b', .60)); n = int(s.w / 1.15); [s.q('tread', (i + .5) / n, 1.5, 180) for i in range(n) if abs(s.X((i + .5) / n) - s.dx) > .85]; s.back(['mirror_3', 'dumbr', 'mirror_3', 'dumbr', 'lockers'], .05); s.q('weights', .30, 3.4, 90); s.q('bagp', .82, 3.3, 0, 0, .82); s.q('bike_x', .60, 3.2, 30); s.wall('w_g_lift', .5, .2, 4.92); s.lights('striplight', (.25, .75), (1.4, 3.6)); s.who(.68, 3.9, 200, 'use', 'staff').who(.45, 3.9, 0, 'idle')
@theme('jobs')
def _(s, id): s.shell('dde2de', '8f989a', 4.4, lit=.76, tile=('838c8e', .60), dado='3a6f7d'); s.back(['filing', 'w_j_jobs', 'shelf_bk', 'filing']); s.q('deskpc', .22, 2.6); s.q('deskpc', .76, 2.6); [s.at('bench', (a + b) / 2, .85, 180) if b - a > 2 else s.at('plant_l', (a + b) / 2, .72) for a, b in s.bays]; s.side(['leaflets', 'noticeb'], True, 1.4); s.side(['cooler', 'leaflets'], False, 1.4); s.wall('clock', .5, .3); s.lights('striplight', (.3, .7), (1.3, 3.0)); s.m.sign('p_staff', s.X(.10), 1.62, .42, .16); s.who(.22, 3.4, 0, 'type', 'staff').who(.60, 1.9, 170, 'phone')
@theme('hair')
def _(s, id): T['barber'](s, 'hair')
@theme('nails')
def _(s, id):
    m = s.m; s.shell('ecd6d6', 'b9a49a', 4.2, 'f6ecea', .78, ('b39c92', .60), dado='c98f9c'); s.back(['polishwall', 'mirror', 'polishwall']); s.side(['pedichair', 'pedichair'], True, 1.5); s.side(['polishwall'], False, 1.6); s.q('nailtable', .36, 2.1, 20); s.q('counter', .68, 3.0); s.bed('f6ecea')
    CS = ['c4142b', 'eaa3ae', 'ee6b55', '7a1428', '2a9da3', '1f2c57', 'c79b45', 'f3ece4', '8f6bc0']
    def f(x, y, z, i): t = block(m, x, y, z, .24, [.08, .24, .15][i % 3], 'f3e6e2'); [(la(m, [(0, 0), (.020, 0), (.021, .035), (.008, .042)], CS[(i * 2 + k) % 9], (x - .06 + .06 * k, t, z), 10), la(m, [(.008, .040), (.009, .078), (0, .080)], '26242a', (x - .06 + .06 * k, t, z), 8)) for k in range(3)]
    s.spread(f, 8, (.28, .50, .66), .12); s.lights('pendant', (.3, .7), (1.2, 2.8)); s.who(.68, 3.6, 0, 'idle', 'staff').who(.22, 2.6, 160, 'browse')
@theme('club')
def _(s, id): s.shell('3a3450', '2a2633', 4.4, '2b2838', .50, dado='23202e'); s.back(['dj']); s.wall('neonfish', .14, .1); s.wall('poster_a', .86); s.q('dball', .5, 2.2, 0, -.1); s.q('dfloor', .5, 2.1); s.q('booth', .10, 2.6, 90); [s.q('ropes', .5, .7)]; s.lights('pendant', (.2, .8), (1.0,))
@theme('white')
def _(s, id):
    s.shell('dfe8ec', 'a9b4ba', 4.4, 'f4f8fa', .80, ('9aa6ad', .60), '3f7f9c'); s.back(['ff_new', 'ff_us', 'ff_new', 'ff_us', 'ff_new', 'ff_new']); s.side(['wm_new', 'dw_new', 'wm_new'], True, 1.6); s.side(['ck_new', 'ck_new', 'wm_new'], False, 1.6); s.q('counter', .30, 3.0) if s.dx < 0 else s.q('counter', .70, 3.0)
    for i, (a, b) in enumerate(s.bays):
        n = int((b - a) / .66); [s.at(['wm_new', 'ck_new', 'dw_new', 'ff_new', 'wm_new', 'ck_new'][(j + i * 2) % 6], a + (b - a) * (j + .5) / n, .62 + .04 * (j % 2)) for j in range(n)]
    s.lights('striplight', (.3, .7), (1.2, 2.9)); s.who(.34 if s.dx < 0 else .66, 3.6, 0, 'idle', 'staff').who(.55, 2.2, 160, 'browse')
@theme('brown')
def _(s, id):
    s.shell('4a566c', '3a4454', 4.4, 'c9d2de', .56, ('323b49', .60), '2f3f58'); s.back(['tvbank', 'hifi', 'hifi']); s.side(['hifi'], True, 1.7); s.side(['tvwall'], False, 1.7); s.q('counter', .5, 2.7); s.bed('26303f', .46)
    for i, (a, b) in enumerate(s.bays):
        c = (a + b) / 2; k = min(1., (b - a - .1) / 1.92); s.at('tvstage', c, .52, 0, s.by - Y0, k) if i == 0 else s.at('hifi', c, .52, 0, s.by - Y0, min(.9, (b - a - .1) / 1.96))
    s.lights('pendant', (.25, .75), (1.0, 2.6)); s.who(.46, 3.3, 0, 'idle', 'staff').who(.76, 1.9, 190, 'idle')
@theme('secondhand')
def _(s, id):
    m = s.m; s.shell('cdbb98', '8f7452', 4.6, 'e9ddc4', .62, ('83683f', .14)); s.back(['wardrobe', 'drawers_t', 'shelf_bk', 'dresser', 'gclock', 'wardrobe']); s.side(['drawers', 'bookw'], True, 1.7); s.side(['trunk', 'shelf_bk'], False, 1.7); s.wall('w_o_sale', .5, .05, 4.52); s.q('stack', .30, 3.3); s.q('rug_f', .5, 2.4)
    for i, (a, b) in enumerate(s.bays):
        c = (a + b) / 2
        if i == 0: s.at('sofa_tat' if b - a > 2. else 'arm', c, .95); s.at('lamp_f', b - .28, 1.55); s.at('sidet', a + .30, .60)
        else: s.at('curios', c, .85, 0, 0, min(1., (b - a - .1) / 1.72)); s.at('wm_new' if b - a > 2.6 else 'plant_m', a + .4, 1.7)
    s.lights('lamp_c', (.25, .75), (1.4, 3.0)); s.who(.55, 3.4, 20, 'idle', 'staff').who(.36, 2.2, 150, 'browse')
@theme('bookies')
def _(s, id):
    s.shell('cfd9d0', '7d8a80', 4.4, 'eef2ec', .70, ('6f7c72', .30), '2f6a4c'); s.back(['tvbank'], z=4.1); s.q('counter', .5, 3.0); s.side(['tvwall'], True, 1.8); s.side(['leaflets', 'noticeb'], False, 1.6); [s.at('stool_b', (a + b) / 2 + d, 1.3) for a, b in s.bays for d in (-.45, .45)]; cards(s, 'p_deals', 1, 1.35, .50, .42); s.bed('2f6a4c', .50, .46); s.lights('striplight', (.3, .7), (1.3, 3.0)); s.who(.5, 3.6, 0, 'idle', 'staff').who(.20, 2.2, 150, 'idle').who(.74, 2.4, 190, 'lean')
@theme('arcade')
def _(s, id):
    s.shell('3a3a6a', '2a2c4c', 4.8, '9a94c8', .62, ('24264a', .30), '7a2f6a'); s.back(['slotm', 'slotm', 'arcade', 'slotm', 'pinball', 'slotm', 'arcade', 'slotm'], .06, z=4.4); s.side(['slotm', 'claw'], True, 1.5); s.side(['arcade', 'slotm'], False, 1.5)
    for i, (a, b) in enumerate(s.bays): s.at(['claw', 'slotm', 'arcade'][i % 3], (a + b) / 2, 1.1)
    s.lights('striplight', (.25, .75), (1.4, 3.2)); s.who(.4, 2.6, 0, 'idle').who(.68, 2.9, 20, 'idle', 'staff')
@theme('pets')
def _(s, id):
    m = s.m; s.shell('dfe0c4', '9a8a68', 4.2, 'f6f4e4', .72, ('8d7d5c', .14), '6a7a4a'); s.back(['shelfr', 'tank', 'shelfr', 'tank', 'shelfr'], .05); s.side(['shelfr'], True, 1.4); s.side(['tank', 'shelfr'], False, 1.4); s.q('counter', .5, 2.9); s.bed('b98a5a', .42)
    def f(x, y, z, i):
        j = i % 5
        if j == 0: # a bed with the shop cat asleep in it
            la(m, [(0, .02), (.20, .02), (.25, .07), (.24, .13), (.20, .10), (0, .05)], '7a5a7a', (x, y, z), 20); soft(m, (x, y + .12, z + .01), (.30, .13, .22), 'd98a4a', 1., .9, 16, 8, 20); ba(m, (x - .13, y + .15, z - .06), (.066, .056, .058), 'd98a4a', 1.05, 12, 8); [la(m, [(.026, 0), (0, .055)], 'd98a4a', (x - .13 + k * .036, y + .188, z - .05), 6) for k in (-1, 1)]; tb(m, [(x + .13, y + .08, z), (x + .10, y + .08, z - .12), (x - .03, y + .09, z - .15)], [.024, .020, .012], 'c97a3a', 1., 7)
        elif j == 1: [(la(m, [(0, 0), (.09, 0), (.10, .03), (.085, .06), (.075, .035), (0, .03)], c, (x + k * .13, y, z - .06 * abs(k)), 16)) for k, c in ((-1, '3f86ae'), (1, 'c9594a'))]; tb(m, [(x - .08, y + .03, z + .10), (x + .08, y + .03, z + .10)], .016, 'f3efe4', 1., 7); [ba(m, (x + a, y + .03 + b, z + .10), .024, 'f3efe4', 1., 7, 5) for a in (-.09, .09) for b in (-.012, .012)]
        elif j == 2: soft(m, (x, y + .22, z), (.32, .44, .16), 'c9a04a', 1., .5, 14, 8); bx(m, (x, y + .24, z - .078), (.20, .18, .006), 'f6f0dc', 1., .003); [ba(m, (x + a, y + .24 + b, z - .084), q, '7a5a3a', 1., 8, 5) for a, b, q in ((0, -.02, .034), (-.04, .025, .016), (0, .038, .016), (.04, .025, .016))]
        elif j == 3: la(m, [(.13, 0), (.14, 0), (.14, .26), (.02, .40), (0, .41)], 'cfd6da', (x, y, z), 14, 1., 10) if False else [tb(m, [(x + np.cos(a) * .13, y + .02, z + np.sin(a) * .13), (x + np.cos(a) * .13, y + .28, z + np.sin(a) * .13), (x, y + .40, z)], .004, 'c9a24a', 1., 4, 10) for a in np.arange(12) * pi / 6]; la(m, [(0, 0), (.14, 0), (.14, .03), (0, .03)], 'c9a24a', (x, y, z), 16, 1., 10); ba(m, (x, y + .19, z), (.032, .044, .036), 'f0c84a', 1., 9, 6); ba(m, (x, y + .24, z - .015), .022, 'f0c84a', 1., 8, 5)
        else: [ba(m, (x + k * .11, y + .055, z), .055, c, 1., 12, 8) for k, c in ((-1, 'c9e05a'), (0, 'e4643c'), (1, '4ac0cf'))]
    s.spread(f, 5); s.lights('striplight', (.3, .7), (1.3, 2.9)); s.who(.46, 3.4, 0, 'idle', 'staff')
@theme('cards')
def _(s, id):
    m = s.m; s.shell('5a5478', '4a4658', 4.2, 'bdb8d0', .60, dado='4a4470'); s.back(['cabinet_g', 'shelf_cu', 'cabinet_g', 'shelf_cu'], .05); s.side(['cabinet_g'], True, 1.4); s.side(['shelf_cu', 'gumball'], False, 1.4); s.q('table_s', .5, 2.4); s.wall('poster_a', .25); s.wall('poster_b', .76); s.bed('2c2844'); FO = ['e0b04a', '4ac0cf', 'e07ab0', '8f6be0', '5fd3a0', 'e4643c']
    def f(x, y, z, i):
        j = i % 4
        if j < 2: # three foil cards on a stand
            for k in (-1, 0, 1): m.push(x + k * .115, y + .10 + (.05 if k == 0 else 0), z + .03 * abs(k), k * 14, 10); bx(m, (0, .02, 0), (.10, .15, .005), FO[(i + k) % 6], 1., .004, 10); bx(m, (0, .035, -.0035), (.080, .075, .002), ['26344a', 'f3efe4', '5a2f4a'][(i + k) % 3], 1., 0); ba(m, (0, .035, -.005), (.022, .026, .003), FO[(i + k + 2) % 6], 1., 8, 5); bx(m, (0, -.030, -.0035), (.080, .030, .002), 'f6f0e0', 1., 0); m.pop()
            bx(m, (x, y + .015, z + .02), (.36, .03, .12), '1d1b2a', 1., .006)
        elif j == 2: [(bx(m, (x - .09 + .09 * (k % 3), y + .065 + .13 * (k // 3), z), (.082, .125, .10), FO[(k + i) % 6], 1., .004), bx(m, (x - .09 + .09 * (k % 3), y + .08 + .13 * (k // 3), z - .0505), (.05, .05, .002), 'f6f0e0', 1., 0)) for k in range(6)]
        else: t = riser(m, x, y, z, .14, .12, '1d1b2a'); la(m, [(0, 0), (.05, 0), (.045, .06), (.07, .15), (.04, .22), (.03, .25)], '8f6be0', (x, t, z), 14); ba(m, (x, t + .29, z), .045, 'e0b890', 1., 10, 7); tb(m, [(x + .06, t + .17, z), (x + .13, t + .24, z - .03), (x + .13, t + .44, z - .03)], .010, 'cfd6da', 1., 6, 10)
    s.spread(f, 5); s.lights('pendant', (.25, .75), (1.1, 2.6)); s.who(.52, 3.3, 0, 'idle', 'staff').who(.62, 1.8, 180, 'idle')
@theme('empty')
def _(s, id): s.shell('b4afa2', '8a8378', 3.6, 'cfcbc0', .30); s.back(['boxes', 'stack', 'boxes']); s.q('ladder', .22, 2.0, 30); s.q('boxes', .62, 1.3, 15); s.q('stack', .84, 2.2); s.q('paintst', .5, 2.9); s.q('sweep', .36, 1.4, 60)
@theme('super')
def _(s, id):
    s.shell('e4e9e5', 'c4c6be', 7.6, 'f0f3f0', .86, ('b9bcb4', .60), None, 3.55); s.q('w_w_fresh', .36, 7.52, 0, .6); s.q('w_w_chill', .78, 7.52, 0, .6)
    [s.at('fridge', s.x1 - 1.5 - i * 2.75, 7.2) for i in range(4)]; [(s.at('gond', s.x1 - 2.2 - i * 2.75, z, 90), s.at('gond', s.x1 - 2.2 - i * 2.75, z + 2.3, 90)) for i in range(4) for z in (3.2,)]; s.side(['shelfr', 'shelfr'], False, 1.6); s.side(['drinkf'] * 5, True, 1.6)
    [s.at('stand', s.x1 - .7 - i * 1.22, 1.15, 0) for i in range(4)]; [s.at('till', x, 1.95, 90) for x in (s.x0 + 1.1, s.x0 + 2.9)]; s.at('dumpbin', s.x1 - 5.9, 1.1); s.at('flowers', s.x0 + 4.3, 1.0); s.at('crates_b', s.x1 - 6.8, 1.2)
    [s.q('hang_a%d' % (i + 1), .15 + i * .19, 3.3, 0, .35) for i in range(4)]; s.lights('striplight', (.12, .37, .62, .87), (1.6, 4.0, 6.2), .62)
    s.who(.905, 1.9, 90, 'scan', 'staff').who(.70, 2.6, 60, 'phone').who(.18, 2.2, 180, 'browse').who(.42, 2.9, 200, 'browse')
WHICH = dict(chippy='cool', arcade='dark', kebab='warm', cafe='warm', curry='rich', pizza='green', clothes='cool', shoes='warm', barber='navy', hair='rose', nails='rose', estate='green', travel='cool', bank='navy', law='rich', furniture='warm', tech='white', phones='white', hardware='green', chandler='navy', antiques='rich', pawn='green', toys='warm', music='dark', books='rich', library='navy', charity='rose', cycles='cool', surf='warm', camping='green', gallery='white', optician='white', vape='dark', tattoo='dark', offie='rich', news='cool', sweets='rose', bakery='warm', butcher='white', grocer='green', icecream='rose', chemist='white', launderette='cool', flowers='green', gym='dark', jobs='cool', club='dark', empty='cool', white='cool', brown='navy', secondhand='warm', bookies='green', pets='green', cards='dark', super='green', pub='pub', kipper='pub')
def seen(V, F, s, rays=56): # only what can be seen from outside, looking in through the glass, is kept
    import trimesh; from trimesh.ray.ray_pyembree import RayMeshIntersector
    P = V[F]; c = P.mean(1); n = np.cross(P[:, 2] - P[:, 0], P[:, 1] - P[:, 0]); ar = np.linalg.norm(n, axis=1) / 2; n /= np.maximum(ar[:, None] * 2, 1e-12); x0, x1, lo, hi = s.x0, s.x1, .30, s.high; q = np.array([(x, y, .05) for x in (x0, x1) for y in (lo, hi)])
    ok = np.max(np.einsum('ijk,ik->ij', q[None] - c[:, None], n), 1) > 1e-4; it = RayMeshIntersector(trimesh.Trimesh(V, F, process=False)); r = np.random.default_rng(3); I = np.where(ok & (ar < .02))[0]; big = ok & (ar >= .02); out = big.copy()
    for a in range(0, len(I), 12000):
        j = I[a:a + 12000]; b = r.dirichlet((1, 1, 1), (len(j), rays)); b[:, 0] = 1 / 3; O = np.einsum('ijk,ikl->ijl', b * .94 + .02, P[j]) + n[j][:, None] * .002; T_ = np.stack([r.uniform(x0, x1, (len(j), rays)), r.uniform(lo, hi, (len(j), rays)), np.full((len(j), rays), .05)], 2); D = T_ - O; L = np.linalg.norm(D, axis=2); f = np.einsum('ijk,ik->ij', D, n[j]) > 0; D /= np.maximum(L[..., None], 1e-9)
        loc, ri, _ = it.intersects_location(O.reshape(-1, 3), D.reshape(-1, 3), multiple_hits=False); d = np.full(len(j) * rays, 1e9); d[ri] = np.linalg.norm(loc - O.reshape(-1, 3)[ri], axis=1); free = (d.reshape(-1, rays) > L - .01) & f; out[j] = free.any(1)
    return F[out]
def make(k):
    if 'wm_new' not in R.K: import trade_kit; R.K.update(trade_kit.K); BB.update(json.load(open(H + '/../../../assets/street/rooms.box.json')))
    if k == 'super': fw = 14.4 - 1.28; s = Room({}, -fw / 2 + .06, fw / 2 - .06, -1.84, .06, .40, 77); th = 'super'; s.high = 3.12
    else:
        sp = dict(next(q for q in S.S_ if q['id'] == {'camping': 'surf', 'nails': 'hair'}.get(k, k))); hw = sp['w'] / 2; L, R_ = -hw + .36, hw - .36; d = sp.get('door', 'c'); dw = .98; dx = 0. if d == 'c' else (R_ - dw / 2 - .10 if d == 'l' else L + dw / 2 + .10); rec = .55 if d == 'c' and R_ - L > 3.6 and not sp.get('flush') else .06
        s = Room(sp, L + .02, R_ - .02, dx, rec, sp.get('riser', .55), sum(map(ord, k)) * 5 + 1); th = {'library': 'books', 'club': 'club', 'hair': 'hair', 'nails': 'nails', 'camping': 'camping'}.get(k, sp.get('theme', k))
    T[th](s, k); V, N, C, U, K, F = s.m.arrays(); pal = np.array([rgb(c) for c in PAL[WHICH[k]]]); i = K[:, 0] >= 40; q = (K[i, 0] - 40).astype(int); C = C.copy(); C[i] = np.clip(pal[q] * (C[i][:, :1] / .8), 0, 1); K = K.copy(); K[i, 0] = np.where((q == 2) | (q == 5), 8, 0); K[(K[:, 0] == 7), 0] = 0
    lit = (K[:, 1] < .01) & (K[:, 0] != 11); K[lit, 1] = s.lit; Ao = shade(V, N, F, None, 32, 1.1); Ao = np.where(K[:, 0] == 11, 1., .16 + .84 * Ao)
    # a doorway's worth of the shop is cut off by the lobby: nothing may stick out through the front
    c = V[F].mean(1); keep = (c[:, 2] > .09) & (c[:, 1] < (3.6 if k == 'super' else TOP + .01)) & ~((abs(c[:, 0] - s.dx) < .50) & (c[:, 2] < s.rec + .05)); F = seen(V, F[keep], s)
    o = {'a0': (V, N, C, Ao, U, K, F)}
    if getattr(s.m, 'p', None): V, N, C, U, K, F = s.m.p.arrays(); K = K.copy(); K[:, 1] = s.lit; o['p0'] = (V, N, C, np.ones(len(V)), U, K, F)
    return k, o, s.people, dict(x0=round(s.x0, 3), x1=round(s.x1, 3), dep=s.dep)
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    names = sys.argv[1:] or ['super'] + [q['id'] for q in S.S_] + ['camping', 'nails']
    with ProcessPoolExecutor(4) as ex: R_ = list(ex.map(make, names))
    out = H + '/../../../assets/street/inside.bin' if len(sys.argv) < 2 else '/home/user/art/out/inside_part.bin'
    pack({k: o for k, o, _, _ in R_}, out); json.dump({k: dict(p=p, **b) for k, _, p, b in R_}, open(out.replace('.bin', '.json'), 'w')); print({k: len(o['a0'][6]) for k, o, _, _ in R_})
    if sys.argv[1:] and 'merge' in __import__('os').environ: # put just these into the real file, thinned like the rest
        import struct; sys.path.insert(0, H + '/..'); import thinner; thinner.PIC[0] = .25; thinner.patch(out); real = H + '/../../../assets/street/inside'; rd = lambda p: (lambda f, n: (json.loads(f[4:4 + n]), f[4 + n:]))(open(p, 'rb').read(), struct.unpack('<I', open(p, 'rb').read(4))[0]); (J, B), (j, b) = rd(real + '.bin'), rd(out); L = [(k, e, B) for k, e in J.items() if k not in j] + [(k, e, b) for k, e in j.items()]; off = 0; N = {}; parts = []
        for k, e, src in L: z = src[e['o']:e['o'] + e['z']]; N[k] = dict(e, o=off); off += len(z); parts.append(z)
        t = json.dumps(N, separators=(',', ':')).encode(); open(real + '.bin', 'wb').write(struct.pack('<I', len(t)) + t + b''.join(parts)); q = json.load(open(real + '.json')); q.update(json.load(open(out.replace('.bin', '.json')))); json.dump(q, open(real + '.json', 'w')); print('merged', len(N))
