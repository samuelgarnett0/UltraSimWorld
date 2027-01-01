"""Shapes the land, cuts the roads and rivers into it and parcels out the fields -> assets/land/land.bin, land.json. Run: python tools/land/bake.py"""
import json, zlib, sys, os, numpy as np
from scipy.ndimage import gaussian_filter1d, gaussian_filter, map_coordinates
from scipy.spatial import cKDTree, Voronoi
from scipy.interpolate import CubicSpline
sys.path.insert(0, os.path.dirname(__file__)); from county import *
rng = np.random.default_rng(39); nx = int((X1 - X0) / S) + 1; nz = int((Z1 - Z0) / S) + 1
gx, gz = np.meshgrid(X0 + np.arange(nx) * S, Z0 + np.arange(nz) * S)
def noise(scale, seed):
    r = np.random.default_rng(seed); n = r.random((int((X1 - X0) / scale) + 5, int((Z1 - Z0) / scale) + 5))
    return map_coordinates(n, [(gx - X0) / scale + 1, (gz - Z0) / scale + 1], order=3) * 2 - 1
def sm(a, b, v): t = np.clip((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def swell(u):
    u = np.clip(u, 0, 1); e = .22; k = 1 / (1 - e); return np.where(u < e, .5 * k * u * u / e, np.where(u > 1 - e, 1 - .5 * k * (1 - u) ** 2 / e, k * (u - e * .5)))
def ell(c, r): return np.hypot((gx - c[0]) / r[0], (gz - c[1]) / r[1])
def spline(p, step=5.0):
    p = np.array(p, float); d = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T) ** .5)]; c = CubicSpline(d, p, bc_type='natural'); f = c(np.linspace(0, d[-1], 4000))
    L = np.r_[0, np.cumsum(np.hypot(*np.diff(f, axis=0).T))]; n = max(2, int(round(L[-1] / step)) + 1); q = np.linspace(0, L[-1], n); return np.c_[np.interp(q, L, f[:, 0]), np.interp(q, L, f[:, 1])]
# ---- the lie of the land
base = 16 + 13 * noise(420, 1) + 7 * noise(190, 2) + 2.2 * noise(80, 3)
base += 62 * np.exp(-((gz + 1155 + 30 * np.sin(gx / 330)) / 105) ** 2) * (1 - sm(350, 900, gx)) * sm(-1000, -700, gx)     # the chalk ridge behind the town
base += 30 * np.exp(-((gx + 620) / 260) ** 2 - ((gz + 1700) / 500) ** 2) + 26 * np.exp(-((gx - 420) / 240) ** 2 - ((gz + 2520) / 260) ** 2) + 22 * np.exp(-((gx - 1350) / 330) ** 2 - ((gz + 2460) / 260) ** 2)
riv = [spline(r['p']) for r in RIVERS]; rt = cKDTree(np.vstack(riv)); rd = rt.query(np.c_[gx.ravel(), gz.ravel()])[0].reshape(gx.shape)
base = base * (.30 + .70 * sm(20, 260, rd)) + 2.5 * (1 - sm(20, 260, rd))                                            # a wide valley for it to run down
for q in PLACES:
    e = ell(q['c'], q['r']); lvl = {'Little Fleece': 5.0, 'Glovestock': 21.0, 'Havenbourne': 13.0}[q['n']]; k = 1 - sm(.75, 1.5, e); base = base * (1 - k) + (lvl + (.30 if q['n'] != 'Little Fleece' else .15) * (base - lvl)) * k
# down to the town's own ground at its northern edge, exactly
hx = np.maximum(gx, -762.5); town = np.maximum(swell((-372 - hx) / 200) * 22, 11 * (1 - swell((hx + 60) / 185)) * np.where(hx > -312, 1, 1 - swell((-312 - hx) / 44))); town = np.where(gx > 128, 0, town)
base += 17 * np.exp(-((gx - 14) / 42) ** 2 - ((gz + 893) / 36) ** 2)   # what the tunnel comes out of
k = sm(-600, -760, gz); base = town * (1 - k) + base * k
rimx = np.maximum(sm(-860, -1000, gx), np.maximum(sm(-2680, -2800, gz), sm(3300, 3400, gx) * 0)); base += 42 * rimx * (1 - sm(-700, -600, gz))   # the edges climb away
# ---- the sea
cz = np.interp(gx[0], [p[0] for p in COAST], [p[1] for p in COAST]); cz = gaussian_filter1d(cz, 3) + 5 * noise(60, 9)[0]; cz = np.where(gx[0] < 200, 1e4, cz); off = gz - cz[None, :]   # + is out to sea
cl = np.zeros(nx); 
for a, b in CLIFF: cl = np.maximum(cl, sm(a - 40, a + 20, gx[0]) * (1 - sm(b - 20, b + 40, gx[0])))
cl = cl[None, :]; ch = 17 + 5 * noise(130, 12); beach = np.where(off > 0, -.2 - off * .05, np.minimum(3.2, -off * .055)); inl = sm(35, 130, -off)
flat = beach * (1 - inl) + np.maximum(base, 2.4) * inl; cliffy = np.where(off > -6, -.2 - np.clip(off + 6, 0, 60) * .05, np.clip((-off - 6) * 1.7, -.2, ch) ) ; cliffy = np.where(-off > 6, cliffy * (1 - sm(60, 200, -off)) + np.maximum(base, 6) * sm(60, 200, -off), cliffy)
near = (off > -400) & (gx > 200); h = np.where(near, flat * (1 - cl) + cliffy * cl, np.maximum(base, 1.5)); h = np.maximum(h, -9)
hb = ell(HARBOUR['c'], HARBOUR['r']) + .10 * noise(70, 14); m0, m1 = HARBOUR['mouth']; chan = np.where((gx > m0) & (gx < m1) & (gz > HARBOUR['c'][1]), np.minimum(gx - m0, m1 - gx) / 14, 0); wet = np.maximum(sm(1.12, .94, hb), np.clip(chan, 0, 1)); h = h * (1 - wet) + -3.4 * wet
P = lambda x, z: map_coordinates(h, [(np.asarray(z) - Z0) / S, (np.asarray(x) - X0) / S], order=1, mode='nearest')
# ---- roads: where they run, then how high
HW = dict(a=4.6, b=3.9, c=2.7, m=4.6, s=4.2, p=1.3, w=3.4, d=5.0, t=3.4); SM = dict(a=16, b=9, c=6, m=34, s=12, p=4, w=20, d=4, t=36); GR = dict(a=.07, b=.09, c=.11, m=.045, s=.07, p=.12, w=.03, d=0, t=.022)
lines = []; joints = {}
def key(p): return (round(float(p[0])), round(float(p[1])))
rounds = {key(r['c']): r for r in ROUND}
for r in ROADS:
    p = spline(r['p']); y = P(p[:, 0], p[:, 1]).clip(1.2); s = SM[r['kind']]; y = gaussian_filter1d(y, s, mode='nearest'); lines.append(dict(r, xz=p, y=y))
def dist2line(q, p): d = np.hypot(p[:, 0] - q[0], p[:, 1] - q[1]); i = int(d.argmin()); return d[i], i
fix = {}   # every place two roads meet gets one height
cross = []
RL = next(L for L in lines if L['kind'] == 't')
for L in lines: # level crossings
    if L is RL or L['kind'] == 'm': continue
    d = np.hypot(*np.moveaxis(L['xz'][:, None] - RL['xz'][None], 2, 0)); i, j = np.unravel_index(d.argmin(), d.shape)
    if d[i, j] < 4.5 and 2 < i < len(L['xz']) - 3: m = RL['xz'][j].copy(); mv = m - L['xz'][i]; w_ = np.exp(-((np.arange(len(L['xz'])) - i) / 3.0) ** 2); w_[[0, -1]] = 0; L['xz'] = L['xz'] + mv * w_[:, None]; L['xz'][i] = m; cross.append([L, i, j]); print('level crossing on', L['n'], m.round(1))
for L in lines:
    for e in (0, -1):
        q = L['xz'][e]; k = key(q); fix.setdefault(k, []).append((L, e % len(L['y'])))
for k, l in list(fix.items()):
    for L in lines:
        if not any(L is a for a, _ in l):
            d, i = dist2line(k, L['xz'])
            if d < 6: l.append((L, i)); L['xz'][i] = k
for q, (L, i, j) in enumerate(cross): fix[('x', q)] = [(L, i), (RL, j)]
for it in range(4):
    for k, l in fix.items():
        v = np.mean([L['y'][i] for L, i in l]); 
        if k == key((-300, -600)): v = 11.0 * (1 - float(swell(np.array((-300 + 60) / 185.)))) - .0
        if k == key((262, -600)): v = 1.5
        for L, i in l:
            d = v - L['y'][i]; n = np.arange(len(L['y'])); L['y'] = L['y'] + d * np.exp(-((n - i) / (14.0 if len(n) > 40 else 7.0)) ** 2)
    for L in lines: # never too steep
        g = GR[L['kind']] * 5.0; y = L['y']; lock = sorted(i for l in fix.values() for M, i in l if M is L)
        for _ in range(60):
            dy = np.diff(y); c = np.clip(dy, -g, g) - dy; y[:-1] -= c * .5; y[1:] += c * .5
        L['y'] = y
for k, l in fix.items():
    v = np.mean([L['y'][i] for L, i in l]); 
    for L, i in l: L['y'][i] = v; L.setdefault('mid', {})[i] = v
for L in lines: # smooth out what the pinning left behind
    pin = {i: L['y'][i] for i in L.get('mid', {})}
    for _ in range(30):
        y = L['y'].copy(); y[1:-1] = y[1:-1] * .5 + (y[:-2] + y[2:]) * .25
        for i, v in pin.items(): y[i] = v
        L['y'] = y
for r in ROUND: r['y'] = float(np.mean([L['y'][i] for L, i in fix[key(r['c'])]]))
for L in lines:
    if L['kind'] == 'd': L['y'][:] = L['y'][0]; L.setdefault('mid', {})
# roads flatten out as they come up to a roundabout, and stop at its edge
out = []
for L in lines:
    p, y = L['xz'], L['y'].copy()
    for e in (0, -1):
        r = rounds.get(key(p[e]))
        if r is None: continue
        d = np.hypot(*(p - np.array(r['c'])).T); k = 1 - sm(r['r'] + 6, r['r'] + 60, d); y = y * (1 - k) + r['y'] * k
    pin = dict(L.get('mid', {}))
    for i in range(len(p)):
        for e in (0, -1):
            r = rounds.get(key(p[e]))
            if r is not None and np.hypot(*(p[i] - np.array(r['c']))) < r['r'] + 8: pin[i] = r['y']
    g = GR[L['kind']] * 5.0; ks = np.array(sorted(pin), int); vs = np.array([pin[i] for i in sorted(pin)])
    for _ in range(1500): # hold the junctions still and let the rest settle until nothing is too steep
        dy = np.diff(y); c = np.clip(dy, -g, g) - dy; y[:-1] -= c * .5; y[1:] += c * .5
        if len(ks): y[ks] = vs
    for _ in range(12):
        y[1:-1] = y[1:-1] * .5 + (y[:-2] + y[2:]) * .25
        if len(ks): y[ks] = vs
    L['y'] = y
def cut(L):
    p, y = L['xz'], L['y']; keep = np.ones(len(p), bool)
    for e in (0, -1):
        r = rounds.get(key(p[e]))
        if r is not None: keep &= np.hypot(*(p - np.array(r['c'])).T) > r['r'] + 1.0
    return p[keep], y[keep]
for L in lines:
    p, y = cut(L); t = np.gradient(p, axis=0); t /= np.hypot(*t.T)[:, None]; sd = np.c_[-t[:, 1], t[:, 0]]     # to the right of the way it runs (x east, z south)
    ends = [key(L['xz'][0]), key(L['xz'][-1])]
    if L['kind'] == 'm': # we drive on the left, so the carriageway going our way is the left-hand one
        w = 6.4 * np.ones(len(p)); s = np.arange(len(p)) * 5.0
        for e, d in ((ends[0], s), (ends[1], s[::-1])):
            if e in rounds: w = np.minimum(w, 4.8 + d / 40.0)
        a = p - sd * w[:, None]; b = (p + sd * w[:, None])[::-1]
        out.append(dict(n=L['n'], kind='m', hw=4.6, way=1, xz=a, y=y, ends=ends, open=L.get('open', 0))); out.append(dict(n=L['n'], kind='m', hw=4.6, way=1, xz=b, y=y[::-1], ends=ends[::-1], open=L.get('open', 0)))
    else: out.append(dict(n=L['n'], kind=L['kind'], hw=HW[L['kind']], way=0, xz=p, y=y, ends=ends, open=0, end=L.get('end', 0)))
for r in ROUND:
    n = int(2 * np.pi * r['r'] / 4) // 4 * 4; a = np.arange(n + 1) * 2 * np.pi / n; out.append(dict(n=r['n'], kind='r', hw=r['hw'], way=1, xz=np.c_[r['c'][0] + np.cos(a) * r['r'], r['c'][1] + np.sin(a) * r['r']], y=np.full(n + 1, r['y']), ends=[key(r['c'])] * 2, ring=1, open=0))
# ---- the services: a slip road off each side of the motorway, past the pumps and back on
services = []; ms = sorted([o for o in out if o['kind'] == 'm'], key=lambda o: -len(o['xz']))[:2]
for q, (o, at_, nm) in enumerate(zip(ms, (.30, .42), ('Fleece Down Services', 'Fleece Down Services'))):
    p, y = o['xz'], o['y']; i0 = int(len(p) * at_); n = 64; i1 = i0 + n; t = np.gradient(p, axis=0); t /= np.hypot(*t.T)[:, None]; left = np.c_[t[:, 1], -t[:, 0]]; k = np.arange(n + 1); off_ = 44 * sm(0, 19, k) * (1 - sm(n - 19, n, k)); xz = p[i0:i1 + 1] + left[i0:i1 + 1] * off_[:, None]
    out.append(dict(n='Fleece Down Services', kind='b', hw=3.9, way=1, xz=xz, y=y[i0:i1 + 1].copy(), ends=[key(xz[0]), key(xz[-1])], open=0)); m = (i0 + i1) // 2; services.append(dict(p=p[m] + left[m] * (44 + 3.9 + 1.2), o=-left[m], y=float(y[m]), nm=nm))
# ---- rivers: always downhill
rivers = []
for r, p in zip(RIVERS, riv):
    y = np.minimum.accumulate(gaussian_filter1d(P(p[:, 0], p[:, 1]), 8, mode='nearest')) - .9; y = np.maximum(y, -1.5); y = np.minimum.accumulate(gaussian_filter1d(y, 10, mode='nearest')); y[P(p[:, 0], p[:, 1]) < -1.0] = -1.5; rivers.append(dict(n=r['n'], w=r['w'], xz=p, y=np.maximum(y, -1.5)))
pts = np.c_[gx.ravel(), gz.ravel()]
def carve(h, xz, y, inner, slope, floor=None, drop=.12):
    f = np.linspace(0, len(xz) - 1, (len(xz) - 1) * 4 + 1); i = np.arange(len(xz)); X = np.c_[np.interp(f, i, xz[:, 0]), np.interp(f, i, xz[:, 1])]; Y = np.interp(f, i, y); lo = X.min(0) - 90; hi = X.max(0) + 90; sel = np.flatnonzero((pts[:, 0] > lo[0]) & (pts[:, 0] < hi[0]) & (pts[:, 1] > lo[1]) & (pts[:, 1] < hi[1]))
    d, j = cKDTree(X).query(pts[sel], distance_upper_bound=85); ok = np.isfinite(d); sel = sel[ok]; d = d[ok]; yy = Y[j[ok]] - drop; H = h.ravel(); dh = H[sel] - yy; reach = inner + 6 + np.abs(dh) * slope; k = 1 - sm(0, 1, (d - inner) / (reach - inner)); H[sel] = H[sel] * (1 - k) + yy * k; return H.reshape(h.shape)
rd = cKDTree(np.vstack([r['xz'] for r in rivers])).query(pts)[0].reshape(h.shape)
order = sorted(out, key=lambda o: 'pwdcstbamr'.index(o['kind'])); dry = h.copy()
for o in order:
    if o['kind'] == 'd': continue
    if o['kind'] != 's': h = carve(h, o['xz'], o['y'], o['hw'] + dict(p=.8, w=2.0, t=6.0).get(o['kind'], 3.6), 2.2); continue
    if o is not next(q for q in order if q['kind'] == 's'): continue
    st = [q for q in order if q['kind'] in 'sa' and (q['kind'] == 's' or q['n'] == 'Wessex Way')]; W_ = np.zeros(h.size); Y_ = np.zeros(h.size); M_ = np.full(h.size, 99.) # the streets settle it between them, so that plots at a corner are not cut twice
    for q in st:
        f = np.linspace(0, len(q['xz']) - 1, (len(q['xz']) - 1) * 4 + 1); i = np.arange(len(q['xz'])); X = np.c_[np.interp(f, i, q['xz'][:, 0]), np.interp(f, i, q['xz'][:, 1])]; Y = np.interp(f, i, q['y']); lo = X.min(0) - 80; hi = X.max(0) + 80; sel = np.flatnonzero((pts[:, 0] > lo[0]) & (pts[:, 0] < hi[0]) & (pts[:, 1] > lo[1]) & (pts[:, 1] < hi[1])); d, j = cKDTree(X).query(pts[sel]); e = np.maximum(d - q['hw'] - 1.5, 0); w = 1 / (e + .6) ** 3; W_[sel] += w; Y_[sel] += w * Y[j]; M_[sel] = np.minimum(M_[sel], e)
    on_ = M_ < 70; yy = np.where(on_, Y_ / np.maximum(W_, 1e-9), 0) - .12; Hh = h.ravel(); dh = Hh - yy; reach = 18 + 6 + np.abs(dh) * 2.2; k = np.where(on_, 1 - sm(0, 1, (M_ - 18) / (reach - 18)), 0); h = (Hh * (1 - k) + yy * k).reshape(h.shape)
for r in ROUND: d = np.hypot(gx - r['c'][0], gz - r['c'][1]); h = np.where(d < r['r'] + r['hw'] + 4, r['y'] - .12, h)
for r in rivers: h = carve(h, r['xz'], r['y'] - 1.3, r['w'] * .5, 1.6, drop=0)
# ---- which bits of road are bridges
rx = np.vstack([r['xz'] for r in rivers]); ry = np.r_[tuple(r['y'] for r in rivers)]; R = cKDTree(rx)
for o in out:
    d, j = R.query(o['xz']); o['deck'] = (d < 13.0) & (o['kind'] not in 'rd')
    if o['deck'].any(): # high enough over the water, with ramps either side
        i = np.arange(len(o['y'])); need = np.where(o['deck'], ry[j] + 1.9, -99); up = np.maximum(need - o['y'], 0); up = np.array([(up * np.exp(-((i - q) / 7.0) ** 2)).max() for q in i]); up[0] = up[-1] = 0; o['y'] = o['y'] + up
h0 = h.copy()
for o in out:
    if o['deck'].any(): # the banks come up to meet the bridge
        i = np.flatnonzero(o['deck']); a = max(0, i[0] - 24); b = min(len(o['y']), i[-1] + 25)
        for q0, q1 in ((a, i[0] + 1), (i[-1], b)):
            if q1 - q0 > 1: t = carve(h.copy(), o['xz'][q0:q1], o['y'][q0:q1], o['hw'] + 2.6, 1.8); h = np.where(rd > 9, t, h)
ln = next(o for o in out if o['kind'] == 't'); oth = np.min([cKDTree(o['xz']).query(pts, distance_upper_bound=30)[0] - o['hw'] for o in out if o['kind'] != 't'], 0) # the ground comes up level with the platforms
for n, x, hl in STATIONS:
    i = int(np.abs(ln['xz'][:, 0] - x).argmin()); u = ln['xz'][i + 1] - ln['xz'][i]; u /= np.hypot(*u); q = pts - ln['xz'][i]; al = q @ u; ac = q @ np.array([-u[1], u[0]]); up = ac if n == 'Little Fleece' else -ac; e = ln['xz'][-1]; end = n != 'Little Fleece'
    out_ = np.maximum(np.maximum(np.abs(al + (0 if not end else -4)) - hl - (0 if not end else 8), 0), np.maximum(np.maximum(-up - 9, up - 32), 0)); d, j = cKDTree(ln['xz']).query(pts); lip = d > 7 if not end else (d > 7) | (al > hl + 9)
    bed = (d < 4.6) & (np.abs(al) < hl + 12) & (al < hl + (3 if end else 12)); h = np.where(bed.reshape(h.shape), np.minimum(h, (ln['y'][np.minimum(j, len(ln['xz']) - 1)] - .7).reshape(h.shape)), h); k = (1 - sm(0, 16, out_)) * sm(1, 9, oth) * lip; h = (h.ravel() * (1 - k) + (ln['y'][np.minimum(j, len(ln['xz']) - 1)] + .78) * k).reshape(h.shape)
for s in services: # a level piece of ground for all of it
    q = pts - s['p']; b = -s['o']; al = np.abs(q @ np.array([-b[1], b[0]])); de = q @ b; far_ = np.maximum(np.maximum(al - 60, 0), np.maximum(np.maximum(-4 - de, de - 66), 0)); k = (1 - sm(0, 62, far_)) * (de > -7); h = (h.ravel() * (1 - k) + (s['y'] - .12) * k).reshape(h.shape)
import os
if os.path.exists('tools/land/fuels.json'): # and one for each filling station in town, where the last layout put them. Moved one? Run the lot twice
    for f in json.load(open('tools/land/fuels.json')):
        if f.get('lot'): continue
        p0 = np.array([f['x'], f['z']]); b = -np.array([f['ox'], f['oz']]); q = pts - p0; al = np.abs(q @ np.array([-b[1], b[0]])); de = q @ b; far_ = np.maximum(np.maximum(al - 16, 0), np.maximum(np.maximum(-de - 1, de - 26), 0)); y0 = float(h[int(round((p0[1] - Z0) / S)), int(round((p0[0] - X0) / S))]); k = (1 - sm(0, 14, far_)) * sm(.5, 5, oth); h = (h.ravel() * (1 - k) + y0 * k).reshape(h.shape)
for o in out: # and whatever was done to the ground since, it never comes up through a road
    if o['kind'] in 'tdp': continue
    f = np.linspace(0, len(o['xz']) - 1, (len(o['xz']) - 1) * 4 + 1); i = np.arange(len(o['xz'])); ok_ = ~o['deck'][np.round(f).astype(int)]; X = np.c_[np.interp(f, i, o['xz'][:, 0]), np.interp(f, i, o['xz'][:, 1])][ok_]; Y = np.interp(f, i, o['y'])[ok_]; d, j = cKDTree(X).query(pts, distance_upper_bound=o['hw'] + 5.0); near = np.isfinite(d); hh_ = h.ravel(); hh_[near] = np.minimum(hh_[near], Y[j[near]] - .10 + .5 * np.maximum(d[near] - o['hw'] - 3.0, 0)); h = hh_.reshape(h.shape)
# ---- where one road runs into another only the bigger one is drawn
rank = dict(r=5, m=4, a=3, b=2, s=1.5, c=1, w=.5, d=.4, p=.3)
def segd(q, p):
    a, b = p[:-1], p[1:]; d = b - a; k = np.clip(((q[:, None] - a) * d).sum(2) / (d * d).sum(1), 0, 1); return np.hypot(*np.moveaxis(q[:, None] - a - d * k[..., None], 2, 0)).min(1)
for i, o in enumerate(out):
    m = (o['xz'][:-1] + o['xz'][1:]) * .5; o['hide'] = np.zeros(len(m), bool)
    for j, u in enumerate(out):
        if j != i and 't' not in o['kind'] + u['kind'] and not (o['kind'] == 'm' and u['kind'] == 'm') and (rank[u['kind']], -j) > (rank[o['kind']], -i):
            lo = u['xz'].min(0) - 12; hi = u['xz'].max(0) + 12
            if ((m > lo) & (m < hi)).all(1).any(): o['hide'] |= segd(m, u['xz']) < u['hw'] - 1.6
aprons = []
for k, l in fix.items():
    if k in rounds or len(l) < 2 or k[0] == 'x': continue
    aprons.append([k[0], round(float(l[0][0]['y'][l[0][1]]), 2), k[1], max(HW[L['kind']] for L, _ in l) + 1.6, int(any(L['kind'] == 's' for L, _ in l))])
aprons.append([938, round(float(map_coordinates(h, [[(-1075 - Z0) / S], [(938 - X0) / S]], order=1)[0]) + .13, 2), -1075, 9, 1])
aprons.append([1896.5, round(float(map_coordinates(h, [[(-1579 - Z0) / S], [(1896.5 - X0) / S]], order=1)[0]) + .13, 2), -1579, 13, 1])  # the turning circle outside the city station
# ---- fields
site = []; 
for a in np.arange(X0 - 200, X1 + 200, 118):
    for b in np.arange(Z0 - 200, Z1 + 200, 96): site.append((a + rng.normal() * 24 + (30 if int(b / 96) % 2 else 0), b + rng.normal() * 20))
site = np.array(site); wx = gx + 14 * noise(150, 21); wz = gz + 14 * noise(150, 22); fid = cKDTree(site).query(np.c_[wx.ravel(), wz.ravel()])[1].reshape(h.shape)
# 0-3 pasture, 4 wheat, 5 rape, 6 ploughed, 7 stubble, 8 wood, 9 heath, 10 town grass, 11 sand, 12 chalk, 13 verge, 14 shallows
kind = rng.choice(9, len(site), p=[.17, .17, .13, .11, .12, .07, .06, .07, .10]); kind[np.hypot((site[:, 0] - 1250) / 260, (site[:, 1] + 1230) / 140) < 1] = 9; pal = kind[fid].astype(np.uint8)
allp = np.vstack([o['xz'] for o in out]); allw = np.concatenate([np.full(len(o['xz']), o['hw']) for o in out]); D, I = cKDTree(allp).query(pts); D = (D - allw[I]).reshape(h.shape)
built = np.min([ell(q['c'], q['r']) for q in PLACES], 0); gy, gxx = np.gradient(h, S); steep = np.hypot(gy, gxx)
park = np.zeros(h.shape, bool)
for s in services: q = pts - s['p']; b = -s['o']; pal[((np.abs(q @ np.array([-b[1], b[0]])) < 62) & (q @ b > -8) & (q @ b < 68)).reshape(h.shape)] = 10
for c, r in PARKS: park |= np.hypot((gx - c[0]) / r[0], (gz - c[1]) / r[1]) < 1.12
back = (D > 38) & ~park; tn = (built < 1.0) & ~back; deep = (built < .8) & back; pick = fid % 3; pal[deep] = np.choose(pick, [6, 8, 1])[deep] # behind the gardens it is all in use: farmland round the outside, allotments, copses and paddocks within
pal[tn] = 10; pal[(gz > -650) | (np.hypot(gx + 330, gz + 700) < 60)] = 1; pal[(D < 5.5)] = 13
for r in ROUND: pal[np.hypot(gx - r['c'][0], gz - r['c'][1]) < r['r'] + 9] = 13
for r in ROUND: D = np.where(np.hypot(gx - r['c'][0], gz - r['c'][1]) < r['r'], 0, D)
pal[rd < 11] = 13; pal[(h < 2.6) & (off > -48) & (gx > 200)] = 11; soft = np.any([np.hypot(*(pts - s['p'] + s['o'] * 30).T) < 190 for s in services], 0).reshape(h.shape); pal[(steep > .62) & ~soft] = 12; pal[(steep > .5) & soft] = 0; pal[(h < -.8)] = 11
# hedges along the field edges
v = Voronoi(site); hedges = []; N1, N2 = noise(150, 21), noise(150, 22); FL = {}; T = lambda q: q - 14 * np.c_[map_coordinates(N1, [(q[:, 1] - Z0) / S, (q[:, 0] - X0) / S], order=1, mode='nearest'), map_coordinates(N2, [(q[:, 1] - Z0) / S, (q[:, 0] - X0) / S], order=1, mode='nearest')]
at = lambda M, q: map_coordinates(FL.setdefault(id(M), M.astype(np.float32)), [(q[:, 1] - Z0) / S, (q[:, 0] - X0) / S], order=1, mode='nearest')
for (a, b), (s, t) in zip(v.ridge_points, v.ridge_vertices):
    if s < 0 or t < 0 or (kind[a] == 8 and kind[b] == 8) or kind[a] == 9 or kind[b] == 9: continue
    p, q = v.vertices[s], v.vertices[t]; n = int(np.hypot(*(q - p)) / 4) + 2
    if n > 120 or n < 7: continue
    l = T(p + (q - p) * np.linspace(0, 1, n)[:, None]); ok = (l[:, 0] > X0 + 8) & (l[:, 0] < X1 - 8) & (l[:, 1] > Z0 + 8) & (l[:, 1] < Z1 - 45); ok &= (at(D, l) > 4.2) & (at(tn, l) < .3) & (at(rd, l) > 12) & np.all([np.hypot(*(l - s['p'] + s['o'] * 30).T) > 82 for s in services], 0) & (at(h, l) > 3.2) & (at(steep, l) < .5) & ((at(off, l) < -60) | (l[:, 0] < 200)); g = rng.integers(4, n - 1); ok[g - 1:g + 1] = False   # a gateway somewhere
    i = 0
    while i < n:
        if not ok[i]: i += 1; continue
        j = i
        while j < n and ok[j]: j += 1
        if j - i > 2: hedges.append(np.round(l[i:j], 1).tolist())
        i = j
# roadside hedges on the country roads
for o in out:
    if o['kind'] not in 'bc' or o['way']: continue
    p = o['xz']; t = np.gradient(p, axis=0); t /= np.hypot(*t.T)[:, None]; sd = np.c_[-t[:, 1], t[:, 0]]
    for s in (-1, 1):
        l = p + sd * s * (o['hw'] + 2.6); ok = (at(D, l) > 2.0) & (at(built, l) > 1.0) & (at(rd, l) > 13) & (at(h, l) > 2.8) & ((at(off, l) < -70) | (l[:, 0] < 200)); ok &= gaussian_filter1d(rng.random(len(l)), 4) < .545; i = 0
        while i < len(l):
            if not ok[i]: i += 1; continue
            j = i
            while j < len(l) and ok[j]: j += 1
            if j - i > 2: hedges.append(np.round(l[i:j], 1).tolist())
            i = j
# ---- out it goes
q = np.round((h + 20) * 100).clip(0, 65535).astype('<u2'); raw = q.tobytes() + pal.astype(np.uint8).tobytes(); open('assets/land/land.bin', 'wb').write(zlib.compress(raw, 9)); open('tools/land/ground.bin', 'wb').write(zlib.compress(raw, 9)) # the second is the land before raise.gd cuts the plots into it
r2 = lambda a: np.round(np.asarray(a, float), 2).tolist()
js = dict(services=[[round(float(v), 3) for v in (*s['p'], *s['o'])] for s in services], cross=[[round(float(L['xz'][i][0]), 2), round(float(L['y'][i]), 2), round(float(L['xz'][i][1]), 2), L['n'], HW[L["kind"]], int(j)] for L, i, j in cross], stations=[list(q) for q in STATIONS], aprons=aprons, coast=[list(p) for p in COAST], x0=X0, z0=Z0, s=S, nx=nx, nz=nz, roads=[dict(n=o['n'], k=o['kind'], hw=o['hw'], way=o['way'], open=o['open'], end=o.get('end', 0), ring=o.get('ring', 0), a=list(o['ends'][0]), b=list(o['ends'][1]), p=np.round(np.c_[o['xz'][:, 0], o['y'], o['xz'][:, 1]], 2).ravel().tolist(), deck=np.flatnonzero(o['deck']).tolist(), hide=np.flatnonzero(o['hide']).tolist()) for o in out],
    rounds=[dict(n=r['n'], x=r['c'][0], z=r['c'][1], r=r['r'], hw=r['hw'], y=round(r['y'], 2)) for r in ROUND], rivers=[dict(n=r['n'], w=r['w'], p=np.round(np.c_[r['xz'][:, 0], r['y'], r['xz'][:, 1]], 2).ravel().tolist()) for r in rivers], hedges=[np.ravel(l).tolist() for l in hedges], places=[dict(n=p['n'], x=p['c'][0], z=p['c'][1], rx=p['r'][0], rz=p['r'][1]) for p in PLACES])
json.dump(js, open('assets/land/land.json', 'w'), separators=(',', ':')); print('bin', os.path.getsize('assets/land/land.bin'), 'json', os.path.getsize('assets/land/land.json'), 'hedges', len(hedges), 'high', h.max())
for o in out: s = np.abs(np.diff(o['y'])) / np.hypot(*np.diff(o['xz'], axis=0).T); len(sys.argv) > 1 and print(o['n'], o['kind'], len(o['y']) * 5, 'm  steepest %.3f' % s.max(), 'y', o['y'].min().round(1), o['y'].max().round(1), 'bridge' if o['deck'].any() else '')
if len(sys.argv) > 1:
    from PIL import Image; C = np.array([[106,160,78],[118,168,84],[96,150,72],[130,172,92],[222,196,102],[232,214,60],[146,108,78],[202,180,124],[70,116,62],[150,130,90],[120,170,92],[238,220,170],[232,230,220],[112,158,80],[90,170,190]], np.uint8); im = C[pal].astype(float); lit = np.clip(1 + (gxx - gy) * 1.2, .55, 1.4); im *= lit[..., None]; im[h < -1.5] = (70, 130, 170); I_ = Image.fromarray(im.clip(0, 255).astype(np.uint8)).resize((nx * 2, nz * 2)); from PIL import ImageDraw; d = ImageDraw.Draw(I_); f = lambda p: [((x - X0) / S * 2, (z - Z0) / S * 2) for x, z in p]
    for l in hedges: d.line(f(l), fill=(50, 90, 45))
    for r in rivers: d.line(f(r['xz']), fill=(70, 130, 170), width=3)
    for o in out: d.line(f(o['xz']), fill={'m': (40, 60, 160), 'a': (30, 110, 60), 'r': (60, 60, 60)}.get(o['kind'], (70, 70, 74)), width=4 if o['kind'] in 'mar' else 3)
    I_.save(sys.argv[1], quality=88)
