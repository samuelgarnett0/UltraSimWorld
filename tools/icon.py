"""Draws the app icon. Usage: python3 tools/icon.py path/to/Anton.ttf"""
import sys, math, random
from PIL import Image, ImageDraw, ImageFont
N, C, Y, P, T = '#0b1029', '#ff4f5e', '#ffe11a', '#f7f1e3', '#19d3c5'; S = 1296
def poly(d, p, c): d.polygon([(x * S, y * S) for x, y in p], fill=c)
def bg():
    im = Image.new('RGB', (S, S), C); d = ImageDraw.Draw(im); poly(d, [(0, 0), (.80, 0), (.36, 1), (0, 1)], N); poly(d, [(.80, 0), (.86, 0), (.42, 1), (.36, 1)], P); poly(d, [(.885, 0), (.90, 0), (.46, 1), (.445, 1)], Y)
    y = .52; r = 0
    while y < 1.02:
        x = .5 * (r % 2) * .05; rad = (y - .5) * .042
        while x < 1.02:
            d.ellipse([(x - rad) * S, (y - rad) * S, (x + rad) * S, (y + rad) * S], fill='#d93a4c' if x > .86 - y * .44 + .06 else '#1a2352') if abs(x - (.83 - y * .44)) > .075 else None; x += .05
        y += .043; r += 1
    return im
def fg():
    im = Image.new('RGBA', (S, S)); F = sys.argv[1]
    def card(ch, cx, cy, sz, ang, paper, ink, sh):
        f = ImageFont.truetype(F, int(sz * S)); b = f.getbbox(ch); w, h = b[2] - b[0], b[3] - b[1]; m = int(.032 * S); t = Image.new('RGBA', (w + m * 2, h + m * 2)); q = ImageDraw.Draw(t); random.seed(ord(ch)); j = lambda: random.randint(0, int(.014 * S))
        q.polygon([(j(), j()), (t.width - j(), j()), (t.width - j(), t.height - j()), (j(), t.height - j())], fill=paper); q.text((m - b[0], m - b[1]), ch, font=f, fill=ink); s = Image.new('RGBA', t.size, sh); s.putalpha(t.getchannel('A')); o = int(.018 * S)
        for lay, dx in ((s, o), (t, 0)): r = lay.rotate(ang, expand=True, resample=Image.BICUBIC); im.alpha_composite(r, (int(cx * S - r.width / 2) + dx, int(cy * S - r.height / 2) + dx))
    card('U', .345, .50, .30, 8, P, N, '#060817'); card('S', .525, .475, .27, -5, Y, N, '#060817'); card('W', .69, .53, .22, 7, N, P, C); return im
b, g = bg(), fg(); im = b.convert('RGBA'); im.alpha_composite(g); full = im.crop((int(S * .165), int(S * .165), int(S * .835), int(S * .835)))
full.resize((192, 192), Image.LANCZOS).save('assets/icon.png'); full.resize((512, 512), Image.LANCZOS).save('assets/icon_512.png'); b.resize((432, 432), Image.LANCZOS).save('assets/icon_bg.png'); g.resize((432, 432), Image.LANCZOS).save('assets/icon_fg.png')
