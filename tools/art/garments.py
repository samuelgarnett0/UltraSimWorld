"""The wardrobe itself: each function cuts one garment from the pieces in tailor.py."""
import tailor as T; from tailor import *
def hemline(c, d=.018, two=True): c.cv.stitch([(0, c.Ly - d), (c.Lx, c.Ly - d)]); two and c.cv.stitch([(0, c.Ly - d + .004), (c.Lx, c.Ly - d + .004)])
def sides(c, a=1.50): [c.cv.ink(c.xy([(a, 1.30), (a, 1.1), (a, c.hem)], s), .0012, 40, 30) for s in (1, -1)]
# ------------------------------------------------------------------ tops
def tee(gm):
    sh = gm.F.shell(.016, .70, extra=dict(x=[(.80, .010), (1.2, .006), (1.4, .0)])); c = trunk(gm.F, sh, .880, 1.484, drop=.030, hemf=lambda t: .006 * np.cos(2 * t)); folds_soft(c, .95, 1); sides(c); hemline(c)
    x, y = c.xy([(0, 1.235)])[0]; r = np.random.default_rng(4); p = [(x + 1.3 * np.cos(a) * q, y + np.sin(a) * q) for a, q in zip(np.linspace(0, 2 * PI, 19)[:-1], [.060 * r.uniform(.9, 1.15) if i % 2 == 0 else .034 for i in range(18)])]; c.cv.fill(p, 1); c.cv.text(x, y, 'WAVE', .036, 0, 6); c.cv.text(x, y + .082, 'BREAKERS BAY', .013, 1)
    gm.add(c, lambda P, t: hang(gm.F, P, torso(gm.F, P), .95, .82, .35), roll=('b',)); neckline(gm, c, .018)
    def art(a): a.cv.stitch(a.q([(0, a.L - .036), (360, a.L - .036)])); a.cv.stitch(a.q([(0, a.L - .030), (360, a.L - .030)])); a.cv.ink(a.q([(180, .05), (180, a.L)]), .0012, 40)
    sleeves(gm, sh, art, L=.40, fit='mid', flare=.004)
def jumper(gm):
    sh = gm.F.shell(.024, .62); c = trunk(gm.F, sh, .892, 1.484, drop=.016); folds_soft(c, 1.05, 3, 1.1); w = c.xy([(0, .945)])[0][1]; c.cv.ribs(0, c.Lx, w, c.Ly + .01, .0085, 66, .0016); q = lambda y: c.xy([(0, y)])[0][1]
    for y, h, n, col in ((1.262, .0075, 0, 2), (1.112, .0075, 0, 2)): c.cv.fill([(0, q(y)), (c.Lx, q(y)), (c.Lx, q(y) + h), (0, q(y) + h)], col)
    for y, h, n in ((1.232, .024, 30), (1.186, .016, 60), (1.146, .020, 30)): P = [(c.Lx * i / (2 * n), q(y) + (h if i % 2 else 0)) for i in range(2 * n + 1)]; c.cv.fill(P + [(a, b + .012) for a, b in P[::-1]], 1)
    gm.add(c, lambda P, t: hang(gm.F, P, torso(gm.F, P), .94, .82, .25), roll=('b',)); neckline(gm, c, .022, .0065, up=.6)
    def art(a): a.cv.ribs(0, a.Lx, a.q([(0, .905)])[0][1], a.Ly + .01, .0075, 66, .0014); a.cv.ink(a.q([(180, .05), (180, .9)]), .0012, 46)
    sleeves(gm, sh, art, fit='loose', puff=.007)
def buttons(c, th, ys, col=2, r=.0068): [c.cv.button(*c.xy([(t, y)])[0], r, col) for y in ys for t in (th if np.iterable(th) else (th,))]
def lapels(gm, c, sh, op, top=1.470, brk=1.150, wd=.078, notch=.62, slots=(A, B2, WHITE), off=.0060): # folded back along the opening, notched where the collar joins
    for s in (1, -1):
        n, m = 40, 12; ts = np.linspace(0, 1, n); P = np.zeros((n, m, 3)); ys = top - (top - brk) * ts
        for i, t in enumerate(ts):
            w = lerpk(t, [(0, .40), (.10, .52), (.22, .80), (.30, 1.0), (.55, .78), (.80, .42), (1., .05)]) * wd
            for j in range(m): v = j / (m - 1); y = ys[i] + .012 * v * ss(.35, .1, t); r_ = max(sh(y, 'f') * .95, .05); P[i, j] = sh.at(y, s * (op(ys[i]) + v * w / r_), off * (1 - .35 * v) + .0045 * np.sin(PI * min(v * 1.6, 1)))
        q = Cloth(P, False, P * [0, 1, 0], 1500); q.cv.stitch([(q.Lx - .006, .01), (q.Lx - .006, q.Ly * .9)]); y = q.Ly * .20; q.cv.ink([(q.Lx * .30, y), (q.Lx * 1.0, y - .006)], .0022, 10); q.cv.soft([(0, 0), (q.Lx * .22, 0), (q.Lx * .22, q.Ly), (0, q.Ly)], 96, .006); gm.add(q, lambda P, t: torso(gm.F, P), slots, rows=1, cols=1, uvof=None if s > 0 else len(gm.parts) - 1)
def inner(gm, sh, top=1.484, drop=.012, slots=(B2, B2, WHITE), art=None, lo=1.02, neck=True, k=.0): # what shows in an open front
    F = gm.F; s2 = F.shell(.004, .25); s2.o = {d: np.minimum(v, np.interp(-s2.ys, -sh.ys, sh.o[d]) - .009) for d, v in s2.o.items()}; c = trunk(F, s2, lo, top, m=110, n=70, drop=drop); folds_soft(c, .6, 9); art and art(c); gm.add(c, lambda P, t: torso(F, P), slots, 5, rows=2, cols=2); neck and neckline(gm, c, .016, .004, slots=slots, kind=5); return c, s2
def coat(gm):
    F = gm.F; hem = .520; sh = F.shell([(.5, .062), (.8, .046), (1.0, .032), (1.12, .026), (1.3, .026), (1.40, .020), (1.45, .014), (1.49, .010)], .55); op = lambda y: lerpk(y, [(hem, .10), (.80, .035), (1.05, .012), (1.150, .012), (1.30, .30), (1.42, .60), (1.476, .82)]); c = trunk(F, sh, hem, 1.476, op); folds_coat(c, 1.1, 5); cv = c.cv
    for s in (1, -1): cv.seam(c.xy([(1.12, 1.34), (1.02, 1.12), (1.14, .95), (1.18, hem)], s), sm=40); cv.ink(c.xy([(1.62, 1.29), (1.60, 1.0), (1.60, hem)], s), .0013, 34, 30); p = c.xy([(.72, .965), (1.22, .985), (1.24, .940), (.74, .920)], s); cv.pocket(p, .0045); cv.soft(c.xy([(.74, .925), (1.24, .945), (1.24, .905), (.74, .890)], s), 88, .008)
    cv.seam(c.xy([(PI, 1.44), (PI, .80)]), two=True); cv.ink(c.xy([(PI, .80), (PI, hem)]), .0026, 10); hemline(c, .030, False); [cv.stitch([(x, .15), (x, c.Ly)]) for x in (.010, c.Lx - .010)]; buttons(c, (.16, .62, -.62), (1.125, 1.045, .965), 1, .0095); [cv.soft(c.xy([(.02, 1.14), (.09, 1.14), (.10, hem), (.02, hem)], s), 84, .006) for s in (1, -1)]
    gm.add(c, lambda P, t: hang(F, P, torso(F, P)), roll=('b',)); lapels(gm, c, sh, op, 1.468, 1.150, .092); collar(gm, sh, 1.490, .74, .056, .004, .012, spread=.0, stand=.016); inner(gm, sh, slots=(B2, B2, WHITE))
    def art(a): a.cv.ink(a.q([(180, .05), (180, a.L)]), .0013, 34); a.cv.seam(a.q([(0, .895), (150, .895)]), .005); a.cv.pocket(a.q([(300, .895), (359, .895), (359, .925), (300, .925)]), .003); a.cv.button(*a.q([(318, .910)])[0], .0075, 1); a.cv.stitch(a.q([(0, .968), (360, .968)]))
    sleeves(gm, sh, art, fit='loose', amp=1.1)
def puffer(gm):
    F = gm.F; sh = F.shell([(.8, .030), (1.0, .034), (1.3, .036), (1.40, .026), (1.45, .016), (1.49, .010)], .75); hem = .885; c = trunk(F, sh, hem, 1.470, lambda y: lerpk(y, [(hem, .010), (1.40, .010), (1.470, .16)])); q = [1.445, 1.385, 1.325, 1.262, 1.198, 1.134, 1.070, 1.006, .945]; ys = c.ys; ph = np.interp(-ys, -np.array([1.50] + q + [.885]), np.arange(len(q) + 2)); bl = np.abs(np.sin(PI * ph)) ** .55; th = np.linspace(0, 1, c.P.shape[1])[None]; r = np.random.default_rng(6); wob = sum(np.sin(2 * PI * (k_ * th + r.random((len(ys), 1)) * 0 + p_)) * a_ for k_, p_, a_ in ((9, .1, .10), (17, .5, .08), (31, .3, .06))); c.D = (bl[:, None] * (1 + wob * (1 + .4 * np.sin(ph[:, None] * 2.1))) - .45) * .0165 * ss(1.468, 1.44, ys)[:, None]
    for i, y in enumerate(q[:-0 or None]): p = c.xy([(t, y) for t in np.linspace(.03, 2 * PI - .03, 60)]); c.cv.ink(p, .0026, 12); c.cv.soft([(a, b - .008) for a, b in p] + [(a, b + .012) for a, b in p[::-1]], 92, .004); [c.cv.ink([(x, p[0][1] + s * .001), (x + r.uniform(-.006, .006), p[0][1] + s * r.uniform(.008, .020))], .0014, 44) for s in (1, -1) for x in r.uniform(.05, c.Lx - .05, 26)]
    [c.cv.band([(x, 0), (x, c.Ly)], .0065, 2, h=.002) for x in (.0045, c.Lx - .0045)]; [c.cv.ink(c.xy([(.62, 1.02), (.92, .945)], s), .0024, 10) for s in (1, -1)]; [c.cv.band(c.xy([(.60, 1.026), (.90, .951)], s), .003, 1) for s in (1, -1)]; x, y = c.xy([(.52, 1.295)], -1)[0]; c.cv.fill([(x - .022, y - .011), (x + .022, y - .011), (x + .022, y + .011), (x - .022, y + .011)], 2, .002); c.cv.text(x, y, 'NORTHSEA', .010, 0)
    gm.add(c, lambda P, t: hang(F, P, torso(F, P), .94, .82, .2), roll=('b',)); stand(gm, sh, 1.462, .058, .20, .016, roll=.010, art=lambda c: [c.cv.ink([(0, c.Ly * .5), (c.Lx, c.Ly * .5)], .0024, 14)]); hood(gm, sh, size=1.05, y0=1.485)
    def art(a):
        t = a.t; f = np.interp(t, np.linspace(.04, .93, 10), np.arange(10)); a.D = ((np.abs(np.sin(PI * f)) ** .55)[:, None] * (1 + .12 * np.sin(np.linspace(0, 2 * PI * 7, a.P.shape[1]))[None]) - .45) * .0150 * ss(.05, .12, t)[:, None]; a.S = []; r = np.random.default_rng(8)
        for u in np.linspace(.04, .93, 10): y = a.q([(0, u)])[0][1]; a.cv.ink([(0, y), (a.Lx, y)], .0026, 12); a.cv.soft([(0, y - .008), (a.Lx, y - .008), (a.Lx, y + .012), (0, y + .012)], 92, .004); [a.cv.ink([(x, y), (x + r.uniform(-.006, .006), y + s * r.uniform(.008, .020))], .0014, 44) for s in (1, -1) for x in r.uniform(0, a.Lx, 9)]
    sleeves(gm, sh, art, fit='bulk')
# ------------------------------------------------------------------ legs
def waistband(gm, slots=(LG, B2, WHITE), belt=True, y=1.004):
    F = gm.F; sh = F.shell(.012, 0.)
    def art(c): c.cv.stitch([(0, .006), (c.Lx, .006)]); c.cv.stitch([(0, c.Ly - .008), (c.Lx, c.Ly - .008)]); [c.cv.fill([(c.th(a) - .005, 0), (c.th(a) + .005, 0), (c.th(a) + .005, c.Ly), (c.th(a) - .005, c.Ly)], 0, .003) for a in (.7, -.7, 1.7, -1.7)]; [c.cv.ink([(c.th(a) + o, 0), (c.th(a) + o, c.Ly)], .0014, 16) for a in (.7, -.7, 1.7, -1.7) for o in (-.005, .005)]; belt or c.cv.button(c.th(0), c.Ly / 2, .0075, 2)
    ring(gm, sh, y, .036, .004, .001, slots, art)
    if belt: ring(gm, sh, y, .028, .004, .0045, (DARK, METAL, METAL), lambda c: (c.cv.fill([(c.th(-.17), .002), (c.th(.17), .002), (c.th(.17), c.Ly - .002), (c.th(-.17), c.Ly - .002)], 1, .003), c.cv.fill([(c.th(-.12), .010), (c.th(.12), .010), (c.th(.12), c.Ly - .010), (c.th(-.12), c.Ly - .010)], 0), c.cv.stitch([(0, .006), (c.Lx, .006)]), c.cv.stitch([(0, c.Ly - .006), (c.Lx, c.Ly - .006)])))
def jeans(gm, fit='slim', hem=.066, turn=0.):
    def art(c):
        q, cv = c.q, c.cv; xo = c.xo; cv.seam(q([(.5, 1.0), (.5, c.hem)]), two=False); x = xo[c.mo] + (c.Lx - xo[c.mo]) * .45; cv.seam([(x, 0), (x, c.Ly)]); cv.seam(q([(.17, 1.0), (.20, .955), (.30, .925), (.485, .915)]), .004, sm=30); cv.stitch(shift(q([(.17, 1.0), (.20, .955), (.30, .925), (.485, .915)]), .008, 30)); cv.ink(q([(.36, .953), (.38, .925)]), .002, 40)
        cv.pocket(q([(.60, .945), (.86, .935), (.855, .845), (.735, .818), (.615, .855)]), .0018); cv.stitch(q([(.62, .905), (.735, .880), (.85, .897)]), sm=20); cv.stitch(q([(.62, .899), (.735, .873), (.85, .891)]), sm=20); cv.seam(q([(.52, .975), (.99, .955)]), .004); cv.stitch([(0, c.Ly - .014), (c.Lx, c.Ly - .014)]); cv.stitch([(0, c.Ly - .010), (c.Lx, c.Ly - .010)])
        G = np.asarray(cv.c[1]).astype('f4'); h, w = G.shape; yy, xx = np.mgrid[0:h, 0:w] / cv.k; W = 0 * G
        for u, y, rx, ry, a in ((.20, .70, .055, .16, 34), (.20, .50, .045, .05, 26), (.80, .80, .06, .07, 22), (.80, .42, .04, .12, 10)): X, Y = q([(u, y)])[0]; W += a * np.exp(-((xx - X) / rx) ** 2 - ((yy - Y) / ry) ** 2)
        r = np.random.default_rng(2)
        for i in range(7): X, Y = q([(.20, .895 - i * .013)])[0]; W += 26 * np.exp(-((yy - Y - .10 * (xx - X) - .003 * np.sin((xx - X) * 60 + i)) / .0024) ** 2 - ((xx - X) / r.uniform(.035, .06)) ** 2)
        cv.c[1] = Image.fromarray(np.clip(G + W * np.clip(G / 128, 0, 1), 0, 255).astype('u1')); cv.d[1] = ImageDraw.Draw(cv.c[1])
        if turn: y = c.Ly - turn; cv.fill([(0, y), (c.Lx, y), (c.Lx, c.Ly), (0, c.Ly)], 0, .0045, sh=168); cv.ink([(0, y), (c.Lx, y)], .002, 12)
        fl = q([(0, 1.0), (.062, 1.0), (.062, .915), (.03, .885), (0, .872)]); c.right = True; cv.stitch(fl[1:], sm=30)
    legs(gm, art, fit=fit, hem=hem); waistband(gm)
TOPS2 = dict(tee=tee, jumper=jumper, coat=coat, puffer=puffer)
LEGS2 = dict(jeans=jeans, straight=lambda gm: jeans(gm, 'straight', .052, .032))
# ------------------------------------------------------------------ the rest of the rail
def ribhem(c, y, v=66, p=.0085): w = c.xy([(0 if c.op is None else 1., y)])[0][1]; c.cv.ribs(0, c.Lx, w, c.Ly + .01, p, v, .0016)
def ribcuff(a, u=.905, p=.0075): a.cv.ribs(0, a.Lx, a.q([(0, u * a.L / .985)])[0][1], a.Ly + .01, p, 66, .0014); a.cv.ink(a.q([(180, .05), (180, .9 * a.L)]), .0012, 46)
def zipper(c, w=.0055, col=2): [c.cv.band([(x, 0), (x, c.Ly)], w, col, h=.0015) for x in (w * .6, c.Lx - w * .6)]; [c.cv.stitch([(x, 0), (x, c.Ly)]) for x in (w * 2.6, c.Lx - w * 2.6)]
def straightcuff(a): a.cv.ink(a.q([(180, .05), (180, a.L)]), .0012, 40); a.cv.seam(a.q([(0, a.L * .905), (360, a.L * .905)]), .0045); a.cv.ink(a.q([(208, a.L * .905), (208, a.L)]), .0015, 24); a.cv.button(*a.q([(218, a.L * .955)])[0], .0048)
def plain(gm, c, q=.25, top=.94, low=.82, roll=('b',), **k): return gm.add(c, lambda P, t: hang(gm.F, P, torso(gm.F, P), top, low, q), roll=roll, **k)
def drawstring(gm, c, y0=1.440, y1=1.300, x=.030): # two cords hanging from the neck
    sh = c.sh
    for s in (1, -1):
        n = 14; Y = np.linspace(y0, y1, n); r_ = np.array([sh(y, 'f') for y in Y]); C = np.array([sh.at(y, s * (x + .006 * np.sin(i * .5)) / r, .0100) for i, (y, r) in enumerate(zip(Y, r_))]); ph = np.linspace(0, 2 * PI, 7); w = np.where(np.arange(n) > n - 3, .0042, .0028); P = C[:, None] + np.stack([np.cos(ph), 0 * ph, np.sin(ph)], 1)[None] * w[:, None, None]; q = Cloth(P, True, np.broadcast_to(C[:, None], P.shape), 1500); q.cv.fill([(0, 0), (q.Lx, 0), (q.Lx, q.Ly), (0, q.Ly)], 2); q.cv.fill([(0, q.Ly * .88), (q.Lx, q.Ly * .88), (q.Lx, q.Ly), (0, q.Ly)], 1); gm.add(q, lambda P, t: torso(gm.F, P), rows=1, cols=1, uvof=None if s > 0 else len(gm.parts) - 1)
def hoodie(gm, zip_=False, word='SEAFRONT'):
    F = gm.F; sh = F.shell(.028, .60); hem = .885; op = (lambda y: lerpk(y, [(hem, .012), (1.24, .012), (1.38, .20), (1.472, .42)])) if zip_ else None; c = trunk(F, sh, hem, 1.476, op, drop=.0 if zip_ else .014); folds_soft(c, 1.15, 4, 1.2); ribhem(c, .938); cv = c.cv
    if zip_: zipper(c); [cv.seam(c.xy([(.30, 1.085), (.86, 1.040), (.98, .950)], s), .004, sm=20) for s in (1, -1)]
    else: p = c.xy([(-.62, 1.105), (.62, 1.105), (1.02, 1.010), (1.02, .945), (-1.02, .945), (-1.02, 1.010)]); cv.pocket(p, .0030); [cv.ink(c.xy([(.62, 1.105), (1.02, 1.010)], s), .0032, 8) for s in (1, -1)]; [cv.soft(c.xy([(.60, 1.085), (.98, .990), (.86, .990), (.50, 1.085)], s), 90, .005) for s in (1, -1)]; x, y = c.xy([(0, 1.235)])[0]; cv.text(x, y, word, .040, 2, 0, 1.25); cv.text(x, y + .034, 'EST. 1789', .012, 2)
    plain(gm, c); neckline(gm, c, .012, .004, up=.5) if not zip_ else inner(gm, sh, slots=(B2, B2, WHITE)); hood(gm, sh, size=1.12, y0=1.476, gap=.34); drawstring(gm, c, 1.432); sleeves(gm, sh, ribcuff, fit='loose', puff=.008, amp=1.1)
def track(gm):
    F = gm.F; sh = F.shell(.020, .5); hem = .895; c = trunk(F, sh, hem, 1.470, lambda y: lerpk(y, [(hem, .010), (1.33, .010), (1.40, .10), (1.470, .24)])); folds_soft(c, 1.0, 6); ribhem(c, .930); cv = c.cv
    for s in (1, -1):
        cv.fill(c.xy([(.012, 1.49), (PI, 1.49), (PI, 1.335), (1.57, 1.335), (.85, 1.300), (.012, 1.262)], s), 1); cv.band(c.xy([(PI, 1.335), (1.57, 1.335), (.85, 1.300), (.012, 1.262)], s), .0075, 2, 30); cv.seam(c.xy([(.62, 1.080), (.80, .985)], s), .004)
    zipper(c); x, y = c.xy([(.50, 1.215)], -1)[0]; cv.text(x, y, 'BWB', .016, 2); plain(gm, c); inner(gm, sh, slots=(WHITE, B2, B2)); stand(gm, sh, 1.462, .050, .22, .008, slots=(B2, A, WHITE), art=lambda c: c.cv.band([(0, .008), (c.Lx, .008)], .004, 2))
    def art(a): ribcuff(a); [a.cv.fill([(d / 360 * a.Lx - .005, 0), (d / 360 * a.Lx + .005, 0), (d / 360 * a.Lx + .005, a.Ly * .915), (d / 360 * a.Lx - .005, a.Ly * .915)], 2) for d in (9, 30)]
    sleeves(gm, sh, art, fit='mid', puff=.005)
def tie(gm, sh, lo=1.115, slots=(A, B2, WHITE)): # knot and blade
    n = 40; Y = np.linspace(1.474, lo, n); w = lerpk(np.linspace(0, 1, n), [(0, .0145), (.07, .0165), (.115, .0100), (.40, .0190), (.88, .0300), (1., .0015)]); u = np.linspace(-1, 1, 9); th = np.where(np.linspace(0, 1, n) < .11, .012, .0055); P = np.array([sh.at(np.full(9, y), u * w_ / max(sh(y, 'f'), .05), .004) + R(0, 0, -1.) * (t_ * (1 - np.abs(u) ** 3))[:, None] for y, w_, t_ in zip(Y, w, th)]); c = Cloth(P, False, P + R(0, 0, .05), 1500); cv = c.cv; cv.ink([(0, c.Ly * .115), (c.Lx, c.Ly * .115)], .0022, 10); [cv.fill([(0, y), (c.Lx, y + .034), (c.Lx, y + .042), (0, y + .008)], 1) for y in np.arange(.03, c.Ly, .036)]; gm.add(c, lambda P, t: torso(gm.F, P), slots, rows=1, cols=1)
def shirtfront(c, ys=(1.36, 1.28, 1.20, 1.12, 1.04), pocket=True):
    cv = c.cv; [cv.seam(c.xy([(s * .115, 1.48), (s * .100, c.hem)]), -s * .004) for s in (1, -1)]; buttons(c, 0., ys, 2, .0052); 
    if pocket: cv.pocket(c.xy([(-.42, 1.270), (-.86, 1.270), (-.86, 1.185), (-.64, 1.168), (-.42, 1.185)]), .0012); cv.stitch(c.xy([(-.42, 1.255), (-.86, 1.255)]))
    [cv.seam(c.xy([(PI * s, 1.385), (2.2 * s, 1.392), (1.7 * s, 1.41)]), .004) for s in (1, -1)]; [cv.ink(c.xy([(s * (PI - .10), 1.385), (s * (PI - .12), 1.15)]), .0013, 44) for s in (1, -1)]
def shirt(gm, with_tie=True, cut='tuck', short=False):
    F = gm.F; hem = .984 if cut == 'tuck' else .860; sh = F.shell(TUCK if cut == 'tuck' else .014, 0. if cut == 'tuck' else .7); c = trunk(F, sh, hem, 1.482, drop=.020, hemf=None if cut == 'tuck' else lambda t: .022 * np.cos(2 * t)); folds_soft(c, 1.05, 7, 1.15); shirtfront(c, (1.36, 1.28, 1.20, 1.12, 1.04, .96)[:5 if cut == 'tuck' else 6]); sides(c); cut == 'tuck' or hemline(c, .010, False); plain(gm, c, .3); collar(gm, sh, 1.492, .010, .018, .042, .0045, stand=.019, spread=.26); with_tie and tie(gm, sh, 1.075, (B2, WHITE, A))
    sleeves(gm, sh, (lambda a: hemline(a, .024)) if short else straightcuff, L=.42 if short else .985, fit='mid', amp=1.1, flare=.005 if short else 0)
def bomber(gm):
    F = gm.F; hem = .905; sh = F.shell([(.8, .030), (1.0, .030), (1.3, .030), (1.42, .018), (1.49, .010)], .70); c = trunk(F, sh, hem, 1.468, lambda y: lerpk(y, [(hem, .03), (1.10, .07), (1.32, .20), (1.468, .48)])); folds_coat(c, .95, 8); ribhem(c, .948); zipper(c); cv = c.cv
    for s in (1, -1): p = c.xy([(.66, 1.055), (.76, 1.060), (.98, .975), (.88, .968)], s); cv.pocket(p, .003); cv.seam(c.xy([(1.56, 1.30), (1.56, .95)], s), .004); cv.seam(c.xy([(.62, 1.47), (.84, 1.36), (1.25, 1.31)], s), .004, sm=20)
    plain(gm, c); inner(gm, sh); stand(gm, sh, 1.460, .030, .40, .006, slots=(A, B2, WHITE), art=lambda c: c.cv.ribs(0, c.Lx, 0, c.Ly, .006, 74, 0))
    def art(a): ribcuff(a, .90); p = a.q([(8, .20), (52, .20), (52, .33), (8, .33)]); a.cv.pocket(p, .003); a.cv.band(a.q([(30, .215), (30, .315)]), .0032, 2)
    sleeves(gm, sh, art, fit='bulk', puff=.006, amp=1.15)
def tank(gm):
    F = gm.F; sh = F.shell(.010, .55); hem = .885; c = trunk(F, sh, hem, 1.452, drop=.060, dip=.030, hemf=None); folds_soft(c, .8, 9); hemline(c); th = np.linspace(-PI, PI, c.P.shape[1]); a = np.abs(np.abs(th) - 1.571); cut_ = np.clip(1 - a / .52, 0, 1) ** .6 * .118
    for j in range(len(th)): c.P[:, j, 1] = np.minimum(c.P[:, j, 1], 1.452 - cut_[j]) if cut_[j] > 0 else c.P[:, j, 1]
    for i in range(c.P.shape[0]): q = sh.at(c.P[i][:, 1], th); m = cut_ > 0; c.P[i][m, 0] = q[m, 0]; c.P[i][m, 2] = q[m, 2]
    c.P[:, -1] = c.P[:, 0]; plain(gm, c, .3); neckline(gm, c, .010, .0035, rib=False)
def polo(gm, tabard=False, name='COSTLESS'):
    F = gm.F; hem = .875; sh = F.shell(.017, .65); c = trunk(F, sh, hem, 1.482, drop=.022); folds_soft(c, .95, 11); sides(c); hemline(c); cv = c.cv; q = lambda y: c.xy([(0, y)])[0][1]
    if tabard:
        for s in (1, -1): cv.fill(c.xy([(1.38, 1.33), (1.76, 1.33), (1.76, hem - .02), (1.38, hem - .02)], s), 1); [cv.ink(c.xy([(a, 1.33), (a, hem)], s), .0016, 20) for a in (1.38, 1.76)]
        cv.fill([(0, q(hem + .030)), (c.Lx, q(hem + .030)), (c.Lx, c.Ly), (0, c.Ly)], 1); cv.ink([(0, q(hem + .030)), (c.Lx, q(hem + .030))], .0016, 20); x, y = c.xy([(-.56, 1.262)])[0]; cv.text(x, y, 'FRESH & SAVE', .0125, 1); cv.fill([(x - .021, y + .012), (x + .021, y + .012), (x + .021, y + .026), (x - .021, y + .026)], 2, .001); cv.ink([(x - .015, y + .019), (x + .012, y + .019)], .0016, 60)
        for s in (1, -1): x = c.Lx / 2 - s * (c.Lx / 2 - .0); 
        X0 = c.xy([(PI * .9999, 1.27)])[0]; [cv.text(X0[0] * 0 + o, X0[1], 'FRESH & SAVE', .030, 1) for o in (0, c.Lx)]; [cv.text(o, X0[1] + .040, 'HAPPY TO HELP', .014, 2) for o in (0, c.Lx)]
    else:
        for y, h, k in ((1.262, .040, 1), (1.205, .010, 2)): cv.fill([(0, q(y)), (c.Lx, q(y)), (c.Lx, q(y) + h), (0, q(y) + h)], k); cv.ink([(0, q(y)), (c.Lx, q(y))], .0012, 40); cv.ink([(0, q(y) + h), (c.Lx, q(y) + h)], .0012, 40)
    [cv.seam(c.xy([(s * .10, 1.48), (s * .10, 1.345)]), -s * .003) for s in (1, -1)]; cv.ink(c.xy([(-.10, 1.345), (.10, 1.345)]), .0016, 20); buttons(c, 0., (1.405, 1.368), 2, .0050); plain(gm, c, .35); collar(gm, sh, 1.490, .10, .038, .020, slots=(B2, A, WHITE) if tabard else (A, B2, WHITE))
    def art(a): y = a.q([(0, a.L - .042)])[0][1]; a.cv.fill([(0, y), (a.Lx, y), (a.Lx, a.Ly), (0, a.Ly)], 1); a.cv.ink([(0, y), (a.Lx, y)], .0016, 20); a.cv.ink(a.q([(180, .05), (180, a.L)]), .0012, 40)
    sleeves(gm, sh, art, L=.41, fit='mid', flare=.003)
def blazer(gm, dbl=False, hem=.845):
    F = gm.F; sh = F.shell([(.8, .030), (1.0, .022), (1.12, .020), (1.3, .024), (1.40, .020), (1.45, .013), (1.49, .009)], .30); op = lambda y: lerpk(y, [(hem, .40), (.93, .13), (1.02, .02), (1.120, .012), (1.25, .24), (1.40, .56), (1.476, .78)]); c = trunk(F, sh, hem, 1.476, op, hemf=lambda t: .010 * np.cos(t)); folds_coat(c, .85, 12); cv = c.cv
    for s in (1, -1): cv.ink(c.xy([(.86, 1.30), (.80, 1.10), (.86, .98)], s), .0013, 40, 30); cv.ink(c.xy([(1.56, 1.29), (1.56, hem)], s), .0013, 38); p = c.xy([(.66, .995), (1.16, 1.005), (1.17, .962), (.67, .952)], s); cv.pocket(p, .0035); cv.soft(c.xy([(.67, .955), (1.17, .965), (1.17, .935), (.67, .925)], s), 92, .006); cv.ink(c.xy([(2.55, .985), (2.55, hem)], s), .0022, 14)
    p = c.xy([(.62, 1.290), (.90, 1.300), (.90, 1.284), (.62, 1.274)], -1); cv.pocket(p, .002, st=.002); cv.fill(c.xy([(.66, 1.290), (.70, 1.318), (.77, 1.300), (.82, 1.322), (.87, 1.298)], -1), 2, .002); cv.ink(c.xy([(PI, 1.44), (PI, hem)]), .0014, 34); buttons(c, (.13,), (1.105, 1.035), 1, .0075); hemline(c, .012, False)
    plain(gm, c, .30); lapels(gm, c, sh, op, 1.468, 1.125, .070); collar(gm, sh, 1.488, .72, .040, .0, .010, spread=0., stand=.010); i, s2 = inner(gm, sh, slots=(WHITE, B2, B2), art=lambda c: shirtfront(c, (1.36, 1.28, 1.20), False)); collar(gm, s2, 1.494, .010, .015, .040, .0035, slots=(WHITE, B2, B2), kind=5, stand=.020, spread=.26); tie(gm, s2, 1.10, (B2, WHITE, A))
    def art(a): a.cv.ink(a.q([(180, .05), (180, a.L)]), .0013, 36); a.cv.ink(a.q([(222, .84), (222, .985)]), .0018, 20); [a.cv.button(*a.q([(212, .885 + i * .026)])[0], .0042, 1) for i in range(3)]; hemline(a, .007, False)
    sleeves(gm, sh, art, fit='mid', amp=.85)
def football(gm):
    F = gm.F; hem = .860; sh = F.shell(.022, .75); c = trunk(F, sh, hem, 1.482, drop=.034); folds_soft(c, .95, 13); hemline(c); cv = c.cv
    for i in range(-6, 7):
        if i % 2: continue
        cv.fill(c.xy([(i * .235 - .12, 1.47), (i * .235 + .12, 1.47), (i * .235 + .12, 1.2), (i * .235 + .12, hem - .02), (i * .235 - .12, hem - .02), (i * .235 - .12, 1.2)]), 1)
    x, y = c.xy([(0, 1.205)])[0]; cv.fill([(x - .095, y - .022), (x + .095, y - .022), (x + .095, y + .022), (x - .095, y + .022)], 0); cv.text(x, y, 'GULLSPAN', .030, 2); x, y = c.xy([(-.52, 1.300)])[0]; cv.fill([(x - .012, y - .014), (x + .012, y - .014), (x + .012, y + .004), (x, y + .018), (x - .012, y + .004)], 2, .001); [cv.text(o, c.xy([(0, 1.17)])[0][1], '9', .13, 2) for o in (0, c.Lx)]
    plain(gm, c, .35); neckline(gm, c, .015, .004, col=1)
    def art(a): y = a.q([(0, a.L - .03)])[0][1]; a.cv.fill([(0, y), (a.Lx, y), (a.Lx, a.Ly), (0, a.Ly)], 1)
    sleeves(gm, sh, art, L=.42, fit='mid', flare=.006)
def crop(gm):
    F = gm.F; hem = 1.060; sh = F.shell(.014, .6); c = trunk(F, sh, hem, 1.482, drop=.034); folds_soft(c, .8, 15); hemline(c); x, y = c.xy([(0, 1.255)])[0]; c.cv.text(x, y, 'NOPE', .040, 1); gm.add(c, lambda P, t: torso(F, P), roll=('b',)); neckline(gm, c, .015)
    sleeves(gm, sh, lambda a: hemline(a, .018), L=.34, fit='mid', flare=.004)
def denim(gm):
    F = gm.F; hem = .930; sh = F.shell([(.8, .026), (1.0, .024), (1.3, .026), (1.42, .018), (1.49, .010)], .35); c = trunk(F, sh, hem, 1.470, lambda y: lerpk(y, [(hem, .10), (1.10, .10), (1.30, .20), (1.470, .52)])); folds_coat(c, 1.0, 17); cv = c.cv; q = lambda y: c.xy([(1., y)])[0][1]
    for s in (1, -1):
        cv.seam(c.xy([(.1, 1.325), (.9, 1.318), (1.5, 1.310)], s), .004, two=True); cv.seam(c.xy([(.46, 1.318), (.56, .975)], s), .004); cv.seam(c.xy([(1.06, 1.312), (.80, .975)], s), .004); p = c.xy([(.46, 1.325), (.98, 1.318), (.98, 1.268), (.72, 1.245), (.46, 1.270)], s); cv.pocket(p, .004); buttons(c, (.72 * s,), (1.262,), 2, .0060); cv.seam(c.xy([(PI, 1.335), (1.6, 1.325)], s), .004); cv.seam(c.xy([(2.7, 1.335), (2.86, .975)], s), .004)
    cv.seam([(0, q(.972)), (c.Lx, q(.972))], .004); [cv.seam([(x, 0), (x, c.Ly)], .004) for x in (.030, c.Lx - .030)]; [cv.button(c.Lx - .016, q(y), .0065) for y in (1.36, 1.28, 1.20, 1.12, 1.04, .952)]
    plain(gm, c, .2); inner(gm, sh); collar(gm, sh, 1.490, .46, .056, .022, .012, slots=(WHITE, B2, A), stand=.016, art=lambda c: [c.cv.ink([(x, y), (x + .004, y + .003)], .0018, 86) for x, y in np.random.default_rng(1).uniform((0, 0), (c.Lx, c.Ly), (420, 2))])
    def art(a): straightcuff(a); a.cv.seam(a.q([(40, .10), (52, .5), (60, .88)]), .004, sm=30)
    sleeves(gm, sh, art, fit='mid', amp=1.15)
def biker(gm):
    F = gm.F; hem = .925; sh = F.shell([(.8, .022), (1.0, .020), (1.3, .024), (1.42, .018), (1.49, .010)], .30); op = lambda y: lerpk(y, [(hem, .16), (1.05, .20), (1.25, .30), (1.40, .52), (1.470, .72)]); c = trunk(F, sh, hem, 1.472, op); folds_coat(c, 1.15, 19); cv = c.cv
    for s in (1, -1): cv.band(c.xy([(.62, 1.080), (1.05, .985)], s), .0045, 2); cv.seam(c.xy([(1.05, 1.32), (.98, 1.12), (1.06, hem)], s), .004, sm=20); cv.seam(c.xy([(PI, 1.360), (2.3, 1.350), (1.62, 1.318)], s), .004); cv.seam(c.xy([(2.55, 1.355), (2.70, hem)], s), .004)
    cv.band(c.xy([(.62, 1.30), (.98, 1.262)], -1), .0045, 2); zipper(c, .0060); hemline(c, .030, False); plain(gm, c, .2); lapels(gm, c, sh, op, 1.462, 1.130, .082); collar(gm, sh, 1.488, .70, .044, .0, .010, spread=0.); inner(gm, sh, slots=(B2, WHITE, WHITE)); ring(gm, sh, .945, .030, .004, .003, art=lambda c: (c.cv.stitch([(0, .006), (c.Lx, .006)]), c.cv.stitch([(0, c.Ly - .006), (c.Lx, c.Ly - .006)]), c.cv.fill([(c.th(.25), .001), (c.th(.52), .001), (c.th(.52), c.Ly - .001), (c.th(.25), c.Ly - .001)], 2, .003)))
    def art(a): straightcuff(a); a.cv.band(a.q([(228, .80), (228, .985)]), .004, 2); [a.cv.ink(a.q([(300, u), (420, u)]), .0014, 40) for u in np.linspace(.44, .56, 6)]
    sleeves(gm, sh, art, fit='mid', amp=1.2)
def overshirt(gm): # flannel, worn open over a tee
    F = gm.F; hem = .840; sh = F.shell(.026, .75); op = lambda y: lerpk(y, [(hem, .52), (1.05, .40), (1.30, .30), (1.472, .44)]); c = trunk(F, sh, hem, 1.474, op, hemf=lambda t: .024 * np.cos(2 * t)); folds_coat(c, 1.05, 21); cv = c.cv
    for s in (1, -1): p = c.xy([(.62, 1.285), (1.04, 1.280), (1.04, 1.190), (.83, 1.172), (.62, 1.195)], s); cv.pocket(p, .002); cv.ink(c.xy([(.62, 1.262), (.83, 1.245), (1.04, 1.257)], s), .0016, 24); buttons(c, (.83 * s,), (1.256,), 2, .0045); cv.seam(c.xy([(PI, 1.385), (2.2, 1.392), (1.7, 1.41)], s), .004); cv.ink(c.xy([(1.56, 1.29), (1.56, hem)], s), .0012, 40)
    [cv.seam([(x, 0), (x, c.Ly)], .004) for x in (.026, c.Lx - .026)]; [cv.button(c.Lx - .013, y, .0048) for y in np.linspace(.05, c.Ly - .06, 7)]; hemline(c, .010, False); plain(gm, c, .3); inner(gm, sh, slots=(WHITE, B2, A), lo=.90); collar(gm, sh, 1.490, .42, .042, .028, .010); sleeves(gm, sh, straightcuff, fit='mid', amp=1.15)
def trench(gm):
    F = gm.F; hem = .500; sh = F.shell([(.5, .088), (.8, .060), (.98, .030), (1.06, .016), (1.14, .022), (1.3, .028), (1.40, .021), (1.45, .014), (1.49, .010)], .20); op = lambda y: lerpk(y, [(hem, .16), (.80, .06), (1.05, .012), (1.170, .012), (1.30, .28), (1.42, .58), (1.476, .80)]); c = trunk(F, sh, hem, 1.476, op); folds_coat(c, 1.25, 23); cv = c.cv
    for s in (1, -1): cv.seam(c.xy([(.62, 1.32), (.95, 1.262), (1.45, 1.275)], s), .005, sm=20); cv.ink(c.xy([(1.60, 1.27), (1.60, hem)], s), .0013, 34); p = c.xy([(.90, .965), (1.02, .975), (1.12, .845), (1.00, .835)], s); cv.pocket(p, .0045); cv.seam(c.xy([(PI, 1.300), (2.4, 1.290), (1.65, 1.315)], s), .005, sm=20)
    cv.ink(c.xy([(PI, .98), (PI, hem)]), .0030, 8); buttons(c, (.18, .66, -.66), (1.150, .985, .900), 1, .0090); hemline(c, .028, False); [cv.stitch([(x, .15), (x, c.Ly)]) for x in (.010, c.Lx - .010)]; gm.add(c, lambda P, t: hang(F, P, torso(F, P)), roll=('b',)); lapels(gm, c, sh, op, 1.468, 1.165, .094); collar(gm, sh, 1.492, .72, .058, .004, .013, spread=0., stand=.018); inner(gm, sh, lo=1.10)
    ring(gm, sh, 1.062, .042, .005, .004, art=lambda c: (c.cv.stitch([(0, .006), (c.Lx, .006)]), c.cv.stitch([(0, c.Ly - .006), (c.Lx, c.Ly - .006)]), c.cv.fill([(c.th(-.16), .001), (c.th(.20), .001), (c.th(.20), c.Ly - .001), (c.th(-.16), c.Ly - .001)], 1, .004), c.cv.fill([(c.th(-.10), .010), (c.th(.14), .010), (c.th(.14), c.Ly - .010), (c.th(-.10), c.Ly - .010)], 0), c.cv.ink([(c.th(.46), 0), (c.th(.46), c.Ly)], .002, 10)))
    def art(a): a.cv.ink(a.q([(180, .05), (180, a.L)]), .0013, 34); y = a.q([(0, .85)])[0][1]; a.cv.fill([(0, y - .009), (a.Lx, y - .009), (a.Lx, y + .009), (0, y + .009)], 0, .004); [a.cv.ink([(0, y + o), (a.Lx, y + o)], .0016, 14) for o in (-.009, .009)]; a.cv.fill(a.q([(200, .836), (222, .836), (222, .864), (200, .864)]), 1, .005); p = a.q([(-22, .02), (22, .02), (16, .115), (0, .128), (-16, .115)]); 
    sleeves(gm, sh, art, fit='loose', amp=1.15)
def raincoat(gm):
    F = gm.F; hem = .760; sh = F.shell([(.7, .070), (.9, .052), (1.1, .040), (1.3, .034), (1.42, .020), (1.49, .010)], .85); c = trunk(F, sh, hem, 1.470, lambda y: lerpk(y, [(hem, .03), (1.40, .012), (1.470, .20)])); folds_coat(c, 1.0, 25); cv = c.cv
    for s in (1, -1): p = c.xy([(.56, 1.010), (1.10, 1.010), (1.10, .870), (.56, .870)], s); cv.pocket(p, .003); cv.fill(c.xy([(.54, 1.024), (1.12, 1.024), (1.12, .980), (.54, .980)], s), 0, .006); cv.ink(c.xy([(.54, 1.024), (1.12, 1.024), (1.12, .980), (.54, .980), (.54, 1.024)], s), .0018, 14); buttons(c, (.62 * s, 1.03 * s), (.994,), 2, .0050); cv.seam(c.xy([(PI, 1.33), (1.6, 1.32), (.02, 1.30)], s), .005); cv.ink(c.xy([(1.58, 1.3), (1.58, hem)], s), .0013, 36)
    [cv.seam([(x, 0), (x, c.Ly)], .004) for x in (.040, c.Lx - .040)]; [cv.button(c.Lx - .020, y, .0070) for y in np.linspace(.06, c.Ly - .12, 6)]; hemline(c, .016); gm.add(c, lambda P, t: hang(F, P, torso(F, P), .93, .72, .5), roll=('b',)); hood(gm, sh, size=1.2, y0=1.478, gap=.30); neckline_open(gm, sh)
    sleeves(gm, sh, straightcuff, fit='bulk', amp=1.1)
def neckline_open(gm, sh): stand(gm, sh, 1.462, .034, .16, .006)
def gilet(gm):
    F = gm.F; hem = .900; sh = F.shell([(.8, .034), (1.0, .036), (1.3, .038), (1.40, .030), (1.45, .018), (1.49, .010)], .55); c = trunk(F, sh, hem, 1.470, lambda y: lerpk(y, [(hem, .06), (1.20, .10), (1.40, .24), (1.470, .40)])); q = [1.40, 1.31, 1.22, 1.13, 1.04, .955]; ys = c.ys; ph = np.interp(-ys, -np.array([1.49] + q + [hem]), np.arange(len(q) + 2)); c.D = ((np.abs(np.sin(PI * ph)) ** .55)[:, None] * (1 + .10 * np.sin(np.linspace(0, 40, c.P.shape[1]))[None]) - .45) * .0170 * ss(1.468, 1.44, ys)[:, None]; r = np.random.default_rng(5)
    for y in q: p = c.xy([(t, y) for t in np.linspace(.12, 2 * PI - .12, 50)]); c.cv.ink(p, .0026, 12); c.cv.soft([(a, b - .008) for a, b in p] + [(a, b + .012) for a, b in p[::-1]], 92, .004); [c.cv.ink([(x, p[0][1] + s * .001), (x + r.uniform(-.006, .006), p[0][1] + s * r.uniform(.008, .020))], .0014, 44) for s in (1, -1) for x in r.uniform(.05, c.Lx - .05, 22)]
    zipper(c, .0065); s2 = F.shell(.012, .4); under = trunk(F, s2, .87, 1.476, drop=.02); folds_soft(under, .8, 3); shirtfront(under, (1.36, 1.28, 1.20, 1.12, 1.04, .96), False); gm.add(under, lambda P, t: hang(F, P, torso(F, P), .94, .82, .2), (B2, WHITE, WHITE), 5, roll=('b',)); collar(gm, s2, 1.494, .10, .036, .026, .007, slots=(B2, WHITE, WHITE)); plain(gm, c, .2); stand(gm, sh, 1.460, .044, .36, .012); sleeves(gm, s2, straightcuff, slots=(B2, WHITE, WHITE), fit='mid')
    for s in (1, -1): # rolled armholes
        ph_ = np.linspace(0, 2 * PI, 40); ce = R(s * (.118 if F.fem else .143), 1.355, 0); k = .98; y = ce[1] + (.082 if F.fem else .090) * np.cos(ph_); z = -(.066 if F.fem else .074) * np.sin(ph_); X = [s * (sh(a, 'x') + .004) * max(1 - min(abs(b) / (sh(a, 'f') if b < 0 else sh(a, 'b')), .98) ** (2 / sh.e), 0) ** (sh.e / 2) for a, b in zip(y, z)]; C = np.c_[X, y, z]; C[-1] = C[0]; o = C - ce; o[:, 0] = 0; o /= np.linalg.norm(o, axis=1, keepdims=True); P = np.array([C + o * (np.cos(a) * .0075) + R(s, 0, 0) * (np.sin(a) * .0085 + .003) for a in np.linspace(0, 2 * PI, 8)]); q_ = Cloth(P, True, np.broadcast_to(C[None], P.shape), 1200); gm.add(q_, lambda P, t: torso(F, P), rows=1, cols=1)
def cardigan(gm):
    F = gm.F; hem = .830; sh = F.shell(.024, .7); op = lambda y: lerpk(y, [(hem, .20), (1.00, .06), (1.16, .05), (1.33, .30), (1.472, .56)]); c = trunk(F, sh, hem, 1.474, op); folds_soft(c, 1.05, 27, 1.0); ribhem(c, .870); cv = c.cv
    for s in (1, -1): p = c.xy([(.60, .985), (1.08, .985), (1.08, .895), (.60, .895)], s); cv.pocket(p, .003); cv.ink(c.xy([(.60, .967), (1.08, .967)], s), .0016, 30); [cv.ink(c.xy([(a, 1.40 if a > .5 else 1.2), (a, .875)], s), .0011, 96) for a in np.arange(.36, PI, .14)]
    [cv.fill([(x - .013, 0), (x + .013, 0), (x + .013, c.Ly), (x - .013, c.Ly)], 1, .002) for x in (.013, c.Lx - .013)]; [cv.ink([(x, 0), (x, c.Ly)], .0016, 24) for x in (.0265, c.Lx - .0265)]; [cv.button(c.Lx - .013, c.xy([(1., y)])[0][1], .0062) for y in (1.15, 1.07, .99, .91)]; plain(gm, c, .35); inner(gm, sh, slots=(WHITE, B2, B2), lo=.95); sleeves(gm, sh, ribcuff, fit='mid', puff=.004)
def blouse(gm):
    F = gm.F; hem = .984; sh = F.shell(TUCK, 0.); c = trunk(F, sh, hem, 1.478, drop=.034); folds_soft(c, 1.1, 29, 1.1); shirtfront(c, (1.35, 1.27, 1.19, 1.11, 1.03), False); plain(gm, c, .1); collar(gm, sh, 1.484, .26, .046, .012, .007, spread=.04); sleeves(gm, sh, straightcuff, fit='loose', puff=.014, amp=1.1)
def hivis(gm):
    F = gm.F; hem = .860; sh = F.shell([(.8, .036), (1.0, .036), (1.3, .038), (1.40, .030), (1.45, .018), (1.49, .010)], .75); s2 = F.shell(.022, .55); u = trunk(F, s2, .885, 1.472, drop=.014); folds_soft(u, 1.0, 4); ribhem(u, .930); gm.add(u, lambda P, t: hang(F, P, torso(F, P), .94, .82, .2), (B2, WHITE, WHITE), 5); c = trunk(F, sh, hem, 1.462, lambda y: lerpk(y, [(hem, .05), (1.25, .05), (1.40, .32), (1.462, .55)])); folds_coat(c, .85, 31); q = lambda y: c.xy([(1., y)])[0][1]
    for y in (1.13, 1.00): c.cv.fill([(0, q(y)), (c.Lx, q(y)), (c.Lx, q(y) + .046), (0, q(y) + .046)], 2, sh=122); [c.cv.ink([(0, q(y) + o), (c.Lx, q(y) + o)], .0016, 20) for o in (0, .046)]
    for s in (1, -1): c.cv.fill(c.xy([(.92, 1.46), (1.20, 1.46), (1.10, 1.13), (.78, 1.13)], s), 2, sh=122); [c.cv.ink(c.xy(p, s), .0016, 20) for p in ([(.92, 1.46), (.78, 1.13)], [(1.20, 1.46), (1.10, 1.13)])]
    [c.cv.band([(x, 0), (x, c.Ly)], .008, 0) for x in (.005, c.Lx - .005)]; plain(gm, c, .2); hood(gm, s2, (B2, WHITE, WHITE), 1.0, 1.476, .36); neckline(gm, u, .014, .004, slots=(B2, WHITE, WHITE)); sleeves(gm, s2, ribcuff, slots=(B2, WHITE, WHITE), fit='loose', puff=.008)
def fleece(gm):
    F = gm.F; hem = .880; sh = F.shell(.026, .6); c = trunk(F, sh, hem, 1.470, lambda y: lerpk(y, [(hem, .0001), (1.27, .0001), (1.30, .03), (1.470, .30)])); folds_soft(c, .8, 33); cv = c.cv; r = np.random.default_rng(3); [cv.ink([(x, y), (x + .003, y + .003)], .0018, 104) for x, y in r.uniform((0, 0), (c.Lx, c.Ly), (2600, 2))]
    for s in (1, -1): cv.fill(c.xy([(.0, 1.49), (PI, 1.49), (PI, 1.345), (1.5, 1.335), (.6, 1.335), (.0, 1.335)], s), 1); cv.seam(c.xy([(PI, 1.345), (1.5, 1.335), (.6, 1.335), (.0, 1.335)], s), .004); 
    p = c.xy([(.44, 1.300), (.86, 1.300), (.86, 1.205), (.44, 1.205)], -1); cv.fill(p, 1, .002); cv.ink(p + [p[0]], .0016, 18); cv.fill(c.xy([(.44, 1.300), (.86, 1.300), (.86, 1.270), (.44, 1.270)], -1), 1, .004); cv.ink(c.xy([(.44, 1.270), (.86, 1.270)], -1), .0016, 18); hemline(c, .014); y1 = c.xy([(1., 1.275)])[0][1]; [cv.band([(x, 0), (x, y1)], .005, 2) for x in (.004, c.Lx - .004)]; plain(gm, c, .25); inner(gm, sh, slots=(WHITE, B2, B2), lo=1.2); stand(gm, sh, 1.462, .056, .30, .014, slots=(A, B2, WHITE)); sleeves(gm, sh, ribcuff, fit='loose', puff=.004)
def parka(gm):
    F = gm.F; hem = .700; sh = F.shell([(.6, .062), (.9, .046), (1.1, .038), (1.3, .036), (1.42, .022), (1.49, .010)], .75); c = trunk(F, sh, hem, 1.470, lambda y: lerpk(y, [(hem, .08), (1.0, .012), (1.38, .012), (1.470, .24)])); folds_coat(c, 1.15, 35); cv = c.cv
    for s in (1, -1): p = c.xy([(.50, .960), (1.10, .965), (1.10, .800), (.50, .795)], s); cv.pocket(p, .004); cv.fill(c.xy([(.48, .975), (1.12, .980), (1.12, .925), (.48, .920)], s), 0, .007); cv.ink(c.xy([(.48, .975), (1.12, .980), (1.12, .925), (.48, .920), (.48, .975)], s), .0020, 12); buttons(c, (.58 * s, 1.02 * s), (.940,), 2, .0052); p = c.xy([(.60, 1.275), (.68, 1.280), (.92, 1.190), (.84, 1.183)], s); cv.pocket(p, .003); cv.seam(c.xy([(PI, 1.33), (1.6, 1.32)], s), .005)
    y = c.xy([(1., 1.055)])[0][1]; cv.seam([(0, y), (c.Lx, y)], .006, two=True); [cv.seam([(x, 0), (x, c.Ly)], .004) for x in (.042, c.Lx - .042)]; [cv.button(c.Lx - .022, y_, .0068) for y_ in np.linspace(.05, c.Ly - .10, 6)]; hemline(c, .020); gm.add(c, lambda P, t: hang(F, P, torso(F, P), .93, .70, .6), roll=('b',)); inner(gm, sh, lo=1.2)
    r = np.random.default_rng(6); hood(gm, sh, size=1.22, y0=1.482, gap=.34, art=lambda c: (c.cv.fill([(0, 0), (c.Lx, 0), (c.Lx, .036), (0, .036)], 2, .004), [c.cv.ink([(x, a), (x + r.uniform(-.004, .004), a + .016)], .0018, 80) for x, a in r.uniform((0, 0), (c.Lx, .030), (520, 2))]))
    def art(a): straightcuff(a); p = a.q([(-10, .20), (36, .20), (36, .30), (-10, .30)])
    sleeves(gm, sh, art, fit='bulk', amp=1.1)
def rollneck(gm): # plain fine knit with a folded neck
    F = gm.F; hem = .900; sh = F.shell(.014, .45); c = trunk(F, sh, hem, 1.484); folds_soft(c, .9, 37); ribhem(c, .940, 74, .006); plain(gm, c, .2); stand(gm, sh, 1.470, .050, .0, .002, art=lambda c: c.cv.ribs(0, c.Lx, 0, c.Ly, .0055, 86, 0), roll=.005); sleeves(gm, sh, ribcuff, fit='mid', puff=.003)
def police(gm): # stab vest over a black shirt
    F = gm.F; s2 = F.shell(TUCK, 0.); u = trunk(F, s2, .984, 1.482, drop=.018); folds_soft(u, .9, 7); shirtfront(u, (1.36,), False); gm.add(u, lambda P, t: torso(F, P)); collar(gm, s2, 1.490, .10, .038, .022); hem = 1.005; sh = F.shell([(.9, .034), (1.1, .034), (1.3, .034), (1.40, .024), (1.46, .010)], .55); c = trunk(F, sh, hem, 1.425, lambda y: lerpk(y, [(hem, .012), (1.30, .012), (1.425, .34)])); cv = c.cv; q = lambda y: c.xy([(1., y)])[0][1]; zipper(c, .005, 0)
    for s in (1, -1): p = c.xy([(.24, 1.150), (.72, 1.150), (.72, 1.045), (.24, 1.045)], s); cv.pocket(p, .010); cv.fill(c.xy([(.22, 1.160), (.74, 1.160), (.74, 1.120), (.22, 1.120)], s), 0, .013); cv.ink(c.xy([(.22, 1.160), (.74, 1.160), (.74, 1.120), (.22, 1.120), (.22, 1.160)], s), .002, 10); [cv.ink(c.xy([(.85, y), (1.9, y)], s), .003, 44) for y in (1.20, 1.16, 1.12, 1.08)]
    p = c.xy([(.24, 1.290), (.86, 1.290), (.86, 1.240), (.24, 1.240)], -1); cv.fill(p, 2, .003, sh=122); cv.ink(p + [p[0]], .0016, 14); x, y = np.mean(p, 0); cv.text(x, y, 'POLICE', .020, 1); X, Y = c.xy([(PI, 1.27)])[0]; cv.fill([(X - .125, Y - .034), (X + .125, Y - .034), (X + .125, Y + .034), (X - .125, Y + .034)], 2, .003, sh=122); cv.text(X, Y, 'POLICE', .044, 1); p = c.xy([(.36, 1.320), (.60, 1.320), (.60, 1.225), (.36, 1.225)]); cv.fill(p, 0, .016); cv.ink(p + [p[0]], .002, 10); cv.fill(c.xy([(.42, 1.310), (.54, 1.310), (.54, 1.285), (.42, 1.285)]), 1, .018)
    gm.add(c, lambda P, t: torso(F, P), roll=('b',))
    def art(a): hemline(a, .012); p = a.q([(-26, .045), (26, .045), (20, .15), (-20, .15)])
    sleeves(gm, s2, art, L=.42, fit='mid')
TOPS2.update(hoodie=hoodie, track=track, shirt=shirt, bomber=bomber, tank=tank, polo=polo, blazer=blazer, football=football, tabard=lambda g: polo(g, True), crop=crop, denim=denim, biker=biker, overshirt=overshirt, trench=trench, raincoat=raincoat, gilet=gilet, cardigan=cardigan, blouse=blouse, hivis=hivis, fleece=fleece, parka=parka, rollneck=rollneck, police=police, ziphood=lambda g: hoodie(g, True), openshirt=lambda g: shirt(g, False, 'out'))
# ------------------------------------------------------------------ legs
def trousers(gm, fit='straight', hem=.045, crease=True, cord=False):
    def art(c):
        q, cv = c.q, c.cv; xo = c.xo; cv.ink(q([(.5, 1.0), (.5, hem)]), .0013, 34); x = xo[c.mo] + (c.Lx - xo[c.mo]) * .45; cv.ink([(x, 0), (x, c.Ly)], .0013, 34); cv.seam(q([(.24, 1.0), (.40, .905)]), .004); cv.ink(q([(.66, .930), (.88, .925)]), .0020, 14); cv.button(*q([(.77, .918)])[0], .0045, 1); hemline(c, .012, False); crease and [cv.ink(q([(u, .93 if u < .5 else .86), (u, hem)]), .0014, 40) for u in (.17, .83)]; cv.stitch(q([(.062, 1.0), (.062, .915), (.03, .885), (0, .872)]), sm=30)
    legs(gm, art, fit=fit, hem=hem, amp=.9); waistband(gm)
def joggers(gm):
    def art(c): q, cv = c.q, c.cv; ribs_ = q([(0, .125)])[0][1]; cv.ribs(0, c.Lx, ribs_, c.Ly + .01, .0070, 66, .0014); [cv.fill(q([(a - .016, 1.02), (a + .016, 1.02), (a + .016, .5), (a + .016, .127), (a - .016, .127), (a - .016, .5)]), 2) for a in (.46, .54)]; cv.seam(q([(.26, .985), (.41, .890)]), .004); cv.pocket(q([(.64, .930), (.86, .925), (.86, .835), (.64, .840)]), .002)
    legs(gm, art, fit='jog', hem=.088, amp=1.1); sh = gm.F.shell(.014, 0.); ring(gm, sh, 1.002, .040, .005, .001, (LG, B2, WHITE), lambda c: c.cv.ribs(0, c.Lx, 0, c.Ly, .008, 70, .001))
def cargo(gm):
    def art(c):
        q, cv = c.q, c.cv; xo = c.xo; cv.seam(q([(.5, 1.0), (.5, c.hem)])); x = xo[c.mo] + (c.Lx - xo[c.mo]) * .45; cv.seam([(x, 0), (x, c.Ly)]); cv.seam(q([(.24, 1.0), (.42, .900)]), .004); p = q([(.36, .690), (.64, .690), (.64, .530), (.36, .530)]); cv.pocket(p, .007); f = q([(.345, .705), (.655, .705), (.655, .655), (.50, .640), (.345, .655)]); cv.fill(f, 0, .011); cv.ink(f + [f[0]], .0020, 10); cv.button(*q([(.5, .660)])[0], .0055, 1); cv.ink(q([(.5, .640), (.5, .53)]), .0018, 24); cv.soft(q([(.36, .53), (.64, .53), (.64, .50), (.36, .50)]), 88, .006); cv.pocket(q([(.64, .930), (.88, .925), (.88, .835), (.64, .840)]), .003); cv.seam(q([(.03, .56), (.25, .575), (.47, .56)]), .004, sm=20); hemline(c, .014)
    legs(gm, art, fit='loose', hem=.058, amp=1.15); waistband(gm)
def shorts(gm):
    def art(c): q, cv = c.q, c.cv; cv.seam(q([(.5, 1.0), (.5, c.hem)])); cv.seam(q([(.24, 1.0), (.42, .900)]), .004); cv.pocket(q([(.62, .940), (.86, .930), (.86, .840), (.62, .845)]), .002); hemline(c, .020)
    legs(gm, art, fit='loose', hem=.500); waistband(gm, belt=False)
def ripped(gm):
    jeans(gm, 'slim', .070)
    c = gm.parts[0]['c']; r = np.random.default_rng(7)
    for (u, y, w, h) in ((.17, .505, .052, .030), (.20, .665, .034, .016), (.15, .40, .030, .012)):
        X, Y = c.q([(u, y)])[0]; p = [(X - w * np.cos(a) * r.uniform(.88, 1.1), Y + h * np.sin(a) * r.uniform(.75, 1.15)) for a in np.linspace(0, 2 * PI, 24)[:-1]]; c.cv.fill(p, 2, -.0015); c.cv.ink(p + [p[0]], .0022, 26)
        for i in range(6): yy = Y - h * .7 + h * 1.4 * i / 5; ww = w * np.sqrt(max(0, 1 - ((yy - Y) / h) ** 2)); q = [(X - ww, yy), (X + ww, yy + r.uniform(-.002, .002))]; c.cv.d[2].line(c.cv.P(q), fill=0, width=max(1, round(.0016 * c.cv.k))); c.cv.d[1].line(c.cv.P(q), fill=200, width=max(1, round(.0016 * c.cv.k)))
    [p.__setitem__('sl', (LG, B2, SK)) for p in gm.parts[:2]]
def leggings(gm):
    def art(c): q, cv = c.q, c.cv; cv.ink(q([(.5, 1.0), (.5, c.hem)]), .0013, 50); hemline(c, .010, False); cv.band(q([(.42, .98), (.46, .6), (.44, .10)]), .0035, 2, 30)
    legs(gm, art, fit='skin', hem=.082, amp=.55); ring(gm, gm.F.shell(.008, 0.), 1.004, .034, .003, .001, (LG, B2, WHITE), lambda c: c.cv.stitch([(0, .006), (c.Lx, .006)]))
def skirt(gm, hem=.60, flare=.05, pleats=0, art=None, amp=1., q=.80, deep=.012):
    F = gm.F; sh = F.shell([(hem, .010 + flare), (.80, .012 + flare * .5), (.92, .010), (1.02, .006)], .9 if flare < .09 else .6, y0=min(.45, hem - .02)); n = int((1.006 - hem) / .0075); m = 201; ys = np.linspace(1.006, hem, n); th = np.linspace(-PI, PI, m); P = np.array([sh.at(np.full(m, y), th, 0.) for y in ys]); c = Cloth(P, True, P * [0, 1, 0], 900); c.ys = ys; c.hem = hem; c.op = None; k = ss(1.0, .90, ys)[:, None]
    c.xy = lambda pts, s=1: [(float((t * s + PI) / (2 * PI) * c.Lx), float(np.interp(-y, -ys, c.Y[:, 0]))) for t, y in pts]
    if pleats:
        f = (th + PI) / (2 * PI) * pleats % 1.; c.D = np.where(f < .78, f / .78, (1 - f) / .22)[None] * deep * (.35 + .65 * ss(1.0, hem, ys)[:, None]) * k; c.D[:, -1] = c.D[:, 0]
        for i in range(pleats): x = (i + .88) / pleats * c.Lx; c.cv.ink([(x, .02), (x, c.Ly)], .0022, 22); c.cv.soft([(x - .001, .03), (x + .016, .03), (x + .020, c.Ly), (x - .001, c.Ly)], 88, .004)
    else: r = np.random.default_rng(2); c.D = (sum(np.sin(th * a + b)[None] * h for a, b, h in ((5, .4, .5), (8, 1.9, .35), (13, .8, .2))) * flare * .16) * ss(.95, hem, ys)[:, None]; [c.S.append((c.xy([(a, .955), (a + r.uniform(-.05, .05), (.95 + hem) / 2), (a + r.uniform(-.07, .07), hem - .02)]), .014, .009 * amp, 1 if i % 2 else -1, .026)) for i, a in enumerate(np.linspace(-2.9, 2.9, 11))]; c.S += [(c.xy([(s * 1.5, .945), (s * .9, .925), (s * .3, .930)]), .011, .0070 * amp, s) for s in (1, -1)]
    hemline(c, .012); [c.cv.ink(c.xy([(1.571, 1.0), (1.571, hem)], s), .0012, 48) for s in (1, -1)]; art and art(c); w = lambda P, t: hang(F, P, one(P, hips=1.), .95, .72, q); gm.add(c, w, (LG, B2, WHITE), 0, roll=('b',)); ring(gm, F.shell(.010, 0.), 1.000, .030, .004, .001, (LG, B2, WHITE), lambda c: c.cv.stitch([(0, .006), (c.Lx, .006)]))
    legs(gm, None, fit='skin', hem=.60, amp=0., slots=(DARK, DARK, DARK)) # opaque shorts beneath
LEGS2.update(joggers=joggers, cargo=cargo, shorts=shorts, suit=trousers, mini=lambda g: skirt(g, .600, .045), long=lambda g: skirt(g, .300, .085, amp=1.2), ripped=ripped, leggings=leggings, chinos=lambda g: trousers(g, 'slim', .052, False), wide=lambda g: trousers(g, 'wide', .030), pleat=lambda g: skirt(g, .560, .060, 22), pencil=lambda g: skirt(g, .480, .002, amp=.6), midi=lambda g: skirt(g, .400, .110, 34, deep=.009))
O_TOPS = ['tee', 'hoodie', 'track', 'shirt', 'bomber', 'tank', 'jumper', 'coat', 'polo', 'blazer', 'football', 'tabard', 'crop', 'puffer']; O_LEGS = ['jeans', 'joggers', 'cargo', 'shorts', 'suit', 'mini', 'long', 'ripped', 'leggings'] # the older numbering comes first
TOPS2 = {k: TOPS2[k] for k in O_TOPS + [k for k in TOPS2 if k not in O_TOPS]}; LEGS2 = {k: LEGS2[k] for k in O_LEGS + [k for k in LEGS2 if k not in O_LEGS]}
