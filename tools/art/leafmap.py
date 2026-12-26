"""Tiling sheet of painted leaves -> assets/town/leaf.png. R: brightness of each leaf, G: soft edge, B: vein"""
import numpy as np; from PIL import Image
n = 512; r = np.random.default_rng(4); R = np.full((n, n), .30); G = np.zeros((n, n)); B = np.zeros((n, n))
for i in range(1500):
    x, y = r.uniform(0, n, 2); L = r.uniform(17, 30); W = L * r.uniform(.40, .52); a = r.normal(np.pi / 2, .9); v = np.clip(r.normal(.5, .22), 0, 1); k = int(L + 3); X, Y = np.meshgrid(np.arange(-k, k + 1), np.arange(-k, k + 1)); u = (X * np.cos(a) + Y * np.sin(a)) / L; w = (-X * np.sin(a) + Y * np.cos(a)) / W
    prof = np.clip(1 - np.abs(u) ** 1.7, 0, 1) ** .8 * (1 - .25 * u); d = prof - np.abs(w); m = d > 0; ix = (int(x) + X) % n; iy = (int(y) + Y) % n; R[iy[m], ix[m]] = v + .10 * (w[m] > 0); G[iy[m], ix[m]] = np.clip(d[m] * 3, 0, 1); B[iy[m], ix[m]] = np.exp(-(w[m] * 9) ** 2)
Image.fromarray((np.stack([np.clip(R, 0, 1), G, B], -1) * 255).astype('u1')).save(__file__.rsplit('/', 1)[0] + '/../../assets/town/leaf.png')
