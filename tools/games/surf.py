"""Paints the walls and floors for the video games: small tiles that repeat. python surf.py"""
import numpy as np, os
from PIL import Image, ImageFilter
N = 256; O = os.path.join(os.path.dirname(__file__), '../../assets/games/t/sf_'); Y, X = np.mgrid[0:N, 0:N]
def noise(c, seed, n=N): # wraps round at the edges
    r = np.random.default_rng(seed).random((c, c)); g = np.pad(r, 2, mode='wrap'); s = n // c; im = Image.fromarray((g * 255).astype('uint8')).resize(((c + 4) * s, (c + 4) * s), Image.BICUBIC); return np.asarray(im).astype(float)[2 * s:2 * s + n, 2 * s:2 * s + n] / 255 - .5
def C(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
def save(n, a): Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(O + n + '.png', optimize=True)
def base(h, *l): return np.ones((N, N, 3)) * C(h) * (1 + sum(noise(c, i + c) * k for i, (c, k) in enumerate(l)))[..., None]
def dark(a, m, k): return a * (1 - np.clip(m, 0, 1)[..., None] * k)
a = base('b8b6ae', (4, .16), (16, .12), (64, .10), (128, .10)); a = dark(a, (X % 128 < 2) | (Y % 128 < 2), .28); a = dark(a, ((X % 128 - 12) ** 2 + (Y % 128 - 12) ** 2 < 9) | ((X % 128 - 116) ** 2 + (Y % 128 - 12) ** 2 < 9), .4); save('concrete', a)
a = base('6f7278', (4, .12), (32, .14), (128, .26)); cr = np.abs(noise(8, 3) + noise(32, 4) * .4) < .012; save('road', dark(a, cr, .35))
row = Y // 16; off = (X + (row % 2) * 16) % 32; mort = (Y % 16 < 2) | (off < 2); r = np.random.default_rng(5).random((16, 9)); br = r[row, ((X + (row % 2) * 16) // 32) % 8]; a = np.ones((N, N, 3)) * C('a8593f') * (.80 + br * .38)[..., None] * (1 + noise(64, 6) * .22 + noise(8, 9) * .14)[..., None]; a[mort] = (C('b8a894') * (1 + noise(64, 7)[mort] * .2)[:, None]); save('brick', a)
w = np.sin(X / 32 * 2 * np.pi); a = np.ones((N, N, 3)) * 214 * (1 + np.sign(w) * np.abs(w) ** .3 * .13 + noise(8, 2) * .06)[..., None]; a = dark(a, (Y < 6) | (Y > 249), .3); rust = np.clip(noise(8, 11) + noise(32, 12) * .7 - .34, 0, 1) * 4; a = a * (1 - np.clip(rust, 0, 1)[..., None] * .55) + C('8a5230') * np.clip(rust, 0, 1)[..., None] * .55; save('box', a)
pl = X // 32; r = np.random.default_rng(8).random(8); a = np.ones((N, N, 3)) * C('b88a5a') * (.84 + r[pl] * .28 + np.sin((Y + r[pl] * 900) / 9 + noise(8, 13) * 14) * .04 + noise(64, 14) * .12)[..., None]; a = dark(a, X % 32 < 2, .5); a = dark(a, ((X % 32 - 16) ** 2 + (Y % 128 - 10) ** 2 < 7), .5); save('wood', a)
a = base('5f9148', (4, .2), (32, .26), (128, .36)); save('grass', a)
a = base('d8c090', (8, .14), (64, .10), (128, .16)); save('sand', a)
a = base('e6dfd0', (4, .10), (16, .06), (128, .05)); save('plaster', dark(a, (Y > 236), .12))
row = Y // 21; off = (X + (row % 2) * 16) % 32; a = np.ones((N, N, 3)) * C('8f4a3a') * (.8 + (Y % 21) / 21 * .3 + noise(32, 15) * .2)[..., None]; save('tiles', dark(a, (off < 2) | (Y % 21 < 2), .4))
a = base('8d949c', (8, .1), (128, .06)); dg = ((X + Y) % 32 < 5) & ((X // 16 + Y // 16) % 2 == 0) | ((X - Y) % 32 < 5) & ((X // 16 + Y // 16) % 2 == 1); a = a * (1 + dg * .16)[..., None]; save('plate', dark(a, (X % 128 < 2) | (Y % 128 < 2), .4))
a = base('eef3f8', (8, .06), (64, .05), (128, .05)); save('snow', a)
k = ((X // 32 + Y // 32) % 2) * .22; a = np.ones((N, N, 3)) * 200 * (1 - k)[..., None]; save('grid', a)
m = [Image.open(O + n + '.png') for n in 'concrete road brick box wood grass sand plaster tiles plate snow grid'.split()]; s = Image.new('RGB', (6 * 256, 512)); [s.paste(q, (i % 6 * 256, i // 6 * 256)) for i, q in enumerate(m)]; s.save('/tmp/claude-0/s/214582476751/scratchpad/m.jpg')
