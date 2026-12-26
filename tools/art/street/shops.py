"""The town's shops, each modelled whole: painted fronts, sash and bay windows, brickwork, cornices, chimneys, window displays. python shops.py [name...] -> assets/street/shops.bin"""
import sys, numpy as np; from parts import *; from signs import FAS
WH, LEAD, IRON, STONE = 'dfe1de', '6f767c', '24272b', 'd3cab6'
D = 9.0 # depth of a shop
# ------------------------------------------------------------------ windows
def glass(m, x0, x1, y0, y1, z, id_, kind=4): # house window: uv = metres from the centre; colour carries id and size
    w, ht = x1 - x0, y1 - y0; k = m.kind; m.kind = kind; m.quad((x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z), np.array([id_, w / 4, ht / 4]), [(-w / 2, -ht / 2), (w / 2, -ht / 2), (w / 2, ht / 2), (-w / 2, ht / 2)]); m.kind = k
def sash(m, cx, y0, w, ht, lod, wall, bars=(1, 0), stone=STONE, head='key', fc=WH, z=0.): # opening w x ht, sill at y0
    x0, x1, y1 = cx - w / 2, cx + w / 2, y0 + ht; d = .13; id_ = m.rng.random()
    if lod: glass(m, x0 + .05, x1 - .05, y0 + .05, y1 - .05, z + .045, id_)
    else:
        for a, b in (((x0, y0), (x0, y1)), ((x1, y1), (x1, y0)), ((x0, y1), (x1, y1))): m.quad((*a, z + d), (*a, z), (*b, z), (*b, z + d), sh(wall, .86))
        glass(m, x0 + .06, x1 - .06, y0 + .06, y1 - .06, z + .115, id_)
    t = .055
    for cxx, cyy, a, b in ((cx, y1 - t / 2, w, t), (cx, y0 + t / 2, w, t), (x0 + t / 2, y0 + ht / 2, t, ht - 2 * t), (x1 - t / 2, y0 + ht / 2, t, ht - 2 * t)): m.box((cxx, cyy, z + .07 if not lod else z + .03), (a, b, .07 if not lod else .05), fc, 0, '+z' if lod else '+z')
    m.box((cx, y0 + ht * .5, z + .065 if not lod else z + .03), (w - 2 * t, .06, .06), fc, 0, '+z +x -x')
    if not lod:
        for i in range(bars[0]): x = x0 + w * (i + 1) / (bars[0] + 1); m.box((x, y0 + ht * .75, z + .088), (.026, ht / 2 - t, .03), fc, 0, '+z +y -y'); m.box((x, y0 + ht * .25, z + .10), (.026, ht / 2 - t, .03), fc, 0, '+z +y -y')
        for q in ((.25, .75) if bars[1] else ()): m.box((cx, y0 + ht * q, z + .092), (w - 2 * t, .026, .03), fc, 0, '+z +x -x')
    m.kind = 9; m.box((cx, y0 - .055, z - .055), (w + .26, .11, .21), stone, 0 if lod else .012, '+z')
    if head == 'key':
        m.poly([(x0 - .02, y1), (x1 + .02, y1), (x1 + .15, y1 + .27), (x0 - .15, y1 + .27)], z - .025, z, stone, not lod)
        if not lod: m.poly([(cx - .07, y1 - .035), (cx + .07, y1 - .035), (cx + .115, y1 + .32), (cx - .115, y1 + .32)], z - .06, z, sh(stone, 1.05)); [m.box((cx + q * w * .30, y1 + .135, z - .026), (.010, .26, .004), sh(stone, .72), 0, '+z') for q in (-1, 1)]
    elif head == 'flat': m.box((cx, y1 + .10, z - .03), (w + .30, .20, .07), stone, 0 if lod else .01, '+z')
    elif head == 'hood': m.box((cx, y1 + .08, z - .03), (w + .16, .16, .07), stone, 0, '+z'); m.box((cx, y1 + .19, z - .09), (w + .34, .07, .19), sh(stone, 1.04), 0 if lod else .012, '+z'); [m.box((cx + q * (w / 2 + .06), y1 + .08, z - .07), (.09, .16, .13), stone, 0, '+z') for q in (-1, 1) if not lod]
    m.kind = 0
def oriel(m, cx, y0, y1, w, lod, fc=WH, pr=.62): # projecting three-sided bay on the first floor
    f = w / 2 - pr * .55; P = [(cx + w / 2, 0), (cx + f, -pr), (cx - f, -pr), (cx - w / 2, 0)]; sill, top = y0 + .62, y1 - .30
    for (xa, za), (xb, zb) in zip(P[:-1], P[1:]): # each face, left to right seen from the street
        L = np.hypot(xb - xa, zb - za); m.push((xa + xb) / 2, 0, (za + zb) / 2, np.degrees(np.arctan2(zb - za, xa - xb)))
        big = L > 1.0; n = 2 if big else 1; hw = L / 2
        m.box((0, y0 + .31, .03), (L, .62, .06), fc, 0, '+z +x -x')
        if not lod:
            for i in range(n): c = -hw + L * (i + .5) / n; m.box((c, y0 + .31, -.008), (L / n - .16, .40, .016), sh(fc, .93), 0, '+z'); m.box((c, y0 + .31, -.018), (L / n - .24, .32, .012), sh(fc, 1.03), 0, '+z')
        m.box((0, top + .10, .03), (L, .20, .06), fc, 0, '+z +x -x')
        [m.box((q * (hw - .035), (sill + top) / 2, .0), (.075, top - sill, .09), fc, 0, '+z') for q in (-1, 1)]
        for i in range(n):
            a, b = -hw + .07 + (L - .14) * i / n, -hw + .07 + (L - .14) * (i + 1) / n; glass(m, a, b, sill, top, .05, m.rng.random() * .5 + .3); c = (a + b) / 2; mid = sill + (top - sill) * .56
            m.box((c, mid, .02), (b - a, .055, .06), fc, 0, '+z +x -x')
            if i: m.box((a, (sill + top) / 2, .0), (.07, top - sill, .09), fc, 0, '+z')
            if not lod: k = 2 if big else 1; [m.box((a + (b - a) * (j + 1) / (k + 1), (sill + top) / 2, .035), (.024, top - sill, .03), fc, 0, '+z +y -y') for j in range(k)]; m.box((c, mid + (top - mid) / 2, .035), (b - a, .022, .03), fc, 0, '+z +x -x')
        m.box((0, sill - .02, -.03), (L + .05, .06, .12), sh(fc, 1.04), 0, '+z'); m.pop()
    def ring(e, y): q = pr + e; return [(cx + w / 2 + e, 0, y), (cx + f + e * .7, -q, y), (cx - f - e * .7, -q, y), (cx - w / 2 - e, 0, y)]
    def band(e0, y0_, e1, y1_, c): A, B_ = ring(e0, y0_), ring(e1, y1_); [m.quad((A[i][0], A[i][2], A[i][1]), (A[i + 1][0], A[i + 1][2], A[i + 1][1]), (B_[i + 1][0], B_[i + 1][2], B_[i + 1][1]), (B_[i][0], B_[i][2], B_[i][1]), c) for i in range(3)]
    for e0, ya, e1, yb, c in ((.0, y1 + .42, .16, y1 + .06, LEAD), (.16, y1 + .06, .16, y1 - .02, sh(fc, 1.05)), (.16, y1 - .02, .08, y1 - .05, sh(fc, .8)), (.08, y1 - .05, .08, y1 - .13, fc), (.08, y1 - .13, .02, y1 - .17, sh(fc, .8)), (.05, y0 + .02, .05, y0 - .06, sh(fc, 1.04)), (.05, y0 - .06, -.02, y0 - .10, sh(fc, .82)), (-.02, y0 - .10, -.16, y0 - .30, fc), (-.16, y0 - .30, -.38, y0 - .46, sh(fc, .92))): band(e0, ya, e1, yb, c)
    A = ring(.0, y1 + .42); m.add([(p[0], p[2], p[1]) for p in A], [(0, 1, 2), (0, 2, 3)], LEAD)
# ------------------------------------------------------------------ inside a shop: real, shallow rooms behind the glass
def ibox(m, c, d, col, b=0): m.box(c, d, col, b)
def goods(m, x0, x1, y, z, dep, cols, hmax=.24, wmin=.08, wmax=.18, gap=.02, face=-1): # a shelf of packs
    x = x0; r = m.rng
    while x < x1 - wmin: w = min(r.uniform(wmin, wmax), x1 - x); q = r.uniform(.55, 1) * hmax; c = sh(cols[r.integers(len(cols))], r.uniform(.86, 1.08)); m.box((x + w / 2, y + q / 2, z), (w - gap, q, dep), c, 0, '-y +z' if face < 0 else '-y'); x += w
def person(m, x, z, ry, coat, hair, legs='3c4250', y=.12): # somebody inside, kept simple
    m.push(x, y, z, ry); m.box((0, .42, 0), (.28, .84, .18), legs, .04); m.lathe([(.14, .80), (.19, 1.0), (.21, 1.30), (.13, 1.46), (.055, 1.50)], coat, 8); [m.tube([(s * .20, 1.36, 0), (s * .25, 1.10, -.04), (s * .20, .92, -.16)], .05, coat, 5) for s in (-1, 1)]; m.ball((0, 1.60, 0), (.085, .11, .095), 'd9ab8e'); m.ball((0, 1.64, .02), (.10, .105, .105), hair); m.pop()
PACK = ['b9cf8e', '7f9f5a', 'd8a35a', 'c9694c', 'e4d9b4', '8fb0b8', '5f8f7c', 'd9c06a', 'a8573f']; SOFT = ['b7aa95', '9aa7a8', 'c3b7a4', '8f9b8c', 'b59a86', '7f8b97']
def room(m, x0, x1, y1, dep, wall, floor, light=.55): # shell of the room, open to the street
    m.aux = light; y0 = .10; z0 = .16
    m.quad((x0, y0, dep), (x1, y0, dep), (x1, y1, dep), (x0, y1, dep), wall); m.quad((x0, y0, z0), (x1, y0, z0), (x1, y0, dep), (x0, y0, dep), floor); m.quad((x0, y1, dep), (x1, y1, dep), (x1, y1, z0), (x0, y1, z0), sh(wall, 1.06))
    m.quad((x1, y0, dep), (x1, y0, z0), (x1, y1, z0), (x1, y1, dep), sh(wall, .92)); m.quad((x0, y0, z0), (x0, y0, dep), (x0, y1, dep), (x0, y1, z0), sh(wall, .92))
def shelfwall(m, x0, x1, z, cols, rows=4, y0=.35, y1=2.2, hmax=.32, wmax=.2, c='7d6a56'):
    for i in range(rows): y = y0 + (y1 - y0) * i / rows; m.box(((x0 + x1) / 2, y - .02, z), (x1 - x0, .04, .34), c, 0, '+z'); goods(m, x0 + .04, x1 - .04, y, z - .02, .22, cols, hmax, .07, wmax)
def lampshade(m, x, z, y=2.2, c='e9d2a0', top=2.9): m.tube([(x, y, z), (x, top, z)], .008, IRON, 3); a = m.aux; m.aux = 1.0; m.kind = 11; m.lathe([(.16, y - .14), (.05, y + .02), (.03, y + .05)], c, 8, (x, 0, z)); m.kind = 0; m.aux = a
def table(m, x, z, c='7b5b42', y=.74): m.box((x, y, z), (.74, .05, .62), c, 0); m.tube([(x, .1, z), (x, y, z)], .035, IRON, 5); [m.box((x + s * .58, .52, z), (.36, .05, .36), sh(c, .85), 0) for s in (-1, 1)]; [m.box((x + s * .74, .78, z), (.05, .50, .34), sh(c, .85), 0) for s in (-1, 1)]
def display(m, theme, x0, x1, y1, r):
    w = x1 - x0; c = (x0 + x1) / 2; X = lambda t: x0 + w * t
    if theme == 'pub':
        room(m, x0, x1, y1, 2.6, '6a4d38', '4b3a2f', .62); m.box((c, .62, 2.1), (w * .9, 1.05, .5), '54382a', .02); m.box((c, 1.17, 2.05), (w * .92, .06, .62), '7a5439', 0); shelfwall(m, X(.08), X(.92), 2.48, ['9b5b3a', '5b7a5a', 'c79a4a', '7a3a34', 'd9d2bf'], 2, 1.55, 2.4, .30, .10, '5a3f2e'); [m.tube([(X(q), 1.2, 1.95), (X(q), 1.46, 1.95)], .035, 'c9a350', 6) for q in (.35, .42, .49, .56)]
        [table(m, X(q), 1.0, '6b4a34') for q in (.22, .72)]; [lampshade(m, X(q), 1.1, 2.15, 'f0c57a') for q in (.2, .5, .8)]; person(m, X(.5), 2.45, 0, '5b6b7a', '4a3a30'); person(m, X(.80), 1.55, 160, '7a5a4a', '8a8a88')
    elif theme == 'chippy':
        room(m, x0, x1, y1, 2.6, 'c9d3d6', '8a8f92', .8); m.box((c - .3, .62, 1.35), (w * .78, 1.04, .6), '9fb0b8', .02); m.box((c - .3, 1.20, 1.45), (w * .78, .10, .72), 'd5dde0', .01); m.box((c - .3, 1.45, 1.2), (w * .70, .42, .04), 'b9cdd6', 0); m.box((c, 1.05, 2.4), (w * .9, 1.8, .3), 'aab5ba', 0); m.sign('p_board', c - .2, 2.35, 1.9, 1.9, None, .05); person(m, X(.40), 1.95, 0, 'e8ebea', '5a4636'); person(m, X(.72), .85, 180, '6f7f5f', '3b3430'); [lampshade(m, X(q), 1.3, 2.35, 'f3e3b8') for q in (.3, .7)]
    elif theme == 'cafe':
        room(m, x0, x1, y1, 2.6, 'a98f74', '7b6450', .6); m.box((c + .4, .62, 2.05), (w * .6, 1.04, .5), '5a4334', .02); m.sign('p_chalk', X(.80), 1.95, .62, 2.55, None, .03); [table(m, X(q), z) for q, z in ((.22, .85), (.70, .95))]; person(m, X(.10), .9, 90, '8a5a4a', '6b4a34', y=-.12); [lampshade(m, X(q), .9, 2.1) for q in (.22, .5, .78)]; shelfwall(m, X(.2), X(.6), 2.5, ['f0e8da', 'c9b7a0', '8a6a52'], 2, 1.5, 2.2, .2, .13)
    elif theme == 'clothes':
        room(m, x0, x1, y1, 2.4, 'cfcac2', '9b8f82', .7)
        for i, q in enumerate((.14, .34, .66, .86)): g = SOFT[(i * 2 + r.integers(3)) % 6] if i % 2 else ['5d6f86', '8a5a52', '4f6157', 'a98a5a'][i]; m.push(X(q), .16, .62, r.uniform(-25, 25)); m.lathe([(.16, 0), (.16, .02), (.02, .03), (.02, .55)], 'b9b4ab', 8); m.lathe([(.15, .55), (.20, .85), (.16, 1.08), (.20, 1.32), (.09, 1.48), (.05, 1.56)], g, 9); m.ball((0, 1.66, 0), (.075, .10, .085), 'd8cfc2'); m.pop()
        for z in (1.5, 2.1): m.tube([(X(.1), 1.55, z), (X(.9), 1.55, z)], .015, '8c9196', 4); [m.box((X(.12) + i * .11, 1.14, z), (.05, .74, .36), sh(SOFT[r.integers(6)], r.uniform(.8, 1.1)), 0) for i in range(int(w * .76 / .11))]
    elif theme == 'barber':
        room(m, x0, x1, y1, 2.4, 'c4ccce', '6f7478', .75)
        for q in (.25, .68): m.box((X(q), 1.55, 2.33), (.8, 1.0, .05), 'dfe9ec', 0); m.box((X(q), .95, 2.15), (.9, .06, .4), '8a6a50', 0); m.push(X(q), 0, 1.4); m.lathe([(.26, .1), (.26, .14), (.05, .18), (.05, .5)], '9aa3a8', 10); m.box((0, .58, 0), (.52, .14, .5), '7a3a36', .04); m.box((0, .98, -.24), (.48, .70, .12), '7a3a36', .04); m.pop()
        person(m, X(.40), 1.5, 90, '3f4650', '2b2523')
    elif theme in ('estate', 'travel'):
        room(m, x0, x1, y1, 2.4, 'd8d4c8', '8d8678', .7); [m.sign('p_house' if theme == 'estate' else 'p_sea', X((i + .5) / 6), .98 + j * .52, .32 if theme == 'estate' else .34, .40) for i in range(6) for j in range(3 if theme == 'estate' else 2)]; m.box((X(.65), .85, 1.6), (1.2, .06, .6), 'a98a68', 0); m.box((X(.65), .5, 1.6), (1.1, .7, .05), '8d7358', 0); person(m, X(.65), 1.95, 0, '4a5a72', '6b4a34', y=-.15); m.box((X(.55), 1.06, 1.6), (.4, .28, .03), '3a4048', 0)
    elif theme in ('bank', 'law'):
        room(m, x0, x1, y1, 2.4, 'cfd3d2' if theme == 'bank' else '9b8670', '7a7f84', .65); m.box((c, .62, 2.0), (w * .85, 1.04, .4), '8b6a4a', .02); m.box((c, 1.6, 2.0), (w * .85, .8, .03), 'b9ccd2', 0); [m.sign(q, X(t), 1.45, .46, .35) for q, t in (('p_sea', .14), ('p_staff', .84))]
        if theme == 'law': shelfwall(m, X(.05), X(.95), 2.3, ['6b3a33', '3f5a4a', '8a6a3f', '39465c'], 4, .5, 2.4, .32, .08)
        person(m, X(.45), 2.3, 0, '3c4656', '7a7068')
    elif theme == 'furniture':
        room(m, x0, x1, y1, 2.6, 'd6cdbd', '9a8468', .7); m.box((X(.28), .48, 1.0), (1.7, .30, .8), '7f8f86', .06); m.box((X(.28), .82, 1.34), (1.7, .6, .2), '7f8f86', .06); [m.box((X(.28) + s * .85, .62, 1.0), (.2, .5, .8), '7f8f86', .05) for s in (-1, 1)]; m.tube([(X(.60), .1, 1.0), (X(.60), 1.5, 1.0)], .02, IRON, 5); m.aux = 1.0; m.kind = 11; m.lathe([(.22, 1.42), (.13, 1.74)], 'f0dcae', 10, (X(.60), 0, 1.0)); m.kind = 0; m.aux = .7; table(m, X(.82), 1.1, 'a9825a'); m.box((X(.45), 1.6, 2.55), (1.4, .9, .04), '8a9fa8', 0); m.box((X(.80), .9, 2.3), (.9, 1.6, .4), '8b6a4a', .02)
    elif theme in ('tech', 'phones'):
        room(m, x0, x1, y1, 2.4, 'aeb9c0', '6b7278', .8); [m.box((X(q), .62, .75), (.9, 1.0, .45), 'dfe4e6', .02) for q in (.2, .8)]
        for q in (.12, .28, .72, .88): m.box((X(q), 1.32, .75), (.36, .26, .03), '2b3138', 0); m.aux = 1.; m.box((X(q), 1.32, .73), (.32, .22, .01), ['5fb0c0', '7a8fc4', '8fbf9a', 'c98f6a'][int(q * 8) % 4], 0); m.aux = .8
        shelfwall(m, X(.08), X(.92), 2.3, ['39424c', 'dfe4e6', '5f7f96'], 4, .5, 2.3, .28, .3, '9aa3a8'); person(m, X(.52), 1.7, 0, '4a5f6b', '3a3230')
    elif theme in ('hardware', 'chandler', 'antiques', 'pawn', 'toys', 'music', 'books', 'charity', 'cycles', 'surf', 'gallery', 'optician', 'shoes', 'vape', 'tattoo', 'offie', 'news', 'sweets'):
        cols = dict(offie=['5b7a5a', '7a3a34', 'c79a4a', '3f5a4a', 'd9d2bf'], books=['7a4a3c', '4a5f72', '8a7a4a', '5a6b52', 'c9b99a', '6a4a62'], toys=['d08a4a', '5f8fb0', 'c9594a', 'e0c060', '7fa36a'], sweets=['e0a0a8', 'f0dcc0', 'c96a72', '9fc4c4', 'e8c874'], vape=['7a6a9a', '9fb4c4', '4a4f62', 'c0b4d0'], news=PACK).get(theme, SOFT); room(m, x0, x1, y1, 2.4, 'bdb3a2' if theme != 'vape' else '8f8aa0', '7d7264', .6)
        shelfwall(m, X(.04), X(.96), 2.25, cols, 5, .3, 2.45, .30, .16); [m.box((X(q), .55, .55), (w * .36, .22, .55), '8a7258', 0) for q in (.24, .76)]; [goods(m, X(a), X(b), .66, .55, .3, cols, .46, .14, .30) for a, b in ((.08, .40), (.60, .92))]; [goods(m, X(a), X(b), .66, .72, .2, cols, .74, .16, .30) for a, b in ((.08, .40), (.60, .92))]
        if theme == 'cycles' or theme == 'surf': [m.box((X(q), 1.2, 1.2), (.42, 1.9, .07), k, .03) for q, k in ((.2, '4f8fa6'), (.34, 'd9a35a'), (.75, 'c9614a'))]
        if theme == 'music': [m.lathe([(0, 0), (.16, .004), (.16, .012), (0, .016)], '26262b', 14, (X(q), 1.5 + .3 * (i % 2), 2.02), True, 2) for i, q in enumerate((.12, .28, .44, .60, .76, .90))]
        if theme == 'gallery': [m.box((X(q), 1.55, 1.9), (.7, .9, .04), k, 0) for q, k in ((.18, '7f9fae'), (.5, 'c9a06a'), (.82, '8a5f56'))]
        person(m, X(.52), 1.55, r.uniform(-60, 60), SOFT[r.integers(6)], ['6b4a34', '3b322e', '9a9a96'][r.integers(3)])
    elif theme in ('kebab', 'pizza', 'curry', 'bakery', 'icecream', 'butcher', 'grocer', 'chemist'):
        cols = dict(bakery=['c9925a', 'b87a42', 'dcb27a', 'a8683a'], butcher=['b05a50', 'c98a7a', 'd9d2c4'], grocer=['7f9f4a', 'c9694c', 'd99a3e', '5f7f3f', 'b9cf8e'], icecream=['e8c9c4', 'c4dcc4', 'f0e2b4', '9a6a4a'], chemist=['e4ebe8', '8fb8ac', 'c4d4d8', 'd9a08a']).get(theme, SOFT); room(m, x0, x1, y1, 2.4, 'd9d2c2', '8a8278', .72)
        m.box((c, .60, 1.25), (w * .86, 1.0, .6), 'c4beb0', .02); m.box((c, 1.28, 1.2), (w * .84, .34, .5), 'cfdcdf', 0); goods(m, X(.10), X(.90), 1.11, .98, .06, cols, .20, .10, .22); shelfwall(m, X(.06), X(.94), 2.28, cols, 3, 1.3, 2.5, .26, .18); goods(m, X(.08), X(.42), .62, .52, .34, cols, .22, .12, .24); m.box((X(.25), .40, .52), (w * .36, .44, .5), '9a7a58', 0); goods(m, X(.60), X(.92), .62, .52, .34, cols, .22, .12, .24); m.box((X(.76), .40, .52), (w * .34, .44, .5), '9a7a58', 0); person(m, X(.45), 1.85, 0, 'e4e4de', '5a4636'); [lampshade(m, X(q), 1.1, 2.3, 'f0dcae') for q in (.25, .5, .75)]
    elif theme == 'launderette':
        room(m, x0, x1, y1, 2.4, 'c4d6dc', '9aa4a6', .85)
        for i in range(int(w / .75)): x = X(.08) + i * .72; m.box((x, .62, 2.1), (.68, 1.04, .5), 'e6eaea', .02); m.lathe([(.22, 0), (.22, .03), (.17, .05), (0, .05)], '8c9aa2', 14, (x, .62, 1.84), True, 2); m.box((x, 1.72, 2.2), (.68, .9, .4), 'dfe4e4', .02); m.lathe([(.24, 0), (.24, .03), (.19, .05), (0, .05)], '5f6f7a', 14, (x, 1.72, 1.98), True, 2)
        m.box((c, .45, 1.0), (w * .6, .07, .4), '9a7a58', 0); person(m, X(.35), 1.2, 60, '9a6a72', '8a8278')
    elif theme in ('flowers',):
        room(m, x0, x1, y1, 2.4, 'c9cfc0', '8a8a78', .7)
        for i in range(16): x, z = X(r.uniform(.05, .95)), r.uniform(.4, 1.2); y = .14 + (z - .4) * .9; m.lathe([(.09, y), (.13, y + .30)], ['8a9a9a', '6b7a72', 'b98a62'][i % 3], 8, (x, 0, z)); m.kind = 7; [m.ball((x + r.uniform(-.13, .13), y + r.uniform(.34, .62), z + r.uniform(-.1, .1)), r.uniform(.05, .085), k, 5, 4) for k in ['5a8a4a', '4a7a42', '6f9a52'] + [['d9708a', 'e8c04a', 'd9d4e8', 'c9594a', 'e89a5a'][i % 5]] * 5]; m.kind = 0
        person(m, X(.6), 1.8, 0, '5f7a62', '7a4a34')
    elif theme == 'gym':
        room(m, x0, x1, y1, 2.6, '8d8f92', '4a4d52', .7); [(m.tube([(X(q) - .8, 1.05, 1.4), (X(q) + .8, 1.05, 1.4)], .02, 'c9cfd4', 5), [m.lathe([(.22, -.03), (.22, .03), (0, .03)], '2b2d31', 14, (X(q) + s * .72, 1.05, 1.4), True, 0) for s in (-1, 1)], m.box((X(q), .45, 1.5), (.3, .1, 1.1), '7a3a36', .02)) for q in (.28, .74)]; m.tube([(X(.5), 2.8, 1.9), (X(.5), 2.1, 1.9)], .02, IRON, 4); m.lathe([(0, 1.0), (.19, 1.05), (.19, 2.0), (0, 2.1)], '7a3a36', 10, (X(.5), 0, 1.9)); person(m, X(.55), 1.4, 20, 'c9614a', '3b322e'); person(m, X(.15), 1.9, 200, '4f6f8a', '6b4a34')
    elif theme == 'empty': room(m, x0, x1, y1, 2.0, 'aaa598', '7d776c', .15); [m.box((X(q), .3, 1.2), (.5, .4, .4), 'a58a64', 0) for q in (.3, .42)]
    else: room(m, x0, x1, y1, 2.4, 'cfc9bc', '8a8278', .6); m.box((c, .6, 1.6), (w * .5, 1.0, .5), '8b7a62', .02); [m.sign('p_staff', X(q), 1.5, .42, .35) for q in (.12, .88)]; person(m, X(.5), 2.0, 0, '4a5a72', '6b4a34')
    m.aux = 0.; m.kind = 0
# ------------------------------------------------------------------ shopfronts
def front(m, g, w, sp, lod): # timber front between two pilasters; returns the opening
    c = sp['col']; hi, lo = sh(c, 1.16), sh(c, .80); r = m.rng; hw = w / 2; pw = .34; TOP = 2.62; FB, FT = 2.74, 3.30; door = sp.get('door', 'c'); th = sp.get('theme', sp['id']); dw = .98; panes = sp.get('panes', 3)
    m.kind = 0
    for s in (-1, 1): # pilaster, plinth, cap and scroll bracket
        x = s * (hw - pw / 2 - .02); m.box((x, .19, -.10), (pw, .38, .24), lo, 0 if lod else .012, '+z'); m.box((x, 1.50, -.075), (pw - .06, 2.26, .17), c, 0 if lod else .01, '+z')
        if not lod: m.box((x, 1.50, -.165), (pw - .17, 1.90, .016), lo, 0, '+z'); m.box((x, 1.50, -.176), (pw - .21, 1.84, .012), c, 0, '+z')
        m.box((x, 2.66, -.11), (pw + .02, .10, .26), hi, 0 if lod else .01, '+z')
        m.push(x + pw / 2 - .02, 0, 0, 90); Z = [(0, 3.42), (.34, 3.42), (.36, 3.34), (.33, 3.10), (.24, 2.92), (.15, 2.82), (.14, 2.71), (0, 2.71)]; m.poly([(q, y) for q, y in Z], -(pw - .04), 0, c, True, True); m.pop()
        if not lod: m.lathe([(.07, 0), (.07, .02), (.03, .03), (0, .03)], hi, 10, (x, 3.18, -.345), True, 2)
    # fascia board tipped forward, cornice over it
    fw = w - 2 * pw - .02; a = -.13; b = -.25
    if sp.get('sign'): u = SG['f_' + sp['sign']]; m.kind = 6; m.quad((-fw / 2, FB, a), (fw / 2, FB, a), (fw / 2, FT, b), (-fw / 2, FT, b), 'ffffff', [(u[2], u[3]), (u[0], u[3]), (u[0], u[1]), (u[2], u[1])]); m.kind = 0
    else: m.quad((-fw / 2, FB, a), (fw / 2, FB, a), (fw / 2, FT, b), (-fw / 2, FT, b), c)
    m.quad((-fw / 2, FB, 0.02), (fw / 2, FB, .02), (fw / 2, FB, a), (-fw / 2, FB, a), lo)
    P = [(.0, 3.60), (-.42, 3.52), (-.42, 3.47), (-.36, 3.45), (-.33, 3.40), (-.27, 3.38), (-.25, FT)] if not lod else [(0, 3.60), (-.42, 3.52), (-.42, 3.45), (-.25, FT)]; m.prof(P, -hw, hw, hi)
    if not lod: m.kind = 13; m.quad((-hw, 3.61, .0), (-hw, 3.53, -.42), (hw, 3.53, -.42), (hw, 3.61, 0), LEAD); m.kind = 0
    if not lod and sp.get('dentil', True): n = int(fw / .16); [m.box((-fw / 2 + (i + .5) * fw / n, 3.405, -.30), (.075, .055, .07), c, 0, '+z +y') for i in range(n)]
    # glazing: door bay and window bays
    L, R_ = -hw + pw + .02, hw - pw - .02; W = R_ - L; sr = sp.get('riser', .55); tr = sp.get('transom', 2.05)
    if door == 'c': dx = 0.
    elif door == 'l': dx = R_ - dw / 2 - .10 # seen from the street, left is +x
    else: dx = L + dw / 2 + .10
    bays = [(L, dx - dw / 2 - .05), (dx + dw / 2 + .05, R_)]; bays = [q for q in bays if q[1] - q[0] > .35]; rec = .55 if door == 'c' and W > 3.6 and not sp.get('flush') else .06
    for x0, x1 in bays:
        wd = x1 - x0; cx = (x0 + x1) / 2; m.box((cx, sr / 2 + .04, .02), (wd, sr - .04, .10), c, 0, '+z'); m.box((cx, .06, -.005), (wd, .12, .13), sp.get('plinth', '6b6f72'), 0, '+z'); m.box((cx, sr + .03, -.03), (wd, .06, .16), hi, 0 if lod else .01, '+z'); m.box((cx, TOP + .05, .02), (wd, .16, .10), c, 0, '+z')
        n = max(1, round(wd / (W / max(panes, 1) if panes else 1.)))
        if not lod:
            for i in range(n): q = x0 + wd * (i + .5) / n; m.box((q, sr / 2 + .10, -.038), (wd / n - .16, sr - .26, .014), lo, 0, '+z'); m.box((q, sr / 2 + .10, -.048), (wd / n - .22, sr - .32, .012), c, 0, '+z')
        for i in range(n + 1): m.box((x0 + .035 + (wd - .07) * i / n, (sr + TOP) / 2, .02), (.07, TOP - sr, .09), hi if i in (0, n) else c, 0, '+z +y -y')
        if tr: m.box((cx, tr, .025), (wd, .055, .08), c, 0, '+z +x -x')
        if tr and not lod and sp.get('leaded'): nn = n * 3; [m.box((x0 + wd * (i + .5) / nn, (tr + TOP) / 2, .03), (.022, TOP - tr, .03), c, 0, '+z +y -y') for i in range(nn) if i % 3 != 2 or True]
        for i in range(n): a_, b_ = x0 + .035 + (wd - .07) * i / n, x0 + .035 + (wd - .07) * (i + 1) / n; (g.quad if not lod else (lambda *q: None))((a_, sr, .045), (b_, sr, .045), (b_, TOP, .045), (a_, TOP, .045), np.array([r.random(), 0, 0]), [(a_, sr), (b_, sr), (b_, TOP), (a_, TOP)])
        if lod: glass(m, x0 + .05, x1 - .05, sr, TOP, .05, r.random(), 5)
    # door leaf, light over it, step
    zz = rec; f = sp.get('dcol', c); m.box((dx, .05, zz * .5 - .04), (dw + .16, .10, zz + .16), 'a9a294', 0, '+z')
    [m.box((dx + s * (dw / 2 + .025), 1.36, .02), (.07, 2.62, .10), hi, 0, '+z') for s in (-1, 1)]; m.box((dx, TOP + .05, .02), (dw + .1, .16, .10), c, 0, '+z')
    if rec > .1 and not lod: [m.quad((dx + s * dw / 2, .1, .07 if s > 0 else zz), (dx + s * dw / 2, .1, zz if s > 0 else .07), (dx + s * dw / 2, TOP, zz if s > 0 else .07), (dx + s * dw / 2, TOP, .07 if s > 0 else zz), sh(c, .9)) for s in (1, -1)]; m.quad((dx - dw / 2, TOP, zz), (dx + dw / 2, TOP, zz), (dx + dw / 2, TOP, .07), (dx - dw / 2, TOP, .07), sh(c, .9))
    m.box((dx, .10 + .48, zz + .03), (dw - .02, .94, .05), f, 0, '+z'); [m.box((dx + s * (dw / 2 - .06), 1.60, zz + .03), (.11, 1.12, .05), f, 0, '+z') for s in (-1, 1)]; m.box((dx, 2.11, zz + .03), (dw - .02, .10, .05), f, 0, '+z')
    if not lod: m.box((dx, .56, zz - .002), (dw - .26, .62, .014), sh(f, .78), 0, '+z'); m.box((dx, .56, zz - .012), (dw - .34, .54, .012), f, 0, '+z'); m.box((dx, .17, zz - .006), (dw - .06, .14, .012), 'b9a25c', 0, '+z', 10); m.kind = 10; m.tube([(dx - dw * .34, 1.05, zz - .01), (dx - dw * .34, 1.05, zz - .06), (dx - dw * .34, 1.45, zz - .06), (dx - dw * .34, 1.45, zz - .01)], .014, 'b9a25c', 5); m.kind = 0; m.sign('p_open', dx, 1.62, .30, zz + .012); m.box((dx, 2.40, zz + .03), (dw - .02, .06, .05), f, 0, '+z') if False else None
    if not lod: g.quad((dx - dw / 2 + .11, 1.05, zz + .035), (dx + dw / 2 - .11, 1.05, zz + .035), (dx + dw / 2 - .11, 2.06, zz + .035), (dx - dw / 2 + .11, 2.06, zz + .035), np.array([r.random(), 0, 0]), [(dx - .4, 1.05), (dx + .4, 1.05), (dx + .4, 2.06), (dx - .4, 2.06)]); g.quad((dx - dw / 2, 2.16, zz + .035), (dx + dw / 2, 2.16, zz + .035), (dx + dw / 2, TOP, zz + .035), (dx - dw / 2, TOP, zz + .035), np.array([r.random(), 0, 0]), [(dx - .5, 2.16), (dx + .5, 2.16), (dx + .5, TOP), (dx - .5, TOP)])
    else: glass(m, dx - dw / 2 + .1, dx + dw / 2 - .1, 1.05, TOP, zz + .02, r.random(), 5)
    if not lod: display(m, th, L + .02, R_ - .02, 2.86, r)
    return dx
def swanlamps(m, xs, y=3.62): # little brass lamps leaning over the sign
    m.kind = 10
    for x in xs: m.tube([(x, y - .10, -.30), (x, y + .16, -.34), (x, y + .25, -.50), (x, y + .17, -.66), (x, y + .06, -.70)], .014, IRON, 5); m.push(x, y + .02, -.71, 0, 25); m.lathe([(.115, -.06), (.10, -.02), (.04, .03), (.02, .06)], IRON, 9); m.kind = 11; m.aux = 1.; m.ball((0, -.05, 0), .045, 'ffe2a8', 6, 4); m.aux = 0; m.kind = 10; m.pop()
    m.kind = 0
def hang(m, x, y, sign, w=.80, out=1.0): # wrought bracket and a double-sided board, square to the wall
    m.kind = 10; L = out + .14; m.tube([(x, y, 0), (x, y, -L)], .016, IRON, 5); m.tube([(x, y - .42, 0), (x, y - .30, -.16), (x, y - .06, -.34)], .011, IRON, 5); m.box((x, y - .16, -.01), (.05, .62, .02), IRON, 0); a = np.linspace(0, 7.2, 16); m.tube([(x, y + .10 + .075 * (1 - q / 9) * np.sin(q), -.20 - .075 * (1 - q / 9) * np.cos(q)) for q in a], .008, IRON, 4); m.tube([(x, y - .0, -L), (x, y + .07, -L - .03), (x, y + .09, -L + .03)], .010, IRON, 4)
    ht = w / SG[sign][4]; zc = -out / 2 - .14; [m.tube([(x, y, zc + s * w * .38), (x, y - .09, zc + s * w * .38)], .008, IRON, 4) for s in (-1, 1)]; m.kind = 0
    m.push(x, y - .09 - ht / 2, zc, 90); m.box((0, 0, 0), (w, ht, .035), '2a2c30', 0); m.sign(sign, 0, 0, w, -.019); m.pop(); m.push(x, y - .09 - ht / 2, zc, -90); m.sign(sign, 0, 0, w, -.019); m.pop()
def basket(m, x, y, out=.62, seed=3): # bracket, wire bowl, flowers spilling over
    r = np.random.default_rng(seed); m.kind = 10; m.tube([(x, y, 0), (x, y + .02, -out)], .013, IRON, 5); m.tube([(x, y - .34, 0), (x, y - .22, -.18), (x, y, -.38)], .010, IRON, 4); m.box((x, y - .14, -.008), (.04, .46, .016), IRON, 0); z = -out + .04; [m.tube([(x, y, z), (x + np.cos(a) * .19, y - .44, z + np.sin(a) * .19)], .004, IRON, 3) for a in (0, 2.1, 4.2)]
    m.kind = 8; m.lathe([(.0, y - .74), (.10, y - .72), (.18, y - .62), (.215, y - .47)], '7d5a3a', 10, (x, 0, z)); m.kind = 7
    for i in range(34): a = r.uniform(0, 6.283); q = r.uniform(.05, .26) ** .8; m.ball((x + np.cos(a) * q, y - .42 - (q > .2) * r.uniform(0, .34) + r.uniform(-.03, .09), z + np.sin(a) * q), r.uniform(.045, .085), ['4c7a42', '5f9150', '3f6b3c', '7aa35a'][i % 4], 5, 4)
    for i in range(40): a = r.uniform(0, 6.283); q = r.uniform(.06, .29); m.ball((x + np.cos(a) * q, y - .36 - (q > .2) * r.uniform(0, .30) + r.uniform(-.02, .10), z + np.sin(a) * q), r.uniform(.022, .040), ['d9566a', 'e8873e', 'f0c14a', 'e9e2ee', 'c65a9a', 'd9566a'][i % 6], 5, 3)
    m.kind = 0
# ------------------------------------------------------------------ whole buildings
def chimney(m, x, z, y, col, lod, pots=3, ht=1.5):
    m.kind = 1; w = .52 + .26 * pots * .5; m.push(x, y, z)
    for (a, b), ry in (((w, .62), 0), ((.62, w), 90), ((w, .62), 180), ((.62, w), 270)): m.push(0, 0, 0, ry); m.wall(-a / 2, a / 2, -1.2, ht, [], col, 1, x * 3.1, 9, -b / 2); m.pop()
    m.box((0, ht - .20, 0), (w + .10, .10, .72), sh(col, .92), 0); m.kind = 9; m.box((0, ht + .04, 0), (w + .16, .10, .78), 'b9ab96', 0); m.kind = 0
    if not lod: [m.lathe([(.125, ht + .08), (.115, ht + .14), (.095, ht + .44), (.12, ht + .50), (.10, ht + .52)], ['b9795a', 'c08a68', 'a96a50'][i % 3], 8, (-w / 2 + (i + .5) * w / pots, 0, 0)) for i in range(pots)]
    else: m.box((0, ht + .28, 0), (w - .1, .36, .2), 'b9795a', 0)
    m.pop()
def shop(sp, lod=0):
    m = Mesh(sum(map(ord, sp['id'])) * 7 + 3); g = Mesh(5); r = m.rng; w = sp['w']; hw = w / 2; fl = sp.get('fl', 3); wall, wk = sp['wall'], 1 if sp.get('brick') else 2; st = sp.get('stone', STONE); G0 = 3.62; Hh = [2.85, 2.55, 2.4]; Y = G0 + sum(Hh[:fl - 1]) + .15; seed = r.uniform(0, 40); step = .75 if not lod else 9.
    # upper wall with its openings
    holes, wins = [], []; y = G0
    for f in range(fl - 1):
        ht = [1.78, 1.42, 1.15][f]; ys = y + .62 if f == 0 else y + .55; n = sp.get('win', 2); ww = sp.get('ww', .98); ori = sp.get('oriel') if f == 0 else None
        for i in range(n):
            cx = -hw + w * (i + .5) / n if n > 1 else 0
            if n == 2: cx = (-1 if i == 0 else 1) * w * .245
            if ori is not None and abs(cx - ori[0]) < ori[1] / 2 + .45: continue
            holes.append((cx - ww / 2, cx + ww / 2, ys, ys + ht)); wins.append((cx, ys, ww, ht))
        y += Hh[f]
    m.wall(-hw, hw, G0 - .4, Y, holes if not lod else [], wall, wk, seed, step)
    for cx, ys, ww, ht in wins: sash(m, cx, ys, ww, ht, lod, wall, sp.get('bars', (1, 0)), st, sp.get('head', 'key'), sp.get('fc', WH), -.05 if lod else 0.)
    if sp.get('oriel'): oriel(m, sp['oriel'][0], G0 + .52, G0 + .52 + 2.45, sp['oriel'][1], lod, sp.get('fc', WH))
    # sides, back, roof
    side, sk = sp.get('side', (wall, wk)); d = D; rh = sp.get('rh', 2.3); top = Y + (.35 if sp.get('parapet') else 0)
    for s in (-1, 1):
        m.push(s * hw, 0, d / 2, 90 * -s if False else (90 if s < 0 else -90)); hs = []
        cs = sp.get('corner') == s
        if cs and not lod: hs = [(-q - .45, -q + .45, G0 + .75, G0 + .75 + 1.5) if False else (q - .45, q + .45, yy, yy + 1.45) for q in (-2.2, 1.6) for yy in ((G0 + .75, G0 + 3.45) if fl > 2 else (G0 + .75,))]
        m.wall(-d / 2, d / 2, 0, top, hs, side, sk, seed + 11.3 * s, .9 if not lod else 9.)
        if cs:
            for a, b, c0, d0 in ([(q - .45, q + .45, yy, yy + 1.45) for q in (-2.2, 1.6) for yy in ((G0 + .75, G0 + 3.45) if fl > 2 else (G0 + .75,))]): sash(m, (a + b) / 2, c0, .9, 1.45, lod, side, (1, 0), st, sp.get('head', 'key'), sp.get('fc', WH), -.05 if lod else 0.)
            if not lod: m.kind = 9; m.box((0, .30, -.03), (d, .60, .07), sh(side, .70) if sk == 1 else 'a59a88', .01, '+z'); m.kind = 0; m.box((2.9, 2.0, -.02), (.34, .24, .04), '4a4d50', .008, '+z'); [m.box((2.9, 1.92 + i * .045, -.045), (.28, .014, .012), '2c2f32', 0, '+z') for i in range(5)]
        gk = m.kind; m.kind = sk; m.add([(-d / 2, top, 0), (d / 2, top, 0), (0, top + rh, 0)] if not sp.get('flat') else [(-d / 2, top, 0), (d / 2, top, 0), (0, top, 0)], [(0, 1, 2)], side, None, [(-d / 2 + seed, top), (d / 2 + seed, top), (seed, top + rh)]); m.kind = gk; m.pop()
    m.push(0, 0, d, 180); m.wall(-hw, hw, 0, Y, [], sh(wall, .95), wk, seed + 3, 9.); m.pop()
    m.kind = 3; sl = np.hypot(d / 2 + .3, rh); ez = Y - .02; rz = Y + rh
    if sp.get('flat'): m.kind = 13; m.quad((-hw, Y - .1, 0), (hw, Y - .1, 0), (hw, Y - .1, d), (-hw, Y - .1, d), '8b9094')
    else:
        rc = sp.get('roof', '66707a'); m.quad((-hw, ez, -.26), (hw, ez, -.26), (hw, rz, d / 2), (-hw, rz, d / 2), rc, [(0, 0), (w, 0), (w, sl), (0, sl)]); m.quad((hw, ez, d + .26), (-hw, ez, d + .26), (-hw, rz, d / 2), (hw, rz, d / 2), rc, [(0, 0), (w, 0), (w, sl), (0, sl)]); m.kind = 0; m.box((0, rz + .03, d / 2), (w, .12, .24), sh(rc, .8), 0)
    m.kind = 0
    # eaves: moulded cornice with blocks, or a parapet
    ec = sp.get('eaves', st)
    if sp.get('parapet'): m.kind = 9; m.wall(-hw, hw, Y, Y + .62, [], wall, wk, seed, 9., -.0); m.kind = 9; m.box((0, Y + .66, .08), (w + .04, .10, .40), ec, 0 if lod else .012); m.prof([(0, Y + .16), (-.26, Y + .10), (-.26, Y + .03), (-.16, Y - .04), (-.08, Y - .16), (0, Y - .20)], -hw, hw, ec); m.kind = 0
    else: m.kind = 9; m.prof([(.0, Y + .06), (-.30, Y + .02), (-.30, Y - .07), (-.20, Y - .13), (-.10, Y - .17), (-.08, Y - .30), (0, Y - .33)] if not lod else [(0, Y + .06), (-.30, Y + .02), (-.30, Y - .07), (0, Y - .33)], -hw, hw, ec); m.kind = 0
    if not lod: n = int(w / .30); m.kind = 9; [m.box((-hw + (i + .5) * w / n, Y - .16, -.17 if not sp.get('parapet') else -.12), (.10, .075, .10), sh(ec, .97), 0, '+z +y') for i in range(n)]; m.kind = 0
    if not sp.get('parapet') and not lod: m.kind = 10; m.tube([(-hw, Y + .02, -.34), (hw, Y + .02, -.34)], .055, sp.get('pipe', '3a3f44'), 6); m.kind = 0
    if sp.get('chim', True) and not sp.get('flat'): chimney(m, sp.get('chimx', hw - .55), d / 2, Y + rh, sp.get('chimc', 'a5664f' if wk != 1 else wall), lod, sp.get('pots', 4))
    if sp.get('dormer'):
        for q in sp['dormer']: m.push(q, Y + .55, .95); m.box((0, .50, .6), (1.15, 1.0, 1.5), 'c9ccca', 0, '-y'); glass(m, -.42, .42, .10, .92, -.155, r.random()); [m.box((s * .46, .5, -.17), (.09, .95, .06), WH, 0) for s in (-1, 0, 1)]; [m.box((0, yy, -.17), (1.0, .08, .06), WH, 0) for yy in (.06, .96)]; m.kind = 13; m.poly([(-.72, 1.0), (.72, 1.0), (0, 1.48)], -.24, 1.5, '66707a'); m.kind = 0; m.pop()
    # quoins, string course, downpipe
    if sp.get('quoin') and not lod: m.kind = 9; [m.box((s * (hw - (.17 if i % 2 else .12)), G0 + .16 + i * .40, -.018), (.34 if i % 2 else .24, .34, .05), st, .008, '+z') for s in (-1, 1) for i in range(int((Y - G0 - .4) / .40))]; m.kind = 0
    if sp.get('band') and fl > 2: m.kind = 9; m.box((0, G0 + Hh[0] + .20, -.03), (w, .14, .08), st, 0, '+z'); m.kind = 0
    if not lod and sp.get('drain', True): px = sp.get('px', -hw + .13); m.kind = 10; m.tube([(px, 3.60, -.09), (px, Y - .30, -.09), (px, Y - .10, -.24), (px, Y - .02, -.33)], .042, sp.get('pipe', '3a3f44'), 6); m.box((px, Y - .36, -.10), (.20, .20, .15), sp.get('pipe', '3a3f44'), 0); [m.box((px, yy, -.06), (.15, .035, .10), sp.get('pipe', '3a3f44'), 0) for yy in np.arange(4.2, Y - .6, 1.5)]; m.kind = 0
    # ground floor
    dx = front(m, g, w, sp, lod)
    if not lod:
        for x, y in sp.get('hang', []): hang(m, x, y, sp['board'], sp.get('bw', .74), .95 if sp['board'] != 'h_pub' else 1.02)
        for i, (x, y) in enumerate(sp.get('baskets', [])): basket(m, x, y, .66, i + 3)
        if sp.get('lamps'): swanlamps(m, [(-hw + w * (i + .5) / sp['lamps']) for i in range(sp['lamps'])])
        if sp.get('menu') is not None: x = sp['menu']; m.box((x, 1.45, -.18), (.34, .48, .05), '2a2c30', .006, '+z'); m.sign('p_menu', x, 1.45, .28, -.207)
        for n, x, y, ww in sp.get('post', []): m.sign(n, x, y, ww, .035)
    else:
        for x, y in sp.get('hang', []): m.push(x, y - .5, -.65); m.box((0, 0, 0), (.05, .8, .76), '3a3f48', 0); m.pop()
        for x, y in sp.get('baskets', []): m.kind = 7; m.ball((x, y - .45, -.6), (.27, .26, .27), '6b8a4c', 6, 4); m.kind = 0
    return m, g, dx
def finish(m, g, lod):
    V, N, C, U, K, F = m.arrays(); A = shade(V, N, F, None, 36 if not lod else 24, 1.3); A = np.where((K[:, 0] == 4) | (K[:, 0] == 5) | (K[:, 0] == 11), 1., .12 + .88 * A); o = {'a': (V, N, C, A, U, K, F)}
    if g.F: V, N, C, U, K, F = g.arrays(); o['g'] = (V, N, C, np.ones(len(V)), U, K, F)
    return o

# ------------------------------------------------------------------ the supermarket
def crate(m, x, y, z, w, d, cols, seed, ry=0, c='6f8f5a'): # tray of loose produce
    r = np.random.default_rng(seed); m.push(x, y, z, ry); m.box((0, .07, 0), (w, .14, d), c, 0, '+y'); m.box((0, .06, 0), (w - .04, .10, d - .04), sh(c, .5), 0); n = max(3, int(w * d / .012)); [m.ball((r.uniform(-.5, .5) * (w - .10), .13 + r.uniform(0, .05), r.uniform(-.5, .5) * (d - .10)), r.uniform(.042, .060), cols[r.integers(len(cols))], 5, 4) for _ in range(min(n, 26))]; m.pop()
def superm(lod=0):
    m, g = Mesh(77), Mesh(5); w = 14.4; hw = w / 2; r = m.rng; brick, st = 'a5624c', 'd2c8b3'; fr = '3b4350'; navy = '3a4d60'; G0 = 4.75; Y = G0 + 5.3; step = .8 if not lod else 9.
    # brick above, stone-dressed windows
    holes, wins = [], []
    for f, (ys, ht) in enumerate(((G0 + .55, 1.85), (G0 + 3.10, 1.45))):
        for i in range(6): cx = -hw + 1.35 + (w - 2.7) * i / 5; holes.append((cx - .55, cx + .55, ys, ys + ht)); wins.append((cx, ys, 1.10, ht))
    m.wall(-hw, hw, 4.2, Y, holes if not lod else [], brick, 1, 3.3, step); [sash(m, *q, lod, brick, (0, 0), st, 'key', WH, -.05 if lod else 0.) for q in wins]
    for s in (-1, 1): m.push(s * hw, 0, D / 2, 90 if s < 0 else -90); m.wall(-D / 2, D / 2, 0, Y + .6, [], brick, 1, 9 * s, 1. if not lod else 9.); m.pop()
    m.push(0, 0, D, 180); m.wall(-hw, hw, 0, Y + .6, [], brick, 1, 0, 9.); m.pop(); m.kind = 13; m.quad((-hw, Y + .05, 0), (hw, Y + .05, 0), (hw, Y + .05, D), (-hw, Y + .05, D), '8b9094')
    m.wall(-hw, hw, Y, Y + .60, [], brick, 1, 3.3, 9.); m.kind = 9; m.box((0, Y + .64, .08), (w + .04, .10, .40), st, .012); m.prof([(0, Y + .18), (-.30, Y + .12), (-.30, Y + .03), (-.18, Y - .05), (-.09, Y - .18), (0, Y - .22)], -hw, hw, st)
    if not lod: [m.box((-hw + (i + .5) * w / 44, Y - .06, -.15), (.13, .11, .16), st, 0, '+z +y') for i in range(44)]
    # rendered piers at each end, stone fascia frame
    m.kind = 2
    for s in (-1, 1): m.box((s * (hw - .32), 2.38, -.06), (.64, 4.75, .30), 'ddd5c3', .012, '+z'); m.box((s * (hw - .32), .25, -.075), (.66, .50, .33), 'a79d8c', .012, '+z')
    m.kind = 0; fw = w - 1.28; fy0, fy1 = 3.16, 4.62; z = -.42
    m.box((0, (fy0 + fy1) / 2, z / 2 + .02), (fw, fy1 - fy0, -z), sh(navy, .86), 0, '+z -z'); u = SG['f_super']; m.kind = 6; m.quad((-fw / 2, fy0, z + .02), (fw / 2, fy0, z + .02), (fw / 2, fy1, z + .02), (-fw / 2, fy1, z + .02), 'ffffff', [(u[2], u[3]), (u[0], u[3]), (u[0], u[1]), (u[2], u[1])]); m.kind = 0
    m.box((0, fy1 + .04, z / 2), (fw + .06, .09, -z + .12), 'c9c0ae', .01, '+z'); m.box((0, fy0 - .03, z / 2), (fw + .02, .07, -z + .06), sh(navy, .7), 0, '+z')
    # shopfront: seven bays, sliding doors in the fifth from the left
    L, R_ = -fw / 2, fw / 2; T = 3.12; tr = 2.42; xs = [R_, R_ - 1.75, R_ - 3.5, R_ - 5.25, R_ - 7.0, R_ - 9.8, R_ - 11.45, L]; door = 4
    for i, x in enumerate(xs): x = np.clip(x, L + .06, R_ - .06); m.box((x, T / 2, .0), (.13, T, .17), fr, 0 if lod else .01, '+z +y')
    m.box((0, T - .04, .0), (fw, .12, .17), fr, 0, '+z'); m.box((0, tr, .0), (fw, .15, .18), fr, 0 if lod else .01, '+z')
    for i in range(7):
        b, a = xs[i], xs[i + 1]; c = (a + b) / 2; wd = b - a
        if i != door:
            m.box((c, .20, -.01), (wd, .40, .19), sh(fr, .86), 0, '+z'); m.box((c, .42, -.02), (wd, .06, .22), fr, 0, '+z')
            if not lod: g.quad((a, .45, .02), (b, .45, .02), (b, T, .02), (a, T, .02), np.array([.2 + i * .1, 0, 0]), [(a, .45), (b, .45), (b, T), (a, T)]); u = SG['film']; m.kind = 6; f0 = (R_ - b) / fw; f1 = (R_ - a) / fw; U = lambda t: u[0] + (u[2] - u[0]) * t; m.quad((a + .06, .45, .045), (b - .06, .45, .045), (b - .06, 1.22, .045), (a + .06, 1.22, .045), 'ffffff', [(U(f1), u[3]), (U(f0), u[3]), (U(f0), u[1]), (U(f1), u[1])]); m.kind = 0
            else: glass(m, a, b, .45, T, .03, .3 + i * .07, 5)
    b, a = xs[door], xs[door + 1]; c = (a + b) / 2 # doors
    m.box((c, .025, -.10), (b - a + .1, .05, .9), '8d8a84', 0, '+z'); m.box((c, 2.60, -.16), (.42, .12, .16), 'c9ced2', .02)
    for s in (-1, 1): q = c + s * (b - a) / 4; dw = (b - a) / 2 - .06; [m.box((q + t * (dw / 2 - .04), 1.20, .05), (.08, 2.30, .06), fr, 0, '+z') for t in (-1, 1)]; [m.box((q, yy, .05), (dw, h_, .06), fr, 0, '+z') for yy, h_ in ((.12, .16), (2.31, .10))]; (g.quad((q - dw / 2, .2, .06), (q + dw / 2, .2, .06), (q + dw / 2, 2.3, .06), (q - dw / 2, 2.3, .06), np.array([.4, 0, 0]), [(q, 0), (q + dw, 0), (q + dw, 2.1), (q, 2.1)]) if not lod else glass(m, q - dw / 2, q + dw / 2, .2, 2.3, .06, .5, 5)); m.sign('p_arrow', q - s * .32, 1.32, .16, .035) if not lod else None
    if lod: return m, g, c
    g.quad((a, tr, .02), (b, tr, .02), (b, T, .02), (a, T, .02), np.array([.6, 0, 0]), [(a, tr), (b, tr), (b, T), (a, T)])
    for n, x, y, ww in (('p_veg', R_ - .95, 1.68, .56), ('p_deals', R_ - 2.62, 1.72, .46), ('p_two', R_ - 4.30, 1.66, .38), ('p_staff', R_ - 6.55, 1.70, .38), ('p_deals', R_ - 10.62, 1.74, .50), ('p_veg', R_ - 12.35, 1.78, .66), ('p_two', R_ - 11.75, 1.40, .30)): m.sign(n, x, y, ww, .012)
    # inside: strip lights, aisles, fruit and veg, tills
    x0, x1, dep = L + .05, R_ - .05, 7.6; m.aux = .95; y0 = .06; y1 = 3.55
    m.quad((x0, y0, dep), (x1, y0, dep), (x1, y1, dep), (x0, y1, dep), 'dfe3df'); m.quad((x0, y0, .1), (x1, y0, .1), (x1, y0, dep), (x0, y0, dep), 'b9b9b2'); m.quad((x0, y1, dep), (x1, y1, dep), (x1, y1, .1), (x0, y1, .1), 'e9ece9'); m.quad((x1, y0, dep), (x1, y0, .1), (x1, y1, .1), (x1, y1, dep), 'd3d8d4'); m.quad((x0, y0, .1), (x0, y0, dep), (x0, y1, dep), (x0, y1, .1), 'd3d8d4')
    m.kind = 11; m.aux = 1.
    for i in range(6): [m.box((x0 + 1.3 + i * 2.1, 3.36, zz), (1.5, .06, .16), 'ffffff', 0) for zz in (1.2, 3.2, 5.2)]
    m.kind = 0; m.aux = .95; VEG = ['8fae5a', '7d9f4c', 'c9694c', 'd99a3e', 'b8c97a', 'a8573f', 'd9c06a']
    def unit(xc, zc, ln, ry, cols, rows=4, h_=1.9, both=False): # shelving, open side local -Z
        m.push(xc, y0, zc, ry); m.box((0, h_ / 2, .24), (ln, h_, .05), 'cfd4d2', 0); m.box((0, h_ + .10, .05), (ln, .20, .42), ['6f9f86', '3f8f98', '8fae5a'][int(abs(xc * 3)) % 3], 0); m.box((0, .10, .0), (ln, .20, .50), '6f7a80', 0)
        for i in range(rows): yy = .22 + (h_ - .30) * i / rows; m.box((0, yy, .0), (ln, .03, .46), 'c4cac8', 0); m.box((0, yy - .005, -.235), (ln, .05, .01), 'e8e4cf', 0); goods(m, -ln / 2 + .03, ln / 2 - .03, yy + .015, -.03, .34, cols, (h_ - .30) / rows * .80, .11, .26)
        m.pop()
    unit(-3.9, 7.1, 5.2, 0, PACK, 5, 2.3); unit(2.0, 7.1, 6.4, 0, VEG, 4, 2.2)
    for xc, cols in ((-5.4, PACK), (-2.5, PACK), (3.1, VEG)): unit(xc - .27, 4.6, 3.4, 90, cols); unit(xc + .27, 4.6, 3.4, -90, cols)
    unit(6.05, 4.0, 4.6, -90 + 180, VEG, 4, 2.0); 
    for i, xx in enumerate((5.6, 4.35, 3.1, 1.85)): m.box((xx, .42, 1.15), (1.1, .72, .8), '8b7355', 0); [crate(m, xx + s * .27, .78, 1.0 + q * .36, .50, .36, [VEG[(i * 2 + q) % 7], VEG[(i * 2 + 1 + s) % 7]], i * 7 + q * 3 + s + 9) for s in (-1, 1) for q in (0, 1)]
    for xx in (-5.7, -4.1): m.box((xx, .48, 2.0), (.62, .84, 1.7), 'd5d8d6', .02); m.box((xx, .92, 2.0), (.56, .04, 1.6), '3b4350', 0); m.box((xx + .1, 1.16, 1.5), (.34, .28, .05), '2b3036', .01); m.box((xx, 1.9, 2.0), (.05, 1.7, .05), '9aa3a8', 0); m.box((xx, 2.6, 2.0), (.42, .26, .08), '3f9a98', 0)
    person(m, -4.9, 2.1, 90, '2f5f6a', '5a4636', y=-.0); person(m, .9, 3.6, 30, '7a5a4a', '8a8a88', y=0); person(m, 4.6, 2.4, 200, '5f6f86', '3b3230', y=0); m.aux = 0
    # outside: projecting sign on the left-hand pier, drainpipe, alarm
    m.kind = 0; x = hw - .30; m.box((x, 4.36, -.72), (.10, 1.02, 1.04), navy, .02); m.push(x, 4.36, -.72, -90); m.sign('h_super', 0, 0, .98, -.055); m.pop(); m.push(x, 4.36, -.72, 90); m.sign('h_super', 0, 0, .98, -.055); m.pop(); [m.box((x, yy, -.20), (.05, .06, .30), IRON, 0) for yy in (4.05, 4.68)]
    m.kind = 10; m.tube([(hw - .10, .2, -.30), (hw - .10, 4.7, -.30), (hw - .10, 4.9, -.09), (hw - .10, Y - .2, -.09)], .05, '3a3f44', 6); m.kind = 0
    return m, g, c
# ------------------------------------------------------------------ the list
B1, B2, B3, B4 = 'a5624c', 'ab6a52', '9c5b47', 'b27760'; C1, C2, C3, C4, C5 = 'e2dac7', 'dcd3c0', 'd8d6cb', 'cfd3d1', 'e6e0d2'
S_ = [ # id = sign; w; wall; extras
 dict(id='pub', w=8.2, wall=B1, brick=1, fl=3, win=3, oriel=(1.15, 2.4), col='332c27', hinge=1, panes=3, door='l', riser=.62, transom=2.10, leaded=1, flush=1, corner=1, lamps=4, hang=[(-1.05, 6.25)], board='h_pub', bw=.86, baskets=[(3.55, 5.55), (3.75, 3.38), (-3.75, 3.30)], menu=3.92, chimx=2.6, pots=4, rh=2.5, dcol='2a2521'),
 dict(id='chippy', w=5.4, wall=B1, brick=1, fl=3, win=2, col='2f5f97', panes=3, door='l', lamps=3, riser=.50, pots=3, chimx=-2.0),
 dict(id='sweets', w=5.0, wall=C1, fl=3, win=2, col='b9cbd2', panes=3, hang=[(1.9, 4.45)], board='h_sweets', head='flat', chim=False, eaves='c9c4b8'),
 dict(id='curry', w=4.8, wall=C3, fl=2, win=1, ww=1.3, col='6b3540', panes=2, door='r', hang=[(1.7, 4.45)], board='h_curry', dormer=[0], bars=(2, 1), head='flat', pots=3, chimc=B3),
 dict(id='news', w=6.0, wall=B2, brick=1, fl=3, win=3, col='8fb0bd', panes=4, dormer=[-1.4, 1.4], pots=4, band=1),
 dict(id='gallery', w=5.4, wall=C2, fl=3, win=2, col='c9cdc8', panes=3, head='hood', parapet=1, flat=1),
 dict(id='cafe', w=5.6, wall=B4, brick=1, fl=3, win=2, col='4c3a2f', panes=3, hang=[(2.1, 4.45)], board='h_cafe', baskets=[(-1.9, 3.9)], oriel=(-1.2, 2.2), pots=3),
 dict(id='kipper', w=6.6, wall=C5, fl=3, win=3, col='2e3b3a', panes=4, lamps=4, hang=[(2.6, 4.5)], board='h_kipper', riser=.62, theme='pub', leaded=1, quoin=1),
 dict(id='chandler', w=5.8, wall=B3, brick=1, fl=3, win=2, ww=1.15, bars=(2, 1), col='27384c', panes=3, hang=[(2.2, 4.45)], board='h_chandler', head='flat', pots=3),
 dict(id='flowers', w=5.0, wall=C1, fl=2, win=2, col='55755a', panes=3, hang=[(1.9, 4.45)], board='h_flowers', baskets=[(-1.9, 3.9), (0, 3.9)], pots=3, chimc=B2),
 dict(id='books', w=5.6, wall=C4, fl=3, win=2, col='3f5a6b', panes=3, oriel=(1.2, 2.2), hang=[(-2.1, 4.5)], board='h_books', bars=(1, 1), head='hood', pots=4, chimc=B1),
 dict(id='barber', w=5.0, wall=B1, brick=1, fl=3, win=2, col='37475c', panes=3, hang=[(1.9, 4.45)], board='h_barber', head='key', pots=3),
 dict(id='bank', w=7.4, wall='d5ccb9', fl=3, win=3, ww=1.15, col='26405f', panes=4, head='hood', parapet=1, flat=1, quoin=1, band=1, bars=(1, 1), dentil=False),
 dict(id='estate', w=6.0, wall=B2, brick=1, fl=3, win=3, ww=.92, col='2f5547', panes=3, door='r', oriel=(1.35, 2.3), pots=4),
 dict(id='jobs', w=6.0, wall=C3, fl=2, win=3, col='3a6f7d', panes=4, head='flat', dentil=False, pots=3, chimc=B4),
 dict(id='clothes', w=5.8, wall=C2, fl=3, win=2, ww=1.2, bars=(2, 1), col='2c2d33', panes=3, head='hood', band=1, pots=4, chimc=B3),
 dict(id='furniture', w=7.0, wall=B3, brick=1, fl=3, win=3, col='a4623f', panes=4, door='l', head='key', parapet=1, flat=1),
 dict(id='law', w=5.8, wall=C5, fl=3, win=2, oriel=(-1.2, 2.2), col='30292a', panes=3, hang=[(2.2, 4.5)], board='h_law', bars=(1, 1), dormer=[0], pots=3, chimc=B1),
 dict(id='tech', w=5.8, wall=B4, brick=1, fl=3, win=3, ww=.9, col='253a4a', panes=3, dentil=False, head='flat', pots=3),
 dict(id='gym', w=7.0, wall=B3, brick=1, fl=2, win=3, ww=1.2, bars=(2, 1), col='2b2c31', panes=4, head='flat', pots=3),
 dict(id='pawn', w=5.2, wall=C1, fl=3, win=2, col='2f4a3c', panes=3, hang=[(2.0, 4.45)], board='h_pawn', pots=3, chimc=B2),
 dict(id='vape', w=4.8, wall=B2, brick=1, fl=2, win=2, col='564a6e', panes=2, door='l', pots=2),
 dict(id='offie', w=5.4, wall=C3, fl=3, win=2, col='7c3233', panes=3, oriel=(0, 2.4), pots=3, chimc=B3),
 dict(id='hardware', w=6.4, wall=B1, brick=1, fl=3, win=3, col='3d5f4d', panes=4, band=1, pots=4),
 dict(id='kebab', w=5.0, wall=C2, fl=2, win=2, col='9a3f35', panes=2, door='r', pots=3, chimc=B4),
 dict(id='launderette', w=5.6, wall=B4, brick=1, fl=3, win=2, col='4f7f9c', panes=3, door='l', pots=3),
 dict(id='bakery', w=5.4, wall=C5, fl=3, win=2, col='b9875a', panes=3, hang=[(2.0, 4.45)], board='h_bakery', baskets=[(-2.0, 3.9)], pots=3, chimc=B1),
 dict(id='charity', w=5.6, wall=B2, brick=1, fl=3, win=2, col='7d5a78', panes=3, head='key', pots=3),
 dict(id='hair', w=5.0, wall=C4, fl=2, win=2, col='d9b9b4', panes=3, hang=[(1.9, 4.45)], board='h_hair', theme='barber', pots=2, chimc=B3),
 dict(id='music', w=5.2, wall=B3, brick=1, fl=3, win=2, col='3b3140', panes=2, hang=[(2.0, 4.45)], board='h_music', pots=3),
 dict(id='toys', w=5.4, wall=C1, fl=3, win=2, col='3f7a86', panes=3, oriel=(1.1, 2.2), pots=3, chimc=B2),
 dict(id='antiques', w=5.6, wall=C3, fl=2, win=2, col='4a4038', panes=4, hang=[(2.1, 4.45)], board='h_antiques', bars=(2, 1), dormer=[0], pots=3, chimc=B1),
 dict(id='optician', w=5.2, wall=B1, brick=1, fl=3, win=2, col='c9d5d8', panes=3, hang=[(2.0, 4.45)], board='h_optician', pots=3),
 dict(id='phones', w=5.4, wall=C2, fl=3, win=2, col='456a95', panes=3, pots=3, chimc=B4, corner=-1, head='flat'),
 dict(id='shoes', w=5.2, wall=B4, brick=1, fl=3, win=2, col='6b4a35', panes=3, pots=3),
 dict(id='grocer', w=5.8, wall=B2, brick=1, fl=3, win=2, col='4e7a4a', panes=3, door='r', oriel=(0, 2.5), pots=3),
 dict(id='library', w=11.0, wall='cfc4ae', fl=2, win=5, ww=1.15, col='3f5f7a', panes=6, head='hood', parapet=1, flat=1, quoin=1, bars=(1, 1), theme='books', dentil=False),
 dict(id='club', w=6.8, wall=B3, brick=1, fl=2, win=3, col='3a2f45', panes=2, head='flat', pots=2, theme='empty', dentil=False),
 dict(id='butcher', w=5.4, wall=B2, brick=1, fl=3, win=2, col='7a3a3a', panes=3, pots=3),
 dict(id='icecream', w=4.8, wall=C4, fl=2, win=2, col='86b3bd', panes=2, pots=2, chimc=B1),
 dict(id='pizza', w=5.2, wall=B3, brick=1, fl=3, win=2, col='476a50', panes=3, baskets=[(1.9, 3.9), (-1.9, 3.9)], pots=3),
 dict(id='surf', w=5.4, wall=C1, fl=2, win=2, ww=1.2, col='3b7f93', panes=3, dormer=[-1.2, 1.2], pots=3, chimc=B3),
 dict(id='tattoo', w=4.8, wall=B1, brick=1, fl=3, win=2, col='2d2b2f', panes=2, hang=[(1.8, 4.45)], board='h_tattoo', pots=2),
 dict(id='travel', w=5.2, wall=C3, fl=3, win=2, col='5c86a8', panes=3, pots=3, chimc=B4),
 dict(id='cycles', w=5.6, wall=B4, brick=1, fl=2, win=2, col='53605c', panes=3, pots=3),
 dict(id='chemist', w=5.4, wall=C2, fl=3, win=2, col='3e6e62', panes=3, oriel=(-1.1, 2.2), pots=3, chimc=B2),
 dict(id='empty', w=5.2, wall=C3, fl=3, win=2, col='8d9290', panes=3, post=[('p_live', 1.4, 1.5, .5), ('p_sea', .85, 1.5, .5)], pots=2, chimc=B3)]
def make(k):
    o = {}
    for lod in (0, 1):
        m, g, dx = superm(lod) if k == 'super' else shop(dict(next(q for q in S_ if q['id'] == k), sign=k), lod)
        for sf, d in finish(m, g, lod).items(): o['ag'[sf == 'g'] + str(lod)] = d
    return k, o, dx
NAMES = {m.group(1): m.group(2) for m in __import__('re').finditer(r"'(\w+)': \([\d.]+, '([^']*)'", open(H + '/signs.py').read())}; NAMES['super'] = 'Fresh & Save'
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    names = sys.argv[1:] or ['super'] + [q['id'] for q in S_]
    with ProcessPoolExecutor(4) as ex: R = list(ex.map(make, names, chunksize=2))
    out = H + '/../../../assets/street/shops.bin' if len(sys.argv) < 2 else '/home/user/art/out/shops_part.bin'
    pack({k: o for k, o, _ in R}, out); json.dump({k: dict(w=14.4 if k == 'super' else next(q['w'] for q in S_ if q['id'] == k), door=round(float(dx), 3), name=NAMES.get(k, '')) for k, _, dx in R}, open(out.replace('.bin', '.json'), 'w')); print({k: [len(o['a0'][6]), len(o['a1'][6])] for k, o, _ in R})
