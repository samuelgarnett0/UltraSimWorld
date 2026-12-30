"""Everything behind the houses: fences, gates, sheds, washing, trampolines, bins, garages, allotments, playground, churchyard. python backs.py -> assets/street/backs.bin
Pieces stand on y=0 and face -Z. Fences and walls run along X, centred, 2.0 m a panel."""
import sys, numpy as np; from parts import *; import shops as S; from shops import finish, crate
K = {}; IR = '3a3f44'; GAL = 'a9b1b6'; W0 = 'b08a62'; W1 = '8f7558'; W2 = '7d7468'
def part(f): K[f.__name__] = f; return f
def post(m, x, h, z=0, t=.09, c='8a867e', kind=9): m.box((x, h / 2, z), (t, h, t), c, 0, '-y', kind)
def leafy(m, c, r, cols, n, seed, k=(1, 1, 1)): # clump of soft leaf balls
    R = r * 1.18; plant(m, c, R, cols, seed, max(14, min(110, int(n * 9))), (), 0, k, .44 if R < .3 else (.34 if R < .7 else .26), .05, .3)
def boards(m, x0, x1, y0, y1, n, c, z=0., t=.02, seed=1, miss=()):
    q = np.random.default_rng(seed); w = (x1 - x0) / n
    for i in range(n):
        if i in miss: continue
        k = q.uniform(.90, 1.07); m.box((x0 + (i + .5) * w, (y0 + y1) / 2 + (q.uniform(-.012, .012)), z + (.006 if i % 2 else 0)), (w * .985, y1 - y0, t), sh(c, k), 0, '-y', 8)
# ------------------------------------------------------------------ fences
@part
def fence(m): post(m, -1.0, 1.86); m.box((0, .11, 0), (1.92, .22, .04), 'a09b91', 0, '-y', 9); boards(m, -.95, .95, .22, 1.76, 9, W0); m.box((0, 1.79, 0), (1.92, .05, .07), sh(W0, .9), 0, '', 8); [m.box((0, y, .035), (1.9, .07, .04), sh(W0, .84), 0, '', 8) for y in (.55, 1.45)]
@part
def fence_b(m): # lapped, with trellis on top
    c = '9a6a48'; post(m, -1.0, 1.92, 0, .08, c, 8); [m.box((0, .16 + i * .165, .004 * (i % 2)), (1.92, .17, .022), sh(c, .92 + .05 * (i % 3)), 0, '', 8) for i in range(8)]; [m.box((x, .75, -.02), (.04, 1.40, .025), sh(c, .8), 0, '', 8) for x in (-.5, 0, .5)]
    m.box((0, 1.46, 0), (1.92, .05, .06), sh(c, .85), 0, '', 8); m.box((0, 1.84, 0), (1.92, .04, .05), sh(c, .85), 0, '', 8); [m.box((x, 1.65, 0), (.022, .36, .016), sh(c, 1.1), 0, '+y -y', 8) for x in np.linspace(-.85, .85, 9)]; m.box((0, 1.65, .01), (1.92, .022, .016), sh(c, 1.1), 0, '', 8)
@part
def fence_old(m): # tired, a board or two gone
    post(m, -1.0, 1.80); m.box((0, .10, 0), (1.92, .20, .04), '8f8b82', 0, '-y', 9); m.push(0, 0, 0, 0, 3, 1.2); boards(m, -.95, .95, .20, 1.70, 9, W2, seed=5, miss=(2, 7)); [m.box((0, y, .035), (1.9, .07, .04), sh(W2, .8), 0, '', 8) for y in (.5, 1.4)]; m.pop()
@part
def picket(m): [m.box((x, .44, 0), (.075, .80, .02), 'e7e6df', 0, '-y', 0) for x in np.linspace(-.93, .93, 13)]; [m.box((0, y, .02), (2.0, .06, .03), 'dcdbd3', 0) for y in (.25, .65)]; post(m, -1.0, .98, 0, .08, 'e7e6df', 0)
@part
def wall_b(m): # brick yard wall with a coping
    m.wall(-1, 1, 0, 1.72, [], 'a4644c', 1, 1.7, 3., -.11); m.push(0, 0, 0, 180); m.wall(-1, 1, 0, 1.72, [], '9d5f49', 1, 5.1, 3., -.11); m.pop(); m.kind = 1; [m.quad((x, 0, .11 * s), (x, 0, -.11 * s), (x, 1.72, -.11 * s), (x, 1.72, .11 * s), '9d5f49', [(0, 0), (.22, 0), (.22, 1.72), (0, 1.72)]) for x, s in ((-1, 1), (1, -1))]; m.kind = 9; m.box((0, 1.76, 0), (2.0, .09, .30), 'b9ad9c', .015)
@part
def wall_f(m): # flint and brick, older
    m.kind = 9; m.box((0, .85, 0), (2.0, 1.7, .30), '9c978c', 0, '-y'); q = np.random.default_rng(4); [m.ball((q.uniform(-.95, .95), q.uniform(.1, 1.55), s * .145), (.08, .06, .03), ['7f7b74', 'b2aca0', '6b6a68', 'a39a88'][i % 4], 5, 3) for i in range(16) for s in (-1, 1)]; m.box((0, 1.75, 0), (2.04, .12, .36), 'aca596', .03)
@part
def gate(m): # tongue and groove garden gate in posts, 1.1 m
    c = '4f6f7f'; [post(m, x, 1.92, 0, .10, sh(W1, .9), 8) for x in (-.55, .55)]; boards(m, -.48, .48, .08, 1.80, 7, c, seed=3); [m.box((0, y, .03), (.94, .09, .03), sh(c, .85), 0, '', 0) for y in (.40, 1.50)]; m.push(0, .95, .03, 0, 0, 48); m.box((0, 0, 0), (1.30, .08, .028), sh(c, .85), 0, '', 0); m.pop(); m.box((.40, 1.0, -.03), (.03, .16, .03), IR, 0, '', 10); m.ball((.40, 1.0, -.05), .025, IR, 6, 4)
@part
def rail5(m): # steel mesh panel for yards and the football cage, 3 m high, 2 m wide
    c = '3e5b52'; post(m, -1.0, 3.0, 0, .06, c, 0); [m.box((x, 1.5, 0), (.012, 2.96, .012), c, 0, '+y -y', 0) for x in np.linspace(-.9, .9, 14)]; [m.box((0, y, .008), (2.0, .016, .016), sh(c, 1.1), 0, '', 0) for y in (.06, .8, 1.55, 2.3, 2.96)]
@part
def chain(m): # low green rail round grass
    c = '34373b'; post(m, -1.0, .95, 0, .07, c, 0); m.tube([(-1, .88, 0), (1, .88, 0)], .022, c, 5); m.tube([(-1, .48, 0), (1, .48, 0)], .016, c, 4)
@part
def ironrail(m): [m.box((x, .62, 0), (.02, 1.16, .02), '2f3337', 0, '-y', 0) for x in np.linspace(-.94, .94, 12)]; [m.add([(x - .025, 1.20, -.012), (x + .025, 1.20, -.012), (x, 1.32, 0), (x + .025, 1.20, .012), (x - .025, 1.20, .012)], [(0, 1, 2), (1, 3, 2), (3, 4, 2), (4, 0, 2)], '2f3337') for x in np.linspace(-.94, .94, 12)]; [m.box((0, y, 0), (2.0, .04, .03), '2f3337', 0) for y in (.14, 1.08)]
# ------------------------------------------------------------------ sheds and buildings
def hut(m, w, d, h0, h1, c, roof='4c4f52', door='', win=1, seed=1): # planked shed, ridge along Z
    m.kind = 8; n = int(w / .16)
    for i in range(n): k = np.random.default_rng(seed + i).uniform(.92, 1.06); x0, x1 = -w / 2 + w * i / n, -w / 2 + w * (i + 1) / n; y = lambda x: h1 - (h1 - h0) * abs(x) / (w / 2); m.quad((x0, 0, -d / 2), (x1, 0, -d / 2), (x1, y(x1), -d / 2), (x0, y(x0), -d / 2), sh(c, k)); m.quad((x1, 0, d / 2), (x0, 0, d / 2), (x0, y(x0), d / 2), (x1, y(x1), d / 2), sh(c, k))
    nz = int(h0 / .16)
    for s in (-1, 1):
        for i in range(nz): y0, y1 = h0 * i / nz, h0 * (i + 1) / nz; m.quad((s * w / 2, y0, d / 2 * -s), (s * w / 2, y0, d / 2 * s), (s * w / 2, y1, d / 2 * s), (s * w / 2, y1, d / 2 * -s), sh(c, .93 + .06 * (i % 2)))
    m.kind = 13; e = .12
    for s in (-1, 1): a, b = (s * (w / 2 + e), h0 - e * (h1 - h0) / (w / 2)), (0, h1); m.push(0, 0, 0); L = np.hypot(a[0], a[1] - b[1]); m.push((a[0]) / 2, (a[1] + b[1]) / 2 + .03, 0, 0, 0, np.degrees(np.arctan2(b[1] - a[1], -a[0])) if s < 0 else -np.degrees(np.arctan2(b[1] - a[1], a[0]))); m.box((0, 0, 0), (L, .05, d + .24), roof, 0); m.pop(); m.pop()
    m.kind = 0; dc = door or sh(c, 1.08); m.box((-w * .18, .92, -d / 2 - .02), (.80, 1.76, .04), dc, 0, '', 8 if not door else 0); [m.box((-w * .18, y, -d / 2 - .05), (.76, .09, .02), sh(dc, .85), 0) for y in (.35, 1.45)]; m.box((-w * .18 + .30, .95, -d / 2 - .06), (.05, .10, .03), GAL, 0, '', 10)
    if win: x = w * .27; m.box((x, 1.25, -d / 2 - .02), (w * .30, .55, .05), 'e2dfd5', 0); m.box((x, 1.25, -d / 2 - .05), (w * .30 - .10, .44, .01), '4a5b68', 0); m.box((x, 1.25, -d / 2 - .06), (.03, .44, .01), 'e2dfd5', 0)
@part
def shed(m): hut(m, 2.2, 1.7, 1.75, 2.25, 'a27a54')
@part
def shed_b(m): hut(m, 1.9, 1.5, 1.70, 2.15, '6d8a92', '4c4f52', '557480', 1, 7)
@part
def shed_g(m): hut(m, 2.6, 2.0, 1.85, 2.45, '6f7f62', '55524c', 'e0ddd2', 1, 12); leafy(m, (1.35, .5, -.7), .35, ['4c7a42', '5f9150'], 5, 2)
@part
def playhouse(m): hut(m, 1.5, 1.3, 1.10, 1.65, '8fb7c4', '4f7f9a', 'e8e6de', 1, 3); m.box((0, .05, -1.0), (1.5, .1, .7), 'b08a62', 0, '', 8); [m.box((x, .35, -1.32), (.05, .5, .04), 'f0efe8', 0) for x in np.linspace(-.7, -.1, 5)]
@part
def greenhouse(m):
    w, d, h0, h1 = 1.9, 2.4, 1.25, 2.05; c = 'd6dad8'; m.box((0, .10, 0), (w, .20, d), '9d9a90', 0, '-y +y', 9); P = lambda x, y: [(x, y, -d / 2), (x, y, d / 2)]
    [m.box((x, h0, 0), (.04, .04, d), c, 0, '', 0) for x in (-w / 2, w / 2)]; m.box((0, h1, 0), (.05, .05, d), c, 0)
    for z in np.linspace(-d / 2, d / 2, 5): [m.tube([(s * w / 2, .2, z), (s * w / 2, h0, z), (0, h1, z)], .016, c, 4) for s in (-1, 1)]
    [m.tube([(x, .2, z), (x, h1 - (h1 - h0) * abs(x) / (w / 2), z)], .014, c, 4) for x in (-.38, .38) for z in (-d / 2, d / 2)]; [m.box((s * .62, .62, 0), (.5, .04, d - .2), W1, 0, '', 8) for s in (-1, 1)]
    q = np.random.default_rng(3); [(m.lathe([(.05, .64), (.07, .76)], 'b0603f', 6, (s * .62, 0, z)), leafy(m, (s * .62, .90, z), .10, ['5f9150', '6fa552'], 3, i), m.ball((s * .60, .92, z - .07), .035, ['c9453a', 'd98a3a'][i % 2], 5, 3)) for i, (s, z) in enumerate([(s, z) for s in (-1, 1) for z in np.linspace(-.95, .95, 5)])]
    m.kind = 4
    for s in (-1, 1): pass
    m.kind = 0
@part
def garage(m, dc='7f959f'): # one lock-up, 2.8 wide: rows of these side by side
    w, h, d = 2.8, 2.35, 5.2; m.wall(-w / 2, w / 2, 0, h, [(-1.18, 1.18, 0, 2.05)], 'a4644c', 1, 2.2, 3.); m.push(0, 0, d, 180); m.wall(-w / 2, w / 2, 0, h, [], '9d5f49', 1, 0, 9.); m.pop(); [(m.push(s * w / 2, 0, d / 2, -90 * s), m.wall(-d / 2, d / 2, 0, h, [], '9d5f49', 1, s, 9.), m.pop()) for s in (-1, 1)]
    m.box((0, h + .06, d / 2), (w + .02, .14, d + .30), '5c5f61', 0, '', 13); m.box((0, 2.13, -.03), (2.5, .18, .10), 'cfcabd', 0, '', 9)
    m.box((0, 1.02, .04), (2.36, 2.04, .05), dc, 0); [m.box((0, .10 + i * .20, .008), (2.30, .15, .03), sh(dc, 1.06 - .02 * (i % 2)), .01) for i in range(10)]; m.box((0, .90, -.02), (.16, .04, .03), GAL, 0, '', 10); [m.box((s * 1.20, 1.02, .01), (.05, 2.05, .07), 'e4e1d6', 0) for s in (-1, 1)]
@part
def garage_b(m): # with a green door left half open on the clutter inside
    w, h, d = 2.8, 2.35, 5.2; m.wall(-w / 2, w / 2, 0, h, [(-1.18, 1.18, 0, 2.05)], 'a4644c', 1, 4.2, 3.); m.push(0, 0, d, 180); m.wall(-w / 2, w / 2, 0, h, [], '9d5f49', 1, 0, 9.); m.pop(); [(m.push(s * w / 2, 0, d / 2, -90 * s), m.wall(-d / 2, d / 2, 0, h, [], '9d5f49', 1, s, 9.), m.pop()) for s in (-1, 1)]
    m.box((0, h + .06, d / 2), (w + .02, .14, d + .30), '5c5f61', 0, '', 13); m.box((0, 2.13, -.03), (2.5, .18, .10), 'cfcabd', 0, '', 9); [m.quad((s * 1.2, 0, 2.4 if s < 0 else 0), (s * 1.2, 0, 0 if s < 0 else 2.4), (s * 1.2, 2.1, 0 if s < 0 else 2.4), (s * 1.2, 2.1, 2.4 if s < 0 else 0), '5a5450') for s in (-1, 1)]; m.quad((-1.2, 0, 2.4), (1.2, 0, 2.4), (1.2, 2.1, 2.4), (-1.2, 2.1, 2.4), '4a4642'); m.quad((-1.2, .01, 0), (1.2, .01, 0), (1.2, .01, 2.4), (-1.2, .01, 2.4), '6f6a62')
    dc = '4d7a68'; m.push(0, 2.02, .2, 0, -72); m.box((0, -1.0, 0), (2.34, 2.0, .05), dc, 0); [m.box((0, -.10 - i * .20, -.03), (2.28, .15, .03), sh(dc, 1.06), 0) for i in range(10)]; m.pop(); [m.box((x, y, 1.6), (.55, .40, .5), c, .01) for x, y, c in ((-.7, .2, 'b98a4f'), (-.7, .6, 'c79a55'), (.6, .2, '6f8fa0'), (.1, .2, 'b98a4f'))]; m.box((.75, .75, 1.9), (.7, .6, .6), 'd9dcda', .02); m.lathe([(.30, -.09), (.30, .09), (.16, .09), (.16, -.09)], '2b2d30', 12, (-.1, .30, .7), True, 0)
@part
def substation(m): c = '6b8073'; m.box((0, .08, 0), (3.2, .16, 2.2), 'a5a196', 0, '-y', 9); m.box((0, 1.05, 0), (2.6, 1.8, 1.5), c, .03); m.box((0, 1.99, 0), (2.75, .08, 1.65), sh(c, .85), .02); [m.box((x, 1.0, -.76), (.58, 1.5, .02), sh(c, 1.08), .01) for x in (-.95, -.32, .32, .95)]; [m.box((x, .55 + i * .05, -.775), (.36, .02, .01), sh(c, .7), 0) for x in (-.95, .95) for i in range(5)]; m.box((-.32, 1.30, -.78), (.24, .26, .01), 'e2b93a', 0); m.add([(-.40, 1.21, -.79), (-.24, 1.21, -.79), (-.32, 1.38, -.79)], [(0, 1, 2)], '26282a')
@part
def scouthut(m): hut(m, 7.0, 11.0, 2.6, 3.9, '5f7d6a', '5b6166', '3d5a6d', 0, 21); [m.box((x, 1.6, -5.53), (1.1, .9, .06), 'e2dfd5', 0) for x in (-2.6, 1.5, 2.7)]; [m.box((x, 1.6, -5.57), (.95, .75, .02), '4a5b68', 0) for x in (-2.6, 1.5, 2.7)]; [m.box((s * 3.53, 1.6, z), (.06, .9, 1.2), 'e2dfd5', 0) for s in (-1, 1) for z in (-3, 0, 3)]; [m.box((s * 3.57, 1.6, z), (.02, .75, 1.05), '4a5b68', 0) for s in (-1, 1) for z in (-3, 0, 3)]; m.box((0, 3.1, -5.56), (2.2, .5, .05), 'e8e4d6', 0)
# ------------------------------------------------------------------ petrol station
@part
def fuelroof(m): # 13 x 8 m canopy on four posts, lights underneath
    [m.box((x, 2.3, z), (.30, 4.6, .30), 'e6eaec', .02) for x in (-3.4, 3.4) for z in (-1.5, 1.5)]; [m.box((x, .35, z), (.40, .70, .40), 'e8b43a', .02) for x in (-3.4, 3.4) for z in (-1.5, 1.5)]
    m.box((0, 5.0, 0), (13, .80, 8), 'eef1f2', .03); m.box((0, 4.585, 0), (12.6, .03, 7.6), 'dfe5e8', 0)
    [m.sign('p_fuel', x, 5.0, 6.0, -4.02) for x in (-3.1, 3.1)]; m.sign('p_fuel', 0, 5.0, 6.0, 4.02, None, None, 180); [m.box((s * 6.515, 5.0, 0), (.03, .80, 8), '1f4f78', 0) for s in (-1, 1)]
    m.kind = 11; m.aux = .8; [m.box((x, 4.56, z), (1.3, .03, .40), 'fff6e0', 0) for x in (-4.6, 0, 4.6) for z in (-2.2, 2.2)]; m.kind = 0; m.aux = 0
@part
def fuelpump(m): # an island with one double-sided pump, a bin, a bucket and somewhere to keep the squeegee
    m.box((0, .08, 0), (3.2, .16, 1.1), 'b9b4a8', .03, '-y', 9); m.box((0, .08, 0), (3.22, .07, 1.12), 'e8b43a', 0); m.box((0, .92, 0), (.92, 1.52, .52), 'eef1f2', .03); m.box((0, 1.76, 0), (1.0, .22, .58), '1f4f78', .02); m.box((0, .34, 0), (.94, .30, .54), '4ac0cf', .01)
    for s in (-1, 1):
        m.push(0, 0, 0, 0 if s < 0 else 180); m.box((0, 1.38, -.265), (.62, .34, .02), '14181d', 0); m.kind = 11; m.aux = .5; [m.box((0, 1.45 - i * .13, -.278), (.44, .07, .004), '9fe6c0', 0) for i in range(2)]; m.kind = 0; m.aux = 0
        for i, c in enumerate(('3f8a5a', '23252b', 'c9a227')): x = -.26 + i * .26; m.box((x, .98, -.275), (.17, .34, .04), '2b2f35', .01); m.box((x, 1.02, -.33), (.055, .20, .09), c, .012); m.tube([(x, .94, -.35), (x + .03, .60, -.42), (x + .02, .48, -.36), (x, .62, -.28)], .016, '1b1d21', 6)
        m.pop()
    m.lathe([(0, .16), (.16, .16), (.19, .74), (0, .74)], '3f5f58', 12, (1.15, 0, 0)); m.lathe([(0, .16), (.11, .16), (.14, .44), (.125, .44), (.11, .20)], '4a7fb0', 12, (-1.1, 0, .2)); m.tube([(-1.1, .3, .2), (-1.02, .86, .1)], .012, '23252b', 5); [m.lathe([(.055, .16), (.055, .98), (0, 1.0)], 'e8b43a', 9, (s * 1.48, 0, z)) for s in (-1, 1) for z in (-.38, .38)]
@part
def fuelshop(m): # the kiosk: glass front, a flat roof, ice and logs outside
    m.box((0, 1.6, 2.4), (9, 3.2, 4.8), 'e9edee', .02, '-z'); m.box((0, 3.32, 2.3), (9.3, .24, 5.3), '1f4f78', .02); m.box((0, .25, .02), (9, .50, .10), '8d9296', 0); m.box((0, 2.95, .0), (9, .5, .12), '1f4f78', 0); m.sign('p_fuel', 0, 2.95, 3.6, -.07)
    m.kind = 5; m.quad((-4.4, .5, 0), (4.4, .5, 0), (4.4, 2.7, 0), (-4.4, 2.7, 0), 'c9dde4', [(0, 0), (3, 0), (3, 1), (0, 1)]); m.kind = 0; [m.box((x, 1.6, -.01), (.08, 2.2, .08), 'f4f6f7', 0) for x in (-4.45, -2.9, -1.4, 0, 1.4, 2.9, 4.45)]; m.box((.7, 1.32, -.03), (1.3, 2.6, .05), '9fb4bd', .01); m.box((.7, 1.4, -.06), (.05, .5, .04), 'c9ced2', 0)
    m.box((-3.4, .65, -.5), (1.4, 1.3, .7), 'dfe9ee', .03); m.box((-3.4, .95, -.86), (1.2, .5, .02), '4a90c0', 0); [m.box((2.6 + (i % 3) * .42, .16 + (i // 3) * .28, -.45), (.40, .26, .5), sh('b08a62', .92 + .05 * (i % 3)), .03) for i in range(8)]; [m.lathe([(0, 0), (.15, 0), (.15, .52), (.07, .60), (.07, .68), (0, .68)], c, 12, (3.95, .0 + j * .72, -.42 + .0 * j)) for j, c in enumerate(('c04a3a', '3f6fa8'))]
@part
def fuelpole(m): m.box((0, .15, 0), (1.9, .30, .7), 'b9b4a8', .03, '-y', 9); [m.box((s * .70, 1.5, 0), (.12, 3.0, .16), 'e6eaec', .01) for s in (-1, 1)]; m.box((0, 3.6, 0), (1.62, 2.34, .20), 'eef1f2', .02); m.sign('p_price', 0, 3.6, 1.5, -.115); m.sign('p_price', 0, 3.6, 1.5, .115, None, None, 180)
# ------------------------------------------------------------------ back of the house
@part
def backdoor(m): # half-glazed kitchen door, step, lamp
    m.box((0, 1.05, -.02), (.98, 2.12, .08), 'e8e6de', 0); m.box((0, 1.02, -.06), (.82, 1.98, .04), '7f9aa5', .01); m.box((0, 1.45, -.085), (.60, .85, .01), '3f4d58', 0); [m.box((x, 1.45, -.092), (.02, .85, .01), 'e8e6de', 0) for x in (0,)]; m.box((0, 1.45, -.092), (.60, .02, .01), 'e8e6de', 0); m.box((.33, .98, -.10), (.04, .14, .04), GAL, 0, '', 10); m.box((0, .06, -.32), (1.2, .13, .60), 'aaa398', .01, '-y', 9); m.box((0, .30, -.085), (.60, .40, .01), sh('7f9aa5', .88), 0)
    m.box((-.72, 2.0, -.08), (.10, .16, .12), IR, 0); m.kind = 11; m.aux = .4; m.box((-.72, 1.96, -.10), (.08, .10, .09), 'f3e2b8', 0); m.kind = 0; m.aux = 0; m.tube([(.75, 0, -.05), (.75, .55, -.05)], .03, 'e4e2da', 5); m.box((.75, .02, -.12), (.26, .04, .26), '6a6c6d', 0)
def bwin(m, w, h, up=0.): # white casement with one opener; up lifts it open
    m.box((0, 0, -.02), (w, h, .08), 'e8e6de', 0); m.box((-w * .22, 0, -.065), (w * .42, h - .14, .01), '43525e', 0); m.box((0, -h / 2 - .03, -.08), (w + .16, .07, .18), 'c9c2b3', 0, '', 9)
    if up: m.box((w * .24, 0, -.062), (w * .40, h - .14, .012), '15181c', 0); m.push(w * .03, 0, -.07, up); m.box((w * .21, 0, 0), (w * .42, h - .10, .035), 'efede5', 0); m.box((w * .21, 0, -.02), (w * .33, h - .22, .01), '5a6d7a', 0); m.box((w * .21, 0, .02), (w * .33, h - .22, .01), '5a6d7a', 0); m.pop()
    else: m.box((w * .24, 0, -.065), (w * .40, h - .14, .012), 'efede5', 0); m.box((w * .24, 0, -.075), (w * .31, h - .24, .01), '4a5a67', 0)
@part
def backwin(m): bwin(m, 1.5, 1.15)
@part
def backwin_o(m): bwin(m, 1.5, 1.15, 34)
def _frame(m, s): # the window you can climb through: one fixed pane, one dark gap where the opener (backleaf) hangs. s 1: opener towards +x
    [m.box((0, y, 0), (1.5, .06, .12), 'e8e6de', 0) for y in (-.545, .545)]; m.box((-.485 * s, 0, 0), (.53, 1.03, .12), 'e8e6de', 0); m.box((.725 * s, 0, 0), (.05, 1.03, .12), 'e8e6de', 0); m.box((-.49 * s, 0, -.065), (.40, 1.01, .01), '43525e', 0); m.box((0, -.605, -.08), (1.66, .07, .18), 'c9c2b3', 0, '', 9) # a real hole: backdark fills it until somebody climbs in
def _leaf(m, s): # hinge at x 0, .96 wide, handle on the far side
    m.box((.48 * s, .47, 0), (.96, .09, .04), 'efede5', .006); m.box((.48 * s, -.47, 0), (.96, .09, .04), 'efede5', .006); m.box((.045 * s, 0, 0), (.09, .86, .04), 'efede5', .006); m.box((.915 * s, 0, 0), (.09, .86, .04), 'efede5', .006)
    m.box((.48 * s, 0, 0), (.80, .86, .012), '5a6d7a', 0); m.box((.90 * s, -.10, .035), (.03, .13, .03), GAL, 0, '', 10); m.box((.90 * s, -.06, .055), (.10, .025, .02), GAL, 0, '', 10)
@part
def backdark(m): m.box((0, 0, 0), (.94, 1.05, .012), '15181c', 0)
@part
def backframe(m): _frame(m, 1)
@part
def backframe_m(m): _frame(m, -1)
@part
def backleaf(m): _leaf(m, 1)
@part
def backleaf_m(m): _leaf(m, -1)
@part
def patiodoor(m): m.box((0, 1.06, -.02), (2.3, 2.14, .08), 'e8e6de', 0); [m.box((x, 1.06, -.065), (1.02, 1.94, .01), '46545f', 0) for x in (-.55, .55)]; [m.box((x, 1.06, -.075), (.10, 1.94, .01), '6d7d86', 0) for x in (-.80, .30)]; m.box((-.06, 1.0, -.085), (.03, .30, .03), GAL, 0, '', 10); m.box((0, .05, -.25), (2.6, .10, .5), 'b5ad9f', 0, '-y', 9)
@part
def ext(m): # small brick kitchen extension, open towards the house at z=0
    w, h, d = 2.9, 2.5, 2.6; m.push(0, 0, -d); m.wall(-w / 2, w / 2, 0, h, [], 'a4644c', 1, 3.1, 3.); bw = m.push(-.55, 1.55, 0); bwin(m, 1.3, 1.0); m.pop(); m.push(.95, 0, 0); m.box((0, 1.02, -.02), (.90, 2.04, .06), 'e8e6de', 0); m.box((0, 1.0, -.05), (.76, 1.92, .03), '5b7f8c', 0); m.box((0, 1.45, -.07), (.5, .75, .01), '3f4d58', 0); m.box((.28, .96, -.09), (.04, .12, .04), GAL, 0, '', 10); m.pop(); m.pop()
    [(m.push(s * w / 2, 0, -d / 2, -90 * s), m.wall(-d / 2, d / 2, 0, h, [], '9d5f49', 1, s, 9.), m.pop()) for s in (-1, 1)]; m.box((0, h + .07, -d / 2), (w + .14, .16, d + .10), '6a6d6f', 0, '', 13); m.box((0, h + .02, -d - .06), (w + .16, .13, .06), 'e4e2da', 0); m.lathe([(.06, h + .1), (.06, h + .5), (.09, h + .5)], GAL, 7, (1.0, 0, -.7)); m.tube([(-w / 2 - .06, 0, -d + .1), (-w / 2 - .06, h, -d + .1)], .035, 'e4e2da', 5)
@part
def conserv(m): # white conservatory against the back wall
    w, d, h0, h1 = 3.2, 2.5, 2.05, 2.75; c = 'eceae3'; m.push(0, 0, -d / 2)
    m.box((0, .30, 0), (w, .60, d), 'a4644c', 0, '-y +y +z', 1); m.box((0, .62, 0), (w + .06, .06, d + .06), c, 0)
    for x in np.linspace(-w / 2, w / 2, 6): m.box((x, (h0 + .6) / 2, -d / 2), (.07, h0 - .6, .07), c, 0, '+y -y')
    for z in np.linspace(-d / 2, d / 2, 4)[1:]: [m.box((s * w / 2, (h0 + .6) / 2, z), (.07, h0 - .6, .07), c, 0, '+y -y') for s in (-1, 1)]
    m.quad((-w / 2 + .02, .64, -d / 2 + .02), (w / 2 - .02, .64, -d / 2 + .02), (w / 2 - .02, h0, -d / 2 + .02), (-w / 2 + .02, h0, -d / 2 + .02), '5e7480'); [m.quad((s * (w / 2 - .02), .64, -d / 2 * s * -1), (s * (w / 2 - .02), .64, d / 2 * s * -1), (s * (w / 2 - .02), h0, d / 2 * s * -1), (s * (w / 2 - .02), h0, -d / 2 * s * -1), '566b77') for s in (-1, 1)]
    m.box((0, h0 + .04, -d / 2), (w + .10, .09, .10), c, 0); m.quad((-w / 2 - .05, h0 + .08, -d / 2 - .05), (w / 2 + .05, h0 + .08, -d / 2 - .05), (w / 2 + .05, h1, d / 2), (-w / 2 - .05, h1, d / 2), 'a9bcc4'); [m.push(x, (h0 + h1) / 2 + .08, 0, 0, -np.degrees(np.arctan2(h1 - h0, d))).box((0, 0, 0), (.05, .05, d + .05), c, 0) or m.pop() for x in np.linspace(-w / 2, w / 2, 6)]
    [m.add([(s * w / 2, h0 + .05, -d / 2), (s * w / 2, h0 + .05, d / 2), (s * w / 2, h1, d / 2)], [(0, 1, 2), (0, 2, 1)], c) for s in (-1, 1)]; m.pop()
@part
def bell(m): # burglar alarm box, real
    m.box((0, 0, -.05), (.30, .36, .10), 'e9e7df', .03); m.box((0, -.02, -.105), (.24, .16, .01), '3f78a8', 0); m.kind = 11; m.aux = .5; m.box((0, -.15, -.10), (.08, .03, .02), '6fc4e0', 0); m.kind = 0; m.aux = 0
@part
def bell_old(m): m.box((0, 0, -.05), (.30, .36, .10), 'cfc6ae', .03); m.box((0, -.02, -.105), (.24, .16, .01), 'a8705a', 0); m.tube([(.10, -.18, -.03), (.12, -.30, -.04), (.08, -.40, -.05)], .008, '2b2d30', 3)
# ------------------------------------------------------------------ garden things
@part
def patio(m): # table, four chairs, folded parasol
    m.lathe([(0, .72), (.52, .72), (.52, .75), (0, .75)], '7f8d93', 14); m.lathe([(.04, 0), (.04, .72)], GAL, 6); m.lathe([(.26, 0), (.24, .05), (0, .06)], '6b7479', 10)
    for a in (35, 125, 215, 305): m.push(0, 0, 0, a); m.push(0, 0, -.86, 180); c = '5a666c'; m.box((0, .43, 0), (.44, .04, .42), sh(c, 1.1), 0); m.box((0, .72, .20), (.42, .46, .03), sh(c, 1.1), 0); [m.tube([(x, 0, z), (x, .92 if z > 0 else .44, z + (.04 if z > 0 else 0))], .014, c, 4) for x in (-.20, .20) for z in (-.18, .18)]; m.pop(); m.pop()
    m.tube([(0, .7, 0), (0, 2.3, 0)], .022, 'd6d3c8', 5); m.lathe([(.03, 1.15), (.09, 1.3), (.07, 1.9), (.02, 2.28)], '4f7f9a', 8)
@part
def trampoline(m):
    n = 20; r = 1.5; A = np.arange(n) * 2 * np.pi / n; m.lathe([(r - .22, .72), (0, .72)], '26282b', n); m.lathe([(r - .22, .74), (r - .20, .77), (r + .02, .77), (r + .04, .72)], '3f78a8', n); m.lathe([(r + .02, .70), (r + .02, .66)], GAL, n)
    for a in A[::5]: x, z = np.cos(a), np.sin(a); m.tube([(x * r, .7, z * r), (x * r, .03, z * r), (np.cos(a + .5) * r, .03, np.sin(a + .5) * r), (np.cos(a + .5) * r, .7, np.sin(a + .5) * r)], .022, GAL, 4)
    for a in A[::3]: x, z = np.cos(a) * r, np.sin(a) * r; m.tube([(x, .7, z), (x, 2.35, z)], .020, '3a3f44', 4)
    [m.tube([(np.cos(a) * r, y, np.sin(a) * r) for a in A], .010, '3a3f44', 3, True) for y in (1.25, 1.8, 2.34)]; [m.tube([(np.cos(a) * r, .75, np.sin(a) * r), (np.cos(a) * r, 2.34, np.sin(a) * r)], .004, '4d5358', 3) for a in A]
def garment(m, kind, c, x):
    y = 1.86
    if kind == 'tee': m.poly([(x - .22, y - .62), (x + .22, y - .62), (x + .22, y - .22), (x + .36, y - .30), (x + .40, y - .16), (x + .20, y), (x - .20, y), (x - .40, y - .16), (x - .36, y - .30), (x - .22, y - .22)], -.012, .012, c, True, True)
    if kind == 'jeans': m.poly([(x - .19, y - .95), (x - .04, y - .95), (x, y - .38), (x + .04, y - .95), (x + .19, y - .95), (x + .18, y), (x - .18, y)], -.014, .014, c, True, True)
    if kind == 'towel': m.box((x, y - .40, 0), (.62, .80, .02), c, 0); m.box((x, y - .70, -.012), (.62, .05, .01), 'efece2', 0)
    if kind == 'sheet': X = np.linspace(x - .85, x + .85, 9); [m.quad((X[i + 1], y - 1.15, .05 * np.sin(i + 1)), (X[i], y - 1.15, .05 * np.sin(i)), (X[i], y, 0), (X[i + 1], y, 0), c) for i in range(8)]; [m.quad((X[i], y - 1.15, .05 * np.sin(i)), (X[i + 1], y - 1.15, .05 * np.sin(i + 1)), (X[i + 1], y, 0), (X[i], y, 0), sh(c, .94)) for i in range(8)]
    if kind == 'sock': m.poly([(x - .05, y - .30), (x + .13, y - .30), (x + .13, y - .22), (x + .05, y - .20), (x + .05, y), (x - .05, y)], -.01, .01, c, True, True)
def line(m, items):
    [(m.tube([(s * 2.4, 0, 0), (s * 2.4, 2.0, 0)], .035, 'd9d8d0', 6), m.tube([(s * 2.4, 1.95, -.3), (s * 2.4, 1.95, .3)], .02, 'd9d8d0', 5)) for s in (-1, 1)]; m.tube([(-2.4, 1.95, 0), (-1.2, 1.89, 0), (0, 1.86, 0), (1.2, 1.89, 0), (2.4, 1.95, 0)], .006, 'e9e7df', 3); [garment(m, k, c, x) for k, c, x in items]
@part
def washing(m): line(m, [('tee', 'e8e5da', -1.8), ('tee', '4f7f9a', -.95), ('jeans', '3f5876', -.25), ('towel', 'c98a86', .55), ('sock', 'e3dfd2', 1.10), ('sock', 'e3dfd2', 1.32), ('tee', '6f8f5f', 1.85)])
@part
def washing_b(m): line(m, [('sheet', 'dfe6e8', -1.2), ('sheet', 'e9dfcf', .75), ('jeans', '2f3b4b', 1.95)])
@part
def airer(m):
    m.tube([(0, 0, 0), (0, 2.1, 0)], .028, GAL, 6); [m.tube([(0, 1.35, 0), (np.cos(a) * 1.25, 2.05, np.sin(a) * 1.25)], .016, GAL, 4) for a in np.arange(4) * np.pi / 2]; [m.tube([(np.cos(a) * r, 1.35 + .56 * r, np.sin(a) * r) for a in np.arange(4) * np.pi / 2], .005, '7f9a5f', 3, True) for r in (.5, .8, 1.1)]
    m.push(.48, .02, .48, 45); garment(m, 'towel', '8fb0b8', 0); m.pop(); m.push(-.5, .0, -.5, 45); garment(m, 'tee', 'c9604a', -.1); garment(m, 'jeans', '3f5876', .55); m.pop()
@part
def pool(m): [m.tube([(np.cos(a) * 1.0, y, np.sin(a) * 1.0) for a in np.arange(16) * np.pi / 8], .11, c, 6, True) for y, c in ((.10, '4f9ab8'), (.28, 'e6e3d8'), (.46, '4f9ab8'))]; m.lathe([(.95, .30), (0, .30)], '7fc0d0', 16); m.lathe([(0, .02), (.13, .02), (.13, .06)], 'e0a63a', 8, (.4, .32, .2)); m.ball((.4, .40, .2), .06, 'e0b63a', 6, 4)
@part
def bbq(m): m.ball((0, .78, 0), (.29, .22, .29), '2b2d30', 12, 8); m.lathe([(.30, .78), (.30, .81)], GAL, 12); [m.tube([(np.cos(a) * .10, .66, np.sin(a) * .10), (np.cos(a) * .34, 0, np.sin(a) * .34)], .013, GAL, 4) for a in (0, 2.1, 4.2)]; m.box((0, 1.02, 0), (.12, .03, .03), W1, 0, '', 8); m.box((.50, .74, 0), (.36, .02, .26), W0, 0, '', 8)
@part
def swing_g(m): c = '4a7f94'; [m.tube([(x, 0, -.75), (x * .97, 2.0, 0), (x, 0, .75)], .030, c, 5) for x in (-1.25, 1.25)]; m.tube([(-1.22, 2.0, 0), (1.22, 2.0, 0)], .032, c, 6); [(m.box((x, .48, 0), (.42, .035, .18), 'd9a03a', .01), [m.tube([(x + s * .19, .5, 0), (x + s * .19, 2.0, 0)], .007, GAL, 3) for s in (-1, 1)]) for x in (-.55, .55)]
@part
def slide_g(m): c = 'd9803a'; m.push(0, .72, -.35, 0, -40); m.box((0, 0, 0), (.44, .03, 1.75), c, 0); [m.box((s * .23, .07, 0), (.03, .16, 1.75), sh(c, .9), 0) for s in (-1, 1)]; m.pop(); [m.tube([(s * .22, 0, .75), (s * .20, 1.55, .28)], .025, '3f78a8', 5) for s in (-1, 1)]; [m.box((0, .25 + i * .26, .70 - i * .075), (.42, .03, .08), '3f78a8', 0) for i in range(5)]
@part
def trike(m): c = 'b8413c'; [m.lathe([(.10, -.02), (.12, 0), (.10, .02)], '2b2d30', 10, p, True, 0) for p in ((-.17, .12, .18), (.17, .12, .18))]; m.lathe([(.14, -.02), (.16, 0), (.14, .02)], '2b2d30', 12, (0, .16, -.28), True, 0); m.tube([(0, .16, -.28), (0, .42, -.20), (0, .52, -.18)], .016, c, 5); m.tube([(0, .36, -.20), (0, .22, .12), (0, .16, .18)], .020, c, 5); m.tube([(-.16, .52, -.16), (.16, .52, -.16)], .013, c, 5); m.box((0, .28, .06), (.16, .04, .18), '2b2d30', .01)
@part
def scope(m): # coin telescope on a pillar, looking out over the rail (-Z)
    g, br = '2f5f6f', 'c49a4a'; m.lathe([(.20, 0), (.20, .05), (.13, .09), (.085, .16), (.075, 1.02), (.11, 1.06), (.11, 1.12), (.05, 1.16), (.05, 1.24)], g, 16); m.box((0, .62, -.085), (.12, .16, .03), br, .008); m.box((0, .665, -.103), (.035, .006, .004), '17181a', 0); m.box((0, .59, -.103), (.07, .035, .004), 'e9e6da', 0)
    m.tube([(-.13, 1.22, .0), (-.13, 1.46, .0)], .016, br, 8); m.tube([(.13, 1.22, .0), (.13, 1.46, .0)], .016, br, 8); m.tube([(-.13, 1.23, .0), (.13, 1.23, .0)], .020, br, 8); m.push(0, 1.46, 0, 180, 3); m.lathe([(.105, -.42), (.115, -.40), (.115, -.30), (.095, -.27), (.088, .14), (.070, .20), (.045, .26), (.045, .33), (.062, .345), (.062, .375), (0, .375)], g, 18, (0, 0, 0), True, 2); [m.lathe([(r, z - .012), (r + .010, z - .010), (r + .010, z + .010), (r, z + .012)], br, 18, (0, 0, 0), True, 2) for r, z in ((.114, -.40), (.093, -.10), (.088, .12), (.045, .28))]; m.lathe([(0, -.405), (.100, -.405)], '9fc4d2', 18, (0, 0, 0), True, 2); m.tube([(-.14, 0, 0), (.14, 0, 0)], .022, br, 8); m.pop()
@part
def football(m): m.ball((0, .11, 0), .11, 'eceae2', 10, 8); [m.ball(np.array([0, .11, 0]) + .085 * np.array(d) / np.linalg.norm(d), .034, '26282b', 5, 4) for d in ((0, 1, 0), (1, .3, 0), (-.8, .2, .6), (.2, .1, -1), (-.3, -.2, -1), (.4, .5, .9))]
@part
def gnome(m): m.lathe([(.09, 0), (.10, .12), (.07, .22)], '3f78a8', 8); m.ball((0, .26, 0), .055, 'd9ab8e', 7, 5); m.lathe([(.06, .29), (.03, .38), (0, .46)], 'b8413c', 8); m.push(0, .21, -.05); m.ball((0, 0, 0), (.045, .06, .03), 'efece2', 6, 4); m.pop()
def bed(m, w=1.8, d=.9): m.box((0, .13, 0), (w, .26, d), W0, 0, '-y +y', 8); m.box((0, .11, 0), (w - .08, .24, d - .08), '5b4636', 0, '-y')
@part
def bed_veg(m): bed(m); [leafy(m, (x, .30, z), .13, ['6f9f56', '87b060', '5c8a4c'], 5, int(i)) for i, (x, z) in enumerate([(x, z) for x in np.linspace(-.7, .7, 5) for z in (-.2, .2)])]
@part
def bed_bean(m): bed(m); [m.tube([(x, .2, -.28), (x, 1.9, 0)], .010, W1, 3) or m.tube([(x, .2, .28), (x, 1.9, 0)], .010, W1, 3) for x in np.linspace(-.75, .75, 5)]; m.tube([(-.8, 1.86, 0), (.8, 1.86, 0)], .010, W1, 3); [leafy(m, (x, y, s * (.24 - y * .10)), .16, ['5f9150', '4c7a42'], 4, int(x * 10 + y * 7) + 40) for x in (-.55, 0, .55) for y in (.5, .95, 1.4) for s in (-1, 1)]; q = np.random.default_rng(3); [m.ball((q.uniform(-.7, .7), q.uniform(.5, 1.6), q.uniform(-.2, .2)), .035, ['c9453a', 'e0a0a8'][i % 2], 4, 3) for i in range(10)]
@part
def bed_flow(m): bed(m); leafy(m, (0, .34, 0), .42, ['5f9150', '4c7a42'], 12, 8, (1.8, .4, .7)); q = np.random.default_rng(5); blooms(m, [(q.uniform(-.8, .8), q.uniform(.50, .64), q.uniform(-.34, .34)) for i in range(30)], ['c98ab0', 'e4c04a', '7f9fd0', 'e9e4d8', 'c9604a'], 5, .055)
@part
def compost(m): [m.box((0, .10 + i * .17, s * .45), (.95, .11, .03), sh(W1, .95 + .04 * (i % 2)), 0, '', 8) for i in range(5) for s in (-1, 1)]; [m.box((s * .47, .10 + i * .17, 0), (.03, .11, .9), sh(W1, .9 + .04 * (i % 2)), 0, '', 8) for i in range(5) for s in (-1, 1)]; m.ball((0, .55, 0), (.44, .26, .42), '5b4a36', 8, 5); leafy(m, (0, .74, 0), .22, ['7f9a4f', 'a08a4a', '5f7f3f'], 5, 9)
@part
def butt(m): m.lathe([(.26, 0), (.30, .2), (.31, .75), (.28, .95)], '46604f', 12); m.lathe([(.30, .95), (.30, .99), (.05, 1.03), (0, 1.03)], '3a5243', 12); m.box((0, .22, -.31), (.05, .05, .08), IR, 0); m.tube([(0, 1.0, .1), (0, 1.7, .28)], .035, 'e4e2da', 5)
@part
def barrow(m): m.push(0, .42, .05, 0, -8); m.quad((-.22, 0, .35), (.22, 0, .35), (.32, .26, .48), (-.32, .26, .48), '5f7f6a'); m.box((0, .02, 0), (.44, .03, .70), '4f6f5a', 0); [m.box((s * .28, .14, 0), (.03, .26, .90), '5f7f6a', 0) for s in (-1, 1)]; m.box((0, .14, -.44), (.56, .26, .03), '5f7f6a', 0); m.pop(); m.lathe([(.13, -.03), (.17, 0), (.13, .03)], '2b2d30', 10, (0, .17, -.55), True, 0); [m.tube([(s * .06, .17, -.55), (s * .24, .38, -.2), (s * .27, .56, .85)], .018, IR, 4) for s in (-1, 1)]; [m.tube([(s * .24, .42, .28), (s * .24, 0, .32)], .016, IR, 4) for s in (-1, 1)]; m.ball((0, .55, 0), (.24, .10, .30), '6a5240', 7, 4)
@part
def pots(m): q = np.random.default_rng(8); [(m.lathe([(r * .7, 0), (r, r * 1.5), (r * 1.08, r * 1.5), (r * 1.08, r * 1.75), (r * .9, r * 1.75)], c, 9, (x, 0, z)), leafy(m, (x, r * 2.3, z), r * 1.2, ['5f9150', '4c7a42', '7faf62'], 5, i), [m.ball((x + q.uniform(-r, r), r * 2.6 + q.uniform(0, .1), z + q.uniform(-r, r)), .035, ['c98ab0', 'e4c04a', 'c9604a'][i % 3], 4, 3) for _ in range(5)]) for i, (x, z, r, c) in enumerate(((0, 0, .17, 'b0603f'), (.38, .08, .13, '6f8f9c'), (-.36, .05, .14, 'b0603f'), (.16, -.30, .10, 'c9b99c')))]
@part
def birdbath(m): m.kind = 9; m.lathe([(.20, 0), (.20, .05), (.09, .10), (.07, .55), (.12, .62), (.32, .70), (.34, .76), (.30, .76), (.10, .70), (0, .70)], 'b9b0a0', 12); m.kind = 0; m.lathe([(.27, .735), (0, .735)], '8fb8c6', 12)
@part
def birdtable(m): m.tube([(0, 0, 0), (0, 1.35, 0)], .035, W1, 5); [m.tube([(0, .25, 0), (np.cos(a) * .28, .01, np.sin(a) * .28)], .02, W1, 4) for a in (0, 1.57, 3.14, 4.71)]; m.box((0, 1.37, 0), (.46, .03, .36), W0, 0, '', 8); [m.box((x, 1.53, 0), (.03, .30, .03), W1, 0, '', 8) for x in (-.19, .19)]; [m.push(s * .13, 1.74, 0, 0, 0, -s * 32).box((0, 0, 0), (.34, .02, .44), '6a5a4a', 0) or m.pop() for s in (-1, 1)]
@part
def pond(m): q = np.random.default_rng(2); [m.ball((np.cos(a) * 1.05, .04, np.sin(a) * .8), (q.uniform(.14, .22), .09, q.uniform(.12, .2)), ['a8a298', '8f8a82', 'bdb6a8'][i % 3], 6, 4) for i, a in enumerate(np.arange(16) * np.pi / 8)]; m.push(0, 0, 0); m.A = m.A @ np.diag([1, 1, .76]); m.lathe([(1.05, .035), (0, .035)], '4f7f8c', 16); m.pop(); [m.lathe([(.14, .045), (0, .045)], '6f9f56', 7, (x, 0, z)) for x, z in ((.3, .2), (.55, .0), (.25, -.15))]; [m.tube([(-.6 + i * .06, .03, .35), (-.62 + i * .08, .7 + i * .06, .38)], .010, '6f8f4a', 3) for i in range(6)]
@part
def bike(m): # leaning on its stand
    m.push(0, 0, 0, 0, 0, 8); c = '4f7f9a'; [m.tube([(0, .33 + np.sin(a) * .32, z + np.cos(a) * .32) for a in np.arange(14) * np.pi / 7], .018, '2b2d30', 4, True) for z in (-.52, .50)]; [m.tube([(0, .33, z), (0, .33 + np.sin(a) * .31, z + np.cos(a) * .31)], .003, GAL, 3) for z in (-.52, .50) for a in np.arange(7) * .9]
    P = dict(b=(0, .30, .05), s=(0, .78, .20), h=(0, .80, -.34), r=(0, .33, .50), f=(0, .33, -.52)); [m.tube([P[a], P[b]], .016, c, 5) for a, b in ('bs', 'bh', 'sh', 'sr', 'br', 'hf')]; m.tube([(0, .80, -.34), (0, .98, -.36)], .014, IR, 4); m.tube([(-.27, 1.0, -.30), (0, 1.0, -.38), (.27, 1.0, -.30)], .014, IR, 4); m.tube([(0, .78, .20), (0, .90, .22)], .013, IR, 4); m.box((0, .92, .24), (.13, .05, .26), IR, .02); m.lathe([(0, -.01), (.09, -.01), (.09, .01), (0, .01)], GAL, 9, (.03, .30, .05), True, 0); m.pop()
@part
def logs(m): q = np.random.default_rng(6); [m.lathe([(0, -.22), (.075, -.22), (.075, .22), (0, .22)], ['8a6246', '7a5840', '9a7050'][(i + j) % 3], 7, ((i - 2.5) * .155 + (j % 2) * .077, .08 + j * .135, 0), True, 2) for j in range(5) for i in range(6)]; [m.box((x, .55, 0), (.06, 1.1, .40), W1, 0, '', 8) for x in (-.53, .60)]; m.box((.03, 1.12, 0), (1.35, .04, .60), '5a5d5f', 0)
@part
def ladder(m): m.push(0, 0, 0, 0, 14); [m.box((x, 1.5, 0), (.05, 3.0, .03), GAL, 0, '', 10) for x in (-.19, .19)]; [m.tube([(-.19, .25 + i * .28, 0), (.19, .25 + i * .28, 0)], .014, GAL, 4) for i in range(10)]; m.pop()
@part
def gazebo(m): c = 'dcdad1'; [m.tube([(x, 0, z), (x, 2.15, z)], .03, c, 5) for x in (-1.45, 1.45) for z in (-1.45, 1.45)]; [m.push(0, 0, 0, r).add([(-1.55, 2.12, -1.55), (1.55, 2.12, -1.55), (0, 2.85, 0)], [(0, 1, 2), (0, 2, 1)], ['5f86a6', '557b9a', '5f86a6', '557b9a'][r // 90]) or m.quad((-1.55, 1.92, -1.56), (1.55, 1.92, -1.56), (1.55, 2.13, -1.55), (-1.55, 2.13, -1.55), 'e6e3d8') or m.pop() for r in (0, 90, 180, 270)]; [m.box((0, .44, z), (1.9, .06, .40), W0, 0, '', 8) for z in (-.95, .95)]; m.box((0, .74, 0), (1.9, .06, .9), W0, 0, '', 8); [m.box((x, .36, z), (.07, .72, .07), W1, 0, '', 8) for x in (-.8, .8) for z in (-.95, 0, .95)]
@part
def hottub(m): m.lathe([(1.05, 0), (1.08, .1), (1.08, .78), (1.12, .82), (1.12, .90), (.95, .92), (.92, .75), (0, .75)], '8a6246', 18); m.lathe([(.92, .80), (0, .80)], '7fc4d4', 18); q = np.random.default_rng(1); [m.ball((np.cos(a) * r, .81, np.sin(a) * r), .07, 'e2f0f2', 5, 3) for a, r in zip(q.uniform(0, 6.28, 12), q.uniform(.1, .8, 12))]; m.box((0, .2, -1.30), (.8, .4, .4), W0, 0, '', 8)
@part
def coop(m): hut(m, .95, .8, .95, 1.25, 'b58a5e', '5a5d5f', '', 0, 31); m.push(1.15, 0, 0); [m.tube([(x, 0, z), (x, .8, z)], .018, W1, 4) for x in (-.65, .65) for z in (-.4, .4)]; [m.tube([(-.65, y, z), (.65, y, z)], .012, W1, 3) for y in (.05, .42, .8) for z in (-.4, .4)]; [m.tube([(x, 0, z), (x, .8, z)], .004, GAL, 3) for x in np.linspace(-.6, .6, 9) for z in (-.4, .4)]; m.pop(); [(m.ball((x, .22, z), (.11, .10, .15), c, 7, 5), m.ball((x, .36, z - .12), (.05, .06, .05), c, 6, 4), m.ball((x, .42, z - .12), (.012, .03, .03), 'c03a34', 4, 3), m.lathe([(.015, 0), (0, .04)], 'e0a63a', 4, (x, .35, z - .17), True, 2)) for x, z, c in ((1.0, .1, 'b0704a'), (1.45, -.05, 'e9e4d8'))]
@part
def caravan(m): # small white tourer
    c = 'e6e5de'; P = [(-2.0, .50), (2.0, .50), (2.18, 1.0), (2.05, 2.15), (1.7, 2.42), (-1.6, 2.42), (-2.05, 2.1), (-2.2, 1.1)]; m.push(0, 0, 0); m.poly([(x, y) for x, y in P], -1.0, 1.0, c, True, True); m.box((0, 1.05, -1.005), (4.15, .10, .01), '5f9ab0', 0); [m.box((x, 1.65, -1.01), (w, .55, .02), '4a5b68', .01) for x, w in ((-1.25, .95), (1.25, 1.0))]; m.box((.05, 1.35, -1.01), (.62, 1.62, .02), sh(c, .95), .01); m.box((.05, 1.70, -1.025), (.42, .45, .01), '4a5b68', 0); m.box((.25, 1.25, -1.03), (.04, .10, .02), IR, 0)
    [m.lathe([(0, -.09), (.18, -.09), (.31, -.07), (.31, .07), (.18, .09), (0, .09)], '2b2d30', 14, (0, .31, s * .92), True, 2) for s in (-1, 1)]; m.box((0, .45, 0), (3.6, .10, 1.7), IR, 0); m.tube([(2.1, .45, .3), (3.0, .45, 0), (2.1, .45, -.3)], .03, IR, 5); m.tube([(2.8, .45, 0), (2.8, .02, 0)], .025, GAL, 5); m.box((-.4, 2.47, 0), (.7, .08, .6), 'd2d1ca', .02); m.box((2.19, 1.60, 0), (.02, .6, 1.4), '4a5b68', 0); m.pop()
def static(m, c, trim, deck): # a static caravan, sited for good: skirting, bay window at the sea end, decking and gas bottles
    L, W = 5.1, 1.7; q = np.random.default_rng(len(trim) + ord(c[0])); m.box((0, .27, 0), (L * 2 - .3, .54, W * 2 - .3), 'a39a8c', 0); [m.box((x, .27, s * (W - .145)), (.10, .40, .02), '7d766a', 0) for x in np.arange(-4.5, 4.6, 1.5) for s in (-1, 1)]
    ys = (.52, .80, 1.3, 1.9, 2.45, 2.76); xs = np.linspace(-L, L, 13); zs = np.linspace(-W, W, 5)
    for y0, y1 in zip(ys, ys[1:]): # small panels, so the shade stays in the corners
        for f in (-1, 1): [m.quad((x0, y0, f * W), (x1, y0, f * W), (x1, y1, f * W), (x0, y1, f * W), c) if f < 0 else m.quad((x1, y0, f * W), (x0, y0, f * W), (x0, y1, f * W), (x1, y1, f * W), c) for x0, x1 in zip(xs, xs[1:])]; [m.quad((f * L, y0, z1), (f * L, y0, z0), (f * L, y1, z0), (f * L, y1, z1), c) if f < 0 else m.quad((f * L, y0, z0), (f * L, y0, z1), (f * L, y1, z1), (f * L, y1, z0), c) for z0, z1 in zip(zs, zs[1:])]
    [m.box((0, .86 + i * .30, s * (W + .004)), (L * 2 - .1, .022, .012), sh(c, .86), 0) for i in range(7) for s in (-1, 1)]; [m.box((s * (L + .004), .86 + i * .30, 0), (.012, .022, W * 2 - .1), sh(c, .86), 0) for i in range(7) for s in (-1, 1)]
    m.box((0, .62, 0), (L * 2 + .06, .16, W * 2 + .06), trim, .01); [m.box((x * L, 1.64, z * W), (.12, 2.26, .12), trim, .01) for x in (-1, 1) for z in (-1, 1)]
    m.push(0, 0, 0, 90); m.poly([(-W - .20, 2.74), (W + .20, 2.74), (W + .20, 2.82), (0, 3.20), (-W - .20, 2.82)], -L - .18, L + .18, '6d7780', True, True); m.pop(); [m.box((0, 2.73, s * (W + .20)), (L * 2 + .40, .13, .06), 'f0eee6', .01) for s in (-1, 1)]
    def win(x, z, w, h, y=1.78): f = -1 if z < 0 else 1; m.box((x, y, z + f * .02), (w + .14, h + .14, .05), 'f0eee6', .01); m.box((x, y, z + f * .045), (w, h, .03), '4a6172', .01); m.box((x - w * .22, y, z + f * .064), (w * .10, h * .9, .004), '7d9aab', 0); [m.box((x + s * w * .40, y, z + f * .064), (w * .16, h * .92, .004), 'd9cdb8', 0) for s in (-1, 1)]
    win(-3.6, -W, 1.5, .85); win(-1.55, -W, .7, .55, 1.95); win(3.55, -W, 1.6, .85); [win(x, W, w, h, y) for x, w, h, y in ((-3.6, 1.3, .8, 1.78), (-.6, .55, .45, 2.0), (1.0, .55, .45, 2.0), (3.5, 1.5, .85, 1.78))]
    m.push(L, 0, 0, -90); [win(x, -.01, w, 1.05) for x, w in ((-.92, .72), (0, .95), (.92, .72))]; m.pop() # the end with the view
    m.box((.9, 1.62, -W - .03), (.86, 2.02, .06), 'f0eee6', .01); m.box((.9, 1.60, -W - .06), (.72, 1.92, .04), trim, .02); m.box((.9, 2.10, -W - .085), (.40, .60, .02), '4a6172', .02); m.box((1.18, 1.55, -W - .10), (.04, .14, .04), GAL, 0); m.box((.35, 2.35, -W - .06), (.12, .18, .10), 'f6e7b0', .02)
    [m.box((.9, .10 + i * .19, -W - 1.02 + i * .30), (1.1, .19, .34), 'b9b2a4', 0) for i in range(3)] if not deck else None
    if deck:
        m.box((2.9, .50, -W - .82), (4.4, .08, 1.55), W1, 0, '', 8); [m.box((x, .24, -W - 1.45), (.10, .48, .10), W0, 0, '', 8) for x in (.8, 2.2, 3.6, 5.0)]; [m.box((.32, .10 + i * .17, -W - .82), (.34, .17 * 1, 1.2), W0, 0, '', 8) for i in (0,)]; m.box((.52, .27, -W - .82), (.34, .16, 1.2), W0, 0, '', 8)
        [m.box((x, .98, -W - 1.55), (.07, .95, .07), W0, 0, '', 8) for x in (.8, 1.85, 2.9, 3.95, 5.05)]; [m.box((2.93, y, -W - 1.55), (4.3, .06, .05), W0, 0, '', 8) for y in (.80, 1.10, 1.42)]; [m.box((5.05, y, -W - .8), (.05, .06, 1.5), W0, 0, '', 8) for y in (.80, 1.10, 1.42)]
    [m.lathe([(0, 0), (.15, 0), (.17, .05), (.17, .55), (.12, .66), (.05, .70), (.05, .78), (0, .78)], g, 10, (-4.7 + i * .42, 0, -W - .24)) for i, g in enumerate(('c9473c', '3f6a86'))]; m.tube([(-3.0, 2.8, W - .4), (-3.0, 3.7, W - .4)], .02, GAL, 4); [m.tube([(-3.35 + i * .02, 3.45 + i * .1, W - .4), (-2.65 - i * .02, 3.45 + i * .1, W - .4)], .010, GAL, 3) for i in range(3)]
@part
def static_a(m): static(m, 'f6f0de', '5fa79a', True)
@part
def static_b(m): static(m, 'd6e8ec', '4f86ae', False)
@part
def static_c(m): static(m, 'f3dfb8', 'c9705a', True)
@part
def tarpcar(m): # a car under a cover
    X = [-2.1, -1.95, -1.1, -.55, .55, 1.2, 2.0, 2.12]; Y = [.35, .82, .95, 1.42, 1.44, 1.02, .85, .35]; W = [.70, .80, .84, .66, .66, .84, .80, .70]; c = '7d8d96'
    for i in range(7): k = .95 + .05 * (i % 2); a = [(X[i], Y[i], -W[i]), (X[i], Y[i], W[i]), (X[i + 1], Y[i + 1], W[i + 1]), (X[i + 1], Y[i + 1], -W[i + 1])]; m.quad(a[1], a[0], a[3], a[2], sh(c, k)); [m.quad((X[i], .10, s * .88), (X[i + 1], .10, s * .88), (X[i + 1], Y[i + 1], s * W[i + 1]), (X[i], Y[i], s * W[i]), sh(c, k * .93)) if s < 0 else m.quad((X[i + 1], .10, s * .88), (X[i], .10, s * .88), (X[i], Y[i], s * W[i]), (X[i + 1], Y[i + 1], s * W[i + 1]), sh(c, k * .93)) for s in (-1, 1)]
    [m.quad((x, .10, -.86 * s), (x, .10, .86 * s), (x, .40, .7 * s), (x, .40, -.7 * s), sh(c, .85)) for x, s in ((-2.11, 1), (2.13, -1))]; [m.lathe([(0, -.08), (.20, -.08), (.31, -.06), (.31, .06), (0, .08)], '2b2d30', 12, (x, .31, s * .80), True, 2) for x in (-1.3, 1.3) for s in (-1, 1)]; m.tube([(-.2, .12, -.9), (-.2, 1.46, -.65), (-.2, 1.46, .65), (-.2, .12, .9)], .012, 'c98a3a', 4)
@part
def boat_t(m): import bits; m.push(0, .35, 0); bits.hull(m, 4.2, .85, '5f86a6'); m.pop(); [m.lathe([(0, -.07), (.24, -.07), (.24, .07), (0, .07)], '2b2d30', 12, (s * .75, .24, .5), True, 0) for s in (-1, 1)]; m.tube([(0, .32, 1.8), (0, .32, -2.6)], .03, GAL, 5); m.tube([(-.75, .28, .5), (.75, .28, .5)], .03, GAL, 5); m.tube([(0, .32, -2.5), (0, 0, -2.5)], .025, GAL, 4)
# ------------------------------------------------------------------ yards and alleys
@part
def eurobin(m): c = '3f6a86'; m.quad((-.62, .16, -.48), (.62, .16, -.48), (.68, 1.18, -.54), (-.68, 1.18, -.54), c); m.quad((.62, .16, .48), (-.62, .16, .48), (-.68, 1.18, .54), (.68, 1.18, .54), c); [m.quad((s * .62, .16, -.48 * -s), (s * .62, .16, .48 * -s), (s * .68, 1.18, .54 * -s), (s * .68, 1.18, -.54 * -s), sh(c, .92)) for s in (-1, 1)]; m.box((0, 1.20, 0), (1.42, .06, 1.12), sh(c, .8), .01); m.push(0, 1.24, .1, 0, 6); m.box((0, .06, 0), (1.38, .10, 1.10), sh(c, 1.12), .03); m.pop(); [m.box((x, .66, -.53), (.05, .90, .04), sh(c, .85), 0) for x in (-.4, 0, .4)]; [m.lathe([(0, -.025), (.08, -.025), (.08, .025), (0, .025)], '2b2d30', 8, (x, .08, z), True, 0) for x in (-.5, .5) for z in (-.35, .35)]
@part
def skip(m): c = 'd0a236'; P = [(-1.75, 1.15), (-1.2, .10), (1.2, .10), (1.75, 1.15)]; m.poly(P, -.85, .85, c, True, True); m.box((0, 1.17, 0), (3.6, .07, 1.78), sh(c, .85), .01, '+y -y'); [m.box((x, .62, z), (.08, .95, .05), sh(c, .85), 0) for x in (-.8, 0, .8) for z in (-.87, .87)]; q = np.random.default_rng(4); m.quad((-1.65, 1.05, -.8), (-1.65, 1.05, .8), (1.65, 1.05, .8), (1.65, 1.05, -.8), '7d7468'); [m.push(q.uniform(-1.3, 1.3), 1.08 + q.uniform(0, .18), q.uniform(-.6, .6), q.uniform(0, 180), q.uniform(-25, 25), q.uniform(-20, 20)).box((0, 0, 0), s_, k_, 0) or m.pop() for s_, k_ in (((.5, .14, .3), 'a4644c'), ((1.3, .05, .15), W0), ((.4, .3, .35), 'bdb6a8'), ((.9, .04, .5), 'd9d6cc'), ((.35, .2, .3), 'a4644c'), ((1.6, .06, .10), W1), ((.6, .5, .08), '6f8f9c'), ((.3, .16, .2), 'a4644c'), ((.45, .25, .4), '8a867e'))]
def pallet(m, y): [m.box((0, y + .13, z), (1.2, .02, .10), W0, 0, '', 8) for z in np.linspace(-.45, .45, 6)]; [m.box((x, y + .07, 0), (.10, .10, 1.0), W1, 0, '', 8) for x in (-.55, 0, .55)]; m.box((0, y + .012, 0), (1.2, .02, .9), W1, 0, '', 8)
@part
def pallets(m): [m.push(0, 0, 0, a).kind or pallet(m, i * .145) or m.pop() for i, a in enumerate((0, 4, -3, 2, 6, -2))]
@part
def boxes(m): q = np.random.default_rng(9); [(m.push(x, y, z, q.uniform(-14, 14)), m.box((0, h / 2, 0), (w, h, d), c, 0), m.box((0, h * .5, -d / 2 - .002), (w * .16, h, .004), sh(c, 1.15), 0), m.pop()) for x, y, z, w, h, d, c in ((0, 0, 0, .6, .45, .5, 'c79a63'), (.62, 0, .05, .5, .38, .45, 'b98a55'), (.05, .45, 0, .5, .35, .42, 'c9a06a'), (-.5, 0, -.1, .38, .6, .38, 'b98a55'), (.6, .38, .02, .36, .28, .34, 'c79a63'))]
@part
def crates(m): c = ['3f6a86', '5f7f5a', 'a04a42']; [m.push((i % 2) * .5 - .25, (i // 2) * .30, 0, [2, -4, 5, -2, 8, 0][i]).box((0, .15, 0), (.46, .28, .34), c[i % 3], 0, '+y') or m.box((0, .16, 0), (.40, .22, .28), sh(c[i % 3], .55), 0) or [m.lathe([(.028, .10), (.028, .24), (.012, .30), (.012, .33)], '4f6f4a', 5, (x, 0, z)) for x in (-.14, 0, .14) for z in (-.08, .08)] and None or m.pop() for i in range(6)]
@part
def kegs(m): [m.lathe([(0, 0), (.16, 0), (.18, .04), (.20, .10), (.205, .30), (.20, .50), (.18, .56), (.16, .60), (.12, .60), (.12, .57), (0, .57)], GAL, 12, p) for p in ((-.45, 0, 0), (0, 0, .06), (.45, 0, -.03), (-.22, .60, .02), (.24, .60, .02))]
@part
def binbags(m): q = np.random.default_rng(3); [(m.ball((x, r * .75, z), (r, r * .85, r), '24272b', 8, 6), m.lathe([(.05, 0), (.03, .05), (.07, .12)], '24272b', 6, (x, r * 1.5, z))) for x, z, r in ((0, 0, .32), (.48, .10, .27), (-.42, .12, .28), (.18, -.36, .24), (.05, .40, .26))]
@part
def fridge(m): m.push(0, 0, 0, 12, 0, 3); m.box((0, .78, 0), (.60, 1.56, .60), 'dfe0dc', .02); m.box((0, 1.10, -.31), (.02, .60, .02), GAL, 0); m.box((0, .62, -.303), (.58, .01, .005), '8d9296', 0); m.quad((-.12, .9, -.312), (.10, .85, -.312), (.12, 1.2, -.312), (-.14, 1.3, -.312), 'a98a6a'); m.pop()
@part
def sofa_old(m): c = '7f6a72'; m.box((0, .24, 0), (1.9, .32, .85), c, .04); m.box((0, .60, .34), (1.9, .60, .22), sh(c, 1.05), .06); [m.box((s * .92, .46, 0), (.20, .50, .85), sh(c, 1.05), .06) for s in (-1, 1)]; m.push(-.38, .46, -.04, 4); m.box((0, 0, 0), (.78, .16, .68), sh(c, 1.12), .05); m.pop(); m.push(.55, .50, -.28, 20, 24); m.box((0, 0, 0), (.78, .16, .68), sh(c, 1.12), .05); m.pop()
@part
def mattress(m): m.push(0, .95, 0, 0, -14); m.box((0, 0, 0), (1.35, 1.9, .20), 'd6d2c4', .06); m.box((.2, -.3, -.105), (.5, .6, .004), 'b9ab8c', 0); [m.box((x, 0, -.103), (.012, 1.8, .004), 'a9bcc4', 0) for x in np.linspace(-.5, .5, 5)]; m.pop()
@part
def tyres(m): [m.lathe([(.17, -.10), (.28, -.11), (.33, -.06), (.33, .06), (.28, .11), (.17, .10), (.17, -.10)], '2b2d30', 14, p) for p in ((0, .11, 0), (.04, .33, .02), (-.03, .55, -.01), (.62, .11, .1))]
@part
def trolley_d(m): import bits; m.push(0, .30, 0, 20, 0, 88); bits.trolley(m, 0); m.pop()
@part
def escape(m): # iron fire escape against a back wall, two floors, 3 m wide
    c = '3a3f44'
    for y in (3.1, 6.0): m.box((0, y, -.55), (3.0, .06, 1.1), c, 0); [m.box((x, y + .52, -1.08), (.03, 1.0, .03), c, 0) for x in np.linspace(-1.45, 1.45, 8)]; [m.box((0, y + q, -1.08), (3.0, .03, .03), c, 0) for q in (.5, 1.02)]; [m.box((s * 1.47, y + .52, -.55), (.03, 1.0, 1.1), c, 0, '+x -x') if 0 else m.box((s * 1.47, y + 1.02, -.55), (.03, .03, 1.1), c, 0) for s in (-1, 1)]; [m.tube([(s * 1.3, y - .03, -1.0), (s * 1.3, y - .7, 0)], .025, c, 4) for s in (-1, 1)]
    for y0, s in ((0, 1), (3.1, -1)): [m.box((s * (1.35 - i * .225), y0 + .24 + i * .245, -.80), (.24, .03, .50), c, 0) for i in range(12)]; [m.tube([(s * 1.5, y0 + .1, z), (s * -1.25, y0 + 3.05, z)], .025, c, 4) for z in (-.55, -1.05)]; m.tube([(s * 1.5, y0 + 1.05, -1.05), (s * -1.25, y0 + 4.0, -1.05)], .018, c, 4)
@part
def acunit(m): m.box((0, .40, 0), (.95, .72, .36), 'c9ccc8', .02); m.lathe([(.26, 0), (.28, .02), (0, .03)], '4a4f53', 14, (-.14, .40, -.185), True, 2); m.lathe([(.05, 0), (0, .02)], 'c9ccc8', 8, (-.14, .40, -.21), True, 2); [m.box((x, .02, 0), (.06, .05, .40), IR, 0) for x in (-.35, .35)]
@part
def vent(m): m.tube([(0, 0, -.18), (0, 5.4, -.18), (0, 5.75, -.10)], .17, GAL, 9); [m.box((0, y, -.09), (.42, .05, .20), '8d959b', 0) for y in (.8, 2.6, 4.4)]; m.box((0, .35, -.22), (.6, .6, .5), 'b5bcc0', .02)
@part
def workbench(m): m.box((0, .82, 0), (1.7, .07, .65), W0, 0, '', 8); [m.box((x, .40, z), (.08, .80, .08), W1, 0, '', 8) for x in (-.75, .75) for z in (-.25, .25)]; m.box((-.5, .95, 0), (.45, .20, .24), 'a04a42', .02); m.box((.35, .90, .05), (.50, .09, .16), GAL, .01, '', 10); m.box((.0, .30, 0), (1.5, .04, .5), W1, 0, '', 8)
# ------------------------------------------------------------------ playing out
@part
def swings(m): c = '4a7f94'; [m.tube([(x, 0, -1.0), (x, 2.35, 0), (x, 0, 1.0)], .045, c, 6) for x in (-2.0, 2.0)]; m.tube([(-2.0, 2.35, 0), (2.0, 2.35, 0)], .05, c, 7); [(m.box((x, .50, 0), (.46, .05, .20), '2b2d30', .015), [m.tube([(x + s * .21, .52, 0), (x + s * .21, 2.33, 0)], .009, GAL, 3) for s in (-1, 1)]) for x in (-1.0, 1.0)]; m.box((0, .012, 0), (5.0, .025, 3.2), '7d8a7a', 0, '-y')
@part
def climber(m): # tower, slide, net
    c, d = '3f7f94', 'd9a03a'; [m.box((x, 1.45, z), (.11, 2.9, .11), W0, 0, '', 8) for x in (-.7, .7) for z in (-.7, .7)]; m.box((0, 1.40, 0), (1.45, .08, 1.45), W1, 0, '', 8); [m.push(0, 2.95, 0, r).add([(-.95, -.05, -.95), (.95, -.05, -.95), (0, .85, 0)], [(0, 1, 2), (0, 2, 1)], [c, sh(c, .9)][r // 90 % 2]) or m.pop() for r in (0, 90, 180, 270)]
    [m.box((x, 1.85, z), s_, d, .01) for x, z, s_ in ((0, .72, (1.3, .75, .04)), (.72, 0, (.04, .75, 1.3)))]; m.push(0, .78, -1.65, 0, -34); m.box((0, 0, 0), (.55, .04, 2.35), GAL, 0, '', 10); [m.box((s * .29, .09, 0), (.04, .22, 2.35), 'b8413c', .01) for s in (-1, 1)]; m.pop()
    [m.tube([(-.75, 1.4 - 1.4 * t, -.6 + i * .3), (-1.6, 0, -.6 + i * .3)][:2] if 0 else [(-.75, 1.4, -.6 + i * .3), (-1.7, .02, -.6 + i * .3)], .014, 'c9b98a', 3) for i in range(5) for t in (0,)]; [m.tube([(-.75 - .95 * t, 1.4 - 1.38 * t, -.6), (-.75 - .95 * t, 1.4 - 1.38 * t, .6)], .014, 'c9b98a', 3) for t in (.15, .35, .55, .75, .95)]; m.box((0, .012, -.6), (5.2, .025, 5.2), '9a7a5a', 0, '-y')
@part
def roundabout(m): m.lathe([(0, .22), (1.15, .22), (1.18, .18), (1.18, .12), (0, .12)], '5f8f9f', 18); m.lathe([(.10, .2), (.08, .75), (0, .78)], 'd9a03a', 8); [m.tube([(np.cos(a) * .12, .72, np.sin(a) * .12), (np.cos(a) * .75, .85, np.sin(a) * .75), (np.cos(a) * 1.05, .80, np.sin(a) * 1.05), (np.cos(a) * 1.08, .2, np.sin(a) * 1.08)], .022, 'd9a03a', 5) for a in np.arange(6) * np.pi / 3]
@part
def springer(m): [m.tube([(np.cos(a) * .09, .02 + a / 40, np.sin(a) * .09) for a in np.linspace(0, 14, 30)], .016, IR, 4)]; m.poly([(-.45, .42), (.40, .40), (.58, .62), (.60, .88), (.42, .92), (.36, .70), (-.2, .66), (-.5, .82)], -.05, .05, '4f8fb0', True, True) if 0 else m.push(0, 0, 0, 90).poly([(-.45, .42), (.40, .40), (.58, .62), (.60, .88), (.42, .92), (.34, .70), (-.2, .66), (-.5, .82)], -.05, .05, '4f8fb0', True, True) or m.pop(); m.box((0, .70, 0), (.26, .04, .34), 'd9a03a', .01); m.tube([(-.20, .84, -.36), (.20, .84, -.36)], .016, IR, 5)
@part
def seesaw(m): m.push(0, .52, 0, 0, 0, 11); m.box((0, 0, 0), (3.0, .08, .22), 'c98a3a', .01); [m.tube([(s * 1.05, .02, -.16), (s * 1.05, .30, -.16), (s * 1.05, .30, .16), (s * 1.05, .02, .16)], .015, IR, 4) for s in (-1, 1)]; m.pop(); m.add([(-.35, 0, -.18), (.35, 0, -.18), (0, .52, -.12), (-.35, 0, .18), (.35, 0, .18), (0, .52, .12)], [(0, 1, 2), (3, 5, 4), (0, 2, 5), (0, 5, 3), (1, 4, 5), (1, 5, 2)], '4a7f94')
@part
def hoop(m): m.lathe([(.07, 0), (.06, 3.0)], '4b4f54', 8, (0, 0, .5)); m.tube([(0, 2.9, .5), (0, 3.1, .05)], .04, '4b4f54', 5); m.box((0, 3.35, 0), (1.7, 1.05, .04), 'e6e6e0', .01); m.box((0, 3.20, -.025), (.60, .45, .008), 'b8413c', 0); m.box((0, 3.20, -.03), (.52, .37, .008), 'e6e6e0', 0); m.tube([(np.cos(a) * .22, 3.02, -.28 + np.sin(a) * .22) for a in np.arange(14) * np.pi / 7], .012, 'c9602f', 4, True); [m.tube([(np.cos(a) * .22, 3.02, -.28 + np.sin(a) * .22), (np.cos(a + .3) * .13, 2.62, -.28 + np.sin(a + .3) * .13)], .005, 'eceae2', 3) for a in np.arange(9) * .698]
@part
def goal(m): c = 'eceae2'; [m.tube([(s * 1.5, 0, 0), (s * 1.5, 1.9, 0), (s * 1.5, 1.7, .5), (s * 1.5, 0, .9)], .035, c, 5) for s in (-1, 1)]; m.tube([(-1.5, 1.9, 0), (1.5, 1.9, 0)], .04, c, 6); [m.tube([(x, 1.88, .02), (x, 1.7, .5), (x, .0, .9)], .005, 'c9ccc8', 3) for x in np.linspace(-1.4, 1.4, 13)]; [m.tube([(-1.5, y, z), (1.5, y, z)], .005, 'c9ccc8', 3) for y, z in ((1.7, .5), (1.3, .60), (.9, .70), (.5, .78), (.1, .88))]
@part
def pingpong(m): m.box((0, .76, 0), (1.5, .06, 2.7), '4a6f8a', .01, '', 9); [m.box((0, .38, z), (1.1, .76, .14), 'a5a196', 0, '', 9) for z in (-.8, .8)]; m.box((0, .87, 0), (1.6, .15, .02), GAL, 0); [m.box((x, .793, 0), (.03, .004, 2.7), 'e6e6e0', 0) for x in (-.73, 0, .73)]
@part
def ramp(m): # quarter pipe, 3 m wide
    n = 8; r = 1.7; P = [(r * np.sin(a), r * (1 - np.cos(a))) for a in np.linspace(0, 1.15, n)]; top = P[-1]; Z = [-z for z, _ in P]; c = '8d9498'
    for i in range(n - 1): m.quad((-1.5, P[i][1], P[i][0]), (1.5, P[i][1], P[i][0]), (1.5, P[i + 1][1], P[i + 1][0]), (-1.5, P[i + 1][1], P[i + 1][0]), sh(c, 1.05))
    zt, yt = top; m.box((0, yt - .02, zt + .5), (3.0, .06, 1.0), sh(c, .95), 0); m.tube([(-1.5, yt, zt), (1.5, yt, zt)], .035, GAL, 6)
    for s in (-1, 1): F = [(0, i, i + 1) for i in range(1, n + 2)]; V = [(s * 1.5, 0, zt + 1.0)] + [(s * 1.5, yt, zt + 1.0)] + [(s * 1.5, y, z) for z, y in P[::-1]] + [(s * 1.5, 0, 0)]; m.add(V, F + [f[::-1] for f in F], '5f8f9f')
    m.quad((1.5, 0, zt + 1), (-1.5, 0, zt + 1), (-1.5, yt, zt + 1), (1.5, yt, zt + 1), '5f8f9f'); [m.box((x, yt + .5, zt + .97), (.04, 1.0, .04), IR, 0) for x in (-1.45, 0, 1.45)]; m.box((0, yt + 1.0, zt + .97), (3.0, .04, .04), IR, 0)
@part
def funbox(m): c = '8d9498'; m.poly([(-2.6, 0), (-1.0, .55), (1.0, .55), (2.6, 0)], -.9, .9, c, True, True); m.box((0, .60, .85), (2.2, .10, .12), 'b8413c', .01); m.tube([(-1.2, .95, .0), (1.2, .95, .0)], .03, GAL, 6); [m.tube([(x, .5, 0), (x, .95, 0)], .025, GAL, 5) for x in (-1.0, 1.0)]
@part
def picnic(m): [m.box((0, .74, z), (1.7, .045, .13), W0, 0, '', 8) for z in np.linspace(-.30, .30, 5)]; [m.box((0, .44, s * .72 + q), (1.7, .045, .13), W0, 0, '', 8) for s in (-1, 1) for q in (-.07, .07)]; [(m.push(x, .37, s * .42, 0, s * 28), m.box((0, 0, 0), (.06, .84, .09), W1, 0, '', 8), m.pop()) for x in (-.6, .6) for s in (-1, 1)]; [m.box((x, .40, 0), (.06, .08, 1.6), W1, 0, '', 8) for x in (-.6, .6)]
@part
def noticeboard(m): [m.box((x, .95, 0), (.09, 1.9, .09), W1, 0, '', 8) for x in (-.62, .62)]; m.box((0, 1.35, 0), (1.15, .85, .08), '4a6b5a', .01); m.box((0, 1.33, -.045), (1.02, .70, .01), 'c9b48a', 0); q = np.random.default_rng(2); [m.box((x, y, -.055), (.20, .25, .004), c, 0) for x, y, c in ((-.35, 1.45, 'e9e6da'), (-.08, 1.42, '9fc0cf'), (.20, 1.47, 'e9d9a0'), (.38, 1.25, 'e9e6da'), (-.30, 1.16, 'd9a8a0'), (.05, 1.13, 'e9e6da'))]; m.push(0, 1.86, 0, 0, 0, 0); m.box((0, 0, 0), (1.45, .06, .32), '5a4a3a', 0, '', 8); m.pop()
@part
def scarecrow(m): m.box((0, .9, 0), (.06, 1.8, .06), W1, 0, '', 8); m.box((0, 1.30, 0), (1.4, .05, .05), W1, 0, '', 8); m.lathe([(.24, .72), (.22, 1.05), (.20, 1.35), (.07, 1.45)], '5f7f9a', 9); [m.tube([(s * .15, 1.32, 0), (s * .62, 1.28, 0)], .075, '5f7f9a', 6) for s in (-1, 1)]; m.ball((0, 1.60, 0), (.13, .15, .13), 'd9c08a', 8, 6); m.lathe([(.28, 1.68), (.14, 1.70), (.12, 1.88), (0, 1.90)], '8a6a4a', 10); [m.tube([(s * .62, 1.28, 0), (s * .78, 1.24 + q, q)], .008, 'e0c878', 3) for s in (-1, 1) for q in (-.06, 0, .06)]
@part
def polytunnel(m): n = 7; A = np.linspace(0, np.pi, n); w, h, d = 1.6, 2.1, 6.0; c = 'd3dbd8'; [m.quad((np.cos(A[i]) * w, np.sin(A[i]) * h, -d / 2), (np.cos(A[i]) * w, np.sin(A[i]) * h, d / 2), (np.cos(A[i + 1]) * w, np.sin(A[i + 1]) * h, d / 2), (np.cos(A[i + 1]) * w, np.sin(A[i + 1]) * h, -d / 2), sh(c, .95 + .02 * i)) for i in range(n - 1)]; [m.tube([(np.cos(a) * (w + .01), np.sin(a) * (h + .01), z) for a in A], .02, GAL, 4) for z in np.linspace(-d / 2, d / 2, 5)]; [m.poly([(np.cos(a) * w, np.sin(a) * h) for a in A], z, z + .02, sh(c, .92), True, True) for z in (-d / 2, d / 2)]; m.box((0, .9, -d / 2 - .02), (.9, 1.8, .03), W0, 0, '', 8)
def grave(m, k):
    m.kind = 9; c = ['a9a498', '95928a', 'b5ad9c'][k]
    if k == 0: a = np.linspace(0, np.pi, 8); m.poly([(-.32, 0), (.32, 0)] + [(np.cos(t) * .32, .70 + np.sin(t) * .28) for t in a], -.07, .07, c, True, True)
    if k == 1: m.box((0, .45, 0), (.55, .90, .11), c, .02); m.box((0, .07, 0), (.75, .14, .32), sh(c, .9), .01)
    if k == 2: m.box((0, .12, 0), (.60, .24, .40), sh(c, .9), .02); m.box((0, .75, 0), (.13, 1.05, .10), c, .01); m.box((0, .95, 0), (.52, .13, .10), c, .01)
    m.kind = 0
for _i, _n in enumerate(('grave_a', 'grave_b', 'grave_c')): K[_n] = (lambda k: lambda m: grave(m, k))(_i)
@part
def church(m): # little parish church, door in the tower towards -Z
    c = 'b3a98f'; m.kind = 9; r = '6a7076'; m.box((0, 3.0, 8.5), (7.6, 6.0, 13.0), c, 0, '-y'); m.box((0, 5.6, 0), (4.6, 11.2, 4.4), sh(c, 1.04), 0, '-y'); m.box((0, 11.3, 0), (5.0, .35, 4.8), sh(c, 1.1), .03); [m.box((x, 11.85, z), (.7, .8, .35) if abs(z) > 2 else (.35, .8, .7), sh(c, 1.05), .02) for x, z in ((-2.1, -2.2), (-.7, -2.2), (.7, -2.2), (2.1, -2.2), (-2.1, 2.2), (.0, 2.2), (2.1, 2.2), (-2.3, -.7), (-2.3, .8), (2.3, -.7), (2.3, .8))]
    m.kind = 3; [m.quad((s * 4.1, 5.8, 1.9 if s < 0 else 15.3), (s * 4.1, 5.8, 15.3 if s < 0 else 1.9), (0, 9.6, 15.3 if s < 0 else 1.9), (0, 9.6, 1.9 if s < 0 else 15.3), r, [(0, 0), (13, 0), (13, 5.6), (0, 5.6)]) for s in (1, -1)]; m.kind = 9; m.add([(3.8, 6.0, 15.0), (-3.8, 6.0, 15.0), (0, 9.5, 15.0)], [(0, 1, 2)], c); [m.box((s * 4.0, 2.4, z), (.6, 4.8, .8), sh(c, .95), .03) for s in (-1, 1) for z in (3.4, 6.8, 10.2, 13.8)]
    a = np.linspace(0, np.pi, 7); arch = lambda w, y0, y1: [(-w, y0), (w, y0)] + [(np.cos(t) * w, y1 + np.sin(t) * w * 1.35) for t in a]
    m.kind = 9; m.poly(arch(.95, 0, 2.0), -2.30, -2.2, sh(c, 1.12)); m.kind = 8; m.poly(arch(.72, 0, 1.95), -2.34, -2.3, '5a4030'); m.kind = 0; [(m.push(0, 0, 0, ry), m.poly(arch(.45, 7.6, 9.0), -2.32 if ry in (0, 180) else -2.42, -2.2, '3b4148'), m.pop()) for ry in (0, 90, 180, 270)]
    for s in (-1, 1): [(m.push(0, 0, z, 90 * s), m.poly(arch(.55, 1.9, 3.7), -3.84, -3.78, '4a6a86'), [m.box((x, 2.9, -3.86), (.05, 2.4, .03), 'cfc6ae', 0, '', 9) for x in (0,)], [m.ball((x, y, -3.85), (.16, .16, .01), k_, 6, 3) for x, y, k_ in ((-.25, 2.5, 'b8604a'), (.25, 2.9, 'd9b04a'), (-.25, 3.3, '5f9f8a'), (.22, 3.7, '9a6fae'))], m.pop()) for z in (5.1, 8.5, 12.0)]
    m.kind = 11; m.aux = .5; m.lathe([(.55, 0), (.55, .04), (0, .05)], 'efe8d2', 16, (0, 6.2, -2.22), True, 2); m.kind = 0; m.aux = 0; m.box((0, 6.35, -2.29), (.05, .36, .02), '2b2d30', 0); m.box((.12, 6.18, -2.29), (.28, .05, .02), '2b2d30', 0)
@part
def lychgate(m): [m.box((x, 1.1, z), (.18, 2.2, .18), W1, 0, '', 8) for x in (-1.1, 1.1) for z in (-.6, .6)]; m.box((0, 2.2, 0), (2.6, .16, 1.5), W1, 0, '', 8); m.kind = 3; [m.quad((s * 1.6, 2.2, -1.0 if s < 0 else 1.0), (s * 1.6, 2.2, 1.0 if s < 0 else -1.0), (0, 3.4, 1.0 if s < 0 else -1.0), (0, 3.4, -1.0 if s < 0 else 1.0), '6a5a50', [(0, 0), (2, 0), (2, 2), (0, 2)]) for s in (1, -1)]; m.kind = 8; [m.add([(-1.5, 2.25, z), (1.5, 2.25, z), (0, 3.36, z)], [(0, 1, 2), (0, 2, 1)], W0) for z in (-.95, .95)]; m.kind = 9; [m.box((x, .35, 0), (.35, .7, 1.5), 'a9a498', .02) for x in (-1.1, 1.1)]
@part
def statue(m): m.kind = 9; m.box((0, .15, 0), (2.4, .30, 2.4), 'b9b0a0', .03); m.box((0, .45, 0), (1.8, .30, 1.8), 'c1b8a8', .03); m.box((0, 1.35, 0), (1.1, 1.5, 1.1), 'c9c0b0', .04); m.box((0, 2.15, 0), (1.35, .15, 1.35), 'c1b8a8', .03); m.kind = 0; c = '5f7f74'; m.lathe([(.30, 2.2), (.32, 2.5), (.24, 3.1), (.30, 3.5), (.12, 3.72), (.08, 3.8)], c, 10); m.ball((0, 3.95, 0), (.15, .19, .16), c, 9, 7); m.lathe([(.26, 4.05), (.17, 4.07), (.17, 4.24), (0, 4.26)], c, 10); m.tube([(.26, 3.45, 0), (.45, 3.1, -.15), (.62, 3.5, -.35)], .075, c, 6); m.tube([(-.26, 3.45, 0), (-.40, 3.05, 0), (-.28, 2.75, -.1)], .075, c, 6); m.box((0, 1.35, -.56), (.7, .5, .02), 'b99a50', .01)
@part
def fountain(m): m.kind = 9; m.lathe([(2.0, 0), (2.05, .40), (2.12, .44), (2.12, .54), (1.85, .55), (1.82, .30), (0, .30)], 'c1b8a8', 20); m.lathe([(.35, .3), (.22, .5), (.18, 1.1), (.75, 1.35), (.80, 1.42), (.70, 1.42), (.2, 1.32), (.12, 1.8), (0, 1.85)], 'c9c0b0', 14); m.kind = 0; m.lathe([(1.83, .46), (0, .46)], '8fc0cf', 20); m.lathe([(.70, 1.40), (0, 1.40)], '9fcad6', 14); [m.tube([(0, 1.8, 0), (np.cos(a) * .3, 2.1, np.sin(a) * .3), (np.cos(a) * .6, 1.42, np.sin(a) * .6)], .014, 'dcebef', 3) for a in np.arange(8) * .785]
@part
def tennisnet(m): [m.lathe([(.05, 0), (.05, 1.1)], '3e5b52', 7, (x, 0, 0)) for x in (-5.4, 5.4)]; m.box((0, .92, 0), (10.8, .07, .03), 'eceae2', 0); [m.box((x, .47, 0), (.012, .86, .01), '4d5358', 0, '+y -y') for x in np.linspace(-5.3, 5.3, 54)]; [m.box((0, y, 0), (10.8, .012, .01), '4d5358', 0) for y in np.linspace(.08, .8, 6)]
@part
def stall(m): c = ['5f86a6', 'e6e3d8']; [m.tube([(x, 0, z), (x, 2.2 + .25 * (z > 0), z)], .03, 'd9d8d0', 5) for x in (-1.3, 1.3) for z in (-.7, .7)]; n = 8; [m.quad((-1.5 + 3 * i / n, 2.15, -1.1), (-1.5 + 3 * (i + 1) / n, 2.15, -1.1), (-1.5 + 3 * (i + 1) / n, 2.5, .8), (-1.5 + 3 * i / n, 2.5, .8), c[i % 2]) or m.quad((-1.5 + 3 * i / n, 1.95, -1.11), (-1.5 + 3 * (i + 1) / n, 1.95, -1.11), (-1.5 + 3 * (i + 1) / n, 2.16, -1.1), (-1.5 + 3 * i / n, 2.16, -1.1), c[i % 2]) for i in range(n)]; m.box((0, .45, -.3), (2.7, .90, .9), W0, 0, '', 8); [crate(m, -.95 + i * .63, .90, -.35, .56, .7, [['c9694c', 'd99a3e'], ['8fae5a', '7d9f4c'], ['d9c06a', 'c98a4a'], ['b0a0b8', '7f5f86']][i], 60 + i) for i in range(4)]
@part
def veg(m): # one allotment row, 3 m
    m.box((0, .05, 0), (3.2, .12, .55), '6a5240', .03, '-y'); [leafy(m, (x, .18, 0), .15, ['6f9f56', '87b060', '5c8a4c'], 4, int(x * 10) + 30) for x in np.linspace(-1.4, 1.4, 7)]
@part
def veg_b(m): m.box((0, .05, 0), (3.2, .12, .55), '6a5240', .03, '-y'); [(m.tube([(x, .1, 0), (x + .02, .55, .02)], .010, '6f8f4a', 3), leafy(m, (x, .48, 0), .11, ['5f9150', '7faf62'], 3, int(x * 10) + 70)) for x in np.linspace(-1.4, 1.4, 8)]; q = np.random.default_rng(4); [m.ball((q.uniform(-1.4, 1.4), q.uniform(.25, .5), q.uniform(-.12, .12)), .045, ['c9453a', 'd98a3a'][i % 2], 5, 3) for i in range(10)]
for _n, _c in (('garage2', 'a4a79f'), ('garage3', '5f7f6a'), ('garage4', '9a5a50')): K[_n] = (lambda c: lambda m: garage(m, c))(_c)
def make(n):
    m = Mesh(sum(map(ord, n))); K[n](m); g = Mesh(1); return n, {sf + '0': d for sf, d in finish(m, g, 0).items()}
# ------------------------------------------------------------------ things people bring with them
@part
def yogamat(m): m.box((0, .008, 0), (.62, .014, 1.80), '4a8fa8', 0); m.box((0, .017, -.70), (.62, .004, .03), 'dfe9ec', 0)
@part
def yogamat_b(m): m.box((0, .008, 0), (.62, .014, 1.80), 'b0708a', 0); m.box((0, .017, -.70), (.62, .004, .03), 'f0e2e6', 0)
@part
def easel(m): [m.tube([(x, 0, z), (0, 1.62, .04)], .016, W1, 5) for x, z in ((-.34, -.10), (.34, -.10), (0, .55))]; m.box((0, .78, -.07), (.62, .04, .07), W1, 0, '', 8); m.push(0, 1.12, -.075, 0, -8); m.box((0, 0, 0), (.62, .48, .025), 'f4f1e8', 0); m.box((0, .11, -.016), (.56, .20, .004), 'a9cfdf', 0); m.box((0, -.07, -.016), (.56, .16, .004), '3f78a0', 0); m.box((-.06, .02, -.019), (.16, .03, .004), 'f4f1e8', 0); m.quad((-.10, .04, -.019), (.04, .04, -.019), (.0, .15, -.019), (-.02, .15, -.019), 'c9564a'); m.pop()
@part
def stool(m): m.lathe([(0, .44), (.17, .44), (.17, .47), (0, .47)], W0, 10); [m.tube([(np.cos(a) * .15, 0, np.sin(a) * .15), (np.cos(a) * .10, .45, np.sin(a) * .10)], .014, W1, 5) for a in (.5, 2.6, 4.7)]
@part
def tackle(m): m.box((0, .13, 0), (.42, .24, .24), '3f6f5a', .015); m.box((0, .265, 0), (.43, .03, .25), '2f5646', 0); m.box((0, .15, -.125), (.08, .05, .01), GAL, 0); m.lathe([(.10, 0), (.135, .26), (.145, .27)], 'd9ddd8', 11, (.42, 0, .05)); m.lathe([(.13, .20), (0, .20)][::-1], '7fa8b4', 11, (.42, 0, .05))
@part
def amp(m): m.box((0, .26, 0), (.46, .50, .28), '2b2d33', .02); m.box((0, .22, -.142), (.40, .36, .008), '4a4d55', 0); m.box((0, .46, -.143), (.40, .06, .008), 'c9b48a', 0); [m.lathe([(0, 0), (.012, 0), (.012, .012), (0, .012)], 'e9e6da', 6, (x, .455, -.155)) for x in (-.12, -.04, .04, .12)]; m.box((.62, .035, -.30), (.95, .07, .32), '3a2f2a', .02); m.box((.62, .072, -.30), (.88, .006, .26), 'a34a4a', 0); q = np.random.default_rng(3); [m.lathe([(0, 0), (.014, 0), (.014, .004), (0, .004)], ['d9b23a', 'c9ced2'][i % 2], 6, (.62 + q.uniform(-.3, .3), .076, -.30 + q.uniform(-.1, .1))) for i in range(12)]
@part
def radio(m): m.box((0, .12, 0), (.36, .20, .10), 'b5533f', .02); [m.lathe([(0, -.056), (.07, -.056), (.07, -.05), (0, -.05)], '2b2d33', 10, (x, .11, 0), True, 0) for x in ()]; m.box((-.10, .11, -.053), (.13, .13, .006), '2b2d33', 0); m.box((.09, .15, -.053), (.13, .04, .006), 'e9e2cf', 0); m.tube([(.15, .22, 0), (.24, .52, .03)], .003, GAL, 3)
@part
def roadworks(m): [m.box((x, .50, -1.0), (.05, 1.0, .05), 'd9d4c8', 0) for x in (-1.0, 1.0)]; m.box((0, .82, -1.0), (2.1, .20, .03), 'd9472f', 0); [m.quad((-.95 + i * .5, .72, -1.018), (-.72 + i * .5, .72, -1.018), (-.60 + i * .5, .92, -1.018), (-.83 + i * .5, .92, -1.018), 'f4f1e8') for i in range(4)]; [m.box((x, .03, -1.0), (.30, .06, .45), '2b2d33', .01) for x in (-1.0, 1.0)]; m.box((0, .012, .35), (1.7, .02, 1.1), '4a4038', 0); leafless = np.random.default_rng(5); [m.ball((1.35 + leafless.uniform(-.35, .35), leafless.uniform(.03, .22), .5 + leafless.uniform(-.35, .35)), leafless.uniform(.08, .20), ['6b5a48', '7a6853', '5c4d3e'][i % 3], 6, 4) for i in range(14)]
@part
def soapbox(m): m.box((0, .15, 0), (.62, .30, .46), 'b58a58', 0, '', 8); m.push(.75, 0, .1, 12); m.box((0, .75, 0), (.05, 1.5, .05), W1, 0, '', 8); m.box((0, 1.42, -.03), (.86, .62, .03), 'f2efe4', 0); [m.box((0, 1.58 - i * .15, -.048), (w, .07, .004), c, 0) for i, (w, c) in enumerate(((.66, 'b8302f'), (.54, '1f2430'), (.70, '1f2430')))]; m.pop()
# ------------------------------------------------------------------ the park
BL = ['c98ab0', 'e4c04a', '7f9fd0', 'efeadd', 'c9503f', 'a878c0']
def blooms(m, P, cols, seed, r=.055): # flower heads sat on the leaves
    q = np.random.default_rng(seed)
    kd, ax = m.kind, m.aux; m.kind = 7; m.aux = 1.; [bloom(m, (x + q.uniform(-.05, .05), y + q.uniform(-.01, .05), z + q.uniform(-.05, .05)), (q.normal(0, .35), 1, q.normal(0, .35) - .35), r * q.uniform(.9, 1.35), cols[i % len(cols)]) for i, (x, y, z) in enumerate(P)]; m.kind, m.aux = kd, ax
@part
def bandstand(m):
    A = np.arange(8) * np.pi / 4 + np.pi / 8; R = lambda r, y: [(np.cos(a) * r, y, np.sin(a) * r) for a in A]
    m.kind = 9; m.lathe([(5.2, 0), (5.2, .18), (4.8, .18), (4.8, .36), (4.45, .36), (4.45, .54), (0, .54)], 'c9c0ae', 8, (0, 0, 0), False); m.kind = 0; ir = 'e6e8e4'; bl = '2f6f8a'
    for a in A:
        x, z = np.cos(a) * 4.0, np.sin(a) * 4.0; m.lathe([(.13, .54), (.13, .72), (.07, .80), (.055, 2.9), (.10, 2.98), (.12, 3.2)], bl, 9, (x, 0, z))
        for s in (-1, 1): t = np.array([-np.sin(a), 0, np.cos(a)]) * s; m.tube([(x, 2.45, z), np.array([x, 2.72, z]) + t * .16, np.array([x, 3.05, z]) + t * .55, np.array([x, 3.14, z]) + t * .85], .024, ir, 5)
    for i in range(8):
        a, b = A[i], A[(i + 1) % 8]; p, q = np.array([np.cos(a) * 4.0, 0, np.sin(a) * 4.0]), np.array([np.cos(b) * 4.0, 0, np.sin(b) * 4.0]); m.tube([p + [0, 3.2, 0], q + [0, 3.2, 0]], .06, ir, 5)
        if i != 1: # open where the steps are
            [m.tube([p + [0, y, 0], q + [0, y, 0]], .025, bl, 5) for y in (.70, 1.44)]; [m.tube([p + (q - p) * k + [0, .70, 0], p + (q - p) * k + [0, 1.44, 0]], .012, bl, 4) for k in np.linspace(.07, .93, 13)]
        m.poly([(0, 0), (0, 0), (0, 0)], 0, 0, ir) if False else None
    m.kind = 3; m.lathe([(4.75, 3.22), (3.1, 3.95), (1.35, 4.42)], '5d7485', 8, (0, 0, 0), False); m.kind = 0; m.lathe([(0, 3.18), (4.6, 3.18), (4.75, 3.20), (4.78, 3.30), (4.70, 3.30)], ir, 8, (0, 0, 0), False); m.lathe([(1.30, 4.40), (1.22, 4.85)], ir, 8, (0, 0, 0), False); m.kind = 3; m.lathe([(1.55, 4.84), (0, 5.74)], '5d7485', 8, (0, 0, 0), False); m.kind = 0; m.lathe([(.05, 5.72), (.10, 5.92), (.04, 6.02), (.02, 6.45), (0, 6.5)], 'd8b45a', 8)
@part
def bed_round(m):
    m.kind = 9; m.lathe([(2.3, 0), (2.3, .16), (2.12, .19), (2.10, .10)], 'b9ae9c', 26); m.kind = 0; m.lathe([(2.12, .10), (1.2, .26), (0, .34)], '54402f', 18); q = np.random.default_rng(3)
    for r, n, c in ((1.85, 22, 0), (1.35, 15, 1), (.85, 9, 2)):
        for i in range(n): a = i * 2 * np.pi / n + c; y = .20 + (2.1 - r) * .14; leafy(m, (np.cos(a) * r, y + .07, np.sin(a) * r), .27, ['5f9150', '4c7a42', '6fa055'], 3, i + c * 50, (1, .55, 1))
        blooms(m, [(np.cos(a) * r, .40 + (2.1 - r) * .14, np.sin(a) * r) for a in np.arange(n * 2) * np.pi / n], [BL[[4, 1, 0][c]], BL[[3, 1, 5][c]]], c, .07)
    leafy(m, (0, .75, 0), .42, ['4c7a42', '5f9150'], 9, 77, (1, 1.2, 1)); blooms(m, [(np.cos(a) * .36, .8 + .25 * np.sin(a * 3), np.sin(a) * .36) for a in np.arange(12) * np.pi / 6], ['efeadd', 'c98ab0'], 9, .075)
@part
def bed_long(m): # 4 m border
    m.kind = 9; m.box((0, .06, 0), (4.0, .12, 1.4), 'b9ae9c', .02); m.kind = 0; m.box((0, .13, 0), (3.8, .06, 1.2), '54402f', 0); q = np.random.default_rng(6)
    for i in range(16): x = -1.75 + (i % 8) * .5; z = -.30 if i < 8 else .28; leafy(m, (x, .28 if i < 8 else .42, z), .34, ['5f9150', '4c7a42', '7aa65a'], 5, i, (1, .8, .8))
    blooms(m, [(q.uniform(-1.8, 1.8), .46, q.uniform(-.55, -.1)) for _ in range(26)], [BL[2], BL[3]], 1, .055); blooms(m, [(q.uniform(-1.8, 1.8), .70, q.uniform(.08, .5)) for _ in range(24)], [BL[0], BL[5], BL[1]], 2, .075)
@part
def hedge(m): # clipped, 2 m a piece
    m.kind = 7; m.box((0, .46, 0), (2.06, .90, .52), '47743f', .08); q = np.random.default_rng(4); [m.ball((q.uniform(-.95, .95), q.uniform(.25, .92), s * .22), q.uniform(.12, .19), ['4c7a42', '5f9150', '426b3b'][i % 3], 5, 4) for i, s in enumerate([-1, 1] * 9)]; m.kind = 0
@part
def topiary(m): m.kind = 9; m.lathe([(.30, 0), (.36, .42), (.40, .46), (.34, .46), (.32, .40), (0, .40)], 'b9ae9c', 12); m.kind = 8; m.tube([(0, .4, 0), (0, .95, 0)], .035, W1, 5); m.kind = 7; m.ball((0, 1.22, 0), .40, '47743f', 10, 8); leafy(m, (0, 1.22, 0), .30, ['4c7a42', '5f9150'], 9, 3); m.kind = 0
def cloth(m, c0, c1):
    n = 6; [m.box((-.85 + (i + .5) * 1.7 / n, .012 + .001 * ((i + j) % 2), -.70 + (j + .5) * 1.4 / n), (1.7 / n, .012, 1.4 / n), c0 if (i + j) % 2 else c1, 0) for i in range(n) for j in range(n)]
    m.box((.52, .14, .34), (.46, .24, .30), 'b98d58', .03, '', 8); m.push(.52, .30, .49, 0, 52); m.box((0, 0, -.14), (.46, .03, .30), 'a87c4a', .01, '', 8); m.pop(); m.tube([(.36, .26, .2), (.40, .40, .2), (.64, .40, .2), (.68, .26, .2)], .012, '8f6a3e', 5)
    [m.lathe([(0, .022), (.10, .022), (.12, .035)], 'f1efe6', 12, (x, 0, z)) for x, z in ((-.25, .1), (.05, -.30), (-.05, .42))]; m.box((-.25, .05, .1), (.10, .05, .08), 'd9b06a', .01); m.lathe([(.035, .02), (.035, .20), (.014, .26), (.014, .31), (0, .31)], '3f6f5a', 9, (.20, 0, .12)); [m.lathe([(.022, .02), (.028, .12)], c, 8, (x, 0, z)) for x, z, c in ((-.42, .22, 'c9604a'), (.0, .18, '5f9ab8'))]; [m.ball((-.05 + i * .06, .055, .42 + (i % 2) * .05), .032, 'c9403f', 6, 5) for i in range(3)]
@part
def rug(m): cloth(m, 'c4483f', 'f1ece0')
@part
def rug_b(m): cloth(m, '3f7f9f', 'eef0ec')
@part
def teahut(m): # hatch faces -Z
    c, d = '8fb7c4', 'f1efe6'; m.box((0, .06, 0), (3.6, .12, 2.7), 'b5ad9f', 0, '-y', 9)
    m.box((0, 1.27, 1.2), (3.3, 2.3, .06), c, 0); [m.box((s * 1.65, 1.27, 0), (.06, 2.3, 2.4), c, 0) for s in (-1, 1)]; m.box((0, .57, -1.2), (3.3, .90, .06), c, 0); m.box((0, 2.26, -1.2), (3.3, .32, .06), c, 0); [m.box((s * 1.42, 1.5, -1.2), (.46, 1.3, .06), c, 0) for s in (-1, 1)]
    for i in range(1, 12): y = .12 + i * .19; ln = sh(c, .80); m.quad((1.62, y, 1.2315), (-1.62, y, 1.2315), (-1.62, y + .014, 1.2315), (1.62, y + .014, 1.2315), ln); m.quad((1.62, y, -1.2315), (-1.62, y, -1.2315), (-1.62, y + .014, -1.2315), (1.62, y + .014, -1.2315), ln) if y < 1.0 else None; m.quad((-1.62, y, 1.2315), (1.62, y, 1.2315), (1.62, y + .014, 1.2315), (-1.62, y + .014, 1.2315), ln); [m.quad(*[(s * 1.6815, y, -1.17), (s * 1.6815, y, 1.17), (s * 1.6815, y + .014, 1.17), (s * 1.6815, y + .014, -1.17)][::o], ln) for s in (-1, 1) for o in (1, -1)]
    [m.box((x, 1.24, z), (.10, 2.3, .10), d, .01) for x in (-1.65, 1.65) for z in (-1.2, 1.2)]; m.box((0, 1.05, -1.30), (2.6, .06, .46), 'c49a6a', .01, '', 8); m.box((0, 1.5, .2), (3.0, 1.0, .04), '4a4038', 0); [m.box((0, y, .1), (2.6, .03, .22), W0, 0, '', 8) for y in (1.35, 1.72)]; q = np.random.default_rng(8); [m.lathe([(.035, 0), (.045, .10), (.045, .12)], ['efeadd', 'c9604a', '5f9ab8', 'e4c04a'][i % 4], 8, (-1.2 + (i % 10) * .26, 1.365 + .37 * (i // 10), .08)) for i in range(20)]
    m.lathe([(.16, 0), (.16, .36), (.10, .42), (0, .44)], 'b9bfc4', 12, (.8, 1.08, -1.15)); m.lathe([(.12, 0), (.14, .05), (.13, .10), (0, .13)], 'c98a5a', 10, (-.5, 1.08, -1.3)); m.lathe([(.14, 0), (.13, .02), (.13, .20), (.0, .24)], 'd6e3e6', 12, (-.9, 1.08, -1.3))
    n = 9; [m.quad((-1.7 + 3.4 * i / n, 2.02, -2.15), (-1.7 + 3.4 * (i + 1) / n, 2.02, -2.15), (-1.7 + 3.4 * (i + 1) / n, 2.50, -1.2), (-1.7 + 3.4 * i / n, 2.50, -1.2), ['2f6f8a', 'f1efe6'][i % 2]) or m.quad((-1.7 + 3.4 * (i + 1) / n, 2.01, -2.15), (-1.7 + 3.4 * i / n, 2.01, -2.15), (-1.7 + 3.4 * i / n, 2.49, -1.2), (-1.7 + 3.4 * (i + 1) / n, 2.49, -1.2), sh(['2f6f8a', 'f1efe6'][i % 2], .7)) for i in range(n)]; [m.quad((-1.7 + 3.4 * i / n, 1.84, -2.16), (-1.7 + 3.4 * (i + 1) / n, 1.84, -2.16), (-1.7 + 3.4 * (i + 1) / n, 2.03, -2.15), (-1.7 + 3.4 * i / n, 2.03, -2.15), ['2f6f8a', 'f1efe6'][i % 2]) for i in range(n)]; [m.tube([(s * 1.6, 1.95, -2.1), (s * 1.6, 1.3, -1.22)], .018, d, 5) for s in (-1, 1)]
    m.kind = 3; [m.push(0, 2.86, s * .68, 0, s * 26) or m.box((0, 0, 0), (3.9, .06, 1.62), '5d7485', 0) or m.pop() for s in (-1, 1)] if False else None
    for s in (-1, 1): m.push(0, 2.80, s * .72, 0, s * 25); m.box((0, 0, 0), (3.9, .07, 1.72), '5d7485', .01); m.pop()
    m.kind = 0; [m.poly([(-1.62, 2.42), (1.62, 2.42), (0, 3.1)], 0, .01, c, False) if False else m.quad((s * 1.66, 2.42, s * -1.2), (s * 1.66, 2.42, s * 1.2), (s * 1.66, 3.08, s * .05), (s * 1.66, 3.08, s * -.05), c) for s in (1, -1)]; m.box((0, 3.16, 0), (3.95, .07, .16), 'e6e8e4', .01)
    m.box((0, 2.72, -1.62), (1.7, .46, .06), '1f3a4a', .02); m.lathe([(.14, 0), (.16, .02), (.17, .20), (.15, .20)], 'f1efe6', 12, (-.45, 2.60, -1.68)); m.tube([(-.29, 2.76, -1.68), (-.20, 2.74, -1.68), (-.20, 2.66, -1.68), (-.30, 2.64, -1.68)], .016, 'f1efe6', 5); [m.box((.28, 2.80 - i * .11, -1.655), (w, .05, .01), 'f1efe6', 0) for i, w in enumerate((.62, .48))]
@part
def cafeset(m): m.lathe([(.36, .70), (.36, .73), (0, .73)], 'e6e8e4', 16); m.tube([(0, .02, 0), (0, .70, 0)], .025, IR, 6); m.lathe([(.22, 0), (.20, .03), (0, .04)], IR, 12); m.lathe([(.035, .73), (.045, .81)], 'efeadd', 8, (.12, 0, .05)); [(m.push(np.sin(a) * .72, 0, np.cos(a) * .72, np.degrees(a)), m.box((0, .45, 0), (.38, .03, .38), '2f6f8a', .01), m.tube([(-.17, .45, .17), (-.17, .86, .23), (.17, .86, .23), (.17, .45, .17)], .013, IR, 5), m.box((0, .72, .21), (.34, .12, .02), '2f6f8a', 0), [m.tube([(x, .45, z), (x * 1.1, 0, z * 1.1)], .012, IR, 4) for x in (-.16, .16) for z in (-.16, .16)], m.pop()) for a in (.4, 3.4)]
@part
def jetty(m): [m.box((0, .34, -2.6 + i * .27), (1.7, .05, .25), sh(W0, .92 + .05 * (i % 3)), 0, '', 8) for i in range(20)]; [m.lathe([(.07, -.5), (.07, .82), (.05, .86), (0, .86)], W1, 8, (x, 0, z)) for x in (-.88, .88) for z in (-2.5, -.6, 1.2)]; [m.tube([(x, .74, -2.5), (x, .60, -1.55), (x, .74, -.6), (x, .60, .3), (x, .74, 1.2)], .018, 'd9d0b8', 5) for x in (-.88, .88)]
@part
def swanboat(m): # pedal boat, bow -Z
    c = 'f3f2ea'; m.lathe([(.0, -.15), (.55, -.12), (.80, .15), (.86, .42), (.78, .46), (.70, .30), (0, .22)], c, 16); m.push(0, 0, .55, 0, 0, 0); m.lathe([(0, -.12), (.50, -.10), (.72, .15), (.78, .48), (.70, .50), (.60, .28), (0, .22)], c, 14); m.pop(); [m.push(s * .74, .50, .45, s * 6, -14) and None for s in ()]
    for s in (-1, 1): m.ball((s * .80, .56, .55), (.13, .34, .74), c, 9, 7); [m.ball((s * .86, .66 - i * .13, .95 + i * .06), (.08, .10, .40), sh(c, .93), 7, 5) for i in range(3)]
    m.tube([(0, .35, -.62), (0, .85, -.98), (0, 1.35, -.86), (0, 1.72, -.78), (0, 1.86, -.98)], .125, c, 9); m.ball((0, 1.86, -1.02), (.15, .14, .20), c, 9, 7); m.lathe([(.075, 0), (.05, .14), (0, .22)], 'd98a3a', 7, (0, 1.80, -1.16)) if False else m.ball((0, 1.81, -1.24), (.06, .045, .14), 'd98a3a', 7, 5); m.ball((0, 1.88, -1.14), (.08, .05, .08), '1f2226', 7, 5); m.box((0, .52, .30), (1.0, .08, .40), '2f6f8a', .03); m.box((0, .78, .56), (1.0, .46, .08), '2f6f8a', .03); m.tube([(0, .4, -.35), (0, .82, -.30), (0, .86, -.18)], .02, GAL, 5)
@part
def reeds(m):
    q = np.random.default_rng(11); cs = ['6f9a52', '5f8a48', '83a85e']
    for i in range(30): x, z = q.normal(0, .42), q.normal(0, .26); h = q.uniform(.7, 1.5); lx, lz = q.uniform(-.22, .22), q.uniform(-.22, .22); w = .022; [m.quad(*(np.array([(x - w * a, -.05, z - w * b), (x + w * a, -.05, z + w * b), (x + lx * .5 + w * .6 * a, h * .7, z + lz * .5 + w * .6 * b), (x + lx, h, z + lz)])[::o]), cs[i % 3]) for a, b in ((.9, .5),) for o in (1, -1)]
    for i in range(7): x, z = q.normal(0, .32), q.normal(0, .2); h = q.uniform(1.0, 1.4); m.tube([(x, 0, z), (x + .04, h, z)], .008, '7a8a4a', 4); m.lathe([(0, h), (.028, h + .02), (.028, h + .20), (0, h + .22)], '6a4630', 6, (x + .04, 0, z))
@part
def boulders(m): m.kind = 9; [m.ball((x, y, z), (rx, ry, rz), c, 7, 5) for x, y, z, rx, ry, rz, c in ((0, .06, 0, .46, .28, .36, 'a39d92'), (.58, .02, .16, .30, .18, .26, 'b3ac9f'), (-.50, .0, .22, .26, .16, .22, '948e84'), (.20, .0, -.38, .20, .12, .17, 'b3ac9f'))]
@part
def rosearch(m): [m.tube([(x, 0, z), (x, 1.9, z), (x * .72, 2.35, z), (0, 2.55, z), (-x * .72, 2.35, z), (-x, 1.9, z), (-x, 0, z)], .025, 'e6e8e4', 5) for x in (1.05,) for z in (-.28, .28)]; [m.box((s * 1.05, .3 + i * .32, 0), (.02, .02, .56), 'e6e8e4', 0) for s in (-1, 1) for i in range(6)]; q = np.random.default_rng(2); T = [(-1.05, .5), (-1.08, 1.0), (-1.05, 1.5), (-1.0, 1.95), (-.72, 2.38), (-.3, 2.55), (.2, 2.58), (.62, 2.44), (.98, 2.05), (1.06, 1.6), (1.08, 1.1), (1.05, .6)]; [leafy(m, (x, y, 0), .28, ['4c7a42', '5f9150'], 4, i) for i, (x, y) in enumerate(T)]; blooms(m, [(x * 1.02 + q.uniform(-.2, .2), y + q.uniform(-.15, .2), s * .26) for x, y in T for s in (-1, 1)], ['d9708a', 'f0d9de', 'c9405a'], 3, .07)
@part
def duckhouse(m): m.box((0, .05, 0), (1.3, .10, 1.0), W1, 0, '', 8); m.box((0, .34, 0), (.66, .48, .56), 'a8744e', .01, '', 8); m.box((0, .28, -.285), (.24, .30, .01), '1d1f22', 0); [(m.push(0, .70, s * .20, 0, s * 32), m.box((0, 0, 0), (.80, .035, .50), '5d7485', 0), m.pop()) for s in (-1, 1)]; [m.quad((s * .33, .57, s * -.28), (s * .33, .57, s * .28), (s * .33, .80, 0), (s * .33, .80, 0), 'a8744e') for s in (1, -1)]
# ------------------------------------------------------------------ the beach
SA = 'e6c98a'
def breaker(m, c0, c1, n=4, sag=.06): # windbreak: striped canvas between posts, 1.3 m a bay, standing in a shallow curve
    P = [(-.65 * n + i * 1.3, .55 * ((i - n / 2) / (n / 2)) ** 2) for i in range(n + 1)]
    [m.tube([(x, -.2, z), (x, 1.18, z)], .016, W0, 5) for x, z in P]
    for i in range(n):
        (x0, z0), (x1, z1) = P[i], P[i + 1]
        for k in range(5):
            a, b = k / 5, (k + 1) / 5; y = lambda t: 1.10 - sag * 4 * t * (1 - t); q = [(x0 + (x1 - x0) * a, .08, z0 + (z1 - z0) * a), (x0 + (x1 - x0) * b, .08, z0 + (z1 - z0) * b), (x0 + (x1 - x0) * b, y(b), z0 + (z1 - z0) * b), (x0 + (x1 - x0) * a, y(a), z0 + (z1 - z0) * a)]; c = [c0, c1][k % 2]; m.quad(*q, c); m.quad(*q[::-1], sh(c, .92))
def towel(m, x, z, a, c0, c1): m.push(x, .012, z, a); [m.box((0, 0, -.8 + i * .2), (.82, .014, .2), c0 if i % 3 else c1, 0) for i in range(9)]; m.pop()
def brolly(m, x, z, c0, c1, tilt=10, r=1.15):
    m.push(x, 0, z, 0, tilt); m.tube([(0, -.2, 0), (0, 2.15, 0)], .02, 'e9e9e4', 6); n = 12
    for i in range(n):
        a, b = i * 2 * np.pi / n, (i + 1) * 2 * np.pi / n; p, q = (np.cos(a) * r, 1.78, np.sin(a) * r), (np.cos(b) * r, 1.78, np.sin(b) * r); pm, qm = (np.cos(a) * r * .55, 2.06, np.sin(a) * r * .55), (np.cos(b) * r * .55, 2.06, np.sin(b) * r * .55); c = [c0, c1][i // 1 % 2]
        for o in (1, -1): cc = c if o > 0 else sh(c, .8); m.quad(*[pm, qm, q, p][::o], cc); m.add([(0, 2.16, 0), qm, pm][::o], [(0, 1, 2)], cc)
    m.ball((0, 2.18, 0), .03, c0, 6, 4); m.pop()
def bucket(m, x, z, c): m.lathe([(.075, 0), (.11, .20), (.12, .205)], c, 11, (x, 0, z)); m.lathe([(.10, .17), (0, .17)], SA, 11, (x, 0, z)); m.tube([(x - .11, .2, z), (x, .33, z), (x + .11, .2, z)], .006, 'f1efe6', 4)
def coolbox(m, x, z, a=0): m.push(x, 0, z, a); m.box((0, .16, 0), (.46, .30, .28), '2f8fb0', .02); m.box((0, .335, 0), (.48, .06, .30), 'f1efe6', .015); m.tube([(-.22, .30, 0), (-.2, .46, 0), (.2, .46, 0), (.22, .30, 0)], .012, 'f1efe6', 5); m.pop()
def deckchair(m, x, z, a, c0, c1):
    m.push(x, 0, z, a); [m.tube([(s * .28, 0, .52), (s * .28, .98, -.0 + .42 - .95 + .9)], .018, W0, 5) if False else m.box((0, 0, 0), (.001, .001, .001), W0, 0) for s in ()]
    for s in (-1, 1): m.tube([(s * .30, .02, -.46), (s * .30, 1.02, .46)], .02, W0, 5); m.tube([(s * .26, .02, .50), (s * .26, .50, -.40)], .02, W0, 5)
    m.tube([(-.30, 1.02, .46), (.30, 1.02, .46)], .018, W0, 5); m.tube([(-.26, .50, -.40), (.26, .50, -.40)], .018, W0, 5); C = [(1.0, .45), (.72, .30), (.42, .14), (.30, -.02), (.34, -.22), (.48, -.39)]
    for i in range(5):
        for k in range(4): x0, x1 = -.24 + k * .12, -.12 + k * .12; q = [(x0, C[i][0], C[i][1]), (x1, C[i][0], C[i][1]), (x1, C[i + 1][0], C[i + 1][1]), (x0, C[i + 1][0], C[i + 1][1])]; c = [c0, c1][k % 2]; m.quad(*q, c); m.quad(*q[::-1], sh(c, .9))
    m.pop()
@part
def camp_a(m): m.push(0, 0, 1.3); breaker(m, 'd8573f', 'f3ead2'); m.pop(); towel(m, -1.0, -.1, 6, '3f9fb8', 'f1efe6'); towel(m, .2, -.2, -5, 'f0b84a', 'd8573f'); coolbox(m, 1.3, .5, 20); bucket(m, 1.5, -.4, 'd8453f'); brolly(m, -2.0, .4, '2f8fb0', 'f3ead2', 12); m.ball((1.9, .19, -1.0), .19, 'f0b84a', 10, 8)
@part
def camp_b(m): deckchair(m, -.55, 0, 170, 'd8573f', 'f3ead2'); deckchair(m, .55, .1, 192, '2f6f9a', 'f3ead2'); brolly(m, 0, .8, 'd8453f', 'f3ead2', 8, 1.3); coolbox(m, 0, -.2, 5); m.box((1.2, .02, -.4), (.26, .03, .36), 'f1efe6', 0); bucket(m, -1.3, -.5, '3fa87a')
@part
def camp_c(m): # pop-up shelter
    c0, c1 = '3fa8a0', '2f7f8f'; A = np.linspace(0, np.pi, 9); f = lambda a, k: (np.cos(a) * 1.15 * (1 - .10 * k), np.sin(a) * 1.15 * (1 - .86 * k ** 1.8), .9 - 0 + k * 1.1 - .9)
    for i in range(8):
        for j in range(5): q = [f(A[i], j / 5), f(A[i + 1], j / 5), f(A[i + 1], (j + 1) / 5), f(A[i], (j + 1) / 5)]; c = c0 if i in (0, 1, 6, 7) else c1; m.quad(*q[::-1], c); m.quad(*q, sh(c, .62))
    m.tube([f(a, 0) for a in A], .016, 'f1efe6', 5); m.box((0, .012, .1), (2.1, .014, 1.7), 'e9e3d2', 0); towel(m, -.4, -1.1, 4, 'c9608a', 'f1efe6'); towel(m, .7, -1.0, -8, '7a9fd0', 'f0d27a'); bucket(m, 1.5, -.6, 'f0b84a'); m.ball((-1.5, .16, -.9), .16, 'e6e8ec', 10, 8)
@part
def camp_d(m): m.push(0, 0, 1.2); breaker(m, '2f7f9a', 'e9e3d2', 5); m.pop(); [towel(m, x, -.1 + .1 * i, 4 * i - 6, a, b) for i, (x, a, b) in enumerate(((-1.7, 'efeadd', '3f9fb8'), (-.6, 'c9608a', 'f1efe6'), (.5, '5fae7a', 'f1efe6')))]; m.box((1.6, .14, .3), (.44, .28, .20), 'c4483f', .04); coolbox(m, 2.1, .2, -15); [m.box((1.4 + i * .14, .02, -.7 + i * .05), (.10, .03, .25), '2f6f9a', .01) for i in range(2)]; brolly(m, -2.4, .3, 'f0b84a', 'f3ead2', 14)
@part
def camp_e(m): towel(m, -.5, 0, 4, 'efeadd', 'd8573f'); towel(m, .55, .1, -4, '3f7f9f', 'f1efe6'); m.box((0, .13, .95), (.30, .22, .12), '26282d', .02); [m.ball((x, .13, .885), (.07, .07, .01), '6f757c', 8, 5) for x in (-.07, .07)]; m.box((1.2, .012, -.2), (.22, .02, .30), 'c9403f', 0); m.lathe([(.035, 0), (.035, .19), (.02, .21), (0, .21)], 'f0b84a', 8, (-1.15, 0, .5)); m.box((-1.2, .14, 0), (.36, .26, .20), '3fa87a', .05)
@part
def sandfort(m):
    m.kind = 9; m.lathe([(1.35, .0), (1.25, -.05), (1.10, .0), (1.0, .10), (0, .16)], 'd4b273', 20); c = 'dcbc7e'
    for x, z, r, h in ((0, 0, .26, .72), (-.55, -.45, .15, .46), (.55, -.45, .15, .46), (-.55, .45, .15, .42), (.55, .45, .15, .42)): m.lathe([(r * 1.15, .06), (r, h), (r * 1.12, h), (r * 1.12, h + .06), (r * .8, h + .06), (0, h + .04)], c, 12, (x, 0, z)); [m.box((x + np.cos(a) * r, h + .085, z + np.sin(a) * r), (.05, .06, .05), c, 0, '-y', 9) for a in np.arange(6) * np.pi / 3]
    [m.box(((x0 + x1) / 2, .20, (z0 + z1) / 2), (abs(x1 - x0) + .08, .28, abs(z1 - z0) + .08), c, .01, '-y', 9) for x0, z0, x1, z1 in ((-.55, -.45, .55, -.45), (-.55, .45, .55, .45), (-.55, -.45, -.55, .45), (.55, -.45, .55, .45))]; m.kind = 0; m.tube([(0, .7, 0), (0, 1.05, 0)], .008, W1, 4); m.quad((0, .90, 0), (.20, .95, 0), (.20, .97, 0), (0, 1.04, 0), 'd8453f'); m.quad((0, 1.04, 0), (.20, .97, 0), (.20, .95, 0), (0, .90, 0), 'd8453f'); bucket(m, 1.2, .9, '2f8fb0'); m.tube([(1.0, .05, 1.1), (.75, .10, 1.3)], .012, 'd8453f', 5)
@part
def sandart(m): # somebody's done a sleeping dragon
    m.kind = 9; c = 'd8b87a'; T = np.linspace(0, 1, 15); P = [(np.cos(.4 + t * 5.0) * (1.9 - t * .7), .10 + .28 * np.sin(np.pi * min(t * 1.25, 1)), np.sin(.4 + t * 5.0) * (1.5 - t * .5)) for t in T]
    for i, (x, y, z) in enumerate(P): r = .16 + .40 * np.sin(np.pi * T[i] ** .8); m.ball((x, y * .8, z), (r, r * .85, r), c if i % 2 else sh(c, .97), 10, 7); i % 2 or r < .25 or m.lathe([(.10, 0), (0, .30)], sh(c, .9), 5, (x, y * .8 + r * .72, z))
    x, y, z = P[-1]; m.ball((x - .42, .20, z + .05), (.36, .22, .24), c, 10, 7); m.ball((x - .76, .15, z + .05), (.22, .14, .17), c, 9, 6); [m.lathe([(.05, 0), (0, .26)], sh(c, .88), 6, (x - .28, .34, z + .05 + s * .12)) for s in (-1, 1)]; m.lathe([(2.7, -.02), (2.6, .04), (2.3, .0)], 'cfae70', 26); m.kind = 0; [m.tube([(np.cos(a) * 3.0, 0, np.sin(a) * 3.0), (np.cos(a) * 3.0, .55, np.sin(a) * 3.0)], .02, W1, 5) for a in np.arange(9) * 2 * np.pi / 9]; m.tube([(np.cos(a) * 3.0, .48, np.sin(a) * 3.0) for a in np.arange(9) * 2 * np.pi / 9], .010, 'e6dfc8', 4, True); m.lathe([(.13, 0), (.15, .24)], 'd8453f', 11, (0, 0, -3.3)); m.box((.5, .30, -3.3), (.55, .40, .03), 'f1efe6', 0); m.tube([(.5, 0, -3.28), (.5, .12, -3.28)], .015, W1, 4)
@part
def helter(m): # helter skelter: front -Z
    n = 16; c = ['d8453f', 'f3ead2']; R = lambda y: 2.0 - .115 * y; H_ = 9.0; ys = np.linspace(.3, H_, 13)
    for i in range(n):
        a, b = i * 2 * np.pi / n, (i + 1) * 2 * np.pi / n
        for j in range(12): ya, yb = ys[j], ys[j + 1]; m.quad((np.cos(b) * R(ya), ya, np.sin(b) * R(ya)), (np.cos(a) * R(ya), ya, np.sin(a) * R(ya)), (np.cos(a) * R(yb), yb, np.sin(a) * R(yb)), (np.cos(b) * R(yb), yb, np.sin(b) * R(yb)), c[i // 2 % 2]); m.quad((np.cos(a) * R(ya), ya, np.sin(a) * R(ya)), (np.cos(b) * R(ya), ya, np.sin(b) * R(ya)), (np.cos(b) * R(yb), yb, np.sin(b) * R(yb)), (np.cos(a) * R(yb), yb, np.sin(a) * R(yb)), c[i // 2 % 2])
    m.kind = 9; m.lathe([(4.4, 0), (4.4, .22), (4.2, .3), (0, .3)], 'c49a6a', 20); m.kind = 0; m.lathe([(1.45, 9.0), (1.45, 9.12), (0, 9.12)], 'f3ead2', 16); [m.tube([(np.cos(a) * 1.2, 9.1, np.sin(a) * 1.2), (np.cos(a) * 1.2, 10.3, np.sin(a) * 1.2)], .04, 'f3ead2', 6) for a in np.arange(8) * np.pi / 4]; m.lathe([(1.36, 9.9), (1.36, 9.95)], '2f6f9a', 16)
    for i in range(n): a, b = i * 2 * np.pi / n, (i + 1) * 2 * np.pi / n; m.add([(0, 12.0, 0), (np.cos(b) * 1.6, 10.3, np.sin(b) * 1.6), (np.cos(a) * 1.6, 10.3, np.sin(a) * 1.6)], [(0, 1, 2), (0, 2, 1)], c[i // 2 % 2])
    m.tube([(0, 11.9, 0), (0, 13.0, 0)], .03, 'e9e9e4', 5); m.quad((0, 12.5, 0), (.7, 12.6, 0), (.7, 12.85, 0), (0, 13.0, 0), '2f6f9a'); m.quad((0, 13.0, 0), (.7, 12.85, 0), (.7, 12.6, 0), (0, 12.5, 0), '2f6f9a'); N = 78; T = np.linspace(0, 1, N); an = lambda t: -np.pi / 2 - t * 5.0 * np.pi; yy = lambda t: .45 + 8.5 * t; ri = lambda t: R(yy(t)) - .02
    for i in range(N - 1):
        A = []; [A.append([(np.cos(an(t)) * r, yy(t) + h, np.sin(an(t)) * r) for r, h in ((ri(t), .02), (ri(t) + .72, 0), (ri(t) + .76, .34))]) for t in (T[i], T[i + 1])]
        for k, cc in ((0, 'f0b84a'), (1, '2f6f9a')): q = [A[0][k], A[1][k], A[1][k + 1], A[0][k + 1]]; m.quad(*q, cc); m.quad(*q[::-1], sh(cc, .8))
    m.box((0, 1.35, -1.86), (1.0, 2.0, .12), '20303a', .02); m.box((0, 2.55, -1.84), (1.5, .42, .12), '2f6f9a', .03); [m.box((-.45 + i * .18, 2.55, -1.91), (.10, .16, .02), 'f3ead2', 0) for i in range(6)]
@part
def puppets(m): # striped puppet booth, front -Z
    c = ['d8453f', 'f3ead2']; n = 8
    for i in range(n):
        x0, x1 = -.8 + i * .2, -.6 + i * .2; m.quad((x0, 0, -.6), (x1, 0, -.6), (x1, 1.35, -.6), (x0, 1.35, -.6), c[i % 2]); m.quad((x1, 0, .6), (x0, 0, .6), (x0, 2.6, .6), (x1, 2.6, .6), c[i % 2])
        for s in (-1, 1): z0, z1 = -.6 + i * .15, -.45 + i * .15; q = [(s * .8, 0, z0), (s * .8, 0, z1), (s * .8, 2.6, z1), (s * .8, 2.6, z0)]; m.quad(*q[::s], c[i % 2]); m.quad(*q[::-s], sh(c[i % 2], .7))
    m.box((0, 1.38, -.70), (1.7, .06, .26), 'e8b94a', .01); m.box((0, 2.0, .1), (1.5, 1.2, .02), '2f5f7a', 0); [m.box((s * .72, 1.98, -.62), (.16, 1.2, .06), 'e8b94a', .01) for s in (-1, 1)]; m.box((0, 2.72, -.62), (1.75, .42, .10), '2f6f9a', .03); m.poly([(-.8, 2.92), (.8, 2.92), (.45, 3.2), (0, 3.34), (-.45, 3.2)], -.66, -.58, 'e8b94a'); [m.box((-.5 + i * .2, 2.72, -.68), (.12, .18, .01), 'f3ead2', 0) for i in range(6)]
    [(m.lathe([(.12, 1.40), (.10, 1.60), (.05, 1.66)], a, 8, (x, 0, -.5)), m.ball((x, 1.76, -.5), .085, 'e9c09a', 8, 6), m.lathe([(.09, 1.80), (.03, 1.96), (0, 1.99)], b, 8, (x, 0, -.5))) for x, a, b in ((-.28, 'd8453f', 'e8b94a'), (.26, '3f7f9f', 'f3ead2'))]; [m.box((x, .22, z), (1.9, .05, .26), W0, .01, '', 8) or [m.box((x + s * .8, .10, z), (.06, .2, .24), W1, 0, '', 8) for s in (-1, 1)] for x in (-1.1, 1.1) for z in (-2.6, -3.5, -4.4)]
@part
def volley(m): [m.tube([(x, 0, 0), (x, 2.45, 0)], .04, '3f7f9f', 7) for x in (-4.3, 4.3)]; m.box((0, 2.38, 0), (8.5, .07, .02), 'f1efe6', 0); m.box((0, 1.50, 0), (8.5, .05, .02), 'f1efe6', 0); [m.box((x, 1.94, 0), (.012, .84, .01), '3a4a55', 0, '+y -y') for x in np.linspace(-4.2, 4.2, 36)]; [m.box((0, y, 0), (8.4, .012, .01), '3a4a55', 0) for y in np.linspace(1.62, 2.26, 5)]; [m.box((x, .01, 0), (.06, .012, 14.0), '2f6f9a', 0) for x in (-4.0, 4.0)]; [m.box((0, .01, z), (8.0, .012, .06), '2f6f9a', 0) for z in (-7.0, 7.0)]; m.ball((1.6, .12, 2.2), .12, 'f3ead2', 10, 8)
@part
def boardwalk(m): q = np.random.default_rng(5); [m.box((q.uniform(-.02, .02), .05, -.9 + i * .2), (2.0, .05, .18), sh('b99a70', q.uniform(.9, 1.06)), 0, '', 8) for i in range(10)]; [m.box((s * .7, .01, 0), (.10, .06, 2.0), W1, 0, '', 8) for s in (-1, 1)]
@part
def kayaks(m): [(m.push(-1.5 + i * .78, 0, .1 * (i % 2), 3 * i), m.lathe([(0, -1.6), (.18, -1.2), (.33, -.3), (.33, .4), (.17, 1.25), (0, 1.62)], c, 9, (0, .20, 0), True, 2), m.ball((0, .38, .05), (.20, .06, .42), '26282d', 9, 5), m.pop()) for i, c in enumerate(('d8453f', 'f0b84a', '2f8fb0', '3fa87a', 'e07a3a'))]
@part
def flags(m): m.tube([(0, 0, 0), (0, 3.2, 0)], .03, 'e9e9e4', 6); [m.quad(*[(0, y0, 0), (1.0, y0 - .05, .1), (1.0, y1 - .05, .1), (0, y1, 0)][::o], c) for y0, y1, c in ((2.35, 2.75, 'f0b84a'), (2.75, 3.15, 'd8453f')) for o in (1, -1)]; m.box((0, 1.4, -.05), (.5, .36, .03), 'f1efe6', .01); m.box((0, 1.46, -.07), (.36, .06, .01), 'd8453f', 0)
@part
def wrack(m): # the tide line, 4 m of it
    q = np.random.default_rng(9); [m.ball((q.uniform(-2, 2), .0, q.normal(0, .16)), (q.uniform(.08, .28), .025, q.uniform(.04, .12)), ['4a4a30', '5a4a34', '3f4a34', '6a5a3a'][i % 4], 6, 3) for i in range(34)]; [m.ball((q.uniform(-2, 2), .01, q.normal(0, .3)), (.035, .018, .03), ['f3ead2', 'e9c0b0', 'd9cfc0'][i % 3], 6, 4) for i in range(18)]; m.tube([(-.9, .03, .1), (-.2, .06, -.05), (.4, .03, .05)], .028, 'a8977c', 5)
@part
def beachdeck(m): # 8 x 6 terrace with rails, open towards -Z
    [m.box((0, .28, -2.9 + i * .2), (8.0, .05, .19), sh('b99a70', .93 + .05 * (i % 3)), 0, '', 8) for i in range(30)]; [m.box((x, .1, z), (.12, .32, .12), W1, 0, '', 8) for x in (-3.9, -1.3, 1.3, 3.9) for z in (-2.9, 0, 2.9)]; m.box((0, .14, -3.2), (2.4, .05, .4), 'b99a70', 0, '', 8); R = [(-4, -3), (-4, 3), (4, 3), (4, -3)]
    for (x0, z0), (x1, z1) in zip(R[:-1], R[1:]): n = int(np.hypot(x1 - x0, z1 - z0) / 1.5); [m.box((x0 + (x1 - x0) * k / n, .80, z0 + (z1 - z0) * k / n), (.07, 1.0, .07), 'f1efe6', 0) for k in range(n + 1)]; [m.tube([(x0, y, z0), (x1, y, z1)], r, 'f1efe6', 5) for y, r in ((1.30, .035), (.95, .014), (.65, .014))]
    m.tube([(-4, 1.3, 3), (-4, 3.0, 3)], .03, W1, 5); m.tube([(4, 1.3, 3), (4, 3.0, 3)], .03, W1, 5); m.tube([(-4, 1.3, -3), (-4, 3.0, -3)], .03, W1, 5); m.tube([(4, 1.3, -3), (4, 3.0, -3)], .03, W1, 5)
    for a, b in (((-4, -3), (4, -3)), ((4, 3), (-4, 3)), ((-4, 3), (-4, -3)), ((4, -3), (4, 3))): L_ = [(a[0] + (b[0] - a[0]) * t, 3.0 - 1.2 * t * (1 - t), a[1] + (b[1] - a[1]) * t) for t in np.linspace(0, 1, 11)]; m.tube(L_, .008, '26282d', 3); m.kind = 11; m.aux = .5; [m.ball((x, y - .06, z), .045, 'ffd89a', 6, 4) for x, y, z in L_[1:-1]]; m.kind = 0; m.aux = 0.
# ------------------------------------------------------------------ the docks
def corr(m, x0, x1, y0, y1, z, c, per=.30, dp=.04, flip=1): # pressed steel sheet facing -Z (flip 1) or +Z
    n = max(1, int(round((x1 - x0) / per))); w = (x1 - x0) / n; P = []
    for i in range(n): a = x0 + i * w; P += [(a, 0), (a + w * .36, 0), (a + w * .5, dp), (a + w * .86, dp)]
    P.append((x1, 0))
    for (xa, da), (xb, db) in zip(P[:-1], P[1:]):
        k = 1. if da == db == 0 else .90 if da == db else .80 if db > da else 1.05; A, B = (xa, y0, z + da * flip), (xb, y0, z + db * flip); C, D_ = (xb, y1, z + db * flip), (xa, y1, z + da * flip)
        m.quad(*( (A, B, C, D_) if flip < 0 else (B, A, D_, C)), sh(c, k))
def contain(m, c='f0efec'): # 6 m shipping container, long way along X, doors at +X; painted pale so each one takes its own colour
    L, H, W = 6.06, 2.59, 2.44
    for s in (-1, 1): corr(m, -L / 2 + .12, L / 2 - .12, .18, H - .12, s * (W / 2 - .02), c, .28, .045, -s if False else (1 if s < 0 else -1))
    m.box((0, H - .03, 0), (L - .1, .05, W - .08), sh(c, 1.04), 0, '-y')
    [m.box((x, H / 2, z), (.16, H, .16), sh(c, .88), .01) for x in (-L / 2 + .08, L / 2 - .08) for z in (-W / 2 + .08, W / 2 - .08)]; [m.box((0, y, z), (L - .3, h, .12), sh(c, .88), 0) for y, h in ((.10, .18), (H - .07, .13)) for z in (-W / 2 + .06, W / 2 - .06)]; [m.box((x, y, 0), (.12, h, W - .3), sh(c, .88), 0) for y, h in ((.10, .18), (H - .07, .13)) for x in (-L / 2 + .06, L / 2 - .06)]
    m.box((-L / 2 + .07, H / 2, 0), (.05, H - .3, W - .3), sh(c, .94), 0); [m.box((L / 2 - .06, H / 2, z * .54), (.05, H - .3, 1.04), sh(c, .97), .01) for z in (-1, 1)]
    for z in (-.86, -.26, .26, .86): m.tube([(L / 2 + .01, .14, z), (L / 2 + .01, H - .12, z)], .022, 'b9bec2', 5); m.box((L / 2 + .02, 1.15, z + .12), (.03, .04, .26), 'b9bec2', 0)
    [m.box((x, y, z), (.19, .13, .19), '5a5f63', .01) for x in (-L / 2 + .09, L / 2 - .09) for y in (.065, H - .06) for z in (-W / 2 + .09, W / 2 - .09)]; m.box((1.9, 2.05, -W / 2 - .002), (1.3, .20, .012), 'fbfaf6', 0); m.box((-2.0, 1.95, -W / 2 - .002), (1.0, .42, .012), 'dcdad4', 0)
@part
def contain_r(m): contain(m, 'b5523f')
@part
def contain_b(m): contain(m, '3f7396')
@part
def contain_y(m): contain(m, 'd9a441')
@part
def contain_g(m): contain(m, '4f7d62')
@part
def contain_w(m): contain(m, 'c9c6bc')
def lattice(m, a, b, w0, w1, n, c, r=.045): # four long bars and a zigzag between them
    a, b = np.array(a, float), np.array(b, float); d = b - a; d /= np.linalg.norm(d); s = np.cross(d, (0, 1, 0)); s = s / np.linalg.norm(s) if np.linalg.norm(s) > .1 else np.array([1., 0, 0]); u = np.cross(s, d); R = []
    for i in range(n + 1): t = i / n; w = w0 + (w1 - w0) * t; p = a + (b - a) * t; R.append([p + (s * x + u * y) * w / 2 for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    for k in range(4):
        m.tube([R[0][k], R[-1][k]], r * 1.5, c, 5)
        for i in range(n): m.tube([R[i][k], R[i + 1][(k + 1) % 4]] if i % 2 else [R[i][(k + 1) % 4], R[i + 1][k]], r * .8, c, 3)
@part
def dockcrane(m): # harbour crane on a four-legged gantry, jib up and out over the water (-Z)
    c, g = 'e0a53a', '4b545c'; m.kind = 10
    for x in (-3, 3):
        for z in (-3, 3): m.tube([(x, .5, z), (x * .62, 7.0, z * .62)], .26, c, 8); m.box((x, .38, z), (.7, .7, 1.7), g, .05); [m.lathe([(0, -.14), (.30, -.14), (.30, .14), (0, .14)], '2c3034', 10, (x, .30, z + q), False, 0) for q in (-.45, .45)]
        m.box((x, .95, 0), (.34, .42, 6.0), sh(c, .92), .03); m.tube([(x * .95, 1.4, -2.8), (x * .7, 5.6, 1.9)], .09, c, 5); m.tube([(x * .95, 1.4, 2.8), (x * .7, 5.6, -1.9)], .09, c, 5)
    m.box((0, 3.6, 2.45), (4.6, .28, .28), c, .02); m.box((0, 7.15, 0), (4.9, .55, 4.9), sh(c, .92), .06); m.lathe([(1.7, 7.4), (1.7, 8.0), (1.5, 8.1)], g, 18); m.box((0, 8.25, .3), (3.4, .30, 5.2), sh(c, .95), .04)
    m.box((.1, 9.75, 1.5), (2.8, 2.7, 2.7), 'd9dcd8', .06); [m.box((.1, 9.4 + i * .2, 2.87), (1.8, .06, .03), '8a9196', 0) for i in range(6)]; m.box((.1, 11.15, 1.5), (3.0, .12, 2.9), g, .02); m.box((0, 9.0, 3.3), (3.0, 1.5, 1.1), '5d666c', .06)
    m.box((-1.05, 9.5, -1.5), (1.25, 2.1, 1.5), c, .06); m.kind = 0; m.box((-1.05, 9.7, -2.26), (1.05, 1.3, .03), '3b4f5e', .01); [m.box((-1.05 + s * .635, 9.8, -1.6), (.03, 1.0, 1.0), '3b4f5e', 0) for s in (-1, 1)]; m.kind = 10
    lattice(m, (.55, 8.6, -1.6), (.55, 22.5, -15.0), 1.35, .55, 12, c, .055); lattice(m, (.55, 8.4, 1.0), (.55, 14.6, 1.2), 1.2, .7, 4, c, .06)
    [m.tube([(.55 + x, 14.5, 1.2), (.55 + x * .5, 22.5, -15.0)], .022, '2c3034', 3) for x in (-.3, .3)]; [m.tube([(.55 + x, 22.4, -15.2), (.55 + x, 7.2, -15.2)], .018, '2c3034', 3) for x in (-.09, .09)]; m.lathe([(0, .30), (.22, .24), (.22, -.24), (0, -.30)], '2c3034', 10, (.55, 22.4, -15.1), False, 0); m.box((.55, 7.0, -15.2), (.34, .55, .20), 'c9473c', .04); m.tube([(.55, 6.75, -15.2), (.55, 6.45, -15.2), (.72, 6.30, -15.2), (.60, 6.15, -15.2), (.42, 6.28, -15.2)], .045, '33383c', 5)
    [m.tube([(2.95 - i * .0, .6 + i * .35, 3.25), (3.35, .6 + i * .35, 3.25)], .018, g, 4) for i in range(18)]; [m.tube([(x, .5, 3.25), (x, 7.9, 3.25)], .025, g, 4) for x in (2.95, 3.35)]
    for s in (-1, 1): m.tube([(s * 2.4, 8.4, -2.4), (s * 2.4, 8.4, 2.4)], .025, 'e8b43a', 4); [m.tube([(s * 2.4, 7.4, z), (s * 2.4, 8.4, z)], .02, 'e8b43a', 4) for z in (-2.4, -.8, .8, 2.4)]
    m.kind = 11; m.aux = 1.; m.ball((.55, 22.95, -15.0), .12, 'ff5a4a', 6, 4); m.kind = 0; m.aux = 0
@part
def dockdoor(m): # roller shutter, canopy, bumpers, number and lamp, for the front of a warehouse
    m.box((0, 2.45, -.05), (5.0, 4.9, .10), '3e464d', .02); m.quad((2.1, .02, -.104), (-2.1, .02, -.104), (-2.1, 4.3, -.104), (2.1, 4.3, -.104), '8b98a1')
    for i in range(20): y = .10 + i * .21; m.box((0, y, -.12), (4.2, .17, .03), ['a9b6bd', 'a2afb7'][i % 2], .012, '+z')
    m.box((0, 4.62, -.30), (4.7, .50, .50), '8f9ba3', .04); [m.box((s * 2.22, 2.2, -.16), (.16, 4.4, .14), 'e3b341', .02) for s in (-1, 1)]; [m.box((s * 2.22, .3 + i * .6, -.232), (.161, .28, .006), '2a2f34', 0) for s in (-1, 1) for i in range(7)]
    [m.box((s * 2.62, .45, -.34), (.28, .8, .30), '26292d', .05) for s in (-1, 1)]; m.push(0, 5.25, -.75, 0, 12); m.box((0, 0, 0), (5.6, .06, 1.6), '3c5f7c', .01); m.pop(); [m.tube([(s * 2.6, 4.7, -.05), (s * 2.6, 5.12, -1.35)], .03, '3e464d', 5) for s in (-1, 1)]
    m.box((3.05, 2.9, -.06), (.62, .62, .06), 'e9e6da', .02); m.box((3.05, 1.5, -.10), (.26, .42, .14), '4c565e', .02); m.box((3.05, 1.6, -.18), (.07, .07, .03), '4f9a5c', .01); m.box((3.05, 1.42, -.18), (.07, .07, .03), 'c9473c', .01)
    m.box((3.05, 3.9, -.18), (.34, .16, .30), '33393e', .02); m.kind = 11; m.aux = .9; m.box((3.05, 3.80, -.18), (.26, .03, .22), 'fff0c8', 0); m.kind = 0; m.aux = 0
@part
def floodmast(m): # 14 m lighting mast
    m.lathe([(.32, 0), (.32, .10), (.17, .14), (.15, 1.2), (.08, 13.6)], '8d969b', 10); m.box((0, 13.6, 0), (2.4, .10, .10), '6d767c', .01); m.box((0, .95, -.16), (.24, .5, .06), '5b646a', .02)
    for x in (-1.05, -.38, .38, 1.05): m.push(x, 13.85, -.12, 0, -28); m.box((0, 0, 0), (.46, .34, .16), '3c4348', .03); m.kind = 11; m.aux = 1.; m.box((0, 0, -.085), (.38, .26, .01), 'fff3d6', 0); m.kind = 0; m.aux = 0; m.pop()
@part
def gatehut(m): # gatekeeper's cabin with a barrier beside it on -X, arm up
    m.box((0, .08, 0), (2.6, .16, 2.2), 'a5a196', .02); m.box((0, .75, 0), (2.2, 1.2, 1.8), '3c5f7c', .03); m.box((0, 1.85, 0), (2.1, 1.05, 1.7), '39464f', .02); [m.box((x, 1.85, z), (.12, 1.1, .12), 'e9e6da', .01) for x in (-1.04, 1.04) for z in (-.84, .84)]; [m.box((0, 1.85, s * .865), (.06, 1.05, .03), 'e9e6da', 0) for s in (-1, 1)]; m.box((0, 2.50, 0), (2.7, .20, 2.3), 'e9e6da', .04); m.box((0, 1.32, -.95), (1.5, .05, .28), 'e9e6da', .01)
    m.box((-2.0, .55, -.2), (.42, 1.1, .42), 'e3b341', .04); m.box((-2.0, 1.16, -.2), (.46, .12, .46), '2f363b', .02)
    m.push(-2.0, 1.0, -.45, 0, 0, 9); [m.box((0, .35 + i * .5, 0), (.12, .5, .05), ['f3f1ea', 'c9473c'][i % 2], 0) for i in range(11)]; m.pop()
@part
def lobsterpots(m): # stacked pots, a heap of net, buoys and rope
    q = np.random.default_rng(6)
    for i, (x, y, z) in enumerate([(-.75, 0, .25), (0, 0, .3), (.78, 0, .22), (-.4, .44, .28), (.42, .44, .26), (0, .88, .27)]):
        m.push(x, y, z, q.uniform(-7, 7)); c = ['3f6f8f', '4c7a5c', 'b0603c'][i % 3]; m.box((0, .03, 0), (.70, .05, .46), '3a3f42', 0)
        for zz in (-.21, 0, .21): m.tube([(-.33, .03, zz), (-.31, .30, zz), (0, .43, zz), (.31, .30, zz), (.33, .03, zz)], .022, '3a3f42', 4)
        for k in range(7): a = k / 6; X = -.33 + .66 * a; Y = .05 + .37 * np.sin(np.pi * a) ** .6; m.tube([(X, Y, -.22), (X, Y, .22)], .010, c, 3)
        for k in range(4): zz = -.22 + k * .147; m.tube([(-.32, .10, zz), (-.27, .32, zz), (0, .42, zz), (.27, .32, zz), (.32, .10, zz)], .009, c, 3)
        m.pop()
    [m.ball((q.normal(1.75, .28), .10 + q.uniform(0, .12), q.normal(.1, .22)), (q.uniform(.22, .40), q.uniform(.10, .20), q.uniform(.2, .34)), ['2f7d84', '3b8a86', '2a6f7a'][i % 3], 8, 5) for i in range(9)]; [m.ball(p, .15, c, 8, 6) for p, c in (((1.4, .42, .0), 'e8703a'), ((1.95, .40, .22), 'f0d24a'), ((-1.35, .15, -.1), 'e8703a'))]
    [m.tube([(-1.5 + r_ * np.cos(t), .03 + k * .035, .35 + r_ * np.sin(t)) for t in np.linspace(0, 6.28, 12)], .022, 'c9b27a', 4) for k, r_ in enumerate((.32, .30, .27, .24))]
@part
def coaster(m): # small cargo ship, 44 m, bow at +X, waterline at y = 0
    L, W = 44., 4.5; n = 22; q = lambda t: (1. if t > .10 else .86 + 1.4 * t) * (1. if t < .74 else max(.012, np.cos((t - .74) / .26 * np.pi / 2) ** .62)); dk = lambda t: 2.5 + (1.9 * ((t - .72) / .28) ** 1.4 if t > .72 else 0) + (.0 if t > .12 else .0)
    T = np.r_[np.linspace(0, .7, 9), np.linspace(.74, 1, n - 9)]; rows = [(-1.2, .80, '9a3f38'), (.35, .97, '9a3f38'), (.35, .97, '2b4a66'), (.50, .98, '2b4a66'), (None, 1.0, '2b4a66'), (9, 1.0, '2b4a66')]
    for s in (-1, 1):
        for (y0, k0, _), (y1, k1, c) in zip(rows[:-1], rows[1:]):
            if y0 == y1: continue
            V = []; N = []
            for t in T:
                for y, k in ((y0, k0), (y1, k1)): Y = dk(t) if y is None else dk(t) + .95 if y == 9 else y; fl = (Y / 4.) * 2.2 * max(0, (t - .74) / .26); V.append((L * (t - .5) + fl, Y, s * W * q(t) * k)); dt = .01; N.append((-(q(min(t + dt, 1)) - q(max(t - dt, 0))) * W / (2 * dt * L), .05, s))
            F = [f for i in range(len(T) - 1) for f in ((i * 2, i * 2 + 1, i * 2 + 3), (i * 2, i * 2 + 3, i * 2 + 2))]; V = np.array(V); N = np.array(N, float); m.add(V, face(V, N, F), c, N)
            if y1 == 9: m.add(V - N * [0, 0, .06], face(V, -N, F), 'd9dcd6', -N)
    m.box((-L / 2 + .02, 1.1, 0), (.06, 4.7, W * 2 * .86), '2b4a66', 0); D_ = []
    for t in T: fl = (dk(t) / 4.) * 2.2 * max(0, (t - .74) / .26); D_ += [(L * (t - .5) + fl, dk(t) + .02, -W * q(t)), (L * (t - .5) + fl, dk(t) + .02, W * q(t))]
    D_ = np.array(D_); N = np.tile([0., 1, 0], (len(D_), 1)); m.add(D_, face(D_, N, [f for i in range(len(T) - 1) for f in ((i * 2, i * 2 + 1, i * 2 + 3), (i * 2, i * 2 + 3, i * 2 + 2))]), '6f7f6d', N)
    m.box((2.5, 3.1, 0), (22.5, 1.25, 6.6), '8a4a40', .05); [m.box((-7.2 + i * 2.8, 3.82, 0), (2.7, .22, 6.8), ['b9bfb8', 'aeb5ae'][i % 2], .04) for i in range(8)]
    C = ['b5523f', '3f7396', 'd9a441', '4f7d62', 'c9c6bc']; [(m.box((x, 3.95 + 1.25, z), (6.0, 2.5, 2.4), C[(i * 3) % 5], .03), [m.box((x - 2.8 + k * .56, 5.2, z + s * 1.21), (.10, 2.2, .03), sh(C[(i * 3) % 5], .86), 0) for k in range(11) for s in (-1, 1)]) for i, (x, z) in enumerate(((9.5, -1.3), (9.5, 1.3), (3.2, -1.3), (3.2, 1.3)))]; m.box((6.4, 7.72, -1.3), (6.0, 2.5, 2.4), C[1], .03)
    w = 'eceae2'; m.box((-16.2, 4.0, 0), (9.0, 3.0, 7.6), w, .08); m.box((-16.2, 6.7, 0), (7.6, 2.5, 7.0), w, .08); m.box((-15.8, 9.2, 0), (6.0, 2.5, 7.2), w, .08); m.box((-15.8, 10.55, 0), (6.8, .16, 8.6), 'd8d6cc', .03); m.box((-16.2, 7.98, 0), (8.6, .12, 8.2), 'd8d6cc', .02); m.box((-16.2, 5.48, 0), (9.6, .12, 8.8), 'd8d6cc', .02)
    m.box((-12.78, 9.65, 0), (.05, .95, 6.6), '33424e', .01); [m.box((-15.4, 9.65, s * 3.61), (4.2, .95, .04), '33424e', .01) for s in (-1, 1)]; [m.box((-12.76, 9.65, z), (.06, .95, .10), w, 0) for z in np.linspace(-2.6, 2.6, 6)]
    [m.lathe([(0, -.03), (.24, -.03), (.24, .03), (0, .03)], '33424e', 10, (x, y, s * z), False, 2) for s in (-1, 1) for x in (-19.0, -17.3, -15.6, -13.9) for y, z in ((6.8, 3.51), (4.1, 3.81))]; [m.box((-12.3, 4.1, z), (.06, 2.0, .8), '7a4a40', .01) for z in (-2.2,)]
    m.box((-18.0, 12.1, 0), (2.4, 3.0, 2.2), '2b4a66', .20); m.box((-18.0, 12.7, 0), (2.44, .7, 2.24), 'd9a441', .20); m.box((-18.0, 13.7, 0), (2.0, .3, 1.8), '2a2f34', .05); m.tube([(-14.6, 10.6, 0), (-14.6, 15.0, 0)], .09, w, 6); m.box((-14.6, 13.6, 0), (.25, .18, 2.6), w, .02); m.box((-14.6, 14.4, 0), (.12, .10, 1.4), w, .01)
    m.tube([(18.8, 4.2, 0), (18.8, 10.2, 0)], .12, w, 6); m.box((18.8, 9.2, 0), (.2, .12, 1.6), w, 0); [m.tube([(18.8, 10.0, 0), (22.8, 5.4, 0)], .02, '3a4045', 3)]; m.box((19.6, 4.35, 0), (1.6, .8, 2.2), '4f5a55', .08)
    for s in (-1, 1): m.box((-19.0, 6.1, s * 4.0), (3.4, .9, 1.2), 'e8703a', .28); m.tube([(-20.3, 5.5, s * 3.7), (-20.3, 7.6, s * 4.0)], .06, w, 5); m.tube([(-17.7, 5.5, s * 3.7), (-17.7, 7.6, s * 4.0)], .06, w, 5); m.tube([(-11.9, 6.5, s * 4.35), (-20.9, 6.5, s * 4.35)], .025, w, 4); [m.tube([(x, 5.5, s * 4.35), (x, 6.5, s * 4.35)], .02, w, 4) for x in np.linspace(-20.9, -11.9, 9)]
    m.kind = 11; m.aux = .8; m.ball((-14.6, 15.1, 0), .13, 'fff3d6', 6, 4); m.ball((18.8, 10.3, 0), .11, 'fff3d6', 6, 4); [m.box((-12.2, 5.2, z), (.10, .14, .30), 'ffe9b8', 0) for z in (-3, 3)]; m.kind = 0; m.aux = 0
@part
def stacker(m): # container lifter, forks and mast towards -Z
    c = 'd8653a'; m.box((0, 1.25, .8), (2.5, 1.2, 4.4), c, .10); m.box((0, 1.7, 2.9), (2.4, 1.6, 1.1), '3a4045', .12); m.box((0, 2.75, .5), (1.6, 1.9, 1.7), '2f3f4a', .06); m.box((0, 3.76, .5), (1.8, .14, 1.9), c, .04); [m.box((x, 2.75, z), (.11, 1.9, .11), c, 0) for x in (-.76, .76) for z in (-.32, 1.32)]
    [m.lathe([(0, -r_), (.66, -r_), (.72, -r_ * .6), (.72, r_ * .6), (.66, r_), (0, r_)], '24272b', 16, (x, .72, z), True, 0) for x, z, r_ in ((-1.35, -.9, .34), (1.35, -.9, .34), (-1.2, 2.5, .24), (1.2, 2.5, .24))]; [m.lathe([(0, -.36), (.34, -.36), (.34, .36), (0, .36)], 'c9ccc8', 10, (x, .72, -.9), False, 0) for x in (-1.35, 1.35)]
    [m.box((x, 2.9, -1.75), (.26, 5.4, .34), '4a525a', .03) for x in (-.8, .8)]; [m.box((0, y, -1.75), (1.6, .22, .20), '4a525a', .02) for y in (.6, 2.8, 5.4)]; m.box((0, 1.2, -2.05), (2.3, 1.1, .16), '3a4045', .03); [m.box((x, .72, -3.1), (.24, .10, 2.1), '2c3034', .02) for x in (-.6, .6)]; m.tube([(.95, 2.0, 2.6), (.95, 3.5, 2.6)], .07, '3a4045', 6)
    m.kind = 11; m.aux = 1.; m.ball((0, 3.95, 1.0), .12, 'ffb43a', 7, 5); m.kind = 0; m.aux = 0
def wheel(m, x, z, r=.50, w=.30): m.lathe([(0, -w / 2), (r * .92, -w / 2), (r, -w * .36), (r, w * .36), (r * .92, w / 2), (0, w / 2)], '24272b', 14, (x, r, z), True, 0); m.lathe([(0, -w / 2 - .015), (r * .56, -w / 2 - .015), (r * .56, w / 2 + .015), (0, w / 2 + .015)], 'b4babd', 10, (x, r, z), False, 0)
@part
def lorry(m): # articulated lorry, back doors at Z = 0, cab away towards -Z
    c = '2f6284'; m.box((0, 2.55, -5.9), (2.5, 2.75, 11.8), 'dfe3e0', .05); m.box((0, 1.10, -5.9), (2.46, .16, 11.7), '4a5258', .02); [m.box((s * 1.262, 2.5, -5.9), (.02, 2.35, 11.4), '3f7396', 0) for s in (-1, 1)]; [m.box((s * 1.275, 2.5, -.5 - i * .9), (.012, 2.35, .05), '325c79', 0) for s in (-1, 1) for i in range(13)]
    [m.box((s * 1.28, 2.75, -5.9), (.012, .55, 5.2), 'eef1ee', 0) for s in (-1, 1)]; m.box((0, 2.55, .01), (2.36, 2.6, .03), 'c9cecb', 0); m.box((0, 2.55, .03), (.03, 2.6, .02), '6d757a', 0); [m.tube([(x, 1.3, .05), (x, 3.8, .05)], .02, '7f878c', 4) for x in (-.8, -.2, .2, .8)]
    [wheel(m, s * 1.05, z) for s in (-1, 1) for z in (-1.7, -2.95, -4.2)]; m.box((0, .62, .02), (2.4, .12, .10), '9a3f38', 0); [m.box((s * .95, .85, .04), (.36, .14, .04), 'c9473c', .01) for s in (-1, 1)]; [m.box((s * 1.1, .8, -7.4), (.10, .5, 3.4), '9aa3a8', .01) for s in (-1, 1)]
    m.box((0, .82, -13.0), (1.0, .26, 6.2), '343a3f', .02); [wheel(m, s * 1.05, z) for s in (-1, 1) for z in (-11.9, -15.3)]; m.box((0, 2.20, -14.9), (2.45, 2.55, 2.1), c, .14); m.prof([(-13.95, 3.45), (-14.1, 4.0), (-14.7, 3.9), (-15.7, 3.45)][::-1], -1.15, 1.15, sh(c, 1.05)); m.box((0, .72, -15.75), (2.45, .55, .45), sh(c, .8), .06)
    m.box((0, 2.75, -15.965), (2.15, 1.05, .04), '2f3f4a', .05); [m.box((s * 1.235, 2.7, -15.1), (.03, .85, 1.15), '2f3f4a', .04) for s in (-1, 1)]; m.box((0, 1.65, -15.97), (1.7, .75, .05), '23292e', .03); [m.box((0, 1.40 + i * .17, -16.0), (1.6, .05, .03), '8f979c', 0) for i in range(4)]; [m.box((s * 1.45, 2.75, -15.8), (.20, .75, .12), '2c3338', .03) for s in (-1, 1)]
    m.kind = 11; m.aux = .5; [m.box((s * .9, .92, -15.99), (.42, .20, .03), 'fff6e0', 0) for s in (-1, 1)]; m.kind = 0; m.aux = 0; [m.box((s * 1.1, .85, -13.5), (.4, .55, 1.0), 'b4babd', .08) for s in (-1, 1)]
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    names = sys.argv[1:] or list(K)
    with ProcessPoolExecutor(3) as ex: R = dict(ex.map(make, names))
    P = H + '/../../../assets/street/backs.bin'
    if sys.argv[1:]: import repack; repack.swap(P, R)
    else: pack(R, P)
    T = {k: len(o['a0'][6]) for k, o in R.items()}; print(sum(T.values()), dict(sorted(T.items(), key=lambda q: -q[1])[:24]))
