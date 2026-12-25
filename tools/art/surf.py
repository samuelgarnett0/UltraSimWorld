"""Painted, tiling surface textures: R = tone (128 plain), G/B = slope across/up, for crisp cel relief. python surf.py"""
import numpy as np; from PIL import Image; from scipy.ndimage import gaussian_filter as gf, map_coordinates
N = 1024; g = np.random.default_rng(11); Y, X = np.mgrid[0:N, 0:N] / N
def noise(f, seed, oct=4, sx=1, sy=1):
    r = np.random.default_rng(seed); o = np.zeros((N, N)); a = 1
    for k in range(oct):
        fx, fy = int(f * sx * 2 ** k), int(f * sy * 2 ** k); q = r.random((max(1, fy), max(1, fx))); q = np.pad(q, ((0, 1), (0, 1)), 'wrap'); u, v = X * q.shape[1:][0] - X, Y * q.shape[0] - Y; u, v = X * (q.shape[1] - 1), Y * (q.shape[0] - 1); i, j = v.astype(int), u.astype(int); a1, b1 = v - i, u - j; a1, b1 = a1 * a1 * (3 - 2 * a1), b1 * b1 * (3 - 2 * b1); i2, j2 = i + 1, j + 1; o += a * (q[i, j] * (1 - a1) * (1 - b1) + q[i2, j] * a1 * (1 - b1) + q[i, j2] * (1 - a1) * b1 + q[i2, j2] * a1 * b1); a *= .5
    o -= o.min(); return o / o.max()
wob = lambda d, f, seed, amt: map_coordinates(d, [(Y * N + (noise(f, seed) - .5) * amt) % N, (X * N + (noise(f, seed + 1) - .5) * amt) % N], order=1, mode='wrap')
blur = lambda d, s: gf(d, s, mode='wrap')
step = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((x - a) / (b - a), 0, 1))
def post(h, tone, k): # height -> slopes; tone gets painted light on top edges, ink in the gaps
    dx = (np.roll(h, 1, 1) - np.roll(h, -1, 1)) * k; dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k * -1
    return np.stack([np.clip(tone, 0, 1), np.clip(.5 + dx, 0, 1), np.clip(.5 + dy, 0, 1)], -1)
def cells(nx, ny, off=.5, gap=.05, seed=1, jit=0, rnd=.02): # courses of blocks; returns inside mask, id noise, local coords
    v = Y * ny; r = np.floor(v); u = X * nx + off * (r % 2); q = np.random.default_rng(seed); id_ = q.random((ny, nx))[r.astype(int) % ny, np.floor(u).astype(int) % nx]; fu, fv = u % 1, v % 1; asp = (1 / nx) / (1 / ny); du = np.minimum(fu, 1 - fu) * asp; dv = np.minimum(fv, 1 - fv); d = np.minimum(du, dv); return d, id_, fu, fv
def brick():
    d, i, fu, fv = cells(4, 12, gap=.1, seed=3); d = wob(d, 24, 5, 7); m = step(.05, .11, d); h = blur(m, 2.2) + noise(40, 2) * .10; t = .5 + (np.round(i * 4) / 4 - .5) * .26 + (i > .93) * -.15 + (noise(18, 9) - .5) * .12; t = t + (fv < .22) * .07 * m; t = t * m + .74 * (1 - m); return post(h, t, 1.3)
def render():
    n = noise(5, 21, 5); b = noise(3, 23, 3, 1, .4); h = blur(noise(60, 22, 3), 1) * .30 + n * .2; t = .5 + (np.round(n * 5) / 5 - .5) * .09; cr = np.abs(noise(4, 28, 5) - .5); c = step(.006, .001, cr) * step(.55, .7, noise(2, 29)); return post(h - c * .3, t - c * .22, .9)
def vor(n, seed, jit=.8):
    r = np.random.default_rng(seed); p = np.stack(np.meshgrid(np.arange(n), np.arange(n)), -1).reshape(-1, 2) + .5 + (r.random((n * n, 2)) - .5) * jit; p = p / n; al = np.concatenate([p + [a, b] for a in (-1, 0, 1) for b in (-1, 0, 1)]); ids = np.tile(np.arange(n * n), 9); from scipy.spatial import cKDTree; d, i = cKDTree(al).query(np.c_[X.ravel(), Y.ravel()], 2); return (d[:, 1] - d[:, 0]).reshape(N, N) * n, r.random(n * n)[ids[i[:, 0]]].reshape(N, N), al, i[:, 0].reshape(N, N)
def rubble():
    d, i, _, _ = vor(7, 31); d = wob(d, 16, 33, 10); m = step(.06, .16, d); h = np.minimum(d, .5) * 1.6 + noise(20, 34) * .25; t = .5 + (i - .5) * .30 + (noise(12, 35) - .5) * .12; return post(blur(h * m, 2), t * m + .30 * (1 - m), 1.1)
def slate():
    d, i, fu, fv = cells(5, 9, seed=41); e = wob(np.minimum(fu, 1 - fu), 20, 43, 6); gap = step(.02, .05, e); h = fv * .9 * gap; t = .5 + (np.round(i * 5) / 5 - .5) * .24 + (noise(10, 44) - .5) * .08; edge = step(.90, .96, fv + (noise(30, 45) - .5) * .05); t = t * (.45 + .55 * gap) * (1 - edge * .55) + step(.86, .90, fv) * (1 - edge) * .10; return post(blur(h, 1.6), t, 1.4)
def pantile():
    u = X * 8; v = Y * 6; r = np.floor(v); q = np.random.default_rng(51).random((6, 8))[r.astype(int) % 6, np.floor(u).astype(int) % 8]; w = np.sin(u % 1 * np.pi) ** .8; h = w * 2.6 + (v % 1) * .8; t = .5 + (np.round(q * 4) / 4 - .5) * .20 + (w - .6) * .16; e = step(.88, .95, v % 1 + (1 - w) * .06); return post(blur(h, 2.5), t * (1 - e * .5), .8)
def asphalt():
    n = noise(6, 61, 4); s = blur(g.random((N, N)), 1.1); s = (s - s.mean()) / s.std(); t = .5 + (np.round(n * 4) / 4 - .5) * .08 + np.clip(s, -2, 2.6) * .028; cr = np.abs(noise(3, 63, 6) - .5); c = step(.007, .002, cr) * step(.5, .62, noise(2, 64)); return post(s * .10 - c * .5, t - c * .26, .7)
def slabs():
    r = np.random.default_rng(71); d, i, fu, fv = cells(4, 6, seed=71); d = wob(d, 10, 72, 4); m = step(.018, .045, d); n = noise(9, 73, 5); t = .5 + (np.round(i * 5) / 5 - .5) * .17 + (np.round(n * 5) / 5 - .5) * .06; b = noise(26, 74); t -= step(.80, .84, b) * .07; cr = np.abs(noise(3, 75, 5) - .5); c = step(.006, .002, cr) * (i > .72); t += step(.055, .045, d) * m * .07; return post(blur(m * 1.0 + i * .3, 1.4) + noise(50, 76) * .06 - c * .4, (t - c * .25) * m + .22 * (1 - m), 1.0)
def setts():
    d, i, fu, fv = cells(6, 10, seed=81); d = wob(d, 20, 83, 9); m = step(.05, .14, d); h = np.sqrt(np.clip(np.minimum(d, .42) / .42, 0, 1)) * 1.3; t = .5 + (np.round(i * 5) / 5 - .5) * .28 + (h - .8) * .10; return post(blur(h, 2), t * m + .24 * (1 - m), 1.2)
def planks():
    u = X * 9; k = np.floor(u).astype(int); r = np.random.default_rng(91); sh = r.random(9)[k]; v = (Y * 1 + sh) % 1; q = r.random((9, 2))[k, (v * 2).astype(int)]; fu = u % 1; e = np.minimum(fu, 1 - fu); end = np.minimum(v * 2 % 1, 1 - v * 2 % 1) * 5; m = step(.03, .07, e) * step(.012, .03, end); gr = map_coordinates(noise(4, 92, 4, 14, 1), [(Y * N) % N, (X * N + 14 * np.sin(Y * 12.566 + k)) % N], order=1, mode='wrap'); t = .5 + (np.round(q * 4) / 4 - .5) * .22 + (np.round(gr * 6) / 6 - .5) * .16; nail = ((fu - .5) ** 2 * .0 + (np.abs(fu - .25) < .035) + (np.abs(fu - .75) < .035)) * (np.abs(end - .12) < .025); return post(blur(m, 1.6) + gr * .15, (t - nail * .25) * m + .16 * (1 - m), 1.2)
def grass():
    t = np.full((N, N), .44); im = Image.new('L', (N, N), 112); from PIL import ImageDraw; d = ImageDraw.Draw(im); r = np.random.default_rng(101); hh = noise(4, 102)
    for k in range(7000):
        x, y = r.random(2) * N; l = r.uniform(12, 34); a = r.normal(0, .5); q = hh[int(y), int(x)]; c = int(np.clip(92 + 60 * q + r.normal(0, 16) + k / 7000 * 26, 40, 215))
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                if -40 < x + ox < N + 40 and -40 < y + oy < N + 40: d.polygon([(x + ox - 2.6, y + oy), (x + ox + 2.6, y + oy), (x + ox + np.sin(a) * l, y + oy - np.cos(a) * l)], fill=c)
    t = np.asarray(im) / 255; return post(blur(t, 1) * .8, t, .8)
def sand():
    w = np.sin((Y * 14 + (noise(3, 111, 4) - .5) * 2.2) * 2 * np.pi); n = noise(5, 112, 5); s = blur(g.random((N, N)), .8); s = (s - s.mean()) / s.std(); m = step(.35, .65, noise(3, 114, 3)); return post(blur(w, 2) * .25 * m + s * .05, .5 + w * .035 * m + (np.round(n * 5) / 5 - .5) * .07 + np.clip(s, -1.5, 3) * .016, 1.0)
def pebble():
    d, i, _, _ = vor(34, 121); h = np.minimum(d, .5); return post(blur(h, 1.5) * 1.2, .5 + (i - .5) * .22 + (h - .3) * .16 + (noise(5, 122) - .5) * .06, 1.0)
def corrug():
    w = np.sin(X * 12 * 2 * np.pi); h = np.clip(w * 1.6, -1, 1); st = noise(8, 131, 4, 3, .4); j = step(.006, .002, np.abs((Y * 2) % 1 - .02)); rst = step(.74, .80, st) * step(.4, .9, noise(3, 133)); return post(blur(h, 5) * 2.2, .5 + (np.round(st * 5) / 5 - .5) * .07 - j * .3 - rst * .10, 1.0)
def carpet():
    s = blur(g.random((N, N)), 1.2); s = (s - s.mean()) / s.std(); n = noise(6, 141); return post(s * .08, .5 + s * .022 + (np.round(n * 4) / 4 - .5) * .05, .8)
def tiles():
    d, i, fu, fv = cells(4, 4, off=0, seed=151); m = step(.015, .035, d); gl = step(.03, .0, np.abs(fu + fv - .62)) * .06 + step(.03, .0, np.abs(fu + fv - .74)) * .03; return post(blur(m, 1.5), (.5 + (i - .5) * .07 + gl) * m + .30 * (1 - m), 1.2)
def herring():
    n = 8; u, v = X * n, Y * n; c, r = np.floor(u).astype(int), np.floor(v).astype(int); k = (c - r) % 4; fu, fv = u % 1, v % 1 # 2x1 blocks
    hor = k < 2; x = np.where(hor, np.where(k == 0, fu, fu + 1) / 2, fu); y = np.where(hor, fv, np.where(k == 3, fv, fv + 1) / 2) ; kx = np.where(hor, np.where(k == 0, c, c - 1), c) % n; ky = np.where(hor, r, np.where(k == 3, r, r - 1)) % n; i = np.random.default_rng(161).random((n, n, 2))[ky, kx, hor.astype(int)]; d = np.minimum(np.minimum(x, 1 - x) * np.where(hor, 2, 1), np.minimum(y, 1 - y) * np.where(hor, 1, 2)); m = step(.03, .09, wob(d, 16, 162, 4)); return post(blur(m, 2), (.5 + (np.round(i * 5) / 5 - .5) * .26) * m + .22 * (1 - m), 1.2)
L = [brick, render, rubble, slate, pantile, asphalt, slabs, setts, planks, grass, sand, pebble, corrug, carpet, tiles, herring]
if __name__ == '__main__':
    import os, sys; from multiprocessing import Pool
    d = __file__.rsplit('/', 1)[0] + '/../../assets/town'; os.makedirs(d, exist_ok=True)
def run(k): return (L[k]() * 255).astype('u1')
if __name__ == '__main__':
    with Pool(4) as p: R = p.map(run, range(len(L)))
    S = Image.new('RGB', (2048, 2048))
    for k, a in enumerate(R): S.paste(Image.fromarray(a).resize((512, 512), Image.LANCZOS), (512 * (k % 4), 512 * (k // 4)))
    S.save(d + '/surf.png'); S.split()[0].resize((1400, 1400)).save('/home/user/art/out/surf.png'); print('OK surf')
