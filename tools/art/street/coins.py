"""The faces struck on the coins in the falls: a gull, a 2 and a 10, as bumps. python coins.py -> assets/slots/coins.png (RG slope, B height)"""
import math, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
N = 1024; FD = '/home/user/art/f2/ttf/'; F = lambda n, s: ImageFont.truetype(FD + n + '.ttf', s)
def ring(g, r, w, v): g.ellipse([N / 2 - r, N / 2 - r, N / 2 + r, N / 2 + r], outline=v, width=w)
def arc(im, t, r, a0, a1, f, v, flip=False):
    for i, ch in enumerate(t):
        a = math.radians(a0 + (a1 - a0) * (i + .5) / len(t)); q = Image.new('L', (160, 160), 0); ImageDraw.Draw(q).text((80, 80), ch, v, f, 'mm'); q = q.rotate(-math.degrees(a) + (180 if flip else 0), Image.BICUBIC); im.paste(v, (int(N / 2 + math.sin(a) * r - 80), int(N / 2 - math.cos(a) * r - 80)), q.point(lambda p: 255 if p > v / 2 else 0))
def blank(): im = Image.new('L', (N, N), 90); g = ImageDraw.Draw(im); g.ellipse([0, 0, N, N], fill=90); ring(g, 506, 44, 235); [g.ellipse([N / 2 + math.sin(a) * 440 - 9, N / 2 - math.cos(a) * 440 - 9, N / 2 + math.sin(a) * 440 + 9, N / 2 - math.cos(a) * 440 + 9], fill=170) for a in np.linspace(0, 2 * math.pi, 73)[:-1]]; return im, g
def gull():
    im, g = blank(); P = lambda l: [(N / 2 + x, N / 2 + y) for x, y in l]
    g.polygon(P([(-190, 300), (-170, 150), (-100, 60), (-110, -40), (-90, -140), (-20, -210), (70, -215), (140, -165), (165, -100), (265, -78), (300, -30), (275, 10), (225, -8), (160, 0), (130, 70), (150, 170), (190, 300)]), fill=185)
    g.polygon(P([(160, -98), (268, -78), (302, -28), (276, 12), (226, -10), (158, -4)]), fill=225); g.ellipse([N / 2 + 60, N / 2 - 140, N / 2 + 112, N / 2 - 88], fill=80); g.ellipse([N / 2 + 76, N / 2 - 126, N / 2 + 96, N / 2 - 106], fill=240)
    [g.line(P([(-150 + i * 60, 290), (-95 + i * 45, 170)]), 120, 12) for i in range(6)]; g.line(P([(-230, 312), (230, 312)]), 200, 12); arc(im, 'TUPPENNY FALLS', 372, -78, 78, F('bitter-800', 78), 200); return im
def num(n, t, c):
    im, g = blank(); f = F('bitter-800', 500 if n == '2' else 400); g.text((N / 2, N / 2 + 6), n, 205, f, 'mm'); ring(g, 300, 8, 150); arc(im, t, 372, -62, 62, F('bitter-800', 84), 200); arc(im, c, 372, 235, 125, F('bitter-800', 64), 190, True); return im
def bump(im):
    h = np.asarray(im.filter(ImageFilter.GaussianBlur(5)).resize((256, 256), Image.LANCZOS)).astype(float) / 255; gy, gx = np.gradient(h); k = 5.5; s = np.stack([.5 - gx * k, .5 - gy * k, h], -1); return Image.fromarray((np.clip(s, 0, 1) * 255).astype('u1'))
A = Image.new('RGB', (768, 256)); [A.paste(bump(q), (i * 256, 0)) for i, q in enumerate([gull(), num('2', 'TWO PENCE', 'WEYMOUTH'), num('10', 'TEN PENCE', 'WEYMOUTH')])]; A.save('../../../assets/slots/coins.png')
