"""Reel art for the fruit machines: every symbol drawn here, in the game's own inks. All designs are ours.
   PYTHONPATH=/home/user/art/pylib /home/user/art/venv/bin/python tools/art/slots.py  -> assets/slots/sym.webp (8 across, 192 px each) + sym.json"""
import skia, math, json, sys, os, random
INK = '101728'
def col(h, a=1.): return skia.Color4f(int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255, a)
def mix(a, b, k): return ''.join('%02x' % round(int(a[i:i+2], 16) * (1 - k) + int(b[i:i+2], 16) * k) for i in (0, 2, 4))
dk = lambda h, k=.35: mix(h, '120a2a', k); lt = lambda h, k=.45: mix(h, 'ffffff', k)
def sv(s):
    p = skia.Path(); t = s.replace(',', ' ').split(); i = 0; f = lambda n: [float(t[i + 1 + q]) for q in range(n)]
    while i < len(t):
        c = t[i]
        if c == 'M': p.moveTo(*f(2)); i += 3
        elif c == 'L': p.lineTo(*f(2)); i += 3
        elif c == 'Q': p.quadTo(*f(4)); i += 5
        elif c == 'C': p.cubicTo(*f(6)); i += 7
        elif c == 'Z': p.close(); i += 1
        else: raise ValueError(c)
    return p
def rot(p, a, x=50, y=50): m = skia.Matrix(); m.setRotate(a, x, y); q = skia.Path(p); q.transform(m); return q
def mv(p, x, y, s=1.): m = skia.Matrix(); m.setScaleTranslate(s, s, x, y); q = skia.Path(p); q.transform(m); return q
def E(x, y, rx, ry=None, a=0): p = skia.Path(); ry = ry or rx; p.addOval(skia.Rect.MakeLTRB(x - rx, y - ry, x + rx, y + ry)); return rot(p, a, x, y) if a else p
def B(x, y, w, h, r=0, a=0): p = skia.Path(); p.addRoundRect(skia.Rect.MakeXYWH(x, y, w, h), r, r); return rot(p, a, x + w / 2, y + h / 2) if a else p
def P(*q): p = skia.Path(); p.addPoly([skia.Point(*v) for v in q], True); return p
def star(x, y, r, n=5, k=.45, a=-90): return P(*[(x + (r if i % 2 == 0 else r * k) * math.cos(math.radians(a + i * 180 / n)), y + (r if i % 2 == 0 else r * k) * math.sin(math.radians(a + i * 180 / n))) for i in range(2 * n)])
def U(*ps):
    o = ps[0]
    for q in ps[1:]: o = skia.Op(o, q, skia.kUnion_PathOp)
    return o
def cut(a, b): return skia.Op(a, b, skia.kDifference_PathOp)
class C:
    def __init__(s, n=192): s.n = n; s.S = skia.Surface(n, n); s.c = s.S.getCanvas(); s.c.scale(n / 100, n / 100)
    def f(s, p, c, a=1., st=0, blur=0): q = skia.Paint(AntiAlias=True, Color4f=col(c, a)); st and (q.setStyle(skia.Paint.kStroke_Style), q.setStrokeWidth(st), q.setStrokeJoin(skia.Paint.kRound_Join), q.setStrokeCap(skia.Paint.kRound_Cap)); blur and q.setMaskFilter(skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, blur)); s.c.drawPath(p, q)
    def g(s, p, a, b, vert=True):
        r = p.getBounds(); q = skia.Paint(AntiAlias=True, Shader=skia.GradientShader.MakeLinear([skia.Point(r.left(), r.top()), skia.Point(r.left(), r.bottom()) if vert else skia.Point(r.right(), r.top())], [col(a).toColor(), col(b).toColor()])); s.c.drawPath(p, q)
    def b(s, p, c, c2=None, ink=INK, w=3.4, sh=(5, 6), gl=True, rim=True): # one solid piece: ink round it, light from the upper left, a hard shadow edge on the lower right
        if w: s.f(p, ink, 1., w * 2)
        s.g(p, lt(c, .12), c2 or dk(c, .10)); s.c.save(); s.c.clipPath(p, True)
        if sh: s.f(cut(p, mv(p, -sh[0], -sh[1])), dk(c2 or c, .42), .85)
        if rim: s.f(mv(p, 1.6, 1.8), lt(c, .7), .8, 1.7)
        s.c.restore()
    def gloss(s, x, y, rx, ry, a=0, k=.9): s.f(E(x, y, rx, ry, a), 'ffffff', k)
    def l(s, p, c=INK, w=2.2, a=1.): s.f(p, c, a, w)
    def t(s, tx, x, y, sz, c, face='anton', ink=INK, w=3.2, c2=None):
        f = skia.Font(FONT[face], sz); b = f.measureText(tx); p = skia.Path()
        for g, px in zip(f.textToGlyphs(tx), f.getXPos(f.textToGlyphs(tx), x - b / 2)):
            q = f.getPath(g); q and p.addPath(mv(q, px, y))
        w and s.f(p, ink, 1., w * 2); s.g(p, lt(c, .25), c2 or dk(c, .18)); return p
def woff(n):
    from fontTools.ttLib import TTFont; o = '/tmp/slotfont_%s.ttf' % n
    if not os.path.exists(o): q = TTFont('assets/fonts/%s.woff2' % n); q.flavor = None; q.save(o)
    return skia.Typeface.MakeFromFile(o)
K = {}
def sym(f): K[f.__name__.strip('_')] = f; return f
# ------------------------------------------------------------------ the old fruit
def leaf(c, x, y, a, s=1.): p = rot(mv(sv('M 0 0 Q 14 -16 32 -4 Q 18 10 0 0 Z'), x, y, s), a, x, y); c.b(p, '55a84e', '2f7a42', w=2.6, sh=(2, 3)); c.l(rot(mv(sv('M 3 -1 Q 14 -6 26 -4'), x, y, s), a, x, y), '1f5a34', 1.3)
@sym
def cherry(c):
    c.l(sv('M 32 58 Q 40 30 62 14'), INK, 8); c.l(sv('M 70 62 Q 70 34 62 14'), INK, 8); c.l(sv('M 32 58 Q 40 30 62 14'), '5d8f3c', 3.6); c.l(sv('M 70 62 Q 70 34 62 14'), '4b7a34', 3.6); leaf(c, 60, 15, 8, 1.05)
    for x, y in ((31, 68), (70, 73)): c.b(E(x, y, 20, 19), 'e8324a', '9c1230'); c.gloss(x - 7, y - 7, 5.4, 3.6, -35); c.gloss(x + 2, y - 12, 1.8, 1.4); c.f(E(x + 5, y + 8, 9, 4, -30), 'ff7a86', .35)
@sym
def lemon(c): p = sv('M 10 60 Q 16 52 20 46 Q 32 20 60 22 Q 76 23 82 34 Q 92 36 92 42 Q 88 46 88 52 Q 84 78 54 82 Q 34 84 22 72 Q 12 70 10 60 Z'); c.b(p, 'ffdf3a', 'e7a712'); c.gloss(42, 38, 13, 5.5, -28); c.gloss(59, 31, 3, 2, -10); [c.f(E(x, y, 1.1), 'c98a10', .7) for x, y in ((62, 50), (70, 58), (54, 62), (66, 68), (48, 72), (74, 46))]; leaf(c, 78, 34, -60, .7)
@sym
def plum(c): c.l(sv('M 52 26 Q 54 14 62 8'), INK, 8); c.l(sv('M 52 26 Q 54 14 62 8'), '7a5230', 3.6); leaf(c, 58, 14, 20, .85); p = sv('M 52 24 Q 82 20 86 50 Q 88 84 52 90 Q 16 88 14 54 Q 16 24 52 24 Z'); c.b(p, '8a4fd0', '3f1c80'); c.l(sv('M 54 26 Q 66 50 56 86'), '33156a', 2.4); c.gloss(33, 42, 8.5, 5, -48); c.gloss(27, 56, 2.4, 3.4, -10); c.f(E(68, 66, 9, 13, 20), 'd59aff', .30)
@sym
def orange(c): c.b(E(50, 55, 36), 'ff9a26', 'd95a10'); [c.f(E(50 + 24 * math.cos(i * 2.4) * (i / 11) ** .5, 57 + 24 * math.sin(i * 2.4) * (i / 11) ** .5, 1.1), 'c44c08', .7) for i in range(12)]; c.gloss(36, 38, 9, 5, -40); c.gloss(48, 30, 2.4, 1.6); c.b(star(50, 22, 6, 5, .5), '4c8a3f', '2f6a34', w=2, sh=None); leaf(c, 52, 21, -14, .95)
@sym
def grape(c):
    c.l(sv('M 50 28 Q 50 14 60 8'), INK, 8); c.l(sv('M 50 28 Q 50 14 60 8'), '7a5230', 3.6); leaf(c, 52, 18, 10, 1.1); leaf(c, 48, 20, 170, .9)
    for x, y in ((26, 38), (50, 36), (74, 38), (38, 53), (62, 53), (26, 56), (74, 56), (50, 68), (34, 70), (66, 70), (50, 84)): c.b(E(x, y, 12.5), '5fbf5a' if 0 else '7b5be0', '3c2a98', w=2.8, sh=(3, 4)); c.gloss(x - 4, y - 5, 3, 2, -35)
@sym
def melon(c): p = sv('M 6 34 Q 50 58 94 34 Q 92 82 50 88 Q 8 82 6 34 Z'); c.b(p, '3aa656', '1c6a3c'); q = sv('M 14 41 Q 50 60 86 41 Q 82 74 50 79 Q 18 74 14 41 Z'); c.f(q, 'f4f0c0', 1, 5); c.g(q, 'ff6a6e', 'd92a48'); [c.b(E(x, y, 2.2, 3.4, a), '2a1420', w=0, sh=None, rim=False) for x, y, a in ((30, 56, 20), (42, 62, 8), (55, 61, -6), (68, 56, -18), (38, 71, 10), (52, 72, 0), (64, 68, -12))]; c.gloss(26, 50, 7, 2.2, 20, .7)
@sym
def bell(c): c.b(E(50, 84, 9), 'c9801a', '8a4c10'); p = sv('M 50 10 Q 58 10 58 18 Q 78 24 78 50 Q 79 66 90 74 Q 90 82 84 82 L 16 82 Q 10 82 10 74 Q 21 66 22 50 Q 22 24 42 18 Q 42 10 50 10 Z'); c.b(p, 'ffd23c', 'd98a14'); c.l(sv('M 18 72 Q 50 78 82 72'), 'a8620e', 2.6); c.l(sv('M 25 58 Q 50 62 75 58'), 'fff0a0', 1.8, .9); c.gloss(35, 38, 4.4, 13, 14); c.gloss(33, 58, 2, 3.4, 8)
@sym
def bar(c):
    for y, a in ((12, 'e23b4e'), (37, '1f3c78'), (62, 'e23b4e')): c.b(B(8, y, 84, 25, 6), a, dk(a, .3)); c.f(B(12, y + 3.6, 76, 17.8, 4), 'ffd76a', 1, 1.6); c.t('BAR', 50, y + 20.3, 20, 'fff6da', w=1.6)
@sym
def seven(c): p = sv('M 16 14 L 84 14 L 84 32 Q 62 56 58 88 L 32 88 Q 36 58 58 34 L 30 34 L 28 42 L 14 42 Z'); c.f(p, INK, 1, 14); c.f(p, 'ffd23c', 1, 7); c.b(p, 'ff3b46', 'a80f2a', w=0); c.l(sv('M 22 20 L 76 20'), 'ffc0b8', 2.8); c.l(sv('M 72 38 Q 54 60 51 82'), 'ff9a94', 2.2, .8)
@sym
def star_(c): p = star(50, 53, 45, 5, .47); c.f(p, INK, 1, 11); c.b(p, 'ffe04a', 'f08a1a', w=0); [c.f(P((50, 53), (50 + 45 * math.cos(math.radians(-90 + 72 * i)), 53 + 45 * math.sin(math.radians(-90 + 72 * i))), (50 + 21 * math.cos(math.radians(-54 + 72 * i)), 53 + 21 * math.sin(math.radians(-54 + 72 * i)))), 'c9640c', .38) for i in range(5)]; c.gloss(40, 38, 4, 2.6, -30)
def fishy(c, a, b, belly, s=1.):
    c.b(sv('M 72 50 L 96 26 Q 88 50 96 76 Z'), dk(a, .1), dk(b, .2)); c.b(sv('M 38 30 Q 52 10 68 32 Z'), dk(a, .1), dk(b, .1)); p = sv('M 5 52 Q 24 22 52 26 Q 74 32 82 51 Q 72 72 50 77 Q 22 78 5 52 Z'); c.b(p, a, b); c.c.save(); c.c.clipPath(p, True); c.f(sv('M 5 58 Q 40 66 84 52 L 80 90 L 5 90 Z'), belly, .95); c.c.restore(); c.l(sv('M 31 34 Q 40 50 32 68'), dk(b, .3), 2.2); c.b(sv('M 42 56 Q 58 56 60 66 Q 48 70 42 56 Z'), dk(a, .1), w=2, sh=None); c.f(E(20, 46, 6.4), INK); c.f(E(20, 46, 5), 'ffffff'); c.f(E(19, 46.6, 2.7), INK); c.gloss(17.8, 45, 1.2, 1.2); c.l(sv('M 7 56 Q 14 60 18 57'), INK, 2); [c.l(rot(sv('M %d 38 Q %d 42 %d 47' % (x, x + 4, x)), 0), lt(a, .5), 1.7, .8) for x in (44, 54, 64)]
@sym
def fish(c): fishy(c, 'ffc93c', 'd9761a', 'fff0b8')
@sym
def cod(c): fishy(c, '6fb7d6', '2f6f9c', 'e2f3f6')
@sym
def tiddler(c): c.c.translate(14, 14); c.c.scale(.72, .72); fishy(c, '8fd6a4', '3a8f70', 'effadf')
@sym
def whopper(c): fishy(c, 'ff7a5c', 'b8283f', 'ffe2cc'); c.b(P((28, 20), (32, 4), (42, 14), (50, 2), (58, 14), (68, 4), (72, 20)), 'ffd23c', 'e08a14', w=2.8)
# ------------------------------------------------------------------ Gullageddon
def gull(c, mad=True, s=1.):
    c.b(sv('M 24 96 Q 22 66 34 58 L 68 58 Q 80 68 78 96 Z'), 'f6f4ee', 'c4cedc'); c.b(sv('M 78 96 Q 88 78 76 62 Q 66 72 68 96 Z'), '8fa3bd', '5b6f8f', w=2.6); p = E(50, 38, 31, 29); c.b(p, 'fdfcf8', 'cfd8e4')
    c.b(sv('M 34 48 Q 50 40 66 48 Q 64 62 50 74 Q 36 62 34 48 Z'), 'ffb52e', 'e0701a'); c.l(sv('M 35 54 Q 50 62 65 54'), '7a3208', 2.4); c.f(E(50, 66, 4, 3), 'e2342e')
    for q in (-1, 1): c.f(E(50 + q * 13, 33, 8.6, 8.2), INK); c.f(E(50 + q * 13, 33, 7, 6.6), 'fff7b0'); c.f(E(50 + q * 11.6, 34.4, 3), INK); c.gloss(50 + q * 11.6 - 1, 33, 1, 1)
    if mad:
        for q in (-1, 1): c.b(P((50 + q * 3, 30), (50 + q * 25, 16), (50 + q * 25, 25), (50 + q * 6, 34)), '2a3550', w=1.6, sh=None, rim=False)
@sym
def gullboss(c): gull(c); c.b(sv('M 16 18 Q 50 2 84 18 L 80 28 Q 50 14 20 28 Z'), 'e2342e', '9c1230', w=2.8); c.t('WILD', 50, 97, 25, 'ffe04a', w=3.6, c2='f08a1a')
@sym
def chipsbag(c):
    for x, a, h in ((24, -14, 30), (34, -4, 36), (44, 6, 30), (54, -6, 38), (64, 8, 32), (74, 14, 28)): c.b(B(x - 4, 50 - h, 9, h + 10, 1.5, a), 'ffd75a', 'e39a24', w=2.4, sh=(2, 2))
    p = sv('M 12 44 L 88 44 L 76 94 L 24 94 Z'); c.b(p, 'f6f1e2', 'cfc6ae'); c.c.save(); c.c.clipPath(p, True); [c.f(P((x, 40), (x + 9, 40), (x + 9 - (x - 45) * .24, 96), (x - (x - 50) * .24, 96)), 'e2414c', .95) for x in (14, 34, 54, 74)]; c.c.restore(); c.b(E(50, 69, 15, 12), 'fffaf0', w=2, sh=None); c.t('CHIPS', 50, 74, 13, '1f3c78', w=0)
@sym
def cone(c): c.b(P((28, 50), (72, 50), (50, 97)), 'eab05a', 'b8702a'); [c.l(P((28 + i * 11, 50), (50 + i * 5, 90 - abs(i) * 4)), '8f4f1c', 1.4, .7) for i in range(4)]; c.b(sv('M 22 50 Q 18 36 32 32 Q 30 20 44 18 Q 46 8 56 4 Q 56 14 64 20 Q 74 24 70 34 Q 84 38 78 50 Q 50 60 22 50 Z'), 'fff6ea', 'e2c8d0'); c.l(sv('M 32 34 Q 50 44 70 34'), 'cfa8b8', 2); c.l(sv('M 43 20 Q 54 28 64 21'), 'cfa8b8', 2); c.b(B(66, 0, 8, 38, 2, 24), '7a4a2a', '4a2818', w=2.4, sh=(2, 1)); c.gloss(33, 44, 4, 2, -10)
@sym
def bucket(c): c.l(sv('M 16 38 Q 50 -14 84 38'), INK, 8); c.l(sv('M 16 38 Q 50 -14 84 38'), 'f4f1ea', 3.6); p = sv('M 12 36 L 88 36 L 78 92 Q 50 100 22 92 Z'); c.b(p, '2fb4d6', '14708f'); c.b(E(50, 37, 38, 9), 'f0d59a', 'd9b26a', w=3); c.b(star(50, 68, 17, 5, .5), 'ffd23c', 'f08a1a', w=2.4); c.gloss(25, 62, 3, 12, 6, .7)
@sym
def parasol(c):
    c.b(B(47, 30, 6, 66, 2), 'e8d2a8', 'a87a48', w=2.6); 
    for i in range(6): x0 = 5 + i * 15; c.b(sv('M 50 8 Q %f 14 %f 50 Q %f 42 %f 50 Q %f 20 50 8 Z' % (x0 - (50 - x0) * .02, x0, x0 + 7.5, x0 + 15, 50 + (x0 + 15 - 50) * .7)), ['ff5a4c', 'fff3df'][i % 2], ['b8283f', 'd8c2b4'][i % 2], w=2.6, sh=(2, 3))
    c.b(E(50, 8, 4), 'ffd23c', w=2.4, sh=None)
@sym
def egg(c): c.f(star(50, 50, 49, 12, .72), 'ffb52e', .5); p = sv('M 50 8 Q 82 14 82 58 Q 80 92 50 92 Q 20 92 18 58 Q 18 14 50 8 Z'); c.b(p, 'dff0e4', '8fb8b4'); [c.f(E(x, y, r, r * .8, x), '5f8a94', .8) for x, y, r in ((36, 30, 4), (62, 26, 3), (70, 46, 4.6), (30, 52, 3))]; c.t('BONUS', 50, 74, 25, 'ff4a56', w=3.6, c2='a80f2a'); c.gloss(36, 26, 4, 8, 24)
# ------------------------------------------------------------------ letters, tinted by whichever game they are in
def letter(tx, a, b):
    def f(c): c.b(B(8, 8, 84, 84, 17), a, b, w=3); c.f(B(13, 13, 74, 74, 13), lt(a, .6), .8, 1.8); c.t(tx, 50, 79 if len(tx) == 1 else 77, 68 if len(tx) == 1 else 60, 'fff8e6', w=3, c2='f2cf8a')
    return f
for n, tx, a, b in (('la', 'A', 'e8445a', '8a1838'), ('lk', 'K', '8a5ae0', '43208a'), ('lq', 'Q', '2f9ad6', '164f8c'), ('lj', 'J', '35b27a', '15664c'), ('lt', '10', 'ef8f2c', '9c4a12')): K[n] = letter(tx, a, b)
# ------------------------------------------------------------------ Temple of the Tides
def gem(a, b, pts):
    def f(c):
        p = P(*pts); c.f(p, INK, 1, 9); c.b(p, a, b, w=0, sh=None, rim=False); n = len(pts); I = [(50 + (x - 50) * .56, 50 + (y - 50) * .56) for x, y in pts]
        for i in range(n): q = P(pts[i], pts[(i + 1) % n], I[(i + 1) % n], I[i]); an = math.atan2((pts[i][1] + pts[(i + 1) % n][1]) / 2 - 50, (pts[i][0] + pts[(i + 1) % n][0]) / 2 - 50); k = -math.cos(an - math.radians(45)); c.f(q, 'ffffff' if k > 0 else '0a0a30', abs(k) * .52); c.l(q, lt(a, .5), .8, .7)
        c.g(P(*I), lt(a, .5), a); c.gloss(I[0][0] - 2, I[0][1] + 7, 4, 2.4, -20)
    return f
K['ruby'] = gem('ff4a62', '9c0f38', [(30, 10), (70, 10), (92, 34), (50, 92), (8, 34)]); K['emerald'] = gem('3fdc8a', '0f7a56', [(28, 10), (72, 10), (90, 28), (90, 72), (72, 90), (28, 90), (10, 72), (10, 28)]); K['sapphire'] = gem('4aa8ff', '143a9c', [(50, 6), (88, 28), (88, 72), (50, 94), (12, 72), (12, 28)]); K['topaz'] = gem('ffc83c', 'c9661a', [(50, 6), (92, 50), (50, 94), (8, 50)])
@sym
def trident(c): c.b(B(46, 34, 8, 62, 3), 'ffd76a', 'b87418', w=3); c.b(sv('M 50 2 L 58 18 L 54 18 L 54 38 Q 74 38 74 20 L 69 20 L 78 5 L 87 20 L 82 20 Q 82 50 50 50 Q 18 50 18 20 L 13 20 L 22 5 L 31 20 L 26 20 Q 26 38 46 38 L 46 18 L 42 18 Z'), 'ffd76a', 'd08a1c', w=3); c.b(E(50, 47, 7), '2fd6d0', '147a8a', w=2.4, sh=(2, 2)); c.b(E(50, 93, 5.5), 'ffd76a', 'b87418', w=2.6, sh=None)
@sym
def shell(c): p = sv('M 50 92 L 38 84 L 34 90 L 24 80 Q 2 58 14 34 Q 24 10 50 8 Q 76 10 86 34 Q 98 58 76 80 L 66 90 L 62 84 Z'); c.b(p, 'ffb0a0', 'd9566a'); c.c.save(); c.c.clipPath(p, True); [c.l(P((50, 90), (50 + 60 * math.sin(math.radians(a)), 90 - 90 * math.cos(math.radians(a)))), 'b8384c', 2.2, .8) for a in (-52, -34, -17, 0, 17, 34, 52)]; c.c.restore(); c.b(E(50, 74, 9), 'fff8f4', 'c8c4dc', w=2.4, sh=(3, 3)); c.gloss(47, 71, 2.4, 1.8); c.gloss(26, 34, 3, 8, 28, .7)
@sym
def mask(c): p = sv('M 14 12 Q 50 0 86 12 Q 94 52 74 78 Q 62 94 50 97 Q 38 94 26 78 Q 6 52 14 12 Z'); c.b(p, 'ffd23c', 'b86a14'); c.b(sv('M 20 16 Q 50 6 80 16 L 78 28 Q 50 20 22 28 Z'), '2fb4c6', '14607a', w=2, sh=(0, 3)); [c.b(E(x, 20.5 - abs(x - 50) * -.05, 3), 'ff4a62', w=1.4, sh=None) for x in (32, 50, 68)]; [(c.f(sv('M %f 46 Q %f 36 %f 46 Q %f 54 %f 46 Z' % (50 + q * 10, 50 + q * 22, 50 + q * 33, 50 + q * 22, 50 + q * 10)), INK), c.f(E(50 + q * 21, 46, 3), '3fe6e0')) for q in (-1, 1)]; c.b(P((50, 38), (57, 62), (43, 62)), 'ffe07a', 'c98018', w=1.8, sh=(3, 0)); c.b(sv('M 34 74 Q 50 68 66 74 Q 50 84 34 74 Z'), '8a2a2a', w=2, sh=None, rim=False); c.l(sv('M 24 60 L 34 66'), 'b86a14', 2); c.l(sv('M 76 60 L 66 66'), 'b86a14', 2)
@sym
def relic(c): c.f(star(50, 50, 49, 16, .8), '3fe6e0', .45); c.b(E(50, 50, 38), 'ffd23c', 'b86a14'); c.b(E(50, 50, 28), '14607a', '0a2c4c', w=1.6, sh=None); c.l(sv('M 28 52 Q 36 40 44 50 Q 52 60 60 48 Q 68 38 74 48'), '7ff0ea', 4.6); c.l(sv('M 30 64 Q 38 54 46 62 Q 54 70 70 58'), '3fb4c6', 3.4); [c.f(E(50 + 33 * math.cos(i * math.pi / 4), 50 + 33 * math.sin(i * math.pi / 4), 2.2), '8a4a0c') for i in range(8)]; c.t('WILD', 50, 99, 24, 'ffe04a', w=3.4, c2='f08a1a')
# ------------------------------------------------------------------ Smugglers' Run
@sym
def barrel(c): p = sv('M 22 12 Q 50 6 78 12 Q 92 50 78 88 Q 50 96 22 88 Q 8 50 22 12 Z'); c.b(p, 'b8743a', '6f3c1c'); c.c.save(); c.c.clipPath(p, True); [c.l(sv('M %f 6 Q %f 50 %f 96' % (50 + x, 50 + x * 1.42, 50 + x)), '4a2410', 1.8, .8) for x in (-20, -7, 7, 20)]; [(c.l(sv('M 4 %f Q 50 %f 96 %f' % (y, y + 5, y)), INK, 9.6), c.l(sv('M 4 %f Q 50 %f 96 %f' % (y, y + 5, y)), 'aab4c2', 6)) for y in (24, 72)]; c.c.restore(); c.t('XXX', 50, 59, 24, 'ffe6b0', w=2.2); c.gloss(27, 46, 2.6, 9, 4, .5)
@sym
def lantern(c): c.l(sv('M 34 24 Q 50 -8 66 24'), INK, 8); c.l(sv('M 34 24 Q 50 -8 66 24'), 'c0c8d0', 3.4); c.f(E(50, 54, 44, 42), 'ffc23c', .35, 0, 6); p = sv('M 28 32 L 72 32 Q 82 56 72 78 L 28 78 Q 18 56 28 32 Z'); c.b(p, 'fff0a8', 'ffa62e', sh=None); c.b(sv('M 50 40 Q 64 58 50 72 Q 36 58 50 40 Z'), 'ff7a2c', 'ffe04a', w=0, sh=None); [c.l(sv('M %f 32 Q %f 56 %f 78' % (x, 50 + (x - 50) * 1.5, x)), INK, 3) for x in (38, 62)]; c.b(B(22, 22, 56, 12, 4), '5a6a80', '2c3850', w=3); c.b(B(20, 77, 60, 15, 4), '5a6a80', '2c3850', w=3)
@sym
def pistol(c): c.b(sv('M 60 44 L 84 44 Q 88 62 96 82 L 74 90 Q 64 74 60 60 Z'), 'a8622e', '5c2f14'); c.b(sv('M 4 30 L 78 28 L 82 46 L 58 52 L 6 42 Z'), 'aeb9c8', '5f6c84'); c.b(B(2, 27, 9, 18, 2), 'ffd76a', 'c98018', w=2.6); c.l(sv('M 46 52 Q 48 70 62 64'), INK, 7); c.l(sv('M 46 52 Q 48 70 62 64'), 'ffd76a', 3); c.b(sv('M 68 28 Q 70 12 82 14 L 78 28 Z'), 'c8d2de', '7a889c', w=2.6, sh=(2, 2)); c.gloss(34, 33, 20, 1.6, -1, .8)
@sym
def map_(c): p = sv('M 8 22 L 34 12 L 64 22 L 92 12 L 92 78 L 64 88 L 34 78 L 8 88 Z'); c.b(p, 'f2dba4', 'cf9f5c'); [c.f(q, '8a5a28', .18) for q in (P((34, 12), (64, 22), (64, 88), (34, 78)),)]; c.l(sv('M 16 72 Q 28 52 40 58 Q 54 66 60 46 Q 64 36 74 36'), 'b8283f', 0.1); [c.f(E(x, y, 2.4), '9c2a2a') for x, y in ((17, 70), (24, 61), (33, 57), (43, 60), (52, 57), (58, 48))]; c.l(P((68, 28), (82, 42)), 'e2342e', 5.4); c.l(P((82, 28), (68, 42)), 'e2342e', 5.4); c.l(E(24, 32, 8), '6a4a24', 1.8); c.l(P((24, 22), (24, 42)), '6a4a24', 1.8)
@sym
def captain(c):
    c.b(sv('M 18 98 Q 20 74 50 74 Q 80 74 82 98 Z'), 'b8283f', '6a1028'); c.b(E(50, 52, 25, 27), 'f0b890', 'c97a58'); c.b(sv('M 26 56 Q 30 66 42 64 Q 50 60 58 64 Q 70 66 74 56 Q 78 90 50 96 Q 22 90 26 56 Z'), '3a2a2c', '1c1418'); c.l(sv('M 42 74 Q 50 78 58 74'), 'f0b0a0', 2.6); c.f(E(60, 48, 5, 4.6), 'ffffff'); c.f(E(60, 48.6, 2.3), INK); c.l(P((53, 41), (67, 38)), INK, 3.4); c.b(E(40, 47, 7.4, 6.8), '20222e', w=1.4, sh=None); c.l(P((26, 36), (74, 44)), '20222e', 2.4)
    c.b(sv('M 4 36 Q 14 10 50 6 Q 86 10 96 36 Q 74 24 50 30 Q 26 24 4 36 Z'), '26324e', '121a30'); c.l(sv('M 6 34 Q 28 22 50 28 Q 72 22 94 34'), 'ffd23c', 2.8); c.f(E(50, 17, 5.4), 'f6f4ee'); c.f(B(47, 20, 6, 4), 'f6f4ee'); [c.f(E(50 + q * 2.2, 17, 1.4), INK) for q in (-1, 1)]
@sym
def chest(c): c.f(E(50, 40, 44, 30), 'ffd23c', .4, 0, 5); c.b(sv('M 10 40 Q 10 8 50 8 Q 90 8 90 40 Z'), 'a8622e', '6a3416'); [c.b(E(x, y, 7), 'ffe04a', 'e0901a', w=2, sh=(2, 2)) for x, y in ((24, 44), (38, 40), (52, 43), (66, 40), (78, 45), (46, 49), (60, 50), (32, 50))]; c.b(B(8, 50, 84, 40, 4), 'b8743a', '6a3416'); [c.b(B(x, 50, 9, 40, 1), 'ffd23c', 'b8741a', w=1.8, sh=None) for x in (16, 75)]; c.b(B(40, 46, 20, 20, 3), 'ffd23c', 'b8741a', w=2.4); c.f(E(50, 54, 3), INK); c.f(P((48.6, 54), (51.4, 54), (52.4, 62), (47.6, 62)), INK)
@sym
def moon(c): c.f(star(50, 50, 49, 14, .8), '9ad8ff', .40); c.b(cut(E(48, 48, 40), E(66, 38, 32)), 'fff3b8', 'e0b050'); c.f(E(26, 56, 4), 'c99a3c', .6); c.f(E(36, 72, 3), 'c99a3c', .6); c.b(star(70, 34, 12, 5, .45), 'ffffff', 'cfe6ff', w=2.4, sh=None); c.t('SCATTER', 50, 97, 21, '8fe6ff', w=3.2, c2='2f8fd6')
# ------------------------------------------------------------------ Nan's Handbag
@sym
def handbag(c): c.l(sv('M 28 44 Q 30 6 50 6 Q 70 6 72 44'), INK, 9.6); c.l(sv('M 28 44 Q 30 6 50 6 Q 70 6 72 44'), 'e0567a', 5); p = sv('M 16 38 L 84 38 Q 96 66 90 88 Q 50 98 10 88 Q 4 66 16 38 Z'); c.b(p, 'ff6a92', 'a82458'); c.l(sv('M 12 58 Q 50 70 88 58'), '8a1c48', 2.6); c.b(E(44, 40, 5.5), 'ffd76a', 'c98018', w=2.4, sh=(1, 2)); c.b(E(56, 40, 5.5), 'ffd76a', 'c98018', w=2.4, sh=(1, 2)); c.gloss(26, 52, 4, 8, 20, .7); [c.f(star(x, y, 4, 4, .4), 'ffd0de', .8) for x, y in ((34, 78), (54, 82), (72, 76))]
@sym
def teeth(c):
    p = sv('M 14 30 Q 50 14 86 30 Q 94 48 84 72 Q 50 92 16 72 Q 6 48 14 30 Z'); c.b(p, 'ff8a96', 'c93a56'); c.f(sv('M 20 48 Q 50 40 80 48 Q 82 52 80 57 Q 50 66 20 57 Q 18 52 20 48 Z'), '3a0c1c')
    for i in range(6): x = 20 + i * 10; c.b(B(x + .4, 34 - (2.5 - abs(i - 2.5)) * 1.6, 9.4, 16, 3), 'fffdf4', 'd8d4c0', w=1.4, sh=(1, 2)); c.b(B(x + .4, 54 + (2.5 - abs(i - 2.5)) * 1.6, 9.4, 15, 3), 'fffdf4', 'd8d4c0', w=1.4, sh=(1, 2))
@sym
def teacup(c): c.l(sv('M 74 42 Q 98 40 90 60 Q 84 70 70 68'), INK, 10); c.l(sv('M 74 42 Q 98 40 90 60 Q 84 70 70 68'), 'f4f1ea', 5); c.b(E(46, 88, 40, 7), 'e8eef4', 'aab8cc', w=3); c.b(sv('M 10 34 L 80 34 Q 80 78 56 84 L 34 84 Q 10 78 10 34 Z'), 'fbfaf4', 'c4cfe0'); c.b(E(45, 35, 34, 8), 'b8703a', '8a4a20', w=2.6, sh=None); c.f(E(38, 34, 14, 3), 'e0a060', .7); c.b(star(45, 60, 11, 6, .5), '4a8fd6', '1f4f9c', w=1.6, sh=None); c.f(E(45, 60, 3.4), 'ffd23c'); [c.l(sv('M %d 22 Q %d 14 %d 8 Q %d 2 %d -4' % (x, x - 7, x, x + 7, x)), 'ffffff', 3, .75) for x in (32, 48, 62)]
@sym
def ball(c): c.b(E(50, 50, 42), 'ff5a4c', '9c1838'); c.b(E(46, 46, 24), 'fffaf0', 'd8d2c8', w=1.6, sh=None); c.t('88', 46, 60, 37, INK, w=0, c2=INK); c.gloss(26, 26, 7, 4, -42)
@sym
def slipper(c): c.b(sv('M 6 66 Q 6 52 20 48 Q 40 24 66 34 Q 90 46 95 66 Q 95 82 80 84 L 18 84 Q 6 82 6 66 Z'), '5f8fd6', '2c4c94'); c.b(sv('M 42 44 Q 60 30 82 46 Q 78 62 60 62 Q 46 58 42 44 Z'), 'f0d8e0', 'c89ab0', w=2.4, sh=None); [c.b(E(x, y, 6), 'ffffff', 'd4dcec', w=1.8, sh=(1, 2)) for x, y in ((20, 50), (30, 43), (41, 47), (48, 57), (60, 63), (72, 60), (82, 50))]; c.f(B(8, 80, 84, 6, 3), '1c2c58'); c.b(E(24, 64, 7), 'ff7a9a', w=2, sh=None)
@sym
def moggy(c): c.b(P((18, 40), (18, 4), (44, 24)), 'f09a3c', 'c9661a'); c.b(P((82, 40), (82, 4), (56, 24)), 'f09a3c', 'c9661a'); c.b(E(50, 55, 40, 36), 'f7a848', 'c9661a'); [c.l(sv(s), '8f3f10', 3.4) for s in ('M 50 20 L 50 34', 'M 38 22 L 41 34', 'M 62 22 L 59 34', 'M 12 54 L 24 56', 'M 88 54 L 76 56')]; [(c.f(E(50 + q * 16, 52, 8, 8.6), INK), c.f(E(50 + q * 16, 52, 6.4, 7), 'c8f06a'), c.f(E(50 + q * 16, 52, 2.2, 6), INK), c.gloss(50 + q * 16 - 2, 49, 1.6, 1.6)) for q in (-1, 1)]; c.f(E(50, 70, 16, 12), 'fff0dc'); c.f(P((45, 63), (55, 63), (50, 69)), 'e0567a'); c.l(sv('M 50 69 Q 44 77 38 72'), INK, 2); c.l(sv('M 50 69 Q 56 77 62 72'), INK, 2); [c.l(sv(s), 'fff6e4', 1.5) for s in ('M 34 68 L 8 64', 'M 34 72 L 10 76', 'M 66 68 L 92 64', 'M 66 72 L 90 76')]
# ------------------------------------------------------------------ Diamond Geezer, Night Trawl
@sym
def diamond(c): c.f(star(50, 50, 49, 4, .3), 'ffffff', .5, 0, 2); gem('a8ecff', '3f9ae0', [(26, 16), (74, 16), (96, 42), (50, 94), (4, 42)])(c); c.f(star(76, 20, 12, 4, .22), 'ffffff')
@sym
def geezer(c):
    c.b(sv('M 14 98 Q 16 76 50 76 Q 84 76 86 98 Z'), '3a4a78', '1c2748'); c.b(P((38, 76), (62, 76), (50, 98)), 'fffaf0', 'd0d4e0', w=2, sh=None); c.b(P((46, 79), (54, 79), (56, 96), (50, 99), (44, 96)), 'e2342e', '8a1028', w=1.4, sh=None); c.b(E(50, 53, 25, 27), 'f4c09a', 'cf8460'); [c.b(E(50 + q * 26, 56, 5, 7), 'f0b48c', w=2.4, sh=None) for q in (-1, 1)]
    c.b(sv('M 24 40 Q 20 12 50 10 Q 80 12 76 40 Q 50 30 24 40 Z'), '7a6a58', '4a3c32'); c.b(sv('M 14 40 Q 50 24 78 38 Q 84 44 74 45 Q 46 34 16 47 Q 8 46 14 40 Z'), '5f5146', '3a2e28', w=2.6); [c.l(rot(P((30, 16 + i * 6), (70, 16 + i * 6)), -6), 'a89478', 1.2, .5) for i in range(4)]
    for q in (-1, 1): c.b(B(50 + q * 12 - 9, 48, 18, 12, 4), '20222e', '10121c', w=1.6, sh=None); c.gloss(50 + q * 12 - 3, 51.5, 3.4, 1.4, -20, .8)
    c.l(P((41, 51), (59, 51)), '20222e', 2.6); c.l(sv('M 40 69 Q 50 77 62 67'), INK, 2.4); c.f(P((53, 70.6), (57, 69.6), (57, 73), (54, 73.6)), 'ffd23c')
@sym
def horseshoe(c): p = cut(cut(sv('M 10 40 Q 10 6 50 6 Q 90 6 90 40 Q 90 70 76 94 L 58 88 Q 70 62 70 42 Q 70 26 50 26 Q 30 26 30 42 Q 30 62 42 88 L 24 94 Q 10 70 10 40 Z'), E(-9, -9, 1)), E(-9, -9, 1)); c.b(p, 'ffd23c', 'c9761a'); [c.f(E(x, y, 2.4), '7a3f0c') for x, y in ((20, 40), (24, 24), (38, 15), (62, 15), (76, 24), (80, 40), (78, 58), (22, 58), (28, 76), (72, 76))]
@sym
def clover(c): c.l(sv('M 50 52 Q 56 76 68 94'), INK, 8.6); c.l(sv('M 50 52 Q 56 76 68 94'), '2f8a4c', 4); [c.b(rot(sv('M 50 50 Q 24 44 28 24 Q 32 10 50 20 Q 68 10 72 24 Q 76 44 50 50 Z'), a), '4cc86a', '1c7a48', w=2.8, sh=(3, 3)) for a in (0, 90, 180, 270)]; [c.gloss(x, y, 3.4, 2, -30, .7) for x, y in ((40, 24), (74, 42), (22, 44), (44, 74))]
@sym
def skipper(c):
    c.b(sv('M 12 98 Q 16 74 50 74 Q 84 74 88 98 Z'), 'ffc62e', 'd98a14'); c.b(E(50, 54, 25, 26), 'f0b088', 'c9704e'); c.b(sv('M 25 54 Q 34 64 50 62 Q 66 64 75 54 Q 80 92 50 95 Q 20 92 25 54 Z'), 'f4f2ec', 'b8c2d0'); c.l(sv('M 40 72 Q 50 80 60 72'), 'a8384a', 3); [(c.f(E(50 + q * 10, 50, 4.6, 4.2), 'ffffff'), c.f(E(50 + q * 10, 50.6, 2.4), '1c4c7a'), c.l(P((50 + q * 4, 43), (50 + q * 17, 41)), 'e8e6de', 4)) for q in (-1, 1)]; c.b(E(50, 57, 5.4, 4.6), 'e88a6a', w=1.6, sh=None)
    c.b(sv('M 18 36 Q 22 6 50 6 Q 78 6 82 36 Z'), 'ffc62e', 'e0901a'); c.b(sv('M 6 38 Q 50 20 94 38 Q 92 46 84 45 Q 50 30 16 45 Q 8 46 6 38 Z'), 'ffd75a', 'd98a14', w=2.8); c.t('WILD', 50, 99, 23, 'ffe04a', w=3.4, c2='f08a1a')
@sym
def ring(c): c.b(cut(E(50, 50, 42), E(50, 50, 21)), 'fff6ea', 'd0c8c4'); d = cut(E(50, 50, 42), E(50, 50, 21)); c.c.save(); c.c.clipPath(d, True); [c.f(rot(P((50, 50), (36, -10), (64, -10)), a), 'e8384a', .97) for a in (45, 135, 225, 315)]; c.f(cut(d, mv(d, -5, -6)), '3a1030', .30); c.c.restore(); c.l(E(50, 50, 42), 'ffffff', 1, .4); c.gloss(28, 26, 7, 2.6, -45, .8)
@sym
def boat(c): c.b(B(30, 22, 34, 32, 3), 'fffaf0', 'cfd6de'); c.b(B(26, 16, 42, 9, 3), 'e2414c', '9c1838', w=2.6); [c.b(B(x, 31, 10, 11, 2), '7fd0ea', '3f8fc0', w=2, sh=None) for x in (35, 50)]; c.b(B(70, 8, 5, 44, 1), 'a87a48', w=2.4, sh=None); c.b(sv('M 4 50 L 96 50 Q 92 80 76 86 L 26 86 Q 10 76 4 50 Z'), '2f7fc4', '15407a'); c.l(sv('M 10 60 L 91 60'), 'fff6ea', 3); c.t('NAN II', 50, 77, 13, 'fff6ea', w=0); c.l(sv('M 2 90 Q 14 82 26 90 Q 38 98 50 90 Q 62 82 74 90 Q 86 98 98 90'), INK, 9); c.l(sv('M 2 90 Q 14 82 26 90 Q 38 98 50 90 Q 62 82 74 90 Q 86 98 98 90'), '9fe0f0', 4.6)
@sym
def net(c): p = sv('M 26 40 L 74 40 Q 84 74 50 96 Q 16 74 26 40 Z'); c.f(p, '4a8fb0', .35); c.c.save(); c.c.clipPath(p, True); [(c.l(P((x, 30), (x + 60, 100)), 'f0dca8', 2), c.l(P((x + 60, 30), (x, 100)), 'f0dca8', 2)) for x in range(-40, 90, 12)]; c.c.restore(); c.l(p, INK, 4); c.l(E(50, 40, 27, 8), INK, 9); c.l(E(50, 40, 27, 8), 'c9d2da', 4.4); c.l(P((72, 36), (92, 4)), INK, 10); c.l(P((72, 36), (92, 4)), 'b8743a', 5)
@sym
def bonus(c): c.f(star(50, 50, 49, 16, .78), 'ff5a9a', 1); c.f(star(50, 50, 49, 16, .78), INK, 1, 4); c.b(E(50, 50, 34), 'ffd23c', 'f07a1a', w=3); c.t('BONUS', 50, 60, 29, 'ffffff', w=3.6, c2='ffe6b0')
# ------------------------------------------------------------------ Take the Tin
@sym
def tin(c): c.b(sv('M 12 30 Q 50 20 88 30 L 88 78 Q 50 92 12 78 Z'), 'd9483f', '8a1c28'); c.b(E(50, 28, 38, 12), 'e8e2d0', 'a8a08c', w=3); c.l(E(50, 28, 30, 8), '8a8270', 1.8); c.f(sv('M 12 44 Q 50 58 88 44 L 88 66 Q 50 80 12 66 Z'), 'fff3d4', .95)
@sym
def blackhat(c): c.b(E(50, 78, 44, 12), '2a2c3a', '14151e'); c.b(sv('M 24 76 L 20 20 Q 50 10 80 20 L 76 76 Q 50 86 24 76 Z'), '343748', '191a26'); c.f(sv('M 23.4 62 Q 50 72 76.8 62 L 76 76 Q 50 86 24 76 Z'), 'e2342e'); c.b(E(50, 19, 30, 7), '3f4256', w=2.4, sh=None); c.gloss(32, 42, 2.6, 13, 3, .35)
# ------------------------------------------------------------------ the little screen: its own chunky pixels
PX = dict(rat=("....pp....pp....", "...pPPp..pPPp...", "...pPPpggpPPp...", "....pggggggp....", "...ggggggggggg..", "..ggkwggggkwggg.", "..ggkkggggkkggg.", ".gggggggggggggg.", ".GggggpkkpggggG.", "..GggggkkggggG..", "...GgwwwwwwgG...", "....GgwggwgG....", ".....GGGGGG...p.", "....gggggggg..p.", "...gg.gggg.ggp..", "................"),
 cheese=("................", "..........yyy...", ".......yyyyyyy..", "....yyyyyyyYYYY.", "..yyyyyyYYYYYYY.", ".yyyYYYYYYYYYYYo", ".YYYYYYYYYYYYYoo", ".yyyyyyyyyyyyyoo", ".yyyooyyyyyyyyoo", ".yyoOOoyyyyooyoo", ".yyoOOoyyyoOOooo", ".yyyooyyyyoOOooo", ".yyyyyyyooyooyoo", ".yyyyyyoOOoyyyo.", ".oooooooooooooo.", "................"),
 dice=("................", ".wwwwwwwwwwwww..", ".wwwwwwwwwwwwws.", ".wwrrwwwwwrrwws.", ".wwrrwwwwwrrwws.", ".wwwwwwwwwwwwws.", ".wwwwwwwwwwwwws.", ".wwwwwrrrwwwwws.", ".wwwwwrrrwwwwws.", ".wwwwwwwwwwwwws.", ".wwwwwwwwwwwwws.", ".wwrrwwwwwrrwws.", ".wwrrwwwwwrrwws.", ".wwwwwwwwwwwwws.", "..sssssssssssss.", "................"),
 bin=("......gggg......", "..GGGGGGGGGGGG..", ".GggggggggggggG.", "..GGGGGGGGGGGG..", "...ggGggGggGgG..", "...ggGggGggGgG..", "...ggGggGggGgG..", "...ggGggGggGgG..", "...ggGggGggGgG..", "...ggGggGggGgG..", "...ggGggGggGgG..", "...ggGggGggGgG..", "...ggGggGggGgG..", "...GGGGGGGGGGG..", "....GGGGGGGGG...", "................"),
 heart=("................", "..rrrr....rrrr..", ".rrrrrr..rrrrrr.", "rrwwrrrrrrrrrrRR", "rrwrrrrrrrrrrrRR", "rrrrrrrrrrrrrrRR", "rrrrrrrrrrrrrRRR", ".rrrrrrrrrrrrRR.", "..rrrrrrrrrrRR..", "...rrrrrrrrRR...", "....rrrrrrRR....", ".....rrrrRR.....", "......rrRR......", ".......RR.......", "................", "................"),
 bolt=("................", ".........yyyy...", "........yyyy....", ".......yyyy.....", "......yyyy......", ".....yyyyo......", "....yyyyyyyyy...", "...yyyyyyyyo....", "......yyyyo.....", ".....yyyyo......", "....yyyyo.......", "...yyyyo........", "...yyyo.........", "...yyo..........", "...oo...........", "................"))
PC = dict(p='ff8fa8', P='ffc0cc', g='a9b4c8', G='5f6c88', k='141826', w='fff8ea', y='ffd93c', Y='fff2a0', o='e0901a', O='8a4a10', r='ff4456', R='a8143a', s='b0a8c0')
def pix(n):
    def f(c):
        c.c.save(); c.c.translate(2, 2); c.c.scale(6, 6)
        for y, row in enumerate(PX[n]):
            for x, q in enumerate(row):
                if q != '.': c.c.drawRect(skia.Rect.MakeXYWH(x, y, 1.02, 1.02), skia.Paint(AntiAlias=False, Color4f=col(PC[q])))
        c.c.restore()
    return f
for n in PX: K['px_' + n] = pix(n)
if __name__ == '__main__':
    os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/../..'); FONT = {n: woff(n) for n in ('anton', 'barlow_xb')}; W, Q = 8, 192; ks = list(K); H = -(-len(ks) // W); A = skia.Surface(W * Q, H * Q); a = A.getCanvas()
    for i, k in enumerate(ks): c = C(Q); c.c.translate(5, 5); c.c.scale(.90, .90); K[k](c); a.drawImage(c.S.makeImageSnapshot(), i % W * Q, i // W * Q)
    im = A.makeImageSnapshot(); im.save('/tmp/sym.png', skia.kPNG); from PIL import Image
    o = Image.open('/tmp/sym.png'); o.save('assets/slots/sym.webp', quality=92, method=6); json.dump(dict(w=W, h=H, at={k: i for i, k in enumerate(ks)}), open('assets/slots/sym.json', 'w')); print(len(ks), 'symbols', os.path.getsize('assets/slots/sym.webp'))
    bg = Image.new('RGB', o.size, '#f0e8d4'); bg.paste(o, (0, 0), o); bg.save(sys.argv[1] if len(sys.argv) > 1 else '/tmp/sym.jpg')
