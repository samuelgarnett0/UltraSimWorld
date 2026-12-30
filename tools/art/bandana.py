"""A folded square of cloth over nose and mouth, tied behind: wrapped round the hero's own head, so it can't cut through it.  Writes assets/hero/bandana.json."""
import struct, json, zlib, numpy as np
f = open('assets/hero/hero.bin', 'rb'); n = struct.unpack('<I', f.read(4))[0]; j = json.loads(f.read(n)); d = f.read()
try: raw = zlib.decompress(d)
except Exception: raw = zlib.decompress(d, -15)
p = 0; P = {}
for e in j['parts']:
    nv = e['nv']; P[e['name']] = np.frombuffer(raw, '<f4', nv * 3, p).reshape(-1, 3); p += nv * 88 + e['ni'] * 4 + e['nm'] * nv * 12
S = P['skin']; C = P['cloth']; Z0 = -.012
H = np.vstack([S[np.abs(S[:, 0]) < .11], C[(np.abs(C[:, 0]) < .11) & (C[:, 1] > 1.40)]]); ear = (np.abs(H[:, 0]) > .082) & (H[:, 1] > 1.555); H = H[~ear]
th = np.arctan2(H[:, 0], -(H[:, 2] - Z0)); ra = np.hypot(H[:, 0], H[:, 2] - Z0)
NT, NV = 57, 15; T = np.linspace(-np.pi, np.pi, NT); V = []
def rad(t, y, dy=.012):
    a = np.abs((th - t + np.pi) % (2 * np.pi) - np.pi); m = (a < .10) & (np.abs(H[:, 1] - y) < dy); return ra[m].max() if m.any() else 0.
ys = np.linspace(1.40, 1.63, 47); R = np.array([[rad(t, y) for t in T] for y in ys])
for i in range(len(ys)): # cloth never dips into a hollow: the outside of the shape at each height
    X = np.c_[np.sin(T) * R[i], np.cos(T) * R[i]]; r2 = R[i].copy()
    for a in range(NT):
        for b in range(1, 9):
            l, r = X[(a - b) % (NT - 1)], X[(a + b) % (NT - 1)]; m = (l + r) / 2; ang = T[a]; r2[a] = max(r2[a], m @ np.array([np.sin(ang), np.cos(ang)]))
    R[i] = r2
for i in range(len(ys) - 2, -1, -1): R[i] = np.maximum(R[i], R[i + 1] * np.where(np.abs(T) < 1.2, .965, .90)) # and hangs from the nose and chin instead of clinging to the neck
for _ in range(3): R[:, 1:-1] = (R[:, :-2] + 2 * R[:, 1:-1] + R[:, 2:]) / 4; R[:, 0] = R[:, -1] = (R[:, 1] + R[:, -2]) / 2
R = np.maximum(R, 0) + .0055
at = lambda k, y: np.interp(y, ys, R[:, k])
for k, t in enumerate(T):
    a = abs(t); top = np.interp(a, [0, .25, .7, 1.2, 1.7, 2.4, np.pi], [1.597, 1.590, 1.583, 1.571, 1.553, 1.545, 1.543]); bot = np.interp(a, [0, .35, .8, 1.3, 1.7, 2.4, np.pi], [1.432, 1.468, 1.500, 1.518, 1.524, 1.527, 1.528])
    for v in range(NV):
        u = v / (NV - 1); y = top + (bot - top) * u; pull = np.interp(a, [0, .5, 1.3, 2.2], [.0, .35, 1., .5]); r = at(k, y) + .0022 * pull * np.sin(u * 15 + a * 2.0) * np.sin(np.pi * u) ** .5 + .004 * u * (a < 1.0) * np.sin(t * 7) * np.sin(np.pi * u) # creases running back to the knot
        V.append([np.sin(t) * r, y, Z0 - np.cos(t) * r])
V = np.array(V); I = []
for k in range(NT - 1):
    for v in range(NV - 1): a = k * NV + v; b = a + NV; I += [a, a + 1, b, b, a + 1, b + 1]
back = V[NV * 0 + NV // 2]; json.dump(dict(n=[NT, NV], v=[round(float(x), 4) for x in V.ravel()], i=I, knot=[round(float(x), 4) for x in back]), open('assets/hero/bandana.json', 'w')); print(back, V.min(0), V.max(0))
