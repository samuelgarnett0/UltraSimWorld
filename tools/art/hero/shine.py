"""The highlights in Aethel's hair: a ring of sharp slanted shards round the head, drawn like the ones on his design sheet. -> assets/hero/shine.png
Across: once round the head, face in the middle. Down: 64 degrees up to 8 degrees up. Half grey is the soft part of a shard, white its bright middle."""
import numpy as np; from PIL import Image, ImageDraw
W, H, K = 2048, 256, 4; E1, E0 = 64., 8.; rg = np.random.default_rng(11); im = Image.new('L', (W * K, H * K), 0); d = ImageDraw.Draw(im); X = lambda a: (a + 180) / 360 * W * K; Y = lambda e: (E1 - e) / (E1 - E0) * H * K
def torn(b, mid, n, big, v0=118, v1=255): # a torn strip: points up along the top, longer points down along the bottom, leaning
    st = [rg.uniform(2.0, 3.6) * big for _ in range(n)]; xs = np.r_[0, np.cumsum(st)]; top, bot = [], []
    for i in range(n):
        x0, x1 = xs[i], xs[i + 1]; sag = 1.8 * abs(i - (n - 1) / 2); u, dn = rg.uniform(3.5, 9.) * big, rg.uniform(4.5, 12.) * big; top += [(x0 + st[i] * .62, u - sag), (x1, -rg.uniform(.0, 1.5) - sag)]; bot += [(x0 + st[i] * .30, -dn - sag), (x0 + st[i] * .92, -rg.uniform(1.5, 3.2) - sag)]
    P = np.array([(0, -.5)] + top + bot[::-1]); P[:, 0] += P[:, 1] * .16; c = P.mean(0); Q = (P - c) * [.80, .58] + c + [.25, .5]
    for q, v in ((P, v0), (Q, v1)):
        for o in (-360, 0, 360): d.polygon([(X(b + x + o), Y(mid + y)) for x, y in q], fill=v)
    return xs[-1]
a = -180.
while a < 180:
    f = np.cos(np.radians(a)); n = int(rg.integers(2, 5)); big = rg.uniform(.75, 1.2) * (1. if f > -.2 else .8); a += torn(a, 37 + 4.5 * f + rg.uniform(-3, 3), n, big, 118 if f > -.3 else 80, 255 if f > -.3 else 118) + rg.uniform(3., 10.) * (1.8 if rg.uniform() < .25 else 1.)
im.resize((W, H), Image.LANCZOS).save('/home/user/ultrasimworld/assets/hero/shine.png'); im.resize((W, H), Image.LANCZOS).save('/home/user/art/out/shine.png')
