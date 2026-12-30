"""The house deck, chips, dice faces and the table cloths' printing for the casino. python cards.py [preview] -> assets/slots/cards.webp (14 x 4, 200 x 280 each; column 13: back, back, joker, blank), chips.webp"""
import skia, math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import slots as S
from slots import sv, E, B, P, star, U, cut, mv, rot, col, mix, dk, lt, INK
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/../..'); S.FONT = {n: S.woff(n) for n in ('anton', 'barlow_xb')}
W, H = 200, 280; RED = 'd8263c'; BLK = '16204a'; PAP = 'fbf6ea'
class D(S.C):
    def __init__(s, w, h): s.S = skia.Surface(w, h); s.c = s.S.getCanvas()
def suit(i, x, y, k): # hearts, diamonds, spades, clubs, about 2k tall
    m = lambda p: mv(p, x, y, k / 50)
    if i == 0: return m(sv('M 0 46 C -62 4 -50 -46 -22 -44 C -8 -43 0 -30 0 -22 C 0 -30 8 -43 22 -44 C 50 -46 62 4 0 46 Z'))
    if i == 1: return m(sv('M 0 -50 Q 14 -18 38 0 Q 14 18 0 50 Q -14 18 -38 0 Q -14 -18 0 -50 Z'))
    if i == 2: return m(U(sv('M 0 -50 C 8 -30 46 -10 46 14 C 46 36 14 38 0 18 C -14 38 -46 36 -46 14 C -46 -10 -8 -30 0 -50 Z'), sv('M -4 10 L 4 10 Q 6 38 20 46 L -20 46 Q -6 38 -4 10 Z')))
    return m(U(E(0, -24, 21), E(-24, 8, 21), E(24, 8, 21), P((-9, -14), (9, -14), (12, 14), (-12, 14)), sv('M -5 6 L 5 6 Q 7 38 20 46 L -20 46 Q -7 38 -5 6 Z')))
def pip(d, i, x, y, k, flip=False): p = suit(i, x, y, k); p = rot(p, 180, x, y) if flip else p; c = RED if i < 2 else BLK; d.f(p, c); d.c.save(); d.c.clipPath(p, True); d.f(cut(p, mv(p, -k * .10, -k * .10)), dk(c, .4), .8); d.f(mv(p, k * .06, k * .08), lt(c, .5), .5, k * .07); d.c.restore()
def card(d, x, y, face=PAP): d.c.save(); d.c.translate(x, y); p = B(3, 3, W - 6, H - 6, 17); d.f(p, INK, 1, 5); d.f(p, face); d.c.clipPath(p, True)
L = {1: 'A', 11: 'J', 12: 'Q', 13: 'K'}
AT = {2: [(.5, 0), (.5, 1)], 3: [(.5, 0), (.5, .5), (.5, 1)], 4: [(0, 0), (1, 0), (0, 1), (1, 1)], 5: [(0, 0), (1, 0), (.5, .5), (0, 1), (1, 1)], 6: [(0, 0), (1, 0), (0, .5), (1, .5), (0, 1), (1, 1)], 7: [(0, 0), (1, 0), (.5, .25), (0, .5), (1, .5), (0, 1), (1, 1)], 8: [(0, 0), (1, 0), (.5, .25), (0, .5), (1, .5), (.5, .75), (0, 1), (1, 1)], 9: [(0, 0), (1, 0), (0, .333), (1, .333), (.5, .5), (0, .667), (1, .667), (0, 1), (1, 1)], 10: [(0, 0), (1, 0), (.5, .167), (0, .333), (1, .333), (0, .667), (1, .667), (.5, .833), (0, 1), (1, 1)]}
def court(d, r, s): # a head and shoulders, then the same the other way up, cut on the slant
    main = RED if s < 2 else '2c4fb0'; alt = 'ffc93c'; skin = ['f2c6a0', 'c98a5e', 'e8b48c', '8a5a3c'][s]; hair = ['6b3a22', '1c1a26', 'd8a24a', 'e8e6ea'][s] if r != 13 else ['e8e6ea', '6b3a22', '1c1a26', 'b8562a'][s]; X = 100
    d.c.save(); d.c.clipPath(P((34, 34), (166, 34), (166, 116), (34, 164)), True); d.c.drawRect(skia.Rect.MakeXYWH(30, 30, 140, 140), skia.Paint(Color4f=col(lt(main, .84)))); [d.f(P((X, 92), (X + 200 * math.cos(a), 92 + 200 * math.sin(a)), (X + 200 * math.cos(a + .13), 92 + 200 * math.sin(a + .13))), main, .16) for a in (i * .262 for i in range(24))]
    if r == 12: d.b(sv('M 66 74 Q 62 38 100 38 Q 138 38 134 74 Q 142 108 136 134 L 64 134 Q 58 108 66 74 Z'), hair, dk(hair, .3), w=2.8)
    d.b(sv('M 30 176 Q 34 122 78 118 L 122 118 Q 166 122 170 176 Z'), main, dk(main, .3), w=3); d.b(sv('M 80 118 L 100 158 L 120 118 L 112 110 L 88 110 Z'), 'fff6e4', 'd8d0ce', w=2.6, sh=(2, 2)); [d.b(E(x, 134, 12, 6), alt, w=2.4, sh=(2, 2)) for x in (52, 148)] if r != 11 else [d.l(sv('M 62 122 L 84 164'), 'fff6e4', 5), d.l(sv('M 138 122 L 116 164'), 'fff6e4', 5)]
    d.b(B(88, 98, 24, 24, 8), dk(skin, .16), w=2.6, sh=None); face = sv('M 74 74 Q 74 54 100 54 Q 126 54 126 74 Q 127 96 113 107 Q 100 116 87 107 Q 73 96 74 74 Z'); d.b(face, skin, dk(skin, .12), w=2.8, sh=(5, 3))
    for q in (-1, 1): d.b(E(X + q * 12, 82, 5.4, 6.4), 'ffffff', w=1.8, sh=None, rim=False); d.f(E(X + q * 12 + .8, 82.6, 3.0, 4.2), dk(main, .3)); d.f(E(X + q * 12 - .4, 80.6, 1.2), 'ffffff'); d.l(sv('M %f 75.4 Q %f 72 %f 75.8' % (X + q * 5, X + q * 12, X + q * 19)), INK, 2.8); d.l(sv('M %f 69 Q %f 65.4 %f 67.6' % (X + q * 5.4, X + q * 12, X + q * 19)), dk(hair, .45), 2.8)
    d.l(sv('M 99 86 Q 97 93 101 94'), dk(skin, .5), 2)
    if r == 13: # a beard, a crown with anchors in it
        d.b(sv('M 74 84 Q 76 98 86 97 Q 100 90 114 97 Q 124 98 126 84 Q 130 116 114 128 Q 100 140 86 128 Q 70 116 74 84 Z'), hair, dk(hair, .3), w=2.6, sh=(4, 3)); d.l(sv('M 92 103 Q 100 107 108 103'), INK, 2.4); d.b(sv('M 70 66 L 64 34 L 82 48 L 100 28 L 118 48 L 136 34 L 130 66 Q 100 56 70 66 Z'), alt, 'd98a14', w=3); [d.b(E(x, y, 3.8), main, w=1.8, sh=None) for x, y in ((84, 55), (100, 52), (116, 55))]
    elif r == 12: d.l(sv('M 92 101 Q 100 106 108 101'), RED, 3.4); d.b(sv('M 72 78 Q 72 50 100 50 Q 128 50 128 78 Q 122 62 104 60 Q 84 62 72 78 Z'), hair, dk(hair, .25), w=2.6, sh=(3, 3)); d.b(sv('M 76 52 L 72 36 L 86 43 L 100 30 L 114 43 L 128 36 L 124 52 Q 100 44 76 52 Z'), alt, 'd98a14', w=2.8, sh=(3, 3)); [d.b(E(x, 104, 3.4), 'fff6e4', w=1.6, sh=None) for x in (72, 128)]
    else: d.l(sv('M 92 101 Q 101 105 109 99'), INK, 2.6); d.b(sv('M 72 80 Q 70 58 86 54 Q 120 50 128 64 Q 130 74 127 80 Q 122 66 110 67 Q 96 70 84 66 Q 76 70 72 80 Z'), hair, dk(hair, .25), w=2.6, sh=(3, 3)); d.b(sv('M 68 60 Q 64 40 100 36 Q 136 40 132 60 Q 100 50 68 60 Z'), 'fff6e4', 'c8d0dc', w=2.8); d.l(sv('M 68 58 Q 100 48 132 58'), main, 5)
    d.c.restore()
def face(d, r, s):
    c = RED if s < 2 else BLK; tx = L.get(r, str(r))
    if r == 1: d.f(E(100, 140, 62), lt(c, .86)); [d.f(P((100, 140), (100 + 62 * math.cos(a), 140 + 62 * math.sin(a)), (100 + 62 * math.cos(a + .2), 140 + 62 * math.sin(a + .2))), c, .13) for a in (i * .3927 for i in range(16))]; pip(d, s, 100, 140, 46)
    elif r < 11: [pip(d, s, 74 + a * 56, 60 + b * 160, 18 if r > 6 else 21, b > .5) for a, b in AT[r]]
    else:
        court(d, r, s); d.c.save(); d.c.rotate(180, 100, 140); court(d, r, s); d.c.restore(); d.l(P((34, 164), (166, 116)), INK, 3.4); d.l(P((34, 164), (166, 116)), 'ffc93c', 1.4); d.l(B(34, 34, 132, 212, 5), c, 3)
    for q in (0, 1):
        d.c.save(); q and d.c.rotate(180, 100, 140); z = 50 if r < 11 else 40; d.t(tx, 26 if r < 11 else 22, 54 if r < 11 else 46, z if tx != '10' else 38, c, w=0, c2=c); pip(d, s, 26 if r < 11 else 20, 76 if r < 11 else 64, 14 if r < 11 else 11); d.c.restore()
def back(d, a, b):
    d.f(B(12, 12, 176, 256, 11), a); d.c.save(); d.c.clipPath(B(12, 12, 176, 256, 11), True)
    for j in range(16):
        for i in range(8): x = i * 28 + (j % 2) * 14 - 4; y = j * 18 + 10; [d.f(E(x, y, r), c) for r, c in ((14, b), (11.4, a), (7.6, b), (4.4, a))]
    d.c.restore(); d.b(E(100, 140, 40, 46), a, dk(a, .3), w=4); d.l(E(100, 140, 34, 40), 'ffc93c', 2.4); d.c.save(); d.c.translate(64, 102); d.c.scale(.72, .72); S.K['gullboss'](Q(d)); d.c.restore() if 0 else d.c.restore(); d.l(B(12, 12, 176, 256, 11), 'ffc93c', 3)
class Q(S.C):
    def __init__(s, d): s.S = d.S; s.c = d.c
    def t(s, *a, **k): return skia.Path() # no lettering on it here
if __name__ == '__main__':
    d = D(14 * W, 4 * H)
    for s in range(4):
        for r in range(1, 14): card(d, (r - 1) * W, s * H); face(d, r, s); d.c.restore()
    for i, (a, b) in enumerate((('a81f34', 'd8485a'), ('1c4a8a', '3f7ac0'))): card(d, 13 * W, i * H); back(d, a, b); d.c.restore()
    for i in (2, 3): card(d, 13 * W, i * H, PAP if i == 2 else 'f2d23c'); d.c.restore()
    from PIL import Image; d.S.makeImageSnapshot().save('/tmp/cards.png', skia.kPNG); im = Image.open('/tmp/cards.png'); im.load(); im.save('assets/slots/cards.webp', quality=88, method=6)
    d = D(9 * 160, 160)
    for i, (v, c, e) in enumerate(((1, 'eef2f6', '2f6fc4'), (5, 'd8323c', 'fff6e4'), (10, '2f6fc4', 'fff6e4'), (25, '2f9c5a', 'fff6e4'), (100, '242838', 'ffd23c'), (500, '7a3fb0', 'fff6e4'), (1000, 'f0b020', '3a1a10'), (5000, 'e8f4f0', 'c8203c'), (25000, '101420', '4fd6c6'))):
        X = i * 160 + 80; d.f(E(X, 80, 78), INK); d.g(E(X, 80, 75), lt(c, .1), dk(c, .16)); d.c.save(); d.c.clipPath(E(X, 80, 75), True); [d.f(rot(B(X - 11, 0, 22, 24), a, X, 80), e) for a in range(0, 360, 45)]; d.c.restore(); d.l(E(X, 80, 51), INK, 6); d.f(E(X, 80, 49), 'fff6e4' if v != 1 else 'dfe8f2'); d.l(E(X, 80, 42), c if v != 1 else e, 3); d.t(str(v) if v < 1000 else '%dK' % (v // 1000), X, 97 if v < 100 else 94, 46 if v < 100 else 36, INK, w=0, c2=INK)
    d.S.makeImageSnapshot().save('/tmp/chips.png', skia.kPNG); im2 = Image.open('/tmp/chips.png'); im2.load(); im2.save('assets/slots/chips.webp', quality=88, method=6)
    if len(sys.argv) > 1: m = Image.new('RGB', (1820, 860), '#1f6a4a'); a = im.crop((0, 0, 2800, 1120)).resize((1820, 728)); m.paste(a, (0, 0), a); b = im2.resize((910, 130)); m.paste(b, (0, 730), b); m.save(sys.argv[1], quality=90)
    print([os.path.getsize('assets/slots/%s.webp' % n) // 1024 for n in ('cards', 'chips')], 'KB')
    # the wheel: thirty-seven pockets, seen from above
    WH = [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]; RD = {1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36}
    d = D(1024, 1024); O = 512; arc = lambda r, a, b, r2: P(*([(O + r * math.sin(a + (b - a) * i / 6), O - r * math.cos(a + (b - a) * i / 6)) for i in range(7)] + [(O + r2 * math.sin(b - (b - a) * i / 6), O - r2 * math.cos(b - (b - a) * i / 6)) for i in range(7)]))
    d.f(E(O, O, 508), INK); d.g(E(O, O, 500), 'ffd76a', 'b87414'); st = 2 * math.pi / 37
    for i, n in enumerate(WH):
        a = (i - .5) * st; c = '1f9a55' if n == 0 else ('d3253f' if n in RD else '1a1c2c'); d.f(arc(484, a, a + st, 380), c); d.f(arc(376, a, a + st, 280), dk(c, .45)); d.f(arc(300, a, a + st, 280), dk(c, .7)); d.c.save(); d.c.rotate(math.degrees(i * st), O, O); d.t(str(n), O, 82, 50, 'fff6e4', w=0, c2='fff6e4'); d.c.restore()
    for i in range(37): a = (i - .5) * st; d.l(P((O + 280 * math.sin(a), O - 280 * math.cos(a)), (O + 486 * math.sin(a), O - 486 * math.cos(a))), 'ffd76a', 5)
    d.l(E(O, O, 378), 'ffd76a', 7); d.l(E(O, O, 484), 'fff0b0', 5); d.f(E(O, O, 282), INK); d.g(E(O, O, 276), '9a5a2c', '5a2c14'); [d.f(P((O, O), (O + 276 * math.sin(i * math.pi / 4), O - 276 * math.cos(i * math.pi / 4)), (O + 276 * math.sin((i + 1) * math.pi / 4), O - 276 * math.cos((i + 1) * math.pi / 4))), 'ffd9a0' if i % 2 else '2a1008', .16) for i in range(8)]; d.l(E(O, O, 268), 'ffd76a', 4)
    d.S.makeImageSnapshot().save('/tmp/wheel.png', skia.kPNG); w = Image.open('/tmp/wheel.png'); w.load(); w.save('assets/slots/wheel.webp', quality=88, method=6)
