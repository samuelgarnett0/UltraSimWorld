# The cuts themselves; read by cuts.py. cut(c, l): c which cut, l 0 short, 1 medium, 2 long. x is his right, the left of the picture.
def pick(l, *v): return v[l]
def wrapa(a): return a if a <= 180 else a - 360
def original(l, kind=None):
    import original as O; V, N, U, C, T = O.build(); V = V.astype(float); n = len(V)
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    _, I = connected_components(coo_matrix((np.ones(len(T) * 2), (np.r_[T[:, 0], T[:, 1]], np.r_[T[:, 1], T[:, 2]])), (n, n)), False); cap_ = C[:, 3] < .01; t = np.where(cap_, 0, C[:, 2]); key = I * 1000 + np.round(t * 500).astype(int); _, inv = np.unique(key, return_inverse=True); inv = inv.ravel(); c = np.bincount(inv); S = np.c_[[np.bincount(inv, V[:, j]) / c for j in range(3)]].T[inv]; G = np.where(cap_, -1, 0); C = C.copy(); m_ = (~cap_) & (np.abs(t - .45) < .16); ni = I.max() + 1; cn = np.maximum(np.bincount(I[m_], minlength=ni), 1); Z = np.degrees(np.arctan2(np.bincount(I[m_], S[m_][:, 0], ni) / cn, -(np.bincount(I[m_], S[m_][:, 2], ni) / cn - .008)))[I]; rg = np.random.default_rng(5)
    if l == 0 and not kind: # trimmed: every lock keeps its point and its lie, and stops sooner
        V2 = V.copy(); c0 = R(0, .140, .006) * 1.0333
        for i in np.unique(I[~cap_]):
            m = np.where(I == i)[0]; ts, k = np.unique(np.round(t[m] * 500).astype(int), return_inverse=True); k = k.ravel()
            if len(ts) < 5: continue
            sp = np.array([S[m[k == j]].mean(0) for j in range(len(ts))]); tv = ts / 500.; tip = sp[-1]; az, el = azel(un(tip - c0)); front = np.exp(-(az / 62) ** 2); a = .84 - .045 * front - .07 * (abs(az) > 75) * ss(5, -25, el) + .05 * ss(20, 50, el) + rg.uniform(-.07, .07) * (el < 30); q = tv[0] + (tv - tv[0]) * a; sq = np.c_[[np.interp(q, tv, sp[:, j]) for j in range(3)]].T; V2[m] = sq[k] + (V[m] - sp[k]) * (.94 if a < .85 else 1); S[m] = sq[k]
        V = V2
    o = dict(V=V, N=N, U=U, C=C, T=T, S=S, G=G, Z=Z)
    import guide_hair; return guide_hair.whole(o, l, Cut, kind)
    if l == 2: # grown out: the same top, with long layers coming through underneath
        s = Cut(77, dict(ax=.116, ay=.130, zf=.142, zb=.116)); u = s.u
        for y, w, lay, up, m in ((-.150, .0195, .62, -.006, 9), (-.115, .0205, .74, -.003, 9), (-.070, .0195, .86, .000, 8)):
            for a in np.linspace(104, 256, m): a = wrapa(a); s.fall(a, y + u(-.018, .018) + .045 * (abs(180 - abs(a)) / 76) ** 2, w * u(.88, 1.12), up=up, el=-10, wave=.0030, turns=.8, ph=u(0, 6), flip=.012 * u(.2, 1.3), points=3, layer=lay, spread=1.2)
        for g in (1, -1):
            for a, y, w, up, lay in ((86, -.030, .0165, -.004, .72), (76, -.050, .0155, -.002, .80), (64, -.036, .0145, -.003, .84), (92, -.058, .0175, .000, .86)): s.fall(g * a, y + u(-.012, .012), w, up=up, el=-10, wave=.0026, turns=.7, ph=u(0, 6), flip=.006, points=3, layer=lay)
        e = s.finish(); k = len(V); o = {q: np.concatenate([o[q], e[q] + (k if q == 'T' else 0)]) for q in o}
    return o
def cut(c, l):
    if c == 0: return original(l)
    if c in (14, 15): return original(l, {14: 'long', 15: 'tail'}[c]) # hers: the same fringe and crown, and length behind
    A = lambda big={}, line={}: Cut(900 + c * 10 + l, big, line); F0 = lambda s: s.face
    if c == 1: # a big messy mop, every end curling its own way
        s = A(dict(ax=pick(l, .120, .129, .131), ay=pick(l, .143, .151, .152), zf=pick(l, .150, .158, .158), zb=pick(l, .118, .126, .128))); u = s.u; F = s.face; s.cap(); d = pick(l, 11, 0, -4)
        if l < 2:
            s.nape(pick(l, .010, -.002)); s.back(((8, -34 + d, .0200, .72, -.003, .017, .004), (8, -20 + d, .0220, .86, .001, .028, .008), (8, 0 + d, .0220, .96, .005, .036, .011)))
        else:
            for y, w, lay, up, m in ((-.085, .0200, .70, -.004, 9), (-.050, .0215, .82, .0, 9), (-.010, .0215, .94, .004, 8)):
                for a in np.linspace(100, 260, m): a = wrapa(a); s.fall(a, y + u(-.018, .018) + .035 * (abs(180 - abs(a)) / 80) ** 2, w * u(.85, 1.15), up=up, el=-6, wave=.0075, turns=1.2, ph=u(0, 6), flip=.012 * u(-.2, 1.4), points=3, layer=lay, spread=1.3)
        for a in (118, 138, 160, 182, -158, -136, -114): s.lay(dirv(a + u(-6, 6), u(-12, 16) + d), .0165, bow=u(-.22, .22), curl=u(.22, .40) * (1 if u() < .5 else -1), up=.0065, tip=.038, flick=u(.004, .014), points=2, layer=1., bulge=.6, root=.35, frm=.64)
        for g in (1, -1):
            for a, e, w, lay, up, tp, cu in ((106, -10, .0190, .80, .0, .021, .22), (92, -16, .0180, .82, .0014, .020, -.18), (112, 2, .0200, .92, .0040, .031, .26), (97, 2, .0195, .97, .0056, .031, -.20), (84, -10, .0175, .97, .0050, .025, .16), (74, -22, .0160, .90, .0030, .019, -.18), (80, -30, .0140, .76, -.001, .013, .10), (64, -28, .0145, .82, .000, .014, .14), (52, -22, .0145, .84, .000, .013, -.12)): s.lay(dirv(g * (a + u(-3, 3)), e + d * .9 + u(-4, 4) - (12 if l == 2 and a < 95 else 0)), w * u(.92, 1.1), bow=g * u(.04, .16), curl=g * cu, up=up, tip=tp, flick=.006, points=3, layer=lay, frm=.60, spread=1.35)
        dy = pick(l, .022, .0, -.012)
        s.fringe([(x, y + dy, .0140, x * 2.6, -x * 1.5, -.0030) for x, y in ((.056, .002), (.038, .012), (.018, .014), (-.003, .015), (-.024, .014), (-.043, .009), (-.058, .000))], .0075, 2)
        for x, y, w, b, cu, up in ((.0600, -.016, .0165, .24, -.30, .0035), (.0420, -.002, .0170, .22, .28, .0055), (.0230, -.004, .0160, .16, -.34, .0045), (.0050, -.020, .0155, .10, .34, .0072), (-.0130, -.002, .0165, -.12, -.30, .0050), (-.0310, -.010, .0165, -.18, .34, .0066), (-.0500, -.004, .0165, -.24, -.26, .0045), (-.0620, -.020, .0150, -.24, .24, .0035)): s.lay(F(x, y + dy * 1.1), w, bow=b, curl=cu, up=up, tip=.0135, points=3, layer=min(1, .86 + up * 20), frm=.60, spread=1.25)
        s.temples(pick(l, 12, 2, -6), curl=.14)
        for a, e, w, b, cu, up in ((30, 14, .0150, .20, -.42, .0100), (-24, 20, .0145, -.24, .40, .0104), (62, 6, .0155, .20, -.34, .0098), (-60, 8, .0155, -.20, .36, .0098), (6, 30, .0125, .24, -.44, .0112)): dd = dirv(a, e + d); s.lay(dd, w, bow=b, curl=cu, up=up, tip=float(s.vol(dd)) + .006, points=2, layer=1., bulge=.55, root=.30, seg=24, frm=.64)
        for a, e, fl in ((24, 60, .020), (-38, 62, .024), (96, 58, .022), (-100, 56, .020), (176, 50, .024), (140, 44, .020)): s.lay(dirv(a, e), .0125, up=.005, tip=.030, flick=fl, bow=u(-.25, .25), curl=u(.2, .4) * (1 if u() < .5 else -1), points=2, layer=1., frm=.6)
    elif c == 2: # one long smooth sweep over the right eye
        s = A(dict(ax=.119, ay=.139, zf=.150, zb=.119)); u = s.u; F = s.face; s.cap(); pt = lambda e: dirv(-34, e)
        if l < 2: s.nape(pick(l, .012, -.004)); s.back(((8, pick(l, -32, -42), .0195, .72, -.003, .013, .001), (8, pick(l, -16, -28), .0215, .86, .0005, .021, .002), (8, pick(l, 4, -8), .0215, .97, .0045, .028, .003)))
        else:
            for y, w, lay, up, m in ((-.140, .0200, .70, -.003, 10), (-.110, .0215, .84, .0005, 10), (-.066, .0210, .95, .0045, 9)):
                for a in np.linspace(96, 264, m): a = wrapa(a); s.fall(a, y + u(-.012, .012) + .035 * (abs(180 - abs(a)) / 84) ** 2, w * u(.9, 1.12), up=up, el=-6, flip=-.004, wave=.0014, turns=.6, ph=u(0, 6), points=3, layer=lay)
        dy = pick(l, .034, .0, -.030)
        for v in np.linspace(0, 1, 11): s.lay(F(.078 - .080 * v, -.058 + .074 * v ** .75 + dy * (1 - .45 * v)), .0170 - .0035 * v, pt(64 - 20 * v), rt=.30, hump=.009, bow=-.02 + .30 * v, curl=-.10, up=-.002 + .001 * v, tip=.011, points=2, layer=.84, frm=.62)
        for x, y, e, w, b, up in ((.076, -.060, 72, .0175, .10, .0045), (.066, -.046, 60, .0170, .20, .0058), (.050, -.030, 53, .0165, .28, .0050), (.030, -.010, 49, .0155, .32, .0062), (.012, .006, 46, .0140, .34, .0048), (.058, -.066, 66, .0120, .22, .0085)): s.lay(F(x, y + dy), w, pt(e), rt=.32, hump=.011, bow=b, curl=-.12, up=up, tip=.0135, points=3, layer=min(1, .90 + up * 12), frm=.60, seg=24, spread=1.1)
        for a, e, w, lay, up, tp in ((82, -26, .0165, .80, -.001, .013), (96, -20, .0185, .84, .001, .017), (108, -10, .0195, .90, .003, .023), (92, -6, .0190, .97, .0055, .024), (76, -18, .0170, .97, .0060, .019)): s.lay(dirv(a, e - (14 if l == 2 else 0) - pick(l, -10, 0, 0)), w, pt(76) if a < 100 else None, bow=.06, curl=.02, up=up, tip=tp, points=3, layer=lay, frm=.62)
        for x, y, e, w, b, cu, up in ((-.052, .024, 46, .0140, -.12, .10, -.001), (-.062, .010, 52, .0145, -.12, .08, -.001), (-.070, -.008, 58, .0145, -.10, .06, .0), (-.074, -.026, 64, .0140, -.08, .04, .001), (-.066, .004, 56, .0140, -.18, .14, .0042)): s.lay(F(x, y + dy * .5), w, pt(e), rt=.32, hump=.006, bow=b, curl=cu, up=up, tip=.010, points=2, layer=min(1, .84 + up * 28), frm=.62)
        for a, e, w, lay, up, tp in ((82, -24, .0150, .78, -.001, .012), (94, -20, .0175, .84, .001, .016), (106, -10, .0190, .90, .003, .022), (90, -4, .0185, .97, .0050, .022)): s.lay(dirv(-a, e - (12 if l == 2 else 0) - pick(l, -10, 0, 0)), w, pt(76) if a < 100 else None, bow=-.06, curl=-.02, up=up, tip=tp, points=3, layer=lay, frm=.62)
        s.temples(pick(l, 8, 0, -8), pt(70)); s.temples(pick(l, 8, 0, -8), pt(80), .001)
        for a, e, e0 in ((120, 10, 84), (150, 6, 86), (178, 8, 86), (-150, 6, 86), (-118, 10, 82)): s.lay(dirv(a, e), .0185, pt(e0), up=.0062, tip=.028, bow=.05 * np.sign(a), points=2, layer=1., frm=.66)
    elif c == 3: # rounded and neat, the fringe chopped into it
        s = A(dict(ax=pick(l, .117, .123, .125), ay=.140, zf=.151, zb=pick(l, .114, .121, .124), p=2.3)); u = s.u; F = s.face; s.cap()
        if l < 2: s.nape(pick(l, .016, .004)); s.back(((9, pick(l, -34, -44), .0190, .74, -.003, .010, -.002), (9, pick(l, -22, -32), .0205, .87, .0, .015, -.003), (9, pick(l, -6, -14), .0205, .97, .0036, .021, -.004)))
        else:
            for y, w, lay, up, m in ((.004, .0200, .72, -.003, 11), (.008, .0215, .85, .0005, 11), (.020, .0210, .96, .0042, 10)):
                for a in np.linspace(84, 276, m): a = wrapa(a); s.fall(a, y + u(-.005, .005), w * u(.94, 1.10), up=up, el=-2, out=.010, flip=-.022, points=3, layer=lay, spread=.9)
        for g in (1, -1):
            for a, e, w, lay, up, tp in ((104, -20, .0180, .80, -.001, .013), (92, -24, .0170, .82, .0, .013), (80, -28, .0160, .84, .0, .012), (68, -30, .0150, .84, -.001, .011), (98, -10, .0190, .96, .0036, .019), (85, -16, .0180, .97, .0042, .018), (72, -20, .0165, .96, .0040, .015), (58, -22, .0150, .92, .0020, .012)): s.lay(dirv(g * a, e - pick(l, -14, 0, 14 if a < 90 else 4)), w, bow=g * .05, curl=-g * .06, up=up, tip=tp, points=3, layer=lay, frm=.68, spread=.9)
        dy = pick(l, .018, .0, -.010)
        s.fringe([(x, y + dy, .0135, x * 1.4, -x * .6, -.0030) for x, y in ((.057, -.002), (.041, .008), (.025, .011), (.009, .012), (-.008, .012), (-.024, .011), (-.040, .008), (-.056, -.002))], .0070, 2)
        for x, y, w, b, cu, up in ((.0520, -.004, .0155, .10, -.12, .0025), (.0370, .010, .0150, .08, .12, .0045), (.0210, .000, .0155, .04, -.12, .0028), (.0040, .011, .0150, .02, .14, .0050), (-.0130, .001, .0155, -.04, .10, .0030), (-.0300, .012, .0150, -.06, -.12, .0048), (-.0460, .000, .0155, -.10, .12, .0025)): s.lay(F(x, y + dy), w, bow=b, curl=cu, up=up, tip=.0095, points=3, layer=min(1, .88 + up * 22), frm=.70, spread=1.2)
        s.temples(pick(l, 9, -2, -12), curl=-.02, bow=.05)
        s.crown(((46, 8, .0165, .10, -.10, .0062, .0), (-42, 10, .0165, -.10, .10, .0062, .0), (72, -2, .0170, .10, -.04, .0064, -.001), (-74, 0, .0170, -.10, .04, .0064, -.001), (116, 4, .0175, .10, .06, .0062, -.001), (-114, 6, .0175, -.10, -.06, .0062, -.001), (164, 0, .0175, .08, -.08, .0066, -.001), (-160, 2, .0175, -.08, .08, .0066, -.001), (8, 22, .0145, .12, -.14, .0070, .0)))
    elif c == 4: # spikes: broad at the root, each lying over the one below and lifting away to a point
        s = A(dict(ax=.106, ay=.134, zf=.143, zb=.109, mn=.006, nape=.0060)); u = s.u; F = s.face; s.cap(h=.0060, shade=.60); s.nape(pick(l, .018, .010, .0)); LN = pick(l, .036, .056, .084); W = pick(l, .0145, .0185, .0215); lf = pick(l, .85, 1., 1.05)
        s.back(((9, -36, .0160, .72, -.002, .010, .003), (9, -20, .0180, .84, .0, .017, .008), (8, -4, .0190, .92, .002, .024, .012)), (104, 256))
        for g in (1, -1):
            for a, e, w, lay, up in ((104, -14, .0150, .74, -.002), (93, -4, .0140, .76, -.002), (80, -24, .0115, .72, -.002), (72, -16, .0125, .76, -.0015), (64, -6, .0130, .78, -.001), (98, 10, .0160, .86, .0005), (84, 6, .0160, .86, .0005), (70, 6, .0150, .86, .0), (56, 6, .0140, .84, -.001), (48, 14, .0140, .84, -.001)): s.lay(dirv(g * a, e - pick(l, 0, 3, 8)), w, dirv(g * (a - 12), 54), up=up, tip=.008, bow=g * .05, curl=g * .12, points=2, layer=lay, frm=.62)
        def spike(a, e, ln, lift, sweep, w, lay): # a, e: where it grows; lift: how far it stands off the head, 0 to 1; sweep: which way it lies, 0 down the head, 1 up it
            d = dirv(a, e); dn = un(np.cross(np.cross(d, R(0, 1, 0)), d) + 1e-6) if abs(d[1]) < .985 else R(0, 0, 1.); dn = dn * (-1 if dn[1] > 0 else 1); side = np.cross(d, dn); al = dn * (1 - 2 * sweep) + side * u(-.35, .35) + R(0, 0, .25 * ss(30, 70, e)); al = un(al - d * (al @ d)); h = LN * ln * s.k; b0 = s.at(d, .002); th = np.radians(90 * lift); P = [b0 - al * h * .18 - d * .003]; p = b0.copy()
            for i in range(1, 5): f = i / 4; ang = th * (.30 + .85 * f); p = p + (al * np.cos(ang) + d * np.sin(ang) + R(0, .16 * f, 0)) * h / 4; P.append(p.copy())
            s.free(P, w, out=un(d * .8 - al * lift * .7), points=2, layer=lay, seg=16, bulge=.34, root=.80, spread=.8, th=.24, frm=.40, cut=u(.72, .84))
        for e0, m, ln, lift, sweep, lay in ((2, 11, .62, .34, .10, .84), (17, 13, .80, .42, .25, .88), (32, 12, .95, .52, .60, .92), (47, 11, 1.05, .60, .85, .96), (62, 8, 1.10, .66, 1., .98), (77, 5, 1.10, .74, 1., 1.)):
            for i in range(m):
                a = -180 + 360 * (i + .5 * (int(e0 / 15) % 2)) / m + u(-7, 7)
                if e0 < s.ln(a) + 5 or (e0 < 25 and abs(a) < 82): continue
                spike(a, e0 + u(-4, 4), ln * u(.85, 1.15), min(.95, lift * lf * u(.85, 1.15)), sweep, W * u(.9, 1.12), lay)
        for a, e, ln, lift, w in ((-34, 31, .92, .60, 1.), (-17, 33, 1.12, .66, 1.05), (1, 32, 1.05, .62, 1.05), (18, 34, 1.20, .68, 1.08), (35, 31, .95, .60, 1.)): spike(a + u(-3, 3), e, ln * u(.95, 1.08), lift * lf, 1., W * w, 1.) # the front row stands up off the forehead
        for x, y, b, cu, up in ((.046, .028, .12, -.18, -.001), (.030, .020, .08, .18, .001), (.013, .030, .04, -.16, .0), (-.006, .018, -.03, .18, .001), (-.024, .029, -.06, -.18, .0), (-.042, .024, -.12, .18, -.001)): s.lay(F(x, y - pick(l, -.012, .0, .012)), .0125, dirv(x * 420, 44), rt=.3, bow=b, curl=cu, up=up, tip=.0110, flick=.003, points=2, layer=.86 + max(up, 0) * 30, frm=.55, spread=1.2)
    elif c == 5: # layers with a kick at the ends
        s = A(dict(ax=pick(l, .118, .123, .124), ay=.141, zf=.150, zb=.119)); u = s.u; F = s.face; s.cap(); pt = lambda e: dirv(22, e)
        if l == 0:
            s.nape(.006); s.back(((8, -38, .0190, .72, -.003, .015, .007), (8, -20, .0210, .86, .0005, .026, .012), (8, 0, .0210, .97, .0045, .032, .014)))
            for g in (1, -1):
                for a, e, w, lay, up, tp in ((106, -16, .0180, .80, .0, .020), (92, -20, .0170, .84, .0014, .019), (80, -26, .0155, .84, .0, .013), (99, -4, .0190, .96, .0045, .028), (85, -10, .0175, .97, .0050, .023), (70, -26, .0150, .88, .0005, .012)): s.lay(dirv(g * a, e), w, bow=g * .08, curl=g * .20, up=up, tip=tp, flick=.012, points=3, layer=lay, frm=.60, spread=1.2)
        else:
            Y = pick(l, 0, .018, -.052)
            for y, w, lay, up, m, fl in ((Y, .0190, .70, -.003, 10, .024), (Y + .022, .0205, .84, .001, 10, .030), (Y + .054, .0205, .95, .005, 9, .036)):
                for a in np.linspace(100, 260, m): a = wrapa(a); s.fall(a, y + u(-.010, .010) + .012 * (abs(180 - abs(a)) / 80) ** 2, w * u(.88, 1.12), up=up, el=-4, flip=fl * u(.7, 1.3), out=-.004, wave=.0012, points=3, layer=lay, spread=1.25)
            for g in (1, -1):
                for a, y, w, up, lay, fl in ((94, Y + .012, .0180, .0, .82, .024), (84, Y + .018, .0165, .001, .86, .020), (74, Y + .010, .0155, .001, .90, .014), (96, Y + .034, .0185, .0048, .97, .032), (82, Y + .042, .0170, .0052, 1., .026)): s.fall(g * a, y + u(-.006, .006), w, dirv(g * 6 + 10, 70), up=up, el=-4, flip=fl, out=-.003, points=3, layer=lay, spread=1.2)
        dy = pick(l, .012, .0, -.010)
        for x, y, e, w, b, cu, up in ((-.066, -.010, 60, .0155, -.10, -.16, -.002), (-.054, .004, 54, .0150, -.20, -.14, -.002), (-.040, .012, 50, .0145, -.24, -.10, -.002), (-.024, .016, 48, .0140, -.24, -.06, -.002), (-.007, .018, 47, .0135, -.18, .0, -.002), (.010, .019, 47, .0130, -.10, .06, -.002), (.032, .014, 47, .0135, .04, .10, -.002), (.050, .004, 50, .0145, .10, .12, -.002), (.064, -.012, 56, .0150, .10, .14, -.002),
            (-.062, -.020, 62, .0160, -.22, -.24, .0040), (-.044, -.002, 55, .0155, -.32, -.18, .0052), (-.022, .006, 51, .0145, -.32, -.10, .0060), (.000, .004, 49, .0135, -.20, .10, .0068), (.046, -.008, 52, .0150, .16, .18, .0045), (.062, -.026, 60, .0155, .16, .22, .0038)): s.lay(F(x, y + dy), w, pt(e), rt=.32, hump=.008, bow=b, curl=-cu, up=up, tip=.0110, flick=.002, points=3 if up > 0 else 2, layer=min(1, .84 + max(up, 0) * 26), frm=.60, spread=1.15)
        s.temples(pick(l, 8, -2, -10), curl=.10)
        for a, e, w, b, cu, up, fl in ((58, 4, .0160, .16, .20, .0070, .012), (-60, 2, .0160, -.16, -.20, .0070, .012), (112, 6, .0165, .14, .20, .0070, .016), (-116, 8, .0165, -.14, -.20, .0070, .016), (160, 4, .0165, .12, .22, .0074, .016), (-158, 0, .0165, -.12, -.22, .0074, .016)): dd = dirv(a, e); s.lay(dd, w, pt(80) if abs(a) < 90 else None, bow=b, curl=cu, up=up, tip=float(s.vol(dd)) * .9, flick=fl, points=2, layer=1., bulge=.6, root=.35, frm=.66)
    elif c == 6: # slicked back
        s = A(dict(ax=pick(l, .101, .107, .108), ay=pick(l, .130, .138, .138), zf=pick(l, .138, .147, .147), zb=pick(l, .105, .112, .113), mn=.007, nape=.0060), {0: 24, 18: 25, 34: 28, 46: 23}); u = s.u; s.cap(shade=.60)
        s.nape(pick(l, .016, .002, .0), (8, 6) if l < 2 else (6, 0))
        if l == 2:
            for y, w, lay, up, m in ((-.110, .0190, .74, -.003, 9), (-.080, .0200, .88, .000, 8)):
                for a in np.linspace(118, 242, m): a = wrapa(a); s.fall(a, y + u(-.014, .014) + .02 * (abs(180 - abs(a)) / 62) ** 2, w * u(.88, 1.12), up=up, el=-14, flip=.012 * u(.3, 1.4), wave=.0022, turns=.7, ph=u(0, 6), points=3, layer=lay)
        for r, (n, e1, up, lay) in enumerate(((23, -34, -.0030, .78), (17, -14, .0005, .90), (12, 12, .0032, 1.))):
            for a in np.linspace(-92, 92, n): lo = s.ln(a) + (0 if abs(a) < 70 else 3); s.lay(dirv(180 - a * .74 + u(-3, 3), e1 + u(-6, 6) + pick(l, 8, 0, -4) + ((14 if r == 0 else 4) if abs(a) < 60 else -8)), .0172 * u(.9, 1.12), dirv(a, lo + r * 4), rt=.06, th=.11, hump=pick(l, .006, .015, .014) * max(0, 1 - (a / 62) ** 2), up=up, tip=pick(l, .009, .012, .012), curl=u(-.05, .05), points=2, layer=lay, frm=.68, seg=20, spread=.8, flick=pick(l, .001, .005, .004))
        for x, y, w, b, cu in pick(l, ((-.014, .034, .0075, -.20, .30),), ((-.012, -.004, .0092, -.26, .34), (-.026, .016, .0070, -.22, .30)), ((-.040, -.046, .0088, -.34, .20), (-.028, -.010, .0066, -.28, .26), (.052, -.050, .0080, .34, -.20))): s.lay(s.face(x, y), w, dirv(np.sign(x) * 11, 31), rt=.5, hump=.014, bow=b, curl=cu, up=.004, tip=.014, points=2, layer=1., frm=.6, seg=24, th=.24)
    elif c == 7: # shaved sides, the top swept across
        s = A(dict(ax=.112, ay=pick(l, .137, .143, .144), zf=pick(l, .146, .154, .154), zb=.112, mn=.006)); u = s.u; F = s.face; s.shaved(); pt = lambda e: dirv(40, e) if e <= 90 else dirv(-140, 180 - e)
        for r, (up, lay, m) in enumerate(((-.002, .80, 13), (.002, .90, 11), (.0055, 1., 9))):
            for v in np.linspace(0, 1, m): a = -26 - v * 122; e = pick(l, 30, 8, -4) + (16 if v > .6 else 0) * (v - .6) * 2.5 + r * 5 + u(-5, 5) + 4 * (1 - v) ** 2; s.lay(dirv(a + u(-4, 4), e), .0185 * u(.9, 1.12), pt(40 + v * 52 + r * 3), rt=.12, hump=pick(l, .012, .017, .016) * (1 - .6 * v), bow=-.20 + .20 * v, curl=.12 - .1 * v, up=up, tip=pick(l, .012, .013, .012) + r * .003, flick=.004, points=3, layer=lay, frm=.62, seg=22, spread=1.1)
        for e0, m, up, lay in ((-2, 11, -.001, .82), (12, 9, .003, .94)): # the back of it, falling over the clippered part
            for a in np.linspace(96, 250, m): s.lay(dirv(wrapa(a) + u(-5, 5), pick(l, 34, 24, 16) + e0 + u(-5, 5)), .0185 * u(.9, 1.1), pt(84 + (a - 96) * .10), rt=.3, hump=.006, up=up, tip=.011 + .004 * (lay > .9), flick=.004, bow=.06, points=3, layer=lay, frm=.6, spread=1.2)
        for x, y, e, w, b, up in ((.030, .040, 40, .0130, .02, -.001), (.013, .036, 39, .0135, -.08, -.001), (-.004, .030, 40, .0140, -.16, .0), (-.022, .022, 41, .0145, -.24, .001), (-.040, .012, 43, .0150, -.28, .002), (-.056, -.002, 46, .0155, -.28, .003), (-.066, -.022, 50, .0155, -.24, .004)): s.lay(F(x, y + pick(l, .026, -.004, -.030)), w, pt(e), rt=.14, hump=pick(l, .012, .020, .018), bow=b, curl=.16, up=up, tip=.014, points=3, layer=.90 + up * 20, frm=.60, seg=22)
        for v in np.linspace(0, 1, 7): s.lay(dirv(52 + v * 100, 40 - 6 * v), .0135, pt(48 + v * 44), rt=.4, up=-.001, tip=.006, bow=.05, points=2, layer=.86, frm=.62)
        if l == 2:
            for a, y, w, up in ((-64, .030, .0165, .001), (-76, .018, .0175, .003), (-90, .030, .0180, .005), (-108, .040, .0180, .003), (-126, .046, .0180, .002)): s.fall(a, y + u(-.006, .006), w, pt(70 + (abs(a) - 64) * .3), up=up, el=4, wave=.0020, turns=.7, flip=.004, points=3, layer=.94)
    elif c == 8: # a shaggy top over long feathered ends
        s = A(dict(ax=pick(l, .121, .127, .128), ay=.145, zf=.152, zb=.123)); u = s.u; s.cap(); Y = pick(l, .012, -.060, -.120)
        for y, w, lay, up, m in ((Y, .0180, .68, -.004, 10), (Y + .030, .0195, .80, .0, 10), (Y + .066, .0195, .92, .004, 9)):
            for a in np.linspace(84, 276, m): a = wrapa(a); s.fall(a, y + u(-.018, .018) + pick(l, .010, .040, .050) * (abs(180 - abs(a)) / 96) ** 2, w * u(.8, 1.15), up=up, el=-4, out=-.006, flip=.020 * u(.1, 1.5), wave=.0036, turns=.8, ph=u(0, 6), points=3, layer=lay, spread=1.4)
        s.back(((8, -6, .0215, .96, .0050, .034, .012),)); s.sides(((104, -10, .0190, .95, .0040, .026, .012, .16), (90, -14, .0180, .97, .0048, .024, .012, .12))); s.temple(pick(l, 6, -4, -8)); s.temples(pick(l, 8, -4, -10), curl=.08); dy = pick(l, .014, .0, -.006)
        s.fringe([(x, y + dy, .0140, x * 2.6, -x * 1.6, up) for x, y, up in ((.058, -.012, -.001), (.044, .006, -.002), (.028, .012, -.002), (.010, .010, -.002), (-.010, .012, -.002), (-.028, .011, -.002), (-.044, .006, -.002), (-.058, -.012, -.001))], .0090, 2)
        for x, y, w, b, cu, up in ((.050, -.012, .0155, .20, -.20, .0040), (.030, .002, .0150, .18, .20, .0052), (.010, -.008, .0145, .14, -.22, .0060), (-.012, .004, .0145, -.14, -.18, .0050), (-.032, -.004, .0150, -.18, .24, .0058), (-.052, -.014, .0155, -.22, .18, .0042)): s.lay(s.face(x, y + dy), w, bow=b, curl=cu, up=up, tip=.0120, points=3, layer=min(1, .88 + up * 18), frm=.6, spread=1.3)
        s.crown(s.CROWN); s.spikes(1.35)
        for a, e, fl in ((20, 58, .022), (-34, 60, .026), (92, 56, .024), (-98, 54, .022), (172, 46, .026)): s.lay(dirv(a, e), .0130, up=.005, tip=.032, flick=fl, bow=u(-.2, .2), curl=u(-.25, .25), points=2, layer=1., frm=.6)
    elif c == 9: # tied back, with pieces getting away
        s = A(dict(ax=.106, ay=.133, zf=.141, zb=.110, mn=.006, nape=.0060), {0: 25, 30: 25.5, 46: 21}); u = s.u; F = s.face; s.cap(h=.0040, shade=.60); td = pick(l, dirv(180, 62), dirv(180, -8), dirv(180, 30)); tie = s.at(td, .013)
        lo_ = 14 if l == 0 else -90
        for r, n in enumerate((30, 17)):
            for a in np.linspace(-178, 178, n):
                lo = max(s.ln(a), lo_)
                if l == 1 and abs(a) > 140: lo = max(lo, -40)
                s.lay(td, .0170 if r == 0 else .0135, dirv(a, lo + 1 + r * 9), rt=.05, th=.10, bow=(.10 if abs(a) < 120 else .02) * np.sign(a) * pick(l, 1., .8, 1.2), up=-.001 + .003 * r, tip=.012, close=.75, points=1, layer=.78 + .16 * r, bulge=.55, root=.46, seg=18)
        if l == 0: # the rest hangs loose under it
            s.nape(.0); s.back(((9, -36, .0185, .72, -.002, .012, .003), (9, -22, .0195, .84, .0, .016, .004)), (100, 260)); s.sides(((106, -14, .0170, .80, .0, .014, .004, .08), (92, -18, .0160, .82, .0, .013, .004, .06), (80, -26, .0140, .82, -.001, .011, .003, .04)))
        s.mark(1); back = un(R(td[0], 0, 1.)); k = s.k
        if l == 0: # a stub of a tail
            for i in range(15): an = i * 2.4; o = R(np.cos(an), np.sin(an) * .8, 0) * .010 * np.sqrt((i + .5) / 15); h = u(.85, 1.15); s.free([tie + o * .5 - back * .008, tie + o * .8 + back * .010 + R(0, .014, 0), tie + o * 1.7 + back * .024 * h + R(o[0], .026 * h, 0), tie + o * 3.0 + back * .044 * h + R(o[0] * 1.5, .024 * h, 0), tie + o * 4.0 + back * .058 * h + R(o[0] * 2, .006 * h + u(-.008, .008), 0)], .0125, out=un(o * 60 + R(0, .7, .2)), points=2, layer=.82 + .18 * (o[1] > 0), seg=16, bulge=.42, root=.42, th=.24)
        else:
            L_ = pick(l, 0, .115, .300); drop = pick(l, 0, .4, 1.)
            for i in range(pick(l, 0, 13, 19)):
                an = i * 2.4; q = np.sqrt((i + .5) / 19); o = R(np.cos(an), 0, np.sin(an) * .7) * .013 * q; ln = L_ * u(.80, 1.05); out_ = pick(l, 0, .030, .048); y1 = tie[1] - ln; z1 = pick(l, 0, .012, .020)
                P = [tie + o * .5 - back * .006, tie + o * .9 + back * out_ * .55 + R(0, .010 * drop, 0), tie + o * 1.3 + back * out_ + R(0, -ln * .16, 0), tie + o * 1.9 + back * (out_ * .95) + R(0, -ln * .52, 0), tie + o * 1.2 + back * (out_ * .70 + z1) + R(u(-.008, .008), -ln * .84, 0), tie + o * .8 + back * (out_ * .55 + z1 * 1.2) + R(u(-.012, .012), -ln, 0)]
                P = np.array(P); cl = clear(P) + .010 + .016 * q; r2 = np.hypot(P[:, 0], P[:, 2] - NC); nd = np.maximum(cl - r2, 0); nd[:2] = 0; P[:, 2] += nd; s.free(P, .0165 * u(.85, 1.1), out=un(o * 8 + R(0, .1, 1.) * .12), points=3, layer=.80 + .20 * (o[2] > 0), seg=22 if l == 1 else 30, bulge=.5, root=.42, th=.22)
        s.mark(0); s.ball(tie + back * .004, (.0125, .0125, .008), .30)
        for x, y, a0, w, b, cu in pick(l, ((.056, -.004, 26, .0085, .16, -.10), (-.054, -.010, -24, .0090, -.16, .12), (.030, .020, 14, .0070, .16, -.22), (-.026, .014, -12, .0075, -.18, .26), (-.006, .030, -5, .0060, -.12, .24)),
            ((.066, -.050, 30, .0088, .20, -.10), (-.066, -.056, -28, .0092, -.20, .12), (.056, -.016, 22, .0070, .20, -.16), (-.048, -.004, -17, .0078, -.22, .24), (-.018, .018, -7, .0062, -.14, .28)),
            ((.070, -.084, 32, .0090, .22, -.08), (-.070, -.090, -30, .0095, -.22, .10), (.060, -.040, 24, .0072, .22, -.14), (-.054, -.026, -18, .0080, -.24, .20), (-.022, .010, -8, .0064, -.16, .30))): s.lay(F(x, y), w, dirv(a0, s.ln(a0) + 5), rt=.35, hump=.013, bow=b, curl=cu, up=.002, tip=.012, points=2, layer=1., frm=.52, seg=24, spread=1.3)
        for g in (1, -1): s.lay(dirv(g * 84, -30), .0085, dirv(g * 66, 30), rt=.3, bow=g * .1, up=.0, tip=.008, points=2, layer=.86, frm=.55)
    elif c == 10: # parted down the middle, swinging out
        s = A(dict(ax=.121, ay=.139, zf=.150, zb=.119)); u = s.u; F = s.face; s.cap()
        if l < 2: s.nape(pick(l, .010, -.002)); s.back(((8, pick(l, -34, -42), .0195, .72, -.003, .014, .002), (8, pick(l, -20, -28), .0215, .86, .0005, .021, .003), (8, pick(l, 0, -8), .0215, .97, .0045, .027, .004)))
        else:
            for y, w, lay, up, m in ((-.105, .0200, .70, -.003, 10), (-.075, .0215, .84, .0005, 10), (-.035, .0210, .95, .0045, 9)):
                for a in np.linspace(98, 262, m): a = wrapa(a); s.fall(a, y + u(-.014, .014) + .03 * (abs(180 - abs(a)) / 82) ** 2, w * u(.9, 1.12), up=up, el=-6, wave=.0034, turns=.9, ph=abs(a) * .05, flip=.006, points=3, layer=lay)
        s.sides(((106, -20 + pick(l, 10, 0, -10), .0190, .80, .0, .017, .004, .08), (94, -26 + pick(l, 10, 0, -8), .0180, .82, .0014, .016, .004, .04), (110, -8, .0200, .92, .0036, .023, .005, .10), (95, -10, .0195, .97, .0048, .022, .005, .06)))
        dy = pick(l, .020, .0, -.026); kx = pick(l, .92, 1., 1.02)
        for g in (1, -1):
            for x, y, e, w, b, cu, up in ((.073, .000, 55, .0165, -.28, .08, -.002), (.072, -.012, 49, .0160, -.18, .08, -.002), (.069, -.014, 45, .0150, -.10, .08, -.002), (.063, -.004, 42, .0140, -.01, .06, -.002), (.056, .006, 41, .0130, .06, .04, -.001), (.075, -.040, 57, .0170, -.18, .10, .0025), (.070, -.028, 49, .0160, -.05, .12, .0045), (.060, -.008, 43, .0145, .05, .10, .0055), (.077, -.056, 65, .0170, -.20, .06, .0060)): s.lay(F(g * x * kx, y + dy * (1 if y < 0 else .6)), w, dirv(g * 1.5, e), bow=g * b, curl=g * cu, up=up, tip=.0125, rt=.30, points=3, layer=min(1, .84 + max(up, 0) * 26), frm=.62, hump=.009, seg=24, flick=.002)
        s.parted(0, ((62, 60), (74, 84), (86, 110), (100, 136)))
    elif c == 11: # close to the head
        if l == 0: s = A(); s.shaved(.0034); return s.finish()
        s = A(dict(ax=.0985, ay=pick(l, 0, .130, .136), zf=pick(l, 0, .139, .146), zb=.104, mn=.006, nape=.0050)); u = s.u; F = s.face; s.shaved(.0030); s.nape(.018, (8, 0)); m_ = pick(l, 0, .0, 1.)
        s.back(((10, -34, .0140, .72, -.002, .0065, .001), (10, -16, .0150, .84, .0, .0085, .002), (9, 6, .0165, .94, .001, .011 + .004 * m_, .004)), (104, 256))
        for g in (1, -1):
            for a, e, w, lay, up in ((104, -14, .0130, .72, -.002), (92, -4, .0120, .74, -.002), (80, -22, .0105, .70, -.002), (72, -12, .0110, .74, -.0015), (63, 0, .0110, .76, -.001), (98, 12, .0145, .86, .0), (84, 10, .0140, .86, .0), (70, 14, .0135, .86, .0)): s.lay(dirv(g * a, e), w, dirv(g * (a - 10), 52), up=up, tip=.0055, bow=g * .04, curl=-g * .10, points=2, layer=lay, frm=.62)
            for a, e, w, up in ((44, 12, .0135, .0), (52, 8, .0135, .0005), (60, 2, .0130, .0), (67, -6, .0120, -.0005), (48, 20, .0140, .003), (58, 14, .0140, .003)): s.lay(dirv(g * a, e - 5 * m_ + u(-3, 3)), w, dirv(g * (a - 8), 58), rt=.4, up=up, tip=.0075, bow=g * .06, curl=-g * .16, points=2, layer=.86 + up * 30, frm=.6)
        for r, (e0, n_, L_) in enumerate(((74, 9, 0), (58, 12, 0), (44, 13, 0))): # short pieces, each pointing forward and a little up
            for a in np.linspace(-165, 165, n_ + 2): dd = dirv(a * .92 + u(-6, 6), e0 - 20 - 6 * m_ + u(-6, 6)); s.lay(dd, .0145 * u(.9, 1.15), dirv(a, e0 + 12), rt=.35, hump=.004 + .004 * m_, up=.001 * r, tip=float(s.vol(dd)) * .8, flick=.007 * u(.4, 1.6) * (1 + .8 * m_), curl=u(-.25, .25), points=2, layer=.84 + .06 * r, frm=.5, seg=13)
        for x, y, b, cu, up in ((.050, .030, .10, -.12, -.001), (.037, .037, .08, .12, .001), (.024, .032, .05, -.14, .000), (.011, .038, .03, .12, .0015), (-.003, .032, .0, -.14, .000), (-.017, .038, -.04, .12, .0015), (-.030, .032, -.06, -.12, .000), (-.043, .036, -.08, .12, .001), (-.054, .028, -.10, -.10, -.001)): s.lay(F(x, y - .004 - .016 * m_), .0135, dirv(x * 420, 66), rt=.4, bow=b, curl=cu, up=up, hump=.005 * m_, tip=.0100, flick=.003 * m_, points=2, layer=.92 + up * 40, frm=.55, seg=15)
    elif c == 12: # never been near a barber's: matted, uneven, in his face
        s = A(dict(ax=.129, ay=.141, zf=.153, zb=.127)); u = s.u; F = s.face; s.cap()
        for y, w, lay, up, m in ((-.290, .0190, .66, -.004, 13), (-.240, .0205, .76, -.001, 13), (-.180, .0200, .86, .003, 12), (-.110, .0190, .95, .007, 10)):
            for a in np.linspace(92, 268, m): a = wrapa(a); s.fall(a + u(-4, 4), y + u(-.050, .040) + .05 * (abs(180 - abs(a)) / 88) ** 2, w * u(.65, 1.2), up=up, el=-4 + u(-4, 4), wave=u(.005, .010), turns=u(1.2, 2.4), ph=u(0, 6), flip=u(-.010, .022), points=3, layer=lay, spread=1.7, seg=30)
        for g in (1, -1):
            for a, y, w, up, lay in ((88, -.170, .0180, .000, .78), (78, -.200, .0175, .002, .84), (68, -.180, .0165, .002, .88), (60, -.120, .0155, .003, .92), (82, -.110, .0180, .006, .97), (70, -.090, .0165, .007, 1.), (54, -.150, .0130, .006, 1.)): s.fall(g * a, y + u(-.035, .035), w * u(.8, 1.1), dirv(g * 4 + 6, 66), up=up, el=-8, wave=u(.004, .009), turns=u(1.0, 2.2), ph=u(0, 6), points=3, layer=lay, spread=1.6, seg=28)
            for x, y, e, w, b, cu, up in ((.074, -.010, 56, .0165, -.20, .16, -.001), (.071, -.034, 50, .0155, -.10, .10, .0), (.066, -.050, 46, .0145, .0, .06, .001), (.058, -.070, 43, .0130, .08, -.10, .003), (.050, -.040, 41, .0115, .12, .14, .005)): s.lay(F(g * x, y + u(-.012, .012)), w, dirv(g * 2 + 6, e), bow=g * b, curl=g * cu * u(.5, 1.6), up=up, tip=.0125, rt=.30, hump=.006, points=3, layer=min(1, .84 + max(up, 0) * 26), frm=.55, spread=1.5, seg=26)
        for x, y, w, b, cu, up in ((.026, -.046, .0095, .16, -.36, .0075), (.012, -.072, .0085, .06, .38, .0085), (-.010, -.030, .0100, -.10, -.36, .0080), (-.030, -.064, .0090, -.16, .34, .0075), (-.002, -.012, .0110, .10, -.30, .0065), (.040, -.020, .0110, .20, .26, .0065), (-.044, -.028, .0110, -.22, -.24, .0065)): s.lay(F(x, y), w, bow=b, curl=cu, up=up, tip=.0150, points=2, layer=1., frm=.5, spread=1.6, seg=28)
        s.parted(6, ((62, 60), (74, 84), (86, 110), (100, 136)))
        for i in range(26): a = u(-180, 180); e = u(-10, 62); dd = dirv(a, e); s.lay(dd, .0040 * u(.7, 1.5), up=.006, tip=float(s.vol(dd)) + u(.002, .012), flick=u(.006, .026), bow=u(-.3, .3), curl=u(-.5, .5), points=1, layer=1., frm=.6, seg=18) # flyaways
    return s.finish()
