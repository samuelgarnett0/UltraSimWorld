"""Where can you walk into something that is drawn but not solid? Reads what tests/shots.gd s_solids wrote.
Slices the town at knee, waist and chest height; anything drawn that sticks out of every solid box is grouped and listed, biggest first."""
import sys, json, os, collections, numpy as np; from scipy import ndimage
D = os.path.expanduser('~/.local/share/godot/app_userdata/Ultra Sim World/'); J = json.load(open(D + 'solids.json')); raw = np.fromfile(D + 'solids.bin', 'u1'); H = np.array(J['h']); R = .1; X0, Z0 = -340., -400.; W, L = int(640 / R), int(800 / R)
def ground(x, z): return ndimage.map_coordinates(H, [(z - Z0) / 2, (x - X0) / 2], order=1, mode='nearest')
BX = np.array(J['boxes']); ys = [.45, .95, 1.45]; drawn = [np.zeros((L, W), 'u2') for _ in ys]; names = ['']; ids = {}
def segs(A, B, k, nid): # draw the cut lines
    n = np.maximum(np.ceil(np.hypot(*(B - A).T) / (R * .5)).astype(int), 1); 
    for c in np.unique(n):
        s = n == c; t = (np.arange(c + 1) / c)[None, :, None]; P = (A[s][:, None] * (1 - t) + B[s][:, None] * t).reshape(-1, 2); i = ((P[:, 1] - Z0) / R).astype(int); j = ((P[:, 0] - X0) / R).astype(int); ok = (i >= 0) & (i < L) & (j >= 0) & (j < W); drawn[k][i[ok], j[ok]] = nid
o = 0
for nm in J['names']:
    nv, ni, nx = raw[o:o + 12].view('<u4'); o += 12; V = raw[o:o + nv * 12].view('<f4').reshape(-1, 3).astype(float); o += nv * 12; I = raw[o:o + ni * 4].view('<i4').reshape(-1, 3); o += ni * 4; X = raw[o:o + nx * 48].view('<f4').reshape(-1, 3, 4).astype(float); o += nx * 48
    nm = nm if not nm.startswith('mesh:@') else 'mesh'; nid = ids.setdefault(nm, len(ids) + 1)
    if any(q in nm for q in ('leaf', 'gull')): continue
    for x in X:
        P = V @ x[:, :3].T + x[:, 3]; T = P[I]; c = T.mean(1); big = len(I) > 5000 or np.ptp(P[:, 0]) > 6
        g = ground(c[:, 0], c[:, 2]) if big else np.full(len(I), ground(np.array([x[0, 3]]), np.array([x[2, 3]]))[0]); Y = T[:, :, 1] - g[:, None]
        for k, h in enumerate(ys):
            S = Y > h; m = S.any(1) & ~S.all(1)
            if not m.any(): continue
            t, y = T[m], Y[m]; s = S[m]; odd = np.where(s.sum(1) == 1, s.argmax(1), (~s).argmax(1)); r = np.arange(len(t)); a, b, c2 = t[r, odd], t[r, (odd + 1) % 3], t[r, (odd + 2) % 3]; ya, yb, yc = y[r, odd], y[r, (odd + 1) % 3], y[r, (odd + 2) % 3]
            f = lambda p, q, yp, yq: (p + (q - p) * ((h - yp) / (yq - yp))[:, None])[:, [0, 2]]; segs(f(a, b, ya, yb), f(a, c2, ya, yc), k, nid)
solid = np.zeros((L, W), bool)
for b in BX:
    B = b[:9].reshape(3, 3).T; c, z = b[9:12], b[12:15] / 2; g = ground(c[[0]], c[[2]])[0]; hy = abs(B[1]) @ z
    if c[1] + hy < g + .55 or c[1] - hy > g + 1.5: continue
    ex = abs(B[0]) @ z + .1; ez = abs(B[2]) @ z + .1; i0, i1 = int((c[2] - ez - Z0) / R), int((c[2] + ez - Z0) / R) + 2; j0, j1 = int((c[0] - ex - X0) / R), int((c[0] + ex - X0) / R) + 2; i0, j0 = max(i0, 0), max(j0, 0)
    if i1 <= 0 or j1 <= 0 or i0 >= L or j0 >= W: continue
    i, j = np.mgrid[i0:min(i1, L), j0:min(j1, W)]; p = np.stack([X0 + (j + .5) * R - c[0], 0 * i, Z0 + (i + .5) * R - c[2]], -1) @ B; solid[i0:min(i1, L), j0:min(j1, W)] |= (abs(p[..., 0]) < z[0] + .16) & (abs(p[..., 2]) < z[2] + .16)
A = np.stack([d > 0 for d in drawn]); loose = A.any(0) & ~solid; lab, n = ndimage.label(ndimage.binary_dilation(loose, iterations=1), np.ones((3, 3))); rows = []; inv = {v: k for k, v in ids.items()}; bl = J['b']; bp = np.array([[q[2], q[3]] for q in bl])
for q, sl in enumerate(ndimage.find_objects(lab)):
    m = (lab[sl] == q + 1) & loose[sl]; dz, dx = (s.stop - s.start - 2 for s in sl); dz *= R; dx *= R
    if max(dx, dz) < .35 or min(m.sum(), 99) < 5: continue
    who = collections.Counter(); 
    for d in drawn: v = d[sl][m]; who.update(v[v > 0].tolist())
    lv = [int((d[sl][m] > 0).sum()) for d in drawn]; x, z = X0 + (sl[1].start + sl[1].stop) / 2 * R, Z0 + (sl[0].start + sl[0].stop) / 2 * R; nb = int(np.argmin(np.hypot(*(bp - [x, z]).T))); rows.append((max(dx, dz), dx, dz, x, z, lv, [(inv[k], c) for k, c in who.most_common(3)], bl[nb][0], bl[nb][1]))
rows.sort(key=lambda r: -r[0]); out = collections.defaultdict(list)
for r in rows: out[r[6][0][0]].append(r)
print(len(rows), 'things drawn but not solid')
for k, v in sorted(out.items(), key=lambda e: -len(e[1])): r = v[0]; print('%4d  %-24s biggest %.1f x %.1f at (%.0f,%.0f) near %s %s levels %s with %s | %s' % (len(v), k, r[1], r[2], r[3], r[4], r[7], r[8], r[5], [q[0] for q in r[6][1:]], ' '.join('(%.0f,%.0f %.1fx%.1f %s)' % (q[3], q[4], q[1], q[2], q[7]) for q in v[1:5])))
if '--fix' in sys.argv: # boxes for what is left, except what is meant to give way or is only a lip
    F = json.load(open(os.path.dirname(os.path.abspath(__file__)) + '/../../assets/town/firm.json')); n0 = len(F); door = np.array([[q[4], q[5]] for q in bl])
    for q, sl in enumerate(ndimage.find_objects(lab)):
        m = (lab[sl] == q + 1) & loose[sl]; h, w = m.shape
        if max(h, w) * R > 12 or max(h, w) * R < .55 or m.sum() < 5: continue
        lv = [int(((d[sl] > 0) & m).sum()) for d in drawn]; who = collections.Counter()
        for d in drawn: v = d[sl][m]; who.update(v[v > 0].tolist())
        nm = inv[who.most_common(1)[0][0]]
        if any(k in nm for k in ('shrub', 'tree', 'win_', 'phonebox', 'parasol', 'yacht', 'door')) or lv[0] + lv[1] < 5: continue
        top = 1.5 if lv[2] > 4 else (1.0 if lv[1] > 4 else .55); f = ndimage.binary_fill_holes(ndimage.binary_closing(np.pad(m, 6), iterations=5))[6:-6, 6:-6] | m
        while f.sum() >= 5: # cover it with the largest rectangles that fit
            best = (0,); hgt = np.zeros(w, int)
            for i in range(h):
                hgt = np.where(f[i], hgt + 1, 0)
                for j in range(w):
                    k, lo = j, hgt[j]
                    while k < w and lo > 0: lo = min(lo, hgt[k]); best = max(best, (lo * (k - j + 1), i - lo + 1, j, lo, k - j + 1)); k += 1
            a, i, j, dh, dw = best
            if a < 4: break
            f[i:i + dh, j:j + dw] = False
            if dh < 3 and dw < 3: continue
            x, z = X0 + (sl[1].start + j + dw / 2) * R, Z0 + (sl[0].start + i + dh / 2) * R; g = float(ground(np.array([x]), np.array([z]))[0])
            if np.min(np.maximum(abs(door[:, 0] - x) - dw * R / 2, abs(door[:, 1] - z) - dh * R / 2)) < .75: continue
            F.append([round(x, 2), round(g + top / 2, 2), round(z, 2), round(max(dw * R - .1, .1), 2), top, round(max(dh * R - .1, .1), 2)])
    json.dump(F, open(os.path.dirname(os.path.abspath(__file__)) + '/../../assets/town/firm.json', 'w'), separators=(',', ':')); print('added', len(F) - n0, 'boxes, now', len(F))
json.dump([[float(q) for q in r[:5]] + [r[6][0][0], r[7]] for r in rows], open('/home/user/art/out/loose.json', 'w'))

if os.environ.get('LOOK'): # a close look at one spot: # drawn and solid, ! drawn but not solid, . solid only
    x, z = map(float, os.environ['LOOK'].split(',')); i, j = int((z - Z0) / R), int((x - X0) / R)
    for a in range(i - 30, i + 30): print(''.join(' .!#'[int(solid[a, b]) + 2 * int(A[:, a, b].any())] for b in range(j - 50, j + 50)))
