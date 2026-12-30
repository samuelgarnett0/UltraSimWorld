"""Footwear for the town, made like Aethel's: a smooth last, a proper sole, laces, a sock, and one drawn panel sheet shared by all five.
Colours: 6 the shoe, 7 its accent, 2 white, 3 near black, 4 metal.  Used by wearpack.py"""
from tailor import *; from skimage.measure import marching_cubes; from scipy.sparse import coo_matrix; import trimesh
SHOE, ACC, BLK = 6, 7, 3; CW, CH = 508, 318; PX = CW / .32; NAMES_ = ['trainers', 'hightops', 'boots', 'smart', 'sliders']
HERS = {'court': ('smart', .056), 'heelboots': ('boots', .046), 'strappy': ('smart', .050), 'flipflop': ('smart', 0.), 'barefoot': ('smart', 0.)} # her heels: which drawing they borrow, how high they stand; the foot tips forward inside them, and the game lifts her by the same amount
CELL = {n: (2 + (i % 2) * 512, 2 + (i // 2) * 322) for i, n in enumerate(NAMES_)}; CELL.update({n: CELL[b] for n, (b, _) in HERS.items()})
P2 = lambda *q: [(z + .10, .20 - y) for z, y in q] # z forward from the ankle, y up
def drawing(n):
    c = Cv(.32, .20, PX)
    if n == 'trainers': # runner: toe guard, heel cup, a wave down the side
        c.fill(P2((.105, 0), (.108, .050), (.128, .058), (.168, .050), (.220, .036), (.220, 0)), 1); c.ink(P2((.105, .02), (.108, .050), (.128, .058), (.168, .050), (.205, .038)), .0016, 20)
        c.fill(P2((-.10, 0), (-.10, .120), (-.052, .110), (-.040, .072), (-.030, .044), (-.004, .034), (0, 0)), 1); c.ink(P2((-.052, .112), (-.040, .072), (-.030, .044), (-.004, .034)), .0016, 20, 20)
        c.fill(P2((-.026, .036), (.012, .040), (.040, .056), (.064, .072), (.072, .064), (.046, .044), (.018, .029), (-.022, .026)), 2, sm=30); c.ink(P2((-.026, .036), (.012, .040), (.040, .056), (.064, .072), (.072, .064), (.046, .044), (.018, .029), (-.022, .026), (-.026, .036)), .0014, 22, 40)
        c.ink(P2((.034, .100), (.060, .090), (.104, .060)), .0016, 24, 14); c.stitch(P2((.030, .095), (.056, .085), (.100, .056)), sm=14); c.stitch(P2((-.058, .108), (-.046, .070), (-.036, .042)))
        for z in (.074, .088, .102): c.ink(P2((z, .040), (z + .006, .050)), .0011, 60)
    elif n == 'hightops':
        c.fill(P2((-.10, 0), (-.10, .080), (-.056, .086), (-.034, .050), (-.020, .034), (.010, .028), (.010, 0)), 1); c.ink(P2((-.10, .080), (-.056, .086), (-.034, .050), (-.020, .034), (.010, .028)), .0016, 20, 24)
        c.fill(P2((.112, 0), (.116, .052), (.150, .052), (.230, .030), (.230, 0)), 1); c.ink(P2((.112, .016), (.116, .052), (.150, .052), (.205, .038)), .0016, 20)
        c.fill(P2((-.10, .118), (-.10, .134), (.090, .134), (.090, .118)), 2); [c.ink(P2((-.10, y), (.09, y)), .0013, 24) for y in (.118, .134)]
        c.fill(P2((-.014, .046), (.018, .092), (.032, .092), (.004, .042)), 2); c.fill(P2((.016, .040), (.046, .084), (.060, .080), (.036, .036)), 2); [c.ink(P2(*q, q[0]), .0013, 24) for q in (((-.014, .046), (.018, .092), (.032, .092), (.004, .042)), ((.016, .040), (.046, .084), (.060, .080), (.036, .036)))]
        c.ink(P2((.038, .116), (.064, .100), (.112, .064)), .0016, 24, 14); c.stitch(P2((.032, .111), (.058, .094), (.106, .059)), sm=14)
    elif n == 'boots':
        c.ink(P2((.112, .016), (.118, .046), (.130, .062)), .0018, 18, 14); c.stitch(P2((.106, .016), (.112, .046), (.124, .062)), sm=14); c.stitch(P2((.102, .016), (.108, .046), (.120, .062)), sm=14)
        c.ink(P2((-.10, .088), (-.060, .090), (-.036, .060), (-.028, .016)), .0018, 18, 20); c.stitch(P2((-.10, .083), (-.063, .085), (-.041, .057), (-.034, .016)), sm=20)
        c.ink(P2((.030, .188), (.036, .110), (.060, .078), (.100, .050)), .0018, 18, 24); c.stitch(P2((.024, .188), (.030, .108), (.055, .073), (.096, .046)), sm=24); c.soft(P2((-.10, .176), (.09, .176), (.09, .20), (-.10, .20)), 80); c.ink(P2((-.10, .168), (.03, .168)), .0016, 22)
        for y in (.098, .114, .130, .146, .162): c.button(*P2((.034 - (y - .098) * .05, y))[0], r=.0030, col=0, v=190)
    elif n == 'smart':
        c.ink(P2((.122, .012), (.122, .036), (.136, .052)), .0015, 20, 12); c.stitch(P2((.118, .012), (.118, .036), (.131, .052)), sm=12); c.ink(P2((.036, .086), (.050, .058), (.044, .020)), .0016, 20, 14); c.stitch(P2((.031, .084), (.044, .057), (.038, .020)), sm=14)
        c.ink(P2((-.10, .066), (-.052, .062), (-.040, .020)), .0014, 24, 14); c.soft(P2((.150, .0), (.150, .05), (.23, .05), (.23, 0)), 150)
    else: # sock and strap
        c.fill([(0, 0), (.32, 0), (.32, .20), (0, .20)], 2)
        for y in np.arange(.112, .20, .006): c.ink(P2((-.10, y), (.12, y)), .0009, 92)
        c.ink(P2((.150, .012), (.146, .040), (.156, .060)), .0011, 70, 12)
    return c.art() if False else Image.merge('RGB', c.c).resize((CW, CH), Image.LANCZOS)
def art(): im = Image.new('RGB', (S, S), (0, 128, 0)); [im.paste(drawing(n), CELL[n]) for n in NAMES_]; return im
def cap(X, Y, Z, a, b, ra, rb, sx=1.): a, b = R(*a), R(*b); ab = b - a; px, py, pz = (X - a[0]) / sx, Y - a[1], Z - a[2]; t = np.clip((px * ab[0] / sx + py * ab[1] + pz * ab[2]) / (ab @ ab), 0, 1); return np.sqrt((px - ab[0] * t / sx) ** 2 + (py - ab[1] * t) ** 2 + (pz - ab[2] * t) ** 2) - (ra + (rb - ra) * t)
def un(a, b, k): q = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b * (1 - q) + a * q - k * q * (1 - q)
TOES = [((-0.0228, 0.025, 0.08), (-0.0222, 0.0246, 0.1215), 0.011, 0.0106), ((-0.0042, 0.025, 0.084), (-0.0027, 0.0218, 0.1235), 0.0075, 0.0068), ((0.0095, 0.024, 0.082), (0.012, 0.0212, 0.1172), 0.0071, 0.0064), ((0.0218, 0.023, 0.077), (0.0251, 0.0207, 0.1088), 0.0066, 0.006), ((0.0317, 0.022, 0.07), (0.0362, 0.0204, 0.098), 0.0064, 0.0058)] # big toe first: root, tip, how thick
FOOT = R(#  z    middle  half as wide  top  underneath: a foot .195 long; a third as high at the instep, a fifth at the ball
    (-.0640, .0000, .0090, .0400, .0290), (-.0610, .0000, .0165, .0520, .0215), (-.0550, .0000, .0212, .0620, .0168), (-.0460, .0000, .0240, .0740, .0155), (-.0300, .0000, .0246, .0880, .0155), (-.0050, .0008, .0238, .0960, .0155), (.0180, .0020, .0236, .0900, .0155), (.0335, .0030, .0246, .0775, .0155),
    (.0530, .0036, .0296, .0630, .0155), (.0725, .0042, .0360, .0500, .0155), (.0860, .0048, .0360, .0410, .0155), (.0960, .0048, .0320, .0345, .0160), (.1040, .0030, .0210, .0280, .0180))
def last(n, h): # signed distance to the upper, on a grid
    X, Y, Z = np.meshgrid(np.arange(-.078, .078, h), np.arange(-.006, .215 if n != 'bare' else .13, h), np.arange(-.112, .222, h), indexing='ij'); C = lambda *a, **k: cap(X, Y, Z, *a, **k)
    if n in ('trainers', 'sliders'):
        q = C((0, .060, -.026), (0, .046, .020), .0415, .0415, .90); q = un(q, C((0, .056, .026), (.004, .034, .128), .0405, .0345, 1.14), .045)
        if n == 'sliders': q = un(q, C((0, .06, -.012), (0, .22, -.006), .0375, .0420, .92), .045); return np.maximum(q, np.maximum(.020 - Y, Y - .196)), None
        q = un(q, C((0, .066, -.012), (0, .110, -.008), .043, .043, .92), .02); q = un(q, C((0, .080, .044), (0, .112, .052), .016, .012, 1.8), .014); return np.maximum(np.maximum(q, .020 - Y), Y - (.079 + .30 * np.clip(Z - .006, 0, .09) + .34 * np.clip(-Z - .030, 0, .05))), (.079, -.004)
    if n in ('court', 'foot'): # a low-cut pointed shoe, and the foot in it
        g_ = 0. if n == 'court' else -.0032; q = C((0, .052, -.028), (0, .040, .020), .0365, .0350, .90); q = un(q, C((0, .047, .026), (.004, .026, .150), .0350, .0190, 1.12), .05)
        if n == 'foot': q = un(q + .0052, C((0, .060, -.012), (0, .15, -.006), .0300, .0290, .92), .035); return np.maximum(np.maximum(q, .019 - Y), Y - .116), None
        q = un(q, C((0, .040, -.026), (0, .072, -.022), .0375, .0365, .92), .02); return np.maximum(np.maximum(q, .012 - Y), Y - (.030 + .030 * ss(-.018, -.050, Z) + .030 * ss(.082, .112, Z))), None
    if n == 'bare': # a whole foot: slices along its length, a slim ankle, five toes
        f = lambda k: np.interp(Z, FOOT[:, 0], FOOT[:, k]); xc, w, tp, bt = f(1), f(2), f(3), f(4); bt = bt + .0150 * np.exp(-((Z - .016) / .026) ** 2) * ss(.006, -.022, X); mid = bt + (tp - bt) * .30; up = Y > mid; px = np.abs(X - xc - np.where(up, -.0035 * np.clip((Y - mid) / (tp - mid), 0, 1) * ss(.0, .05, Z), 0)) / w; py = np.where(up, (Y - mid) / (tp - mid), (mid - Y) / (mid - bt)); e = np.where(up, 1.9, 2.8)
        q = ((px ** e + py ** e) ** (1 / e) - 1) * np.minimum(w, tp - mid); q = np.maximum(q, np.maximum(-.0640 - Z, Z - .1040))
        an = (np.sqrt((X / (.0240 - .10 * np.clip(Y - .102, 0, .02))) ** 2 + ((Z + .0055) / (.0324 - .10 * np.clip(Y - .112, 0, .02))) ** 2) - 1) * .0262; an = np.maximum(an, .058 - Y); q = un(q, an, .022) # the ankle
        for x, y, z in ((-.0250, .0740, -.004), (.0246, .0670, -.011)): q = un(q, np.sqrt((X - x * .82) ** 2 + (Y - y) ** 2 + (Z - z) ** 2) - .0076, .012) # its two bones
        t = None
        for a, b, r0, r1 in TOES: m_ = tuple(R(*a) * .42 + R(*b) * .58 + R(0, .0016, 0)); w_ = np.minimum(C(a, m_, r0, r1 * .96), C(m_, b, r1 * .96, r1)); t = w_ if t is None else np.minimum(t, w_)
        return np.maximum(np.maximum(un(q, t, .0040), .0155 - Y), Y - .116), None
    if n == 'smart':
        q = C((0, .054, -.026), (0, .042, .020), .0375, .0370, .92); q = un(q, C((0, .050, .026), (.003, .028, .146), .0365, .0255, 1.10), .05); q = un(q, C((0, .066, -.012), (0, .110, -.008), .0395, .0395, .93), .02); q = un(q, C((0, .074, .046), (0, .098, .050), .014, .011, 1.7), .012); return np.maximum(np.maximum(q, .014 - Y), Y - (.074 + .26 * np.clip(Z - .006, 0, .09) + .10 * np.clip(-Z - .030, 0, .05))), (.074, -.004)
    b = n in ('boots', 'heelboots'); q = C((0, .09, -.002), (0, .24, -.004), .0445 if b else .0425, .0460 if b else .0425, .93); q = un(q, C((0, .056, -.030), (0, .048, .020), .044 if b else .043, .043 if b else .042, .92), .03); q = un(q, C((0, .056, .030), (.004, .036 if b else .033, .128), .0435 if b else .042, .0405 if b else .037, 1.12), .045); top = .188 if b else .146
    q = un(q, C((0, .125, .042), (0, top + .030, .050), .016, .013, 1.7), .012); return np.maximum(np.maximum(q, .020 - Y), Y - (top + .12 * np.clip(Z, 0, .08))), (top, -.004)
def tube(p, r, n=5, flat=.8): D = np.gradient(p, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); a = np.cross(D, R(0, .3, 1)); a /= np.linalg.norm(a, axis=1, keepdims=True); b = np.cross(D, a); ph = np.linspace(0, 2 * PI, n, endpoint=False); return np.stack([p + a * (np.cos(t) * r) + b * (np.sin(t) * r * flat) for t in ph], 1)
def gridm(G, wrap=True): r, c = G.shape[:2]; i = np.arange(r * c).reshape(r, c); i = np.c_[i, i[:, :1]] if wrap else i; a, b, c_, d = i[:-1, :-1].ravel(), i[:-1, 1:].ravel(), i[1:, 1:].ravel(), i[1:, :-1].ravel(); return G.reshape(-1, 3), np.r_[np.c_[a, b, c_], np.c_[a, c_, d]]
def outline(V, m, k): # the sole follows the shoe that sits on it, a few millimetres proud all round, nipped in at the instep
    from scipy.spatial import ConvexHull
    q = V[(V[:, 1] > .021) & (V[:, 1] < .050)][:, [0, 2]]; h = q[ConvexHull(q).vertices]; h = np.r_[h, h[:1]]; d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(h, axis=0), axis=1))]; t = np.linspace(0, d[-1], 721)[:-1]; P = np.c_[np.interp(t, d, h[:, 0]), np.interp(t, d, h[:, 1])]
    g = np.exp(-.5 * (np.arange(-30, 31) / 10.) ** 2); g /= g.sum(); P = np.stack([np.convolve(np.r_[P[-30:, i], P[:, i], P[:30, i]], g, 'valid') for i in (0, 1)], 1); T_ = np.roll(P, -1, 0) - np.roll(P, 1, 0); N_ = np.c_[T_[:, 1], -T_[:, 0]]; N_ /= np.linalg.norm(N_, axis=1, keepdims=True); N_ *= np.sign(((P - P.mean(0)) * N_).sum(1).mean()); P = P + N_ * (m + .0012)
    P[:, 0] = np.where(P[:, 0] < 0, P[:, 0] * (1 - .13 * np.exp(-.5 * ((P[:, 1] - .022) / .030) ** 2)), P[:, 0]); i0 = np.argmin(P[:, 1]); P = np.roll(P, -i0, 0); P = P[::-1] if P[90, 0] < P[-90, 0] else P; return P[np.linspace(0, 720, k, endpoint=False).astype(int)]
def pair(n, sex, lod, simp):
    """-> dict V N T UV a b c ao W cut, both feet"""
    F = Fig(sex); sz = 1. if sex == 'male' else .915; fx = F.j[5]
    def solid(n, h=.0046):
        q, col_ = last(n, h); V, T, _, _ = marching_cubes(q, 0); return V * h + [-.078, -.006, -.112], T, col_
    toes = n in ('strappy', 'flipflop', 'barefoot'); V, T, collar_ = solid('bare', .0017 if not lod else .0040) if toes else solid(n); E = np.r_[T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]; M = coo_matrix((np.ones(len(E) * 2), (np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]])), (len(V),) * 2).tocsr(); M.data[:] = 1; dg = np.asarray(M.sum(1)).ravel()
    for _ in range(2 if toes else 4): V = V * .4 + (M @ V) / dg[:, None] * .6
    ps = [] # points in shoe space: x inwards-outwards, y up, z forward; triangles, three colours, shade, drawn or not
    top = collar_[0] if collar_ else 0; ao = .72 + .28 * ss(.020, .050, V[:, 1])
    if collar_: r_ = np.hypot(V[:, 0] / .92, V[:, 2] + .008); ao = np.where((V[:, 1] > top - .004) & (r_ < .036), .30, ao)
    if toes: ps.append((V, T, (9, 9, 9), .80 + .20 * ss(.016, .030, V[:, 1]), False, 2200 if not lod else 130, np.c_[V[:, 0], V[:, 2], V[:, 1]])) # its place on the foot goes along with it: the lines between the toes and round the ankle are drawn by footlines() in people.gdshaderinc
    else: ps.append((V, T, (2 if n == 'sliders' else SHOE, ACC, 2), ao, True, dict(trainers=430, hightops=470, boots=470, smart=380, sliders=330, court=420, heelboots=470)[n] if not lod else 74))
    if n == 'court': v_, t_, _ = solid('foot'); ps.append((v_, t_, (9, 9, 9), np.ones(len(v_)), False, 360 if not lod else 70))
    pts = outline(V + [0, .012 if toes else 0, 0], .0042 if n not in ('smart', 'court', 'strappy') else .0024, 52 if not lod else 18); c = pts.mean(0)
    def slab(cl, rows, spring=.012, zone=None): # stacked outlines
        G = np.array([np.c_[((pts - c) * k + c)[:, 0], np.full(len(pts), y) + spring * ss(.12, .194, pts[:, 1]) + .004 * ss(-.05, -.08, pts[:, 1]), ((pts - c) * k + c)[:, 1]] for y, k in rows])
        if zone: G[..., 2] = np.clip(G[..., 2], *zone)
        V_, T_ = gridm(G); ps.append((V_, T_, (cl,) * 3, np.full(len(V_), .92), False, 0))
    full = lambda *r: r if not lod else (r[0], r[2], r[-1])
    if n in ('trainers', 'hightops'): slab(2, full((.0, .02), (.0, .92), (.003, 1.0), (.018, 1.025), (.029, 1.012), (.0320, .93), (.0320, .78))); lod or slab(ACC if n == 'trainers' else SHOE, ((.0100, 1.006), (.0100, 1.034), (.0145, 1.034), (.0145, 1.006)))
    elif n == 'boots': slab(BLK, full((.004, .02), (.004, .93), (.006, 1.0), (.020, 1.03), (.028, 1.03), (.0310, .95), (.0310, .80))); slab(BLK, ((.0, .3), (.0, .98), (.012, .98)), .0, (-.09, -.020)); lod or slab(8 if False else SHOE, ((.0265, 1.0), (.0265, 1.045), (.0290, 1.045), (.0290, 1.0)))
    elif toes:
        if n == 'strappy': slab(BLK, full((.004, .02), (.004, .95), (.005, 1.0), (.0110, 1.01), (.0145, 1.), (.0160, .97), (.0160, .30)), .003)
        elif n == 'flipflop': slab(SHOE, full((.0, .02), (.0, .96), (.002, 1.0), (.0105, 1.01), (.0145, 1.), (.0160, .97), (.0160, .30)), .004)
        def band(zs, w, th=.0020, lim=104, lean=0., slim=0.): # a strap lying on the foot: how far the skin is in every direction round this slice of it
            an = np.radians(np.linspace(-lim, lim, 23 if not lod else 7)); rows = []
            for q_z, up in ((-1, .0002), (-.9, th), (.9, th), (1, .0002)):
                out = []
                for a in an: z_ = zs + q_z * w * (1 - slim * max(0, np.cos(a))); P = V[np.abs(V[:, 2] - z_) < .0030]; c_ = R(P[:, 0].mean(), .026); q = P[:, :2] - c_; ph = np.arctan2(q[:, 0], q[:, 1]); r = np.hypot(*q.T); rr = max(r[np.abs(ph - a) < .20].max(initial=.01), .01) + up; out.append([c_[0] + np.sin(a) * rr, max(c_[1] + np.cos(a) * rr, .012), z_ + lean * np.sin(a)])
                D_ = np.array([[c_[0], .026]] * len(out)); G_ = np.array(out); rr = np.hypot(*(G_[:, :2] - D_).T); rr = np.maximum(rr, np.convolve(np.r_[rr[:1], rr, rr[-1:]], [.25, .5, .25], 'valid')); rr[1:-1] = rr[1:-1] * .5 + (rr[:-2] + rr[2:]) * .25 + .0002; G_[:, 0] = D_[:, 0] + np.sin(an) * rr; G_[:, 1] = np.maximum(.026 + np.cos(an) * rr, .012); rows.append(G_)
            V_, T_ = gridm(np.array(rows), False); ps.append((V_, T_, (SHOE,) * 3, np.full(len(V_), 1.), False, 0))
        if n == 'strappy':
            band(.0740, .0064); band(.0500, .0060, lean=.0, slim=.5); an = np.linspace(0, 2 * PI, 20 if not lod else 9, endpoint=False); rows = [] # and one round the ankle
            for y, up in ((.0935, .0002), (.0940, .0018), (.1030, .0018), (.1035, .0002)):
                P = V[np.abs(V[:, 1] - y) < .006]; q = P[:, [0, 2]] - [0, -.008]; ph = np.arctan2(q[:, 0], q[:, 1]); r = np.hypot(*q.T); rr = np.array([max(r[np.abs((ph - a + PI) % (2 * PI) - PI) < .25].max(initial=.0245), .0245) for a in an]) + up + .0016; rows.append(np.c_[np.sin(an) * rr, np.full(len(an), y), -.008 + np.cos(an) * rr])
            V_, T_ = gridm(np.array(rows)); ps.append((V_, T_, (SHOE,) * 3, np.full(len(V_), 1.), False, 0)); hy = np.linspace(.0165, .1000, 13 if not lod else 5); rows = [] # the cup round the heel, narrowing as it climbs to the strap
            for iy, y in enumerate(hy):
                f = (y - hy[0]) / (hy[-1] - hy[0]); sp = np.radians(98 - 74 * f ** .62); P = V[np.abs(V[:, 1] - y) < .0035]; cz = -.022; q = P[:, [0, 2]] - [0, cz]; ph = np.arctan2(q[:, 0], -q[:, 1]); r = np.hypot(*q.T); aa = np.linspace(-sp, sp, 13 if not lod else 5); rr = np.array([r[np.abs(ph - a) < .16].max(initial=.012) for a in aa]) + .0016; rr[[0, -1]] -= .0014; rows.append(np.c_[np.sin(aa) * rr, np.full(len(aa), y), cz - np.cos(aa) * rr])
            G = np.array(rows); G[1:-1] = G[1:-1] * .5 + (G[:-2] + G[2:]) * .25; V_, T_ = gridm(G, False); ps.append((V_, T_, (SHOE,) * 3, np.full(len(V_), 1.), False, 0))
        elif n == 'flipflop':
            for g_ in (1, -1): # from between the first two toes, over the top and down each side
                path = []
                for u in np.linspace(0, 1, 11 if not lod else 5):
                    z = .0970 - .070 * u; a = g_ * np.radians(108) * u ** 1.05 - np.radians(0); P = V[np.abs(V[:, 2] - z) < .0045]; c_ = R(-.0105 * (1 - u) + P[:, 0].mean() * u, .026); q = P[:, :2] - c_; ph = np.arctan2(q[:, 0], q[:, 1]); r = np.hypot(*q.T); rr = r[np.abs(ph - a) < .22].max(initial=.012) + .0012; path.append([c_[0] + np.sin(a) * rr, max(c_[1] + np.cos(a) * rr, .015), z])
                path = np.array(path); path[0, 1] -= .010; path[1:-1] = path[1:-1] * .5 + (path[:-2] + path[2:]) * .25; V_, T_ = gridm(tube(path, .0046, 6 if not lod else 4, .55)); ps.append((V_, T_, (SHOE,) * 3, np.full(len(V_), 1.), False, 0))
        if not lod:
            for a, b, r0, r1 in TOES: # nails: a small curved plate on each toe; its picture is drawn by nails() in people.gdshaderinc
                a, b = R(*a), R(*b); fw = (b - a) / np.linalg.norm(b - a); sd_ = np.cross(R(0, 1, 0), fw); sd_ /= np.linalg.norm(sd_); up_ = np.cross(fw, sd_); L = r1 * 1.22; g, w_ = [], []
                for v in np.linspace(.07, .97, 6):
                    f_ = r1 * .84 - v * L; rr = r1 * np.sqrt(max(1 - (max(f_, 0) / r1) ** 2, .05)) + .0011
                    for x in np.linspace(-.56, .56, 6): t_ = x * 1.14 * (1 - .22 * abs(2 * v - 1.04) ** 3); g.append(b + fw * f_ + (sd_ * np.sin(t_) + up_ * np.cos(t_)) * rr); w_.append((x, v))
                g = np.array(g).reshape(6, 6, 3); V_, T_ = gridm(g, False); ps.append((V_, T_, (10, 10, 10), np.ones(len(V_)), False, 0, np.array(w_)))
    elif n == 'court': slab(BLK, full((.008, .02), (.008, .95), (.009, 1.0), (.0130, 1.01), (.0150, 1.), (.0160, .95), (.0160, .80)), .004)
    elif n == 'heelboots': slab(BLK, full((.010, .02), (.010, .95), (.011, 1.0), (.020, 1.02), (.0270, 1.02), (.0300, .95), (.0300, .80)), .006)
    elif n == 'smart': slab(BLK, full((.008, .02), (.008, .95), (.009, 1.02), (.0145, 1.035), (.0165, 1.02), (.0175, .95), (.0175, .80)), .008); slab(BLK, ((.0, .3), (.0, .97), (.013, .97)), .0, (-.09, -.018))
    else:
        slab(SHOE, full((.0, .02), (.0, .94), (.003, 1.0), (.016, 1.02), (.025, 1.01), (.0275, .95), (.0275, .60)), .006); t = np.linspace(-1, 1, 15 if not lod else 7) # the strap over the foot
        G = np.array([[(x * (.0560 - .004 * j), .018 + (.060 + .012 * j) * (1 - abs(x) ** 2.6), .102 - .062 * jj) for x in t] for j, jj in ((0, 0.), (0, .02), (.5, .5), (1, .98), (1, 1.))]); G[0] *= [.95, .96, 1]; G[-1] *= [.95, .96, 1]; V_, T_ = gridm(G, False); ps.append((V_, T_, (ACC,) * 3, np.full(len(V_), 1.), False, 0))
    if n not in ('sliders', 'court', 'heelboots', 'strappy', 'flipflop', 'barefoot') and not lod: # laces
        ys = dict(trainers=(.066, .074, .083, .092, .101), hightops=(.070, .083, .096, .110, .124, .137), boots=(.074, .090, .106, .122, .138, .154, .170), smart=(.064, .073, .082))[n]; front = lambda x, y: V[(np.abs(V[:, 0] - x) < .006) & (np.abs(V[:, 1] - y) < .006)][:, 2]
        for i, y in enumerate(ys):
            for g_ in (1, -1):
                x = np.linspace(-.016, .016, 5); yy = y + g_ * x / .016 * .0042; zz = np.array([max(front(a, b).max(initial=.03), .02) for a, b in zip(x, yy)]); G = tube(np.c_[x, yy, zz + .0022], .0023, 4); V_, T_ = gridm(G); ps.append((V_, T_, ((2 if n in ('trainers', 'hightops') else BLK),) * 3, np.full(len(V_), 1.), False, 0))
    if collar_ and n not in ('boots', 'heelboots'): # sock
        ph = np.linspace(0, 2 * PI, 14 if not lod else 7, endpoint=False); y0 = top - .012; G = np.array([np.c_[np.sin(ph) * r * .92, np.full(len(ph), y), -.006 - np.cos(ph) * r * 1.04] for y, r in ((y0, .037), (top + .02, .0385), (top + .048, .0400), (top + .051, .0385), (top + .049, .034))]); V_, T_ = gridm(G); ps.append((V_, T_, (2 if n != 'smart' else BLK,) * 3, np.repeat([.45, .85, 1, 1, .5], len(ph)), False, 0))
    if collar_ and not lod: # padded edge round the opening
        ph = np.linspace(0, 2 * PI, 22); zz = -.006 - np.cos(ph) * (.043 if n != 'smart' else .040); yy = {'trainers': lambda z_: .079 + .30 * np.clip(z_ - .006, 0, .09) + .34 * np.clip(-z_ - .030, 0, .05), 'smart': lambda z_: .074 + .26 * np.clip(z_ - .006, 0, .09) + .10 * np.clip(-z_ - .030, 0, .05)}.get(n, lambda z_: top + .12 * np.clip(z_, 0, .08))(zz); rr = dict(trainers=.0400, smart=.0368, hightops=.0398, boots=.0430, heelboots=.0430)[n]; G = tube(np.c_[np.sin(ph) * rr, yy - .001, zz], .0042 if n != 'smart' else .0026, 5, 1.); V_, T_ = gridm(G); ps.append((V_, T_, (ACC if n == 'hightops' else SHOE,) * 3, np.full(len(V_), .95), False, 0))
    if n == 'barefoot': ps = [(P - np.c_[P[:, 0] * 0, .0155 * (1 - ss(.055, .105, P[:, 1])), P[:, 0] * 0], *r) for P, *r in ps] # straight on the floor
    if n in HERS and HERS[n][1] > 0: # up on the heel: the front of the foot goes down, the ankle stays where it was
        h = HERS[n][1] / sz; dn = lambda P: h * ss(-.030, .098 if not toes else .078, P[:, 2]) * (1 - ss(.075, .125, P[:, 1])); ps = [(P - np.c_[P[:, 0] * 0, dn(P), P[:, 0] * 0], *r) for P, *r in ps]
        k = ss(-.022, -.030, pts[:, 1])[:, None]; bk_ = pts[pts[:, 1] < -.020][:, 0]; q_ = np.c_[np.clip(pts[:, 0], bk_.min(), bk_.max()), np.minimum(pts[:, 1], -.024)]; c_ = q_.mean(0); wd = (.50, .62) if n == 'court' else (.36, .34) if n == 'strappy' else (.80, .90) # a tapering block under the heel
        rows = ((-h, .05, .05, .004), (-h, wd[0], wd[1], .004), (-h + .004, wd[0], wd[1], .004), (-h * .45, wd[0] + .06, wd[1] + .06, .002), (.004, .92, .96, .0), (.016, .96, .98, .0), (.016, .3, .3, 0))
        if n == 'strappy': rows = [(-h, .05, .05, .006), *((-h + (h + .012) * t, wd[0] + (.95 - wd[0]) * t ** 3.0, wd[1] + (.97 - wd[1]) * t ** 2.2, .006 * (1 - t) ** 1.5) for t in (R(0, .10, .3, .5, .66, .8, .9, 1.) if not lod else R(0, .5, .8, 1.)))]; tip = [(-h - .0004, .05, .05, .006), (-h - .0004, wd[0] + .02, wd[1] + .02, .006), (-h + .0046, wd[0] + .03, wd[1] + .03, .006), (-h + .0046, .2, .2, .006)]; mk = lambda rows: np.array([np.c_[((q_ - c_) * [a, b] + c_ + [0, dz])[:, 0], np.full(len(q_), y), ((q_ - c_) * [a, b] + c_ + [0, dz])[:, 1]] for y, a, b, dz in rows]); V_, T_ = gridm(mk(tip)); ps.append((V_, T_, (BLK,) * 3, np.full(len(V_), .92), False, 0))
        G = np.array([np.c_[((q_ - c_) * [a, b] + c_ + [0, dz])[:, 0], np.full(len(q_), y), ((q_ - c_) * [a, b] + c_ + [0, dz])[:, 1]] for y, a, b, dz in rows]); V_, T_ = gridm(G); ps.append((V_, T_, (BLK if n == 'heelboots' else SHOE,) * 3, np.full(len(V_), .92), False, 0))
    o = dict(V=[], N=[], T=[], UV=[], a=[], b=[], c=[], ao=[], W=[], cut=[]); n0 = 0; X0, Y0 = CELL[n]
    for V_, T_, cl, ao_, drawn, tgt, *own in ps:
        m = trimesh.Trimesh(V_, T_, process=False); skin = bool(own) and own[0].shape[1] == 3; hi = own[0][:, 2] if skin else None; vol = m.volume if not own or skin else np.sign(m.face_normals[:, 1].mean()); T_ = T_ if vol > 0 else T_[:, ::-1]; N_ = np.array(trimesh.Trimesh(V_, T_, process=False).vertex_normals); uv = np.c_[(X0 + .5 + np.clip((V_[:, 2] + .10) / .32, 0, 1) * (CW - 1)) / S, (Y0 + .5 + np.clip(1 - V_[:, 1] / .20, 0, 1) * (CH - 1)) / S]
        if own: uv = own[0][:, :2]
        if tgt: T_ = simp(V_, T_, N_, uv, tgt, .05); u = np.unique(T_); r = np.zeros(len(V_), int); r[u] = np.arange(len(u)); V_, N_, uv, T_, ao_ = V_[u], N_[u], uv[u], r[T_], np.asarray(ao_)[u]; hi = hi[u] if skin else None
        for k, s in ((1, 'r'), (-1, 'l')):
            t = np.radians(6 * k); f = R(np.sin(t), 0, -np.cos(t)); sd = R(-f[2], 0, f[0]) * k; B = np.stack([sd, R(0, 1, 0), f]); w_ = V_ * [sz * (.95 if sex == 'female' else 1), sz if n not in ('boots', 'hightops', 'heelboots') else 1, sz]; P = w_ @ B + R(k * fx, 0, .012); Q = N_ @ B; T2 = T_ if np.linalg.det(B) > 0 else T_[:, ::-1]
            W = W0(len(P)); fz = ss(-.078, -.112, P[:, 2]) * .9; a = ss(.115, .160, P[:, 1]) * .62 if not toes else ss(.050, .092, P[:, 1]) * .5; W[:, IX['to_' + s]] = fz; W[:, IX['sh_' + s]] = a; W[:, IX['ft_' + s]] = 1 - fz - a
            o['V'].append(P); o['N'].append(Q); o['T'].append(T2 + n0); n0 += len(P); o['UV'].append(uv); [o[x].append(np.full(len(P), float(v))) for x, v in zip('abc', cl)]; o['ao'].append(ao_); o['W'].append(W); o['cut'].append(hi if skin else np.full(len(P), 2 + S / PX if drawn else 0.))
    return {k: np.concatenate(v) for k, v in o.items()}
