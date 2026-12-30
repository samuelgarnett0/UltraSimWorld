"""Backdrops, glass and logos for the fruit machines. python slots_bg.py [preview.jpg]  -> assets/slots/bg_*.webp, logo_*.webp"""
import skia, math, sys, os, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import slots as S
from slots import sv, E, B, P, star, U, cut, mv, rot, col, mix, dk, lt, INK
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/../..'); S.FONT = {n: S.woff(n) for n in ('anton', 'barlow_xb')}
class D(S.C):
    def __init__(s, w, h): s.w, s.h = w, h; s.S = skia.Surface(w, h); s.c = s.S.getCanvas(); s.r = random.Random(4)
    def sky(s, *cs): n = len(cs); s.c.drawPaint(skia.Paint(Shader=skia.GradientShader.MakeLinear([skia.Point(0, 0), skia.Point(0, s.h)], [col(c).toColor() for c in cs], [i / (n - 1) for i in range(n)])))
    def glow(s, x, y, r, c, a=.6): s.c.drawCircle(x, y, r, skia.Paint(Shader=skia.GradientShader.MakeRadial(skia.Point(x, y), r, [col(c, a).toColor(), col(c, 0).toColor()])))
    def rays(s, x, y, c, a=.10, n=16, r=1400, off=0): [s.f(P((x, y), (x + r * math.cos(t), y + r * math.sin(t)), (x + r * math.cos(t + math.pi / n), y + r * math.sin(t + math.pi / n))), c, a) for t in (off + i * 2 * math.pi / n for i in range(n))]
    def dots(s, x0, y0, x1, y1, c, a, g=16, big=5.2, down=True): 
        y = y0; j = 0
        while y < y1:
            k = (y - y0) / (y1 - y0); k = k if down else 1 - k; [s.f(E(x + (j % 2) * g / 2, y, big * k), c, a) for x in range(int(x0), int(x1), g) if k > .06]; y += g * .86; j += 1
    def cloud(s, x, y, k, c, a=1.): s.f(U(E(x, y, 60 * k, 34 * k), E(x + 58 * k, y - 22 * k, 52 * k, 44 * k), E(x + 120 * k, y - 4 * k, 62 * k, 36 * k), B(x - 40 * k, y, 210 * k, 36 * k, 18 * k)), c, a)
    def waves(s, y, c, c2, amp=10, L=90, ph=0): 
        p = skia.Path(); p.moveTo(-20, s.h + 20); p.lineTo(-20, y); x = -20
        while x < s.w + L: p.quadTo(x + L / 4 + ph, y - amp, x + L / 2, y); p.quadTo(x + L * .75 + ph, y + amp, x + L, y); x += L
        p.lineTo(s.w + 40, s.h + 20); p.close(); s.g(p, c, c2); s.l(p, lt(c, .5), 3, .7)
    def sy(s, k, x, y, z, a=0): s.c.save(); s.c.translate(x, y); s.c.rotate(a); s.c.scale(z / 100, z / 100); s.c.translate(-50, -50); S.K[k](s); s.c.restore()
    def well(s, r=(100, 62, 1080, 632), c='0b1226', a=.72, rim='ffd76a'): p = B(*r, 26); s.f(p, INK, 1, 22); s.f(p, rim, 1, 13); s.f(p, lt(rim, .6), .9, 3); s.c.save(); s.c.clipPath(p, True); s.f(p, c, a); s.c.restore()
    def meter(s, c='0b1226'): [(s.f(B(x, 716, w, 72, 14), INK, 1, 10), s.f(B(x, 716, w, 72, 14), c, .96), s.f(B(x, 716, w, 72, 14), 'ffffff', .22, 2.4)) for x, w in ((100, 330), (462, 356), (850, 330))]
    def save(s, n, q=86):
        im = s.S.makeImageSnapshot(); im.save('/tmp/bg.png', skia.kPNG); from PIL import Image; o = Image.open('/tmp/bg.png'); o.load(); o.save('assets/slots/%s.webp' % n, quality=q, method=6); return o
def logo(n, tx, a, b, edge='ffffff', tilt=0, spark=None):
    d = D(1280, 200); d.sky('0b1226', '0b1226'); h = S_HUE[n]; d.sky(dk(h, .15), dk(h, .62)); d.rays(640, 240, lt(h, .4), .20, 22); d.dots(0, 90, 1280, 200, 'ffffff', .10, 14, 4)
    f = skia.Font(S.FONT['anton'], 100); w = f.measureText(tx); z = min(150, 150 * 860 / (w * 1.5)); f = skia.Font(S.FONT['anton'], z); x = 640 - f.measureText(tx) / 2; p = skia.Path(); y = 100 + z * .37
    for i, (g, px) in enumerate(zip(f.textToGlyphs(tx), f.getXPos(f.textToGlyphs(tx), x))): q = f.getPath(g); k = (px - 640) / 640; q and p.addPath(mv(q, px, y + tilt * k * k))
    d.f(mv(p, 7, 9), '05070f', .8, 24); d.f(p, INK, 1, 28); d.f(p, edge, 1, 15); d.f(p, INK, 1, 6); d.g(p, a, b); d.c.save(); d.c.clipPath(p, True); d.f(B(0, 0, 1280, y - z * .46), 'ffffff', .38); d.f(cut(p, mv(p, -4, -5)), dk(b, .4), .6); d.c.restore()
    for k, x_, a_ in (spark or []): d.sy(k, x_, 100, 170, a_)
    d.f(B(4, 4, 1272, 192, 10), lt(h, .5), .9, 6); d.save('logo_' + n)
S_HUE = dict(vpoker='1f3f9a', vroul='0f5a4a', vbj='14603f', keno='7a2a8a', bingo='c03a6a', quiz='1f5f8a', mackerel='b8242f', handbag='a82a6a', rat='1f7a5a', geezer='1d4f9c', gull='2f7fb8', trawl='1c4a6a', temple='0f6a78', smuggler='4a2a5c', locker='16405c', tins='8a1c28')
DIGI = [('vpoker', 'JACK THE LAD', 'ffffff', '9ad0ff', '1f3f9a', 8, [('lj', 120, -10), ('la', 1160, 10)]), ('vroul', 'THE NIGHT WHEEL', 'fff3a0', 'f0a020', '8a1c28', 0, [('ball', 110, 0), ('ball', 1170, 0)]), ('vbj', 'STICK OR TWIST', 'ffffff', 'ffd23c', '14603f', 10, [('lk', 110, -10), ('la', 1170, 10)]), ('keno', 'LUCKY LIFEBOAT', 'ffffff', 'ffb0f0', '7a2a8a', 12, [('ring', 105, 0), ('boat', 1175, 0)]), ('bingo', 'EYES DOWN', 'fff3a0', 'ff8ab0', 'c03a6a', 12, [('clover', 130, -8), ('horseshoe', 1150, 8)]), ('quiz', 'NOBODY LIKES A SMARTARSE', 'ffffff', 'ffd23c', '1f5f8a', 0, [('teacup', 96, -6), ('blackhat', 1184, 6)])]
def digi():
    for n, tx, a, b, e, t, sp in DIGI:
        logo(n, tx, a, b, e, t, sp); d = D(1280, 800); h = S_HUE[n]; d.sky(lt(h, .22), h, dk(h, .55)); d.rays(640, 380, lt(h, .5), .16, 26); d.glow(640, 60, 520, lt(h, .6), .45); d.dots(0, 0, 1280, 800, 'ffffff', .07, 18, 5); d.dots(0, 430, 1280, 800, '05070f', .26)
        [d.sy(k, x, y, 150, a_) for k, x, y, a_ in ((sp[0][0], 48, 190, -12), (sp[1][0], 1232, 190, 12), (sp[1][0], 48, 560, 10), (sp[0][0], 1232, 560, -10))]; d.well(a=.80); d.meter(); d.save('bg_' + n)
def beach(d):
    d.sky('3f9ad6', '9ad8ec', 'ffe8b8'); d.glow(980, 200, 420, 'fff6c8', .9); d.rays(980, 200, 'ffffff', .13); d.f(E(980, 200, 78), 'fff8d8'); [d.cloud(x, y, k, 'ffffff', .85) for x, y, k in ((80, 130, 1.1), (420, 70, .8), (1080, 90, .9), (700, 150, .6))]
    d.waves(420, '2f8fc0', '1f6f9c'); d.waves(470, '49b0cc', '2f86ac', 8, 130, 10); d.waves(560, 'f2d9a0', 'd8a864', 6, 420); d.b(B(-20, 372, 420, 16, 3), 'f4f1ea', w=4); [d.b(B(20 + i * 74, 386, 10, 96, 2), '8a6a4a', w=3) for i in range(5)]; d.b(sv('M 60 372 L 60 300 L 130 262 L 200 300 L 200 372 Z'), 'ff6a5a', 'b8283f', w=4); d.b(sv('M 210 372 L 210 318 L 340 318 L 340 372 Z'), 'fff3df', 'd8c2a4', w=4)
    d.dots(0, 560, 1280, 800, '8a5a20', .13); d.sy('parasol', 60, 610, 190, -12); d.sy('chipsbag', 1226, 640, 150, 14); [d.l(sv('M %d %d q' % (0, 0)) if 0 else sv('M %f %f Q %f %f %f %f Q %f %f %f %f' % (x - 26 * k, y - 8 * k, x - 12 * k, y - 16 * k, x, y, x + 12 * k, y - 16 * k, x + 26 * k, y - 8 * k)), '26324e', 5 * k) for x, y, k in ((300, 210, 1), (560, 250, .7), (820, 90, .9), (1180, 300, .8), (640, 40, .7))]
def night(d):
    d.sky('0a1636', '1c3a68', '3a7a98'); [d.f(E(d.r.random() * 1280, d.r.random() * 330, 1 + d.r.random() * 2), 'ffffff', .3 + d.r.random() * .6) for _ in range(130)]; d.glow(240, 150, 330, 'cfe6ff', .55); d.f(E(240, 150, 70), 'f6f2dc'); d.f(E(262, 138, 14), 'd8d0b0', .7); d.f(E(218, 172, 9), 'd8d0b0', .7)
    d.f(sv('M 860 400 L 1280 330 L 1280 480 L 820 480 Z'), '0c1a34'); d.b(B(1080, 200, 40, 150, 4), 'f4f1ea', 'a8b4c4', w=4); d.f(B(1080, 246, 40, 28), 'e2342e'); d.b(B(1070, 176, 60, 28, 6), '26324e', w=4); d.f(P((1070, 190), (300, 60), (300, 240)), 'fff3b8', .18); d.glow(1100, 188, 60, 'fff3b8', .95); d.waves(400, '1f5a80', '143f62'); d.waves(480, '1a4c74', '0f3254', 14, 170); d.waves(600, '123a60', '091e3a', 16, 230); d.sy('boat', 110, 460, 230, -6); d.f(E(240, 470, 90, 7), 'f6f2dc', .35); d.f(E(250, 500, 60, 5), 'f6f2dc', .3); d.dots(0, 520, 1280, 800, '000820', .25)
def sunk(d, deep=False):
    d.sky(*(('0f5a86', '0b3358', '061a34') if deep else ('2fc0c0', '127a8c', '08384e'))); [d.f(P((x, -20), (x + 90, -20), (x + 330, 800), (x + 60, 800)), 'd8fff6', .08) for x in (60, 330, 520, 860, 1080)]
    if not deep:
        for x in (20, 1160): d.b(B(x, 120, 100, 640, 6), 'c8bc98', '6a7a70', w=5, sh=(16, 0)); d.b(B(x - 20, 90, 140, 40, 6), 'e2d8b4', '8a9484', w=5); [d.l(P((x + 22 + i * 28, 140), (x + 22 + i * 28, 750)), '5a6a60', 5, .6) for i in range(3)]
        d.b(sv('M 120 80 L 1160 80 L 1160 40 L 640 -70 L 120 40 Z'), 'd8cca4', '8a947f', w=5); [d.sy('mask', x, 30, 70) for x in (340, 640, 940)]
    else: d.sy('ring', 60, 180, 130, 20); d.b(sv('M 900 800 L 940 520 Q 1100 420 1290 470 L 1290 800 Z'), '3f3040', '1c1626', w=5); [d.b(E(1010 + i * 100, 600, 26), '14304c', '3fb4c6', w=6) for i in range(3)]
    for x, h in ((40, 190), (90, 260), (1190, 230), (1240, 170), (150, 130), (1130, 120)): d.c.save(); d.l(sv('M %d 810 Q %d %d %d %d Q %d %d %d %d' % (x, x - 34, 810 - h * .3, x, 810 - h * .5, x + 34, 810 - h * .75, x + 4, 810 - h)), INK, 24); d.l(sv('M %d 810 Q %d %d %d %d Q %d %d %d %d' % (x, x - 34, 810 - h * .3, x, 810 - h * .5, x + 34, 810 - h * .75, x + 4, 810 - h)), '3fae7a' if not deep else '2a7a78', 15); d.c.restore()
    [d.l(E(d.r.random() * 1280, d.r.random() * 760, 4 + d.r.random() * 12), 'd8fff6', 2.6, .5) for _ in range(46)]; d.dots(0, 480, 1280, 800, '021020', .28)
def cave(d):
    d.sky('4a2a6a', '2a1a48', '120c26'); d.glow(640, 330, 520, 'ff9a5a', .55); d.f(sv('M 260 800 Q 220 340 640 250 Q 1060 340 1020 800 Z'), '2f6f9c'); d.c.save(); d.c.clipPath(sv('M 260 800 Q 220 340 640 250 Q 1060 340 1020 800 Z'), True); d.sky('1c2f66', '3f6fae', 'ffb87a'); d.f(E(640, 400, 60), 'fff0c0'); d.glow(640, 400, 220, 'fff0c0', .7); d.waves(600, '2f6f9c', '14406a'); d.sy('boat', 640, 590, 150); d.c.restore(); d.l(sv('M 260 800 Q 220 340 640 250 Q 1060 340 1020 800'), INK, 14)
    for x, h, w in ((40, 220, 60), (150, 130, 44), (270, 190, 50), (430, 100, 40), (860, 110, 40), (1010, 200, 54), (1130, 120, 42), (1240, 240, 60)): d.b(P((x - w, -10), (x + w, -10), (x + 6, h)), '5a3f78', '2a1a44', w=5, sh=(10, 0))
    d.sy('barrel', 70, 690, 200, -4); d.sy('barrel', 190, 730, 150, 6); d.sy('chest', 1190, 710, 210, 3); d.sy('lantern', 1120, 170, 120); d.dots(0, 500, 1280, 800, '080414', .30)
def skyline(d):
    d.sky('14245c', '2f4fa0', 'ff8f6a'); d.rays(640, 640, 'ffd08a', .13, 20); d.glow(640, 620, 560, 'ffc070', .7)
    for i in range(26): w = 40 + d.r.random() * 50; x = i * 52 - 20; h = 130 + d.r.random() * 330; d.f(B(x, 800 - h, w, h + 20, 2), ['16234f', '1c2c62', '101a3e'][i % 3]); [d.f(B(x + 8 + q % 3 * 14, 800 - h + 14 + q // 3 * 24, 7, 11), 'ffe08a', .75) for q in range(int(h / 24) * 3 - 3) if d.r.random() < .42]
    d.b(sv('M 60 800 L 60 330 L 110 230 L 160 330 L 160 800 Z'), '26357a', '141d48', w=5); d.b(E(110, 380, 36), 'fff6da', w=5, sh=None); d.l(P((110, 380), (110, 354)), INK, 5); d.l(P((110, 380), (128, 388)), INK, 5); d.dots(0, 440, 1280, 800, '060a20', .30); [d.f(star(x, y, r, 4, .2), 'ffffff', .8) for x, y, r in ((240, 90, 16), (1040, 60, 20), (1180, 170, 12), (420, 40, 10), (860, 120, 11))]
def studio(d):
    d.sky('5a0f24', 'a82038', '4a0c1c'); d.rays(640, 860, 'ffb060', .20, 24); [d.f(P((x, -10), (x + 60, -10), (x + dx + 230, 800), (x + dx - 110, 800)), 'fff0c0', .10) for x, dx in ((120, 120), (420, 60), (820, -60), (1100, -160))]
    for y in range(3): d.b(B(-20, 640 + y * 58, 1320, 60, 4), ['c93a4a', 'a82438', '861a2c'][y], w=4, sh=None); [d.f(E(20 + i * 44, 654 + y * 58, 5), 'ffe6a0', .95) for i in range(30)]
    [(d.b(B(x, 60, 18, 580, 4), '2c3346', w=3), d.f(E(x + 9, 60, 20), 'fff3c8')) for x in (30, 1232)]; d.dots(0, 420, 1280, 800, '1a0008', .28)
def glass(d, h, wins): # the old painted glass, clear where the reels are
    d.sky(lt(h, .06), dk(h, .52)); d.rays(640, 400, 'ffe0a0', .24, 26); d.dots(0, 0, 1280, 260, 'ffffff', .12, 15, 4.4, False); d.dots(0, 540, 1280, 800, '100010', .26, 15, 5)
    for x, y, w, hh in wins: r = B(x, y, w, hh, 12); d.f(r, INK, 1, 36); d.f(r, 'ffd76a', 1, 24); d.f(r, 'fff6c8', 1, 5); d.f(r, '8a5210', 1, 9); d.f(r, INK, 1, 4)
    q = skia.Paint(AntiAlias=True, BlendMode=skia.BlendMode.kClear); [d.c.drawPath(B(x, y, w, hh, 10), q) for x, y, w, hh in wins]
W3 = [(282, 180, 226, 440), (527, 180, 226, 440), (772, 180, 226, 440)]
def panel(d, x, y, w, h, c='0b1226', a=.88, rim='ffd76a'): p = B(x, y, w, h, 14); d.f(p, INK, 1, 11); d.f(p, c, a); d.f(p, rim, .95, 4)
if __name__ == '__main__':
    prev = []
    for n, f in (('gull', beach), ('trawl', night), ('temple', sunk), ('locker', lambda d: sunk(d, True)), ('smuggler', cave), ('geezer', skyline), ('tins', studio)):
        d = D(1280, 800); f(d)
        if n == 'geezer': d.well((330, 62, 620, 632))
        elif n != 'tins': d.well(a=.66 if n != 'gull' else .60, rim={'gull': 'ffd76a', 'trawl': '9fe0f0', 'temple': 'ffd76a', 'locker': '7fd0d8', 'smuggler': 'ffb45a'}[n])
        d.meter(); prev.append(d.save('bg_' + n))
    for n, sy in (('mackerel', ['fish', 'cherry', 'seven', 'bell']), ('handbag', ['handbag', 'moggy', 'teeth', 'teacup'])):
        d = D(1280, 800); glass(d, S_HUE[n], W3); panel(d, 26, 168, 208, 464); panel(d, 1046, 168, 208, 464); panel(d, 282, 26, 716, 104); d.meter(); [d.sy(k, x, y, z, a) for k, x, y, z, a in zip(sy, (128, 1152, 128, 1152), (84, 84, 676, 676), (150, 140, 0.01, 0.01), (-8, 8, 0, 0))]; prev.append(d.save('bg_' + n, 90))
    d = D(1280, 800); d.sky('cfc3a8', '9c9076'); d.f(B(90, 24, 1100, 676, 60), '5b554c', 1); d.f(B(110, 40, 1060, 644, 56), '2a2824', 1); d.g(B(140, 66, 1000, 592, 44), '0c2c22', '05140f'); d.meter(); d.dots(0, 0, 1280, 800, '5a5040', .10); prev.append(d.save('bg_rat'))
    for n, tx, a, b, e, t, sp in (('mackerel', 'REEL MACKEREL', 'fff3a0', 'ff9a1a', 'c8202c', 10, [('fish', 110, -8), ('fish', 1170, -8)]), ('handbag', "NAN'S HANDBAG", 'ffffff', 'ff9ac0', 'c02068', 12, [('handbag', 110, -8), ('moggy', 1170, 6)]), ('rat', 'RAT RUN', 'c8ff8a', '3fc06a', '0c4a3a', 0, [('px_rat', 150, 0), ('px_cheese', 1130, 0)]), ('geezer', 'DIAMOND GEEZER', 'ffffff', '8fd0ff', '1c5ac0', -8, [('diamond', 105, -8), ('geezer', 1175, 4)]), ('gull', 'GULLAGEDDON', 'fff08a', 'ff7a1a', 'b8202c', -14, [('gullboss', 110, -8), ('chipsbag', 1170, 10)]), ('trawl', 'NIGHT TRAWL', 'e8fbff', '6fc8f0', '0f4a80', 12, [('skipper', 110, -4), ('whopper', 1170, -10)]), ('temple', 'TEMPLE OF THE TIDES', 'fff6b0', 'f0a01a', '0c5a68', 0, [('mask', 90, -6), ('trident', 1190, 10)]), ('smuggler', "SMUGGLERS' RUN", 'ffe6a8', 'ff8a3a', '5a1c48', 10, [('captain', 110, -4), ('barrel', 1170, 6)]), ('locker', "DAVY'S LOCKER", 'd0fff4', '3fc0c0', '0c3a54', -8, [('chest', 110, -4), ('ring', 1170, 14)]), ('tins', 'TAKE THE TIN', 'ffffff', 'ffd23c', 'a01424', 10, [('tin', 115, -6), ('blackhat', 1165, 8)])): logo(n, tx, a, b, e, t, sp)
    digi()
    if len(sys.argv) > 1:
        from PIL import Image; m = Image.new('RGB', (1920, 1600), '#888'); [m.paste(p.convert('RGBA').resize((480, 300)), (i % 4 * 480, i // 4 * 300), p.convert('RGBA').resize((480, 300))) for i, p in enumerate(prev)]; [m.paste(Image.open('assets/slots/logo_%s.webp' % n).resize((640, 100)), (i % 3 * 640, 920 + i // 3 * 110)) for i, n in enumerate(S_HUE)]; m.save(sys.argv[1], quality=88)
    print(sum(os.path.getsize('assets/slots/' + f) for f in os.listdir('assets/slots')) // 1024, 'KB')
