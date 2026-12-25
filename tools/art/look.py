"""python look.py out.png a[+b..]:sex[:b] ...   renders finished parts side by side"""
import sys, math, numpy as np; sys.path.insert(0, __file__.rsplit('/', 1)[0]); import view
O = '/home/user/art/out/'; PAL = np.array([(.72, .10, .13), (.9, .62, .08), (.85, .83, .78), (.03, .03, .05), (.6, .6, .65), (.06, .08, .16), (.75, .75, .72), (.75, .06, .10), (.10, .12, .30), (.75, .5, .38), (.05, .03, .03), (.5, .5, .5)])
view.reset(); it = sys.argv[2:]; w = .78
for i, s in enumerate(it):
    q, sex = s.split(':')[:2]; R = [-1, 1, -1] if s.endswith(':b') else [1, 1, 1]; X = [(i - (len(it) - 1) / 2) * w, 0, 0]
    for n in q.split('+'):
        if n == 'head':
            d = np.load(f'{O}head_{sex}.npz')
            for a, b in (('V', 'T'), ('Ev', 'Et')): view.add(n, (d[a] + [0, 1.668, 0]) * R + X, d[b], PAL[9])
        elif n[:4] == 'hair': d = np.load(f'{O}{n if "_" in n else n + "_0"}.npz'); view.add(n, (d['V'] + [0, 1.668, 0]) * R + X, d['T'], cols=np.array([.05, .03, .03]) * (.5 + d['C'][:, 1:]))
        else: d = np.load(f'{O}w_{n}_{sex}.npz'); view.add(n, d['V'] * R + X, d['T'], cols=PAL[d['a'].astype(int)] * d['ao'][:, None] ** 1.2)
lo, hi = 0, 1.87; cy = (lo + hi) / 2; W, H = 400 * len(it), 960; D = 7; view.shoot(sys.argv[1], (1.2, cy + .3, -D), (0, cy, 0), (W, H), math.degrees(2 * math.atan(max(w * len(it), hi * W / H) / 2 / D)) * 1.02, 16)
