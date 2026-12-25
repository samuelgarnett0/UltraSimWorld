"""Drawn details for each garment. R: primary->secondary colour, G: light/dark (128 = plain), B: third colour (white, or skin in the ripped jeans)."""
from wardrobe import TOPS, LEGS
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import numpy as np, sys, glob
S, K = 1024, 2; Z = S * K; HERE = __file__.rsplit('/', 1)[0]
def font(sz): return ImageFont.truetype(sorted(glob.glob(HERE + '/../../assets/fonts/*'))[0] if not FONT else FONT, int(sz * K))
FONT = '/home/user/art/fonts/anton.ttf' # assets/fonts/anton.woff2 converted with fontTools
class Sheet:
    def __init__(s): s.c = [Image.new('L', (Z, Z), v) for v in (0, 128, 0)]; s.d = [ImageDraw.Draw(i) for i in s.c]
    def poly(s, ch, P, v): s.d[ch].polygon([(x * Z, y * Z) for x, y in P], fill=v)
    def line(s, P, w=2.2, v=38, ch=1, close=False): P = [(x * Z, y * Z) for x, y in P]; P = P + P[:1] if close else P; s.d[ch].line(P, fill=v, width=int(w * K), joint='curve')
    def dash(s, P, w=1.6, v=62, n=60):
        P = np.array(P); t = np.linspace(0, 1, n * 2); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; L /= L[-1]; q = np.c_[np.interp(t, L, P[:, 0]), np.interp(t, L, P[:, 1])]
        for i in range(0, len(q) - 1, 2): s.line([tuple(q[i]), tuple(q[i + 1])], w, v)
    def text(s, x, y, t, sz, ch=2, v=255, rot=0, squash=1.5):
        f = font(sz); b = f.getbbox(t); im = Image.new('L', (b[2] - b[0] + 8, b[3] - b[1] + 8)); ImageDraw.Draw(im).text((4 - b[0], 4 - b[1]), t, font=f, fill=255); im = im.resize((max(1, int(im.width * squash)), im.height)).rotate(rot, expand=True); s.c[ch].paste(Image.new('L', im.size, v), (int(x * Z - im.width / 2), int(y * Z - im.height / 2)), im)
    def save(s): return Image.merge('RGB', [i.resize((S // 2, S // 2), Image.LANCZOS) for i in s.c])
tv = lambda y: (1.52 - y) / 1.02 * .72; su = lambda t: (t + .06) / .60
def star(cx, cy, r, n=9, k=.52, sx=1.0, rot=0, jag=0): g = np.random.default_rng(4); return [(cx + sx * np.cos(rot + np.pi * i / n) * r * (1 if i % 2 == 0 else k) * (1 + jag * g.uniform(-1, 1)), cy + np.sin(rot + np.pi * i / n) * r * (1 if i % 2 == 0 else k) * (1 + jag * g.uniform(-1, 1))) for i in range(2 * n)]
def make(n):
    s = Sheet(); top = n in TOPS
    hem = dict(tee=.885, football=.88, polo=.88, tabard=.88, tank=.89, hoodie=.90, jumper=.905, track=.90, bomber=.93, puffer=.90, blazer=.84, coat=.50, shirt=.955, crop=1.105).get(n, .9); L = dict(tee=.20, football=.23, polo=.21, tabard=.21, crop=.15, tank=0, bomber=.50, blazer=.49, coat=.50, puffer=.50).get(n, .505)
    if top:
        H = tv(hem); long_ = L > .4
        if L: s.line([(su(.048), .73), (su(.048), 1)], 2.2, 44)
        for u in (.25, .75): s.line([(u, tv(1.30)), (u, H)], 1.6, 60) # side seams
        if n not in ('puffer', 'coat', 'blazer', 'shirt'): s.dash([(0, H - .016), (1, H - .016)], 1.8, 60, 160); 
        if L and not long_: s.dash([(su(L - .018), .74), (su(L - .018), 1)], 1.8, 60, 60)
        if n in ('hoodie', 'jumper', 'track', 'bomber'): # ribbed hem and cuffs
            w = .045
            s.line([(0, H - w * .72), (1, H - w * .72)], 2.4, 40); s.line([(su(L - .055), .73), (su(L - .055), 1)], 2.4, 40)
            for i in range(120): s.line([(i / 120, H - w * .70), (i / 120, H + .02)], 1.3, 84)
            for i in range(40): s.line([(su(L - .055), .74 + .26 * i / 40), (su(L + .01), .74 + .26 * i / 40)], 1.3, 84)
        if n == 'tee': s.poly(0, star(.5, tv(1.225), .062, 9, .5, 1.25, .2, .22), 255); s.text(.5, tv(1.225), 'WAVE', 34, 0, 0, 7); s.text(.5, tv(1.10) - .004, 'BREAKERS BAY', 13, 0, 255, 0)
        if n == 'hoodie': s.text(.5, tv(1.205), 'SEAFRONT', 34, 2, 255, 0, 1.4); s.text(.0, tv(1.28), 'S', 10, 2, 0); s.text(.985, tv(1.25), '', 10)
        if n == 'track':
            for k in (0, 1): s.poly(2, [(su(-.06), .74 + .1155 + k * .017), (su(.45), .74 + .1155 + k * .017), (su(.45), .74 + .1235 + k * .017), (su(-.06), .74 + .1235 + k * .017)], 255)
            s.poly(0, [(0, 0), (1, 0), (1, tv(1.345)), (.75, tv(1.345)), (.5, tv(1.285)), (.25, tv(1.345)), (0, tv(1.345))], 255); s.line([(0, tv(1.345)), (.25, tv(1.345)), (.5, tv(1.285)), (.75, tv(1.345)), (1, tv(1.345))], 7, 255, 2); s.text(.418, tv(1.235), 'BWB', 14, 2)
        if n == 'shirt':
            for x in (-.011, .011): s.line([(.5 + x, 0), (.5 + x, H)], 1.6, 56)
            for y in (1.36, 1.27, 1.18, 1.09, 1.01): s.poly(2, star(.5, tv(y), .0042, 8, .97), 255)
            s.line([(.405, tv(1.275)), (.455, tv(1.275)), (.455, tv(1.21)), (.43, tv(1.198)), (.405, tv(1.21))], 1.8, 50, close=True); s.line([(.405, tv(1.262)), (.455, tv(1.262))], 1.6, 60)
            s.line([(su(L - .055), .73), (su(L - .055), 1)], 2.0, 44)
        if n == 'bomber': s.poly(0, [(su(.06), .865 - .036), (su(.115), .865 - .036), (su(.115), .865 + .036), (su(.06), .865 + .036)], 255); s.line([(su(.06), .829), (su(.115), .829), (su(.115), .901), (su(.06), .901)], 2, 40, close=True)
        if n == 'jumper':
            for j, (y, h, z) in enumerate(((1.225, .020, 24), (1.185, .012, 48))): s.poly(0, [(i / (2 * z), tv(y) + (h if i % 2 else 0)) for i in range(2 * z + 1)] + [(1 - i / (2 * z), tv(y) + .014 + (h if i % 2 else 0)) for i in range(2 * z + 1)], 255)
            for y in (1.262, 1.128): s.poly(2, [(0, tv(y)), (1, tv(y)), (1, tv(y) + .006), (0, tv(y) + .006)], 255)
        if n == 'coat': s.line([(.5, tv(1.19)), (.5, tv(.50))], 2.6, 36); s.line([(0, tv(1.0)), (0, tv(.4))], 2.4, 36); s.line([(1, tv(1.0)), (1, tv(.4))], 2.4, 36); s.line([(su(.42), .73), (su(.42), 1)], 2.2, 40); s.poly(0, [], 0) if False else None
        if n == 'blazer': s.line([(.5, tv(1.16)), (.5, tv(.9)), (.515, tv(.84))], 2.6, 36); [s.line([(u, tv(1.22)), (u + (.5 - u) * .1, tv(1.03))], 1.5, 66) for u in (.40, .60)]; [s.poly(2, star(su(L - .03 - .018 * i), .74 + .2, .0035, 8, .97), 255) for i in range(3)]; s.line([(0, tv(1.0)), (0, tv(.8))], 2.2, 40)
        if n == 'polo':
            for y, h, c in ((1.245, .040, 0), (1.185, .010, 2)): s.poly(c, [(0, tv(y)), (1, tv(y)), (1, tv(y) + h), (0, tv(y) + h)], 255)
            s.line([(.5, 0), (.5, tv(1.372)), ], 1.8, 50); s.poly(0, [(su(L - .014), .74), (su(L + .02), .74), (su(L + .02), 1), (su(L - .014), 1)], 255)
        if n == 'football':
            for i in range(9): u = .5 + (i - 4) * .056; s.poly(0, [(u - .014, 0), (u + .014, 0), (u + .014, H + .02), (u - .014, H + .02)], 255)
            for i in range(8): u = (i - 3.5) * .056; [s.poly(0, [(u + o - .014, 0), (u + o + .014, 0), (u + o + .014, H + .02), (u + o - .014, H + .02)], 255) for o in (0, 1)]
            s.poly(0, [(.385, tv(1.215)), (.615, tv(1.215)), (.615, tv(1.13)), (.385, tv(1.13))], 0); s.text(.5, tv(1.172), 'COSTLESS', 27, 0); s.poly(0, [(su(L - .022), .74), (su(L + .02), .74), (su(L + .02), 1), (su(L - .022), 1)], 255)
            for o in (0, 1): s.poly(0, [(o - .075, tv(1.31)), (o + .075, tv(1.31)), (o + .075, tv(1.06)), (o - .075, tv(1.06))], 0)
            for ox in (0, 1): s.text(ox, tv(1.185), '9', 110, 2)
        if n == 'tabard':
            for u in (.25, .75): s.poly(0, [(u - .018, tv(1.32)), (u + .018, tv(1.32)), (u + .018, H + .03), (u - .018, H + .03)], 255); [s.line([(u + o, tv(1.32)), (u + o, H + .03)], 1.8, 50) for o in (-.018, .018)]
            s.poly(0, [(0, H - .028), (1, H - .028), (1, H + .03), (0, H + .03)], 255); s.poly(0, [(su(L - .022), .74), (su(L + .02), .74), (su(L + .02), 1), (su(L - .022), 1)], 255); s.text(.555, tv(1.245), 'COSTLESS', 13, 0); s.line([(.505, tv(1.225)), (.605, tv(1.225))], 2.4, 255, 0)
            for ox in (0, 1): s.text(ox, tv(1.235), 'COSTLESS', 32, 0); s.text(ox, tv(1.17), 'HAPPY TO HELP', 13, 2)
        if n == 'crop': s.poly(0, star(.5, tv(1.235), .040, 5, .42, 1.25, -np.pi / 2), 255)
        if n == 'tank': [s.line([(u, tv(1.40)), (u, tv(1.25))], 1.4, 90) for u in (.45, .55)]
        if n == 'puffer':
            for i in range(12): v = tv(1.50 - .066 * i); s.line([(0, v), (1, v)], 3.0, 40)
            for i in range(10): t = .062 * (i + 1) - .02; s.line([(su(t), .73), (su(t), 1)], 3.0, 40) if t > .05 else None
            s.poly(2, [(.405, tv(1.29)), (.452, tv(1.29)), (.452, tv(1.255)), (.405, tv(1.255))], 255); s.text(.4285, tv(1.2725), 'BRR', 10, 1, 30)
    else:
        lv = lambda y: 1.02 - y; hem = dict(jeans=.075, ripped=.075, joggers=.095, cargo=.07, shorts=.505, suit=.05, leggings=.09, mini=.62, long=.27)[n]; H = lv(hem)
        if n in ('mini', 'long'):
            H = tv(hem); s.dash([(0, H - .012), (1, H - .012)], 1.6, 60, 160); [s.line([(u, tv(.93)), (u, H)], 1.3, 92) for u in np.linspace(0, 1, 13)]; s.line([(.75, tv(1.0)), (.75, tv(.88))], 2, 50); return s.save()
        for u in ((0, 1, .5) if n != 'suit' else (0, 1)): s.line([(u, .05), (u, H)], 2.0, 48)
        if n not in ('joggers', 'leggings'): s.dash([(0, H - .016), (1, H - .016)], 1.7, 62, 70)
        if n in ('jeans', 'ripped', 'cargo'):
            [s.dash([(.5 + o, .06), (.5 + o, H)], 1.5, 80, 130) for o in (-.018, .018)]
            s.line([(.33, .052), (.345, .085), (.40, .108), (.5, .115)], 2.4, 40); s.dash([(.335, .060), (.352, .093), (.405, .117), (.5, .124)], 1.5, 80, 30); s.line([(.015, .05), (.030, .12), (.0, .155)], 2.0, 50)
            s.line([(.64, .105), (.86, .105), (.86, .195), (.75, .225), (.64, .195)], 2.4, 40, close=True); s.dash([(.652, .118), (.848, .118), (.848, .188), (.75, .214), (.652, .188), (.652, .118)], 1.5, 80, 60); s.line([(.66, .160), (.75, .145), (.84, .160)], 1.8, 84)
        if n in ('jeans', 'ripped'): # worn thighs
            m = Image.new('L', (Z, Z), 0); d = ImageDraw.Draw(m); d.ellipse([.14 * Z, .14 * Z, .38 * Z, .50 * Z], fill=70); d.ellipse([.66 * Z, .34 * Z, .86 * Z, .56 * Z], fill=34); m = m.filter(ImageFilter.GaussianBlur(26 * K)); s.c[1].paste(Image.new('L', (Z, Z), 190), (0, 0), m); s.d[1] = ImageDraw.Draw(s.c[1])
        if n == 'ripped':
            g = np.random.default_rng(7)
            for (cx, cy, w, h) in ((.25, .505, .15, .038), (.27, .39, .10, .020), (.23, .60, .08, .016)):
                P = [(cx - w * np.cos(a) * g.uniform(.9, 1.15), cy + h * np.sin(a) * g.uniform(.75, 1.15)) for a in np.linspace(0, 2 * np.pi, 26)[:-1]]; s.poly(2, P, 255); s.line(P, 2.2, 30, close=True)
                for i in range(4): y = cy - h * .6 + h * 1.2 * i / 3; s.line([(cx - w * .8, y), (cx + w * .8, y + g.uniform(-.004, .004))], 1.9, 0, 2); s.line([(cx - w * .8, y), (cx + w * .8, y)], 1.6, 170)
        if n in ('joggers', 'shorts'): s.poly(2, [(.455, .05), (.485, .05), (.485, H + .02), (.455, H + .02)], 255); s.poly(2, [(.515, .05), (.545, .05), (.545, H + .02), (.515, H + .02)], 255)
        if n == 'joggers': s.line([(0, H - .03), (1, H - .03)], 2.2, 44); [s.line([(i / 40, H - .03), (i / 40, H + .02)], 1.3, 80) for i in range(41)]
        if n == 'cargo': s.line([(0, .56), (1, .56)], 1.8, 60)
        if n == 'suit': s.line([(.25, .14), (.25, H)], 2.0, 60); s.line([(.75, .16), (.75, H)], 2.0, 60); s.line([(.36, .05), (.44, .16)], 2.0, 44)
        if n == 'leggings': s.poly(2, [(.49, .05), (.51, .05), (.51, H), (.49, H)], 90)
    return s.save()
if __name__ == '__main__':
    import os; out = HERE + '/../../assets/people'; os.makedirs(out, exist_ok=True); names = TOPS + LEGS; sheet = Image.new('RGB', (512 * 6, 512 * 4), (0, 128, 0))
    for i, n in enumerate(names): sheet.paste(make(n), (512 * (i % 6), 512 * (i // 6)))
    sheet.save(out + '/cloth.png'); sheet.resize((1536, 1024)).save('/home/user/art/out/cloth_prev.png'); print('OK', len(names))
