"""Paints over our own views of the town, big strokes first, then smaller ones where they're needed. usage: paintings.py [n...]"""
import sys, os, math, numpy as np, cv2
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); V = 'abdefghi'; W, H = 768, 576
def run(n):
    f = f'{R}/shots/view_{V[n]}.png'; a = cv2.imread(f)
    if a is None: print('no view', V[n]); return
    a = cv2.resize(a, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32); rng = np.random.default_rng(n + 5)
    hsv = cv2.cvtColor(a / 255, cv2.COLOR_BGR2HSV); hsv[..., 1] = np.clip(hsv[..., 1] * 1.22, 0, 1); a = cv2.cvtColor(hsv, cv2.COLOR_HSV2BGR) * 255 # a painter's colours, a little braver
    SS = 2; out = np.zeros((H * SS, W * SS, 3), np.uint8); out[:] = tuple(int(v) for v in a.mean((0, 1)) * .8 + np.array([40, 60, 80]) * .2)
    hgt = np.zeros((H * SS, W * SS), np.float32)
    for r, T, step in ((22, 0, .55), (11, 16, .6), (6, 15, .7), (3, 17, .9), (1.6, 20, 1.1)):
        ref = cv2.GaussianBlur(a, (0, 0), r * .55); g = cv2.cvtColor(ref / 255, cv2.COLOR_BGR2GRAY); gx = cv2.GaussianBlur(cv2.Sobel(g, cv2.CV_32F, 1, 0), (0, 0), r * .8); gy = cv2.GaussianBlur(cv2.Sobel(g, cv2.CV_32F, 0, 1), (0, 0), r * .8)
        now = cv2.resize(out, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32); diff = cv2.GaussianBlur(np.linalg.norm(ref - now, axis=2), (0, 0), r * .5); st = max(2, r * step * 1.5)
        pts = [(x + rng.uniform(-st, st) * .5, y + rng.uniform(-st, st) * .5) for y in np.arange(0, H, st) for x in np.arange(0, W, st)]; rng.shuffle(pts)
        for x, y in pts:
            xi, yi = int(min(W - 1, max(0, x))), int(min(H - 1, max(0, y)))
            if diff[yi, xi] < T: continue
            c = ref[yi, xi]; L = [(x, y)]; dx = dy = 0.0; px, py = x, y
            for k in range(9 if r > 5 else 7):
                X, Y = int(min(W - 1, max(0, px))), int(min(H - 1, max(0, py))); vx, vy = -gy[Y, X], gx[Y, X]; m = math.hypot(vx, vy)
                if m < .004: vx, vy = math.cos(n + X * .004), .25 * math.sin(Y * .01); m = math.hypot(vx, vy)
                vx /= m; vy /= m
                if vx * dx + vy * dy < 0: vx, vy = -vx, -vy
                dx, dy = .7 * vx + .3 * dx, .7 * vy + .3 * dy; px += dx * r * .9; py += dy * r * .9
                if k > 1 and np.linalg.norm(ref[int(min(H - 1, max(0, py))), int(min(W - 1, max(0, px)))] - c) > 34: break
                L.append((px, py))
            if len(L) < 2: L.append((x + r * .6, y))
            j = rng.normal(0, 5 if r > 5 else 3.4, 3); col = np.clip(c + j + rng.normal(0, 5), 0, 255); P = (np.array(L) * SS).astype(np.int32).reshape(-1, 1, 2)
            q = P[:, 0, :].astype(np.float32); d = q[-1] - q[0]; nn = np.array([-d[1], d[0]]); nn /= max(1e-3, np.linalg.norm(nn)); bw = max(1, int(r * SS * 2 / 5)) if r > 2.5 else None
            if bw is None: cv2.polylines(out, [P], False, tuple(float(v) for v in col), max(1, int(r * 2 * SS)), cv2.LINE_AA); continue
            for b in range(-2, 3): # five bundles of bristles, each with a slightly different load
                sh = rng.normal(0, 4.5); O = (q + nn * b * bw * .95).astype(np.int32).reshape(-1, 1, 2); cv2.polylines(out, [O], False, tuple(float(v) for v in np.clip(col + sh, 0, 255)), bw + 2, cv2.LINE_AA); cv2.polylines(hgt, [O], False, float(rng.uniform(.3, 1.0)), bw + 1)
    o = out.astype(np.float32); h = cv2.GaussianBlur(hgt, (0, 0), 1.0); sh = np.clip((h - np.roll(np.roll(h, 2, 0), 2, 1)) * 14, -9, 9); o = np.clip(o + sh[..., None], 0, 255)
    o = cv2.resize(o.astype(np.uint8), (W, H), interpolation=cv2.INTER_AREA); cv2.imwrite(f'{R}/assets/art/view_{n}.webp', o, [cv2.IMWRITE_WEBP_QUALITY, 88]); print(n, 'ok')
if __name__ == '__main__':
    from multiprocessing import Pool
    ns = [int(v) for v in sys.argv[1:]] or range(8)
    with Pool(3) as p: p.map(run, ns)
