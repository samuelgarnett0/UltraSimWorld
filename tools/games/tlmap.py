"""Paints Towerline's map and marks where the trees are too thick to walk. python tlmap.py. Same shapes as src/console/towerline.gd"""
import numpy as np, os
from PIL import Image, ImageFilter
H = 50.0; N = 1024; O = os.path.join(os.path.dirname(__file__), '../../assets/games/t/')
top = [(-34, 32), (-38, 20), (-38, -28), (-28, -38), (20, -38), (32, -34)]; mid = [(-32, 32), (32, -32)]; bot = [(-x, -y) for x, y in top][::-1]
camps = [(-26, 6), (-24, -10), (-6, 26), (10, 27)]; camps += [(-x, -y) for x, y in camps]; pits = [(-17, -20), (17, 20)]
ways = [((-34, 30), (-26, 6)), ((-26, 6), (-24, -10)), ((-24, -10), (-17, -20)), ((-26, 6), (-14, 10)), ((-24, -10), (-37, -14)), ((-30, 34), (-6, 26)), ((-6, 26), (10, 27)), ((10, 27), (17, 20)), ((-6, 26), (-9, 12)), ((10, 27), (14, 37))]
ways += [((-a[0], -a[1]), (-b[0], -b[1])) for a, b in ways]
def seg(X, Y, a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]; t = np.clip(((X - a[0]) * dx + (Y - a[1]) * dy) / (dx * dx + dy * dy), 0, 1); return np.hypot(X - a[0] - t * dx, Y - a[1] - t * dy)
def noise(n, c, seed):
    r = np.random.default_rng(seed); im = Image.fromarray((r.random((c, c)) * 255).astype('uint8')); return np.asarray(im.resize((n, n), Image.BICUBIC)).astype(float) / 255
def field(n):
    c = (np.arange(n) + .5) / n * 2 * H - H; X, Y = np.meshgrid(c, c); w = (noise(n, 40, 1) - .5) * 1.6 + (noise(n, 90, 2) - .5) * .8 if n > 200 else 0
    lane = np.min([seg(X, Y, l[i], l[i + 1]) for l in (top, mid, bot) for i in range(len(l) - 1)], 0) + w
    river = seg(X, Y, (-36, -36), (36, 36)) + w; way = np.min([seg(X, Y, a, b) for a, b in ways], 0) + w; camp = np.min([np.hypot(X - x, Y - y) for x, y in camps], 0) + w; pit = np.min([np.hypot(X - x, Y - y) for x, y in pits], 0) + w
    base = np.min([np.hypot(X - x, Y - y) for x, y in ((-37, 37), (37, -37))], 0); return X, Y, lane, river, way, camp, pit, base
X, Y, lane, river, way, camp, pit, base = field(100)
free = (lane < 4.4) | (river < 3.6) | (way < 2.3) | (camp < 4.6) | (pit < 5.4) | (base < 15.5); free &= (abs(X) < 46.5) & (abs(Y) < 46.5)
Image.fromarray(np.where(free, 0, 255).astype('uint8')).save(O + 'tl_solid.png')
X, Y, lane, river, way, camp, pit, base = field(N); s = lambda a, b, v: np.clip((v - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((v - a) / (b - a), 0, 1))
n1, n2, n3 = noise(N, 60, 3), noise(N, 220, 4), noise(N, 14, 5); side = np.clip((Y - X) / 40 * .5 + .5, 0, 1) # blue's end is leafy, red's end is autumn
def C(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
def mix(a, b, k): return a * (1 - k[..., None]) + b * k[..., None]
g = mix(mix(np.ones((N, N, 3)) * C('a8a04a'), C('5f9a4c'), s(.30, .62, side)), C('3f7a46'), n3 * .5); g = g * (1 + (n1[..., None] - .5) * .22 + (n2[..., None] - .5) * .14)
blade = noise(N, 512, 9); g += ((blade > .80) * 12.0)[..., None]
path = mix(np.ones((N, N, 3)) * C('c9a873'), C('a98455'), n1) * (1 + (n2[..., None] - .5) * .16); peb = noise(N, 380, 11); path += ((peb > .84) * 16.0 - (peb < .14) * 16.0)[..., None]
d = np.minimum(np.minimum(lane - 3.2, way - 1.3), np.minimum(camp - 3.4, base - 14)); im = mix(g, C('8d7a4a') * np.ones(3), 1 - s(.2, 1.5, d)); im = mix(im, path, 1 - s(-.4, .35, d))
wet = np.minimum(river - 2.9, pit - 4.4); im = mix(im, C('d8c48c'), 1 - s(.3, 1.1, wet)); water = mix(np.ones((N, N, 3)) * C('3f9fc0'), C('6fd0dc'), s(-2.4, .2, wet)); water += ((noise(N, 130, 7) > .74) * 14.0)[..., None]; im = mix(im, water, 1 - s(-.15, .25, wet)); im = mix(im, C('f2fbff'), np.exp(-(wet - .1) ** 2 / .02) * .75)
ford = 1 - s(3.0, 3.8, lane); im = mix(im, path * .95, ford * (1 - s(.4, 1.2, wet)) * .92) # where a lane crosses the river
for bx, by, c in ((-37, 37, '9fb6d8'), (37, -37, 'd8a49f')): # paved bases
    r = np.hypot(X - bx, Y - by); a = np.arctan2(Y - by, X - bx); ring = np.floor(r / 1.5); st = np.floor((a / (2 * np.pi) * np.maximum(ring, 1) * 5 + ring * .5)); e = np.minimum(np.abs(r / 1.5 - np.round(r / 1.5)), .5) < .045; q = ((ring * 7 + st * 13) % 5) / 5; f = a / (2 * np.pi) * np.maximum(ring, 1) * 5 + ring * .5; e |= np.abs(f - np.round(f)) < .045 * 1.5 / np.maximum(r, 1) * np.maximum(ring, 1) * .5
    t = (C(c) * (.88 + q[..., None] * .2)) * np.where(e, .74, 1.0)[..., None]; im = mix(im, t, 1 - s(12.6, 13.2, r)); im = mix(im, C('f4f0e2'), np.exp(-(r - 13) ** 2 / .05) * .8)
sol = np.asarray(Image.fromarray(np.where(free, 0, 255).astype('uint8')).resize((N, N), Image.BICUBIC).filter(ImageFilter.GaussianBlur(5))).astype(float) / 255; im = mix(im, im * np.array([.42, .52, .55]), s(.25, .8, sol) * .85)
Image.fromarray(np.clip(im, 0, 255).astype('uint8')).save(O + 'tl_map.png'); print(free.mean())
