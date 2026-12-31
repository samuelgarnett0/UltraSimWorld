"""Puts the buildings along the streets of the county -> assets/land/lots.json (shops, built with the town) and tools/land/homes.json (everything else, built by tools/land/raise.tscn).
Run after bake.py."""
import json, zlib, sys, os, numpy as np
from collections import Counter
from scipy.spatial import cKDTree
from scipy.ndimage import map_coordinates
sys.path.insert(0, os.path.dirname(__file__)); from county import *
L = json.load(open('assets/land/land.json')); nx, nz = L['nx'], L['nz']; raw = zlib.decompress(open('tools/land/ground.bin', 'rb').read()); H = np.frombuffer(raw[:nx * nz * 2], '<u2').reshape(nz, nx) * .01 - 20
info = json.load(open('assets/street/shops.json')); rng = np.random.default_rng(7); soil = lambda p: map_coordinates(H, [(p[:, 1] - Z0) / S, (p[:, 0] - X0) / S], order=1, mode='nearest')
def fine(p, st=1.0): p = np.asarray(p, float); d = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]; q = np.arange(0, d[-1], st); return np.c_[np.interp(q, d, p[:, 0]), np.interp(q, d, p[:, 1])], q
R = []
for r in L['roads']: p = np.array(r['p']).reshape(-1, 3)[:, [0, 2]]; f, q = fine(p); r['f'] = f; c3 = np.array(r['p']).reshape(-1, 3); r['p3'] = np.c_[f[:, 0], np.interp(q, np.r_[0, np.cumsum(np.hypot(*np.diff(c3[:, [0, 2]], axis=0).T))], c3[:, 1])]; r['pv'] = dict(s=2.7, p=.3, w=.4, d=.4, t=5.6).get(r['k'], 1.2); R.append(r)
allp = np.vstack([r['f'] for r in R]); allw = np.concatenate([np.full(len(r['f']), r['hw'] + r['pv']) for r in R]); rt = cKDTree(allp); own = np.concatenate([np.full(len(r['f']), i) for i, r in enumerate(R)])
riv = cKDTree(np.vstack([fine(np.array(r['p']).reshape(-1, 3)[:, [0, 2]])[0] for r in L['rivers']])); coast = np.array(L['coast'], float)
def clear(p): # how far past the back of the pavement each point is
    d, i = rt.query(p, k=24); return (d - allw[i]).min(1)
DIM = dict(terr=(2.2, 8.5, 6), semi=(5.5, 8.5, 8), geo=(1.8, 12, 5), cott=(.9, 7.5, 6), villa=(9, 10, 9), shop=(0, 9, 4), big=(0, 0, 4)); WID = dict(terr=5.4, semi=11, geo=7.4, cott=6.2, villa=12); GAP = dict(terr=0, semi=4, geo=0, cott=0, villa=9.5)
done = []; grid = {}
def corners(p, o, x0, x1, z0, z1): b = -o; s = np.array([-b[1], b[0]]) * -1; return np.array([p + s * x0 + b * z0, p + s * x1 + b * z0, p + s * x1 + b * z1, p + s * x0 + b * z1])
def hit(A, B):
    for P in (A, B):
        for i in range(2): e = P[i + 1] - P[i]; n = np.array([-e[1], e[0]]) / np.hypot(*e); a = A @ n; b = B @ n
        # both axes of each box
        for i in range(2):
            e = P[i + 1] - P[i]; n = np.array([-e[1], e[0]]) / np.hypot(*e); a = A @ n; b = B @ n
            if a.max() <= b.min() + .06 or b.max() <= a.min() + .06: return False
    return True
def taken(A):
    lo = np.floor(A.min(0) / 40).astype(int); hi = np.floor(A.max(0) / 40).astype(int); seen = set()
    for i in range(lo[0], hi[0] + 1):
        for j in range(lo[1], hi[1] + 1):
            for k in grid.get((i, j), ()):
                if k not in seen:
                    seen.add(k)
                    if hit(A, done[k]): return True
    return False
def keep(A):
    lo = np.floor(A.min(0) / 40).astype(int); hi = np.floor(A.max(0) / 40).astype(int); done.append(A)
    for i in range(lo[0], hi[0] + 1):
        for j in range(lo[1], hi[1] + 1): grid.setdefault((i, j), []).append(len(done) - 1)
def land(A, inset=.35):
    c = A.mean(0); u = np.linspace(0, 1, 6); P = np.array([(A[0] * (1 - a) + A[1] * a) * (1 - b) + (A[3] * (1 - a) + A[2] * a) * b for a in u for b in u]); c = clear(P)
    if c.min() < -inset or riv.query(P)[0].min() < 8: return False
    h = soil(P); cz = np.interp(P[:, 0], coast[:, 0], coast[:, 1]); return h.min() > 2.2 and h.max() - h.min() < 3.4 and (P[:, 1] - cz).max() < -24
homes = []; shops = []
def put(kind, p, o, w, street, opt=None, d=None, yard=None):
    z0, dd, yd = DIM[kind]; dd = d or dd; yd = yd if yard is None else yard; xl, xr = -w / 2, w / 2
    if kind == 'villa': xr += 4.2
    A = corners(p, o, xl, xr, .0, z0 + dd)
    if not land(A) or taken(A): return False
    y = 0
    if yd:
        for t in (yd, yd * .55):
            B = corners(p, o, xl, xr, z0 + dd, z0 + dd + t)
            if land(B, -.6) and not taken(B): y = t; keep(B); break
    keep(A); row = dict(k=kind, x=round(p[0], 2), z=round(p[1], 2), ox=round(o[0], 4), oz=round(o[1], 4), w=round(w, 2), st=street, y=round(y, 1)); row.update(opt or {}); (shops if kind == 'shop' else homes).append(row); return True
def side(r, s): # points along the back of the pavement and which way is out to the road; s=-1 left, 1 right
    f = r['f']; t = np.gradient(f, axis=0); t /= np.hypot(*t.T)[:, None]; sd = np.c_[-t[:, 1], t[:, 0]] * s; return f + sd * (r['hw'] + r['pv'] + .32), -sd
def road(n, i=0): return [r for r in R if r['n'] == n and r['k'] != 'r'][i]
def chord(P, a, w): # a frontage w wide starting a metres along: its middle and the way it faces
    b = a + w
    if b >= len(P) - 1: return None
    q = lambda v: P[int(v)] * (1 - v % 1) + P[int(v) + 1] * (v % 1); A, B = q(a), q(b); return (A + B) / 2, B - A
def fill(n, s, a, b, kinds, run=(4, 8), opt=None, i=0):
    r = road(n, i); P, O = side(r, s); N = len(P); t = a * N; end = b * N; w0 = 0
    while t < end:
        kd = kinds[rng.integers(len(kinds))]; m = int(rng.integers(*run)) if GAP[kd] == 0 else 1; col = 0
        for _ in range(m):
            w = WID[kd]; c = chord(P, t, w)
            if c is None or t + w > end + 2: t = end; break
            p, e = c; o = O[int(t + w / 2)]; e = e / np.hypot(*e); o2 = np.array([-e[1], e[0]]); o2 = o2 if o2 @ o > 0 else -o2; q = P[int(t + w / 2)]
            if (q - p) @ o2 < 0: p = q                                     # on the inside of a bend, stand back from it
            op = dict(opt or {}); ww = np.hypot(*(np.asarray(chord(P, t, w)[1]))) - .02 if GAP[kd] == 0 else w
            if put(kd, p, o2, ww if kd != 'villa' else w, r['n'], op): t += w + GAP[kd]; col += 1
            else: t += 1.5; col = 0
        t += (GAP[kd] or 2.6)
    return
def row(n, s, a, ids, up=None, i=0):
    r = road(n, i); P, O = side(r, s); t = a * len(P); left = list(ids); tries = 0
    while left and t < len(P) - 6:
        w = info[left[0]]['w']; c = chord(P, t, w)
        if c is None: break
        p, e = c; o = O[int(t + w / 2)]; e = e / np.hypot(*e); o2 = np.array([-e[1], e[0]]); o2 = o2 if o2 @ o > 0 else -o2; q = P[int(t + w / 2)]
        if (q - p) @ o2 < 0: p = q
        if put('shop', p, o2, w, r['n'], dict(id=left[0])): t += w; left.pop(0)
        else: t += 1.0
    if left: print('no room on', n, s, 'for', left)
def big(n, s, a, w, d, h, name='', i=0, **o):
    r = road(n, i); P, O = side(r, s); N = len(P)
    for da in np.arange(0, .5, .01):
        for sg in (1, -1):
            j = int(np.clip(a + da * sg, 0, .999) * N); back = o.get('back', 0)
            if put('big', P[j] - O[j] * back, O[j], w, r['n'], dict(d=d, h=h, name=name, **{k: v for k, v in o.items() if k != 'back'}), d=d): return
    print('no room for', name or n)
fuels = []; parks = []
def fuel_at(p, o, name, x=0.): b = -o; s = np.array([-b[1], b[0]]) * -1; p = p + s * x; fuels.append(dict(x=round(p[0], 2), z=round(p[1], 2), ox=round(o[0], 4), oz=round(o[1], 4), nm=name, w=30, d=25))
def fuel(n, s, a, name, i=0): # a filling station with its side to the street
    r = road(n, i); P, O = side(r, s); N = len(P)
    for da in np.arange(0, .6, .01):
        for sg in (1, -1):
            j = int(np.clip(a + da * sg, .02, .98) * N); A = corners(P[j], O[j], -15, 15, .0, 25)
            if land(A, .6) and not taken(A): keep(A); fuel_at(P[j], O[j], name); return
    print('no room for', name)
def carpark(p, o, x0, n, z, turn=0): # bays in a row, noses in
    b = -o; s = np.array([-b[1], b[0]]) * -1
    for i in range(n): q = p + s * (x0 + i * 2.7) + b * z; f = b if not turn else o; parks.append([round(q[0], 2), round(q[1], 2), round(f[0], 4), round(f[1], 4), int(rng.random() < .62)])
for sx, sz, sox, soz in L['services']: # fuel at one end, then the shops, then somewhere to sleep
    p = np.array([sx, sz]); o = np.array([sox, soz]); b = -o; s = np.array([-b[1], b[0]]) * -1; keep(corners(p, o, -60, 60, -4, 66)); fuel_at(p + b * 6, o, 'Fleece Down Fuel', -36); x = -14
    for id_ in ['cafe', 'news', 'arcade']: w = info[id_]['w']; q = p + s * (x + w / 2) + b * 38; shops.append(dict(k='shop', x=round(q[0], 2), z=round(q[1], 2), ox=round(o[0], 4), oz=round(o[1], 4), w=round(w, 2), st='Fleece Down Services', y=0, id=id_)); x += w
    q = p + s * (x + 20) + b * 38; homes.append(dict(k='big', x=round(q[0], 2), z=round(q[1], 2), ox=round(o[0], 4), oz=round(o[1], 4), w=34, st='Fleece Down Services', y=0, d=13, h=6.6, name='The Dozy Lodge', col='e6dcc6', style=1, side=8, scol='2a3560', roof='gable', rh=2.4, rs=9, sy=5.4)); fuels[-1]['lot'] = 1
    carpark(p, o, -12, 22, 13); carpark(p, o, -12, 22, 22, 1)
# ================================================================ who goes where
# --- the city
big('Westover Parade', 1, .55, 40, 26, 21, 'The Royal Dolphin Hotel', col='f3ead6', style=2, side=2, scol='7a2f3c', sy=4.6, back=6)
big('Westover Parade', -1, .16, 54, 40, 13, 'Priory Shopping Centre', col='dfe5ea', style=5, side=5, scol='2f6fa8', sy=5.0, back=5)
big('Poole Road', -1, .80, 24, 20, 48, 'Bournestone House', col='c4ced8', style=5, side=5, scol='2a3560', back=4)
big('Old Priory Road', -1, .05, 26, 22, 39, 'Lansmere Point', col='aebccb', style=5, side=5, scol='19808a', back=4)
big('Westover Parade', 1, .10, 22, 22, 57, 'Dolphin Tower', col='e6ebef', style=5, side=5, scol='15151f', back=4)
big('Poole Road', 1, .62, 30, 18, 27, 'Wessex Gate', col='b9a58d', style=5, side=5, scol='3f5f7a', back=3)
big('Undercliff Drive', -1, .60, 34, 18, 30, 'Cliffside Court', col='f4f1ea', style=5, side=5, scol='2f6fa8', back=4)
big('Undercliff Drive', -1, .36, 30, 18, 24, 'Durley Sands Hotel', col='f3e3c3', style=2, side=2, scol='b3202f', back=4)
big('Undercliff Drive', -1, .82, 36, 24, 12, 'Havenbourne Pavilion', col='f0e4cf', style=2, side=2, scol='b3202f', ink='ffd23f', sy=4.6, back=5)
big('East Overcliff', -1, .22, 34, 18, 18, 'The Alum Hotel', col='fdfaf0', style=2, side=2, scol='2a3560', back=6)
big('East Overcliff', 1, .45, 30, 16, 24, 'Overcliff Heights', col='dcd3c2', style=5, side=5, scol='6b4a38', back=5)
big('Bath Hill', 1, .5, 30, 18, 33, 'Bath Hill Court', col='e8e2d6', style=5, side=5, scol='2d6f5a', back=5)
big('Bath Hill', -1, .4, 26, 18, 21, 'Harcourt House', col='c9b08a', style=1, side=8, scol='15151f', back=4)
big('West Cliff Road', 1, .30, 34, 18, 21, 'Mermaid Quay Hotel', col='e9f0f2', style=2, side=2, scol='19808a', back=5)
big('Charminster Avenue', 1, .10, 50, 24, 15, 'Havenbourne University', col='c7d3da', style=5, side=5, scol='6b2350', back=8)
big('Alder Road', 1, .35, 56, 26, 18, 'Havenbourne Royal Hospital', col='dfe7ea', style=5, side=5, scol='3f63c9', back=10)
big('Charminster Avenue', -1, .62, 40, 26, 9, 'Cherries Leisure Centre', col='cfd6e4', style=6, side=6, scol='b3202f', back=8)
big('Queens Park Road', 1, .45, 40, 20, 9, 'Queens Park School', col='a4553e', style=1, side=8, roof='gable', rh=3, rs=9, scol='2a3560', back=8)
big('Quay Road', -1, .30, 22, 14, 12, 'The Old Customs Rooms', col='b7694c', style=1, side=8, scol='15151f', back=1)
ln = next(r for r in R if r['k'] == 't')
for (n, x, hl), (w, d, h, col, st, sd) in zip(L['stations'], [(17, 6.5, 4.2, 'b7694c', 1, 8), (48, 12, 7.5, 'b7694c', 1, 8)]): # the station buildings, their backs to the platform
    f = ln['f']; i = int(np.abs(f[:, 0] - x).argmin()); u = f[i + 1] - f[i]; u /= np.hypot(*u); s = np.array([-u[1], u[0]]) * (1 if n == 'Little Fleece' else -1); s = s if n != 'Little Fleece' or s[1] > 0 else -s
    if n != 'Little Fleece': s = s if s[1] < 0 else -s
    p = f[i] + s * (8.4 + d) - u * (6 if n == 'Little Fleece' else 4); homes.append(dict(k='big', x=round(p[0], 2), z=round(p[1], 2), ox=round(s[0], 4), oz=round(s[1], 4), w=w, st='Station Approach', y=0, d=d, h=h, name=n, col=col, style=st, side=sd, roof='gable', rh=2.6, rs=9, scol='15151f', sz=.8, sy=3.6, stn=1)); keep(corners(p, s, -w / 2, w / 2, 0, d)); keep(corners(p + s * 26, s, -w / 2 - 3, w / 2 + 3, 0, 26)); keep(corners(f[i] + s * 13, s, -hl, hl, 0, 26))
fuel('Poole Road', 1, .36, 'Saltway Fuel, Poole Road'); fuel('Charminster Avenue', 1, .55, 'Pegasus Fuels'); fuel('Quay Road', -1, .72, 'Harbourside Fuel'); fuel('East Overcliff', -1, .8, 'Overcliff Garage')
fuel('Dorchester Road', 1, .18, 'Fleece Bridge Garage'); fuel('Goldcroft', -1, .3, 'Glovers Garage')
row('Old Priory Road', 1, .13, ['bank', 'clothes', 'shoes', 'phones', 'chemist', 'cafe', 'books', 'optician', 'toys', 'bakery', 'travel', 'cards', 'jobs'])
row('Old Priory Road', -1, .17, ['music', 'hair', 'super', 'tech', 'charity', 'pizza', 'barber', 'sweets', 'antiques', 'estate', 'vape'])
row('Westover Parade', -1, .52, ['club', 'pub', 'arcade', 'icecream', 'chippy', 'gallery', 'surf'])
row('Westover Parade', 1, .78, ['icecream', 'cafe', 'kipper'])
row('Poole Road', 1, .10, ['news', 'curry', 'launderette', 'bookies', 'kebab', 'offie', 'pawn'])
row('Poole Road', -1, .12, ['pub', 'secondhand', 'tattoo', 'white', 'furniture', 'nails' if 'nails' in info else 'hair', 'gym', 'brown'])
row('Quay Road', -1, .55, ['pub', 'kipper', 'chandler', 'cafe', 'antiques']); row('Quay Road', 1, .50, ['surf', 'pub', 'chippy'])
row('Winton Grove', 1, .05, ['news', 'chippy', 'grocer', 'launderette']); row('Charminster Avenue', -1, .30, ['news', 'butcher', 'bakery', 'hardware', 'cycles', 'pets'])
fill('Quay Road', -1, .02, .98, ['geo', 'terr'], (3, 6)); fill('Quay Road', 1, .02, .98, ['geo', 'terr'], (3, 6))
fill('West Cliff Road', -1, .02, .98, ['geo', 'villa', 'geo'], (3, 6)); fill('West Cliff Road', 1, .02, .98, ['geo', 'villa'], (3, 6)); fill('Undercliff Drive', -1, .05, .97, ['geo'], (4, 8))
for q in (1, -1):
    fill('Old Priory Road', q, .05, .66, ['geo', 'terr'], (4, 8)); fill('Old Priory Road', q, .62, .99, ['terr', 'semi', 'semi'], (4, 8)); fill('Poole Road', q, .06, .94, ['geo', 'terr'], (3, 7)); fill('Westover Parade', q, .06, .95, ['geo'], (3, 6)); fill('Bath Hill', q, .04, .96, ['geo', 'villa'], (3, 5))
    fill('East Overcliff', q, .04, .96, ['villa', 'villa', 'geo'], (3, 5)); fill('Charminster Avenue', q, .03, .97, ['terr', 'semi', 'terr'], (5, 9)); fill('Winton Grove', q, .03, .97, ['terr'], (5, 10)); fill('Cardigan Road', q, .06, .94, ['terr'], (5, 9)); fill('Alder Road', q, .03, .97, ['semi'])
    fill('Herbert Avenue', q, .03, .97, ['semi', 'terr'], (4, 7)); fill('Library Road', q, .04, .96, ['terr'], (5, 9)); fill('Queens Park Road', q, .04, .96, ['semi', 'villa']); fill('Durley Chine', q, .04, .96, ['geo', 'semi'], (3, 5))
    for c in ('Meyrick Close', 'Talbot Close', 'Knyveton Close', 'Quarr Close', 'Vicarage Close'): fill(c, q, .04, 1, ['semi'])
# --- Glovestock
big('Hendford', 1, .55, 30, 20, 12, 'Glovestock Town Hall', col='c9b08a', style=2, side=2, scol='2a3560', back=5)
big('Tannery Row', 1, .5, 44, 22, 10, 'Pitard & Sons Gloves', col='a4553e', style=1, side=8, roof='gable', rh=3, rs=9, scol='6b4a38', back=3)
big('Penn Hill', -1, .55, 40, 18, 9, 'Glovestock School', col='b7694c', style=1, side=8, roof='gable', rh=3, rs=9, scol='2d6f5a', back=8)
row('Princes Street', 1, .10, ['bank', 'bakery', 'charity', 'chemist', 'clothes', 'news', 'hair']); row('Princes Street', -1, .10, ['pub', 'butcher', 'shoes', 'cafe', 'books', 'curry', 'bookies']); row('Hendford', -1, .10, ['super', 'pub', 'antiques', 'barber']); row('Hendford', 1, .10, ['chippy', 'offie', 'hardware'])
for q in (1, -1):
    fill('Hendford', q, .06, .97, ['terr', 'geo'], (3, 6), dict(stone=1)); fill('Princes Street', q, .06, .97, ['terr', 'cott'], (3, 6), dict(stone=1)); fill('Tannery Row', q, .03, .97, ['terr'], (6, 10)); fill('Penn Hill', q, .03, .97, ['semi', 'semi', 'villa']); fill('Bond Street', q, .04, .96, ['terr', 'semi'], (5, 8)); fill('Goldcroft', q, .04, .96, ['semi'])
    fill('Long Ash Lane', q, .925, .985, ['semi', 'cott'], (3, 5)); fill('Sherborne Way', q, .02, .115, ['semi', 'cott'], (3, 5))
# --- Little Fleece
row('Dorchester Road', -1, .30, ['pub', 'news']); row('Dorchester Road', 1, .58, ['cafe', 'antiques'])
for q in (1, -1):
    fill('Dorchester Road', q, .03, .97, ['cott'], (2, 4), dict(th=1)); fill('Spring Lane', q, .06, .97, ['cott'], (2, 4), dict(th=1)); fill('Duck Street', q, .06, 1, ['cott', 'semi'], (2, 4), dict(th=1))
# ---- everything else that stands about: [what, x, z, turn, size, height to stand at or None]
bits = []; pal = np.frombuffer(raw[nx * nz * 2:], np.uint8).reshape(nz, nx); P_ = lambda p: pal[np.clip(np.round((p[:, 1] - Z0) / S).astype(int), 0, nz - 1), np.clip(np.round((p[:, 0] - X0) / S).astype(int), 0, nx - 1)]
def free(p, m): return not taken(np.array([p + [-m, -m], p + [m, -m], p + [m, m], p + [-m, m]]))
def bit(n, p, turn=0., s=1., y=None): bits.append([n, round(float(p[0]), 2), round(float(p[1]), 2), round(float(turn), 3), round(float(s), 2), y])
def face(o): return float(np.arctan2(-o[0], -o[1]))
TREE = ['tree_a', 'tree_a', 'tree_b', 'tree_d', 'tree_c', 'tree_e']
for pl in PLACES:
    n = int(pl['r'][0] * pl['r'][1] * 3.14 / 210); c = np.array(pl['c'], float); r = np.array(pl['r'], float); q = c + r * 1.02 * (rng.random((n, 2)) * 2 - 1); q = q[(((q - c) / r) ** 2).sum(1) < 1.05]; ok = (clear(q) > 1.6) & (P_(q) == 10) & (soil(q) > 2.6) & (riv.query(q)[0] > 7); near = clear(q)
    for p in q[ok]:
        if free(p, 1.6): bit(TREE[rng.integers(6)], p, rng.random() * 6.28, rng.uniform(.75, 1.5))
    for p in (c + r * (rng.random((n // 2, 2)) * 2 - 1)):
        if clear(p[None])[0] > .8 and P_(p[None])[0] == 10 and soil(p[None])[0] > 2.6 and free(p, .7): bit('shrub', p, rng.random() * 6.28, rng.uniform(.7, 1.4))
for pl in PLACES: # allotments: a grid of plots with a shed each, rows of green, water butts
    c = np.array(pl['c'], float); r = np.array(pl['r'], float)
    for gx_ in np.arange(c[0] - r[0], c[0] + r[0], 9.0):
        for gz_ in np.arange(c[1] - r[1], c[1] + r[1], 13.0):
            p = np.array([gx_, gz_]); pr = np.array([p, p + [4, 0], p - [4, 0], p + [0, 6], p - [0, 6]])
            if (((p - c) / r) ** 2).sum() > .64 or (P_(pr) != 6).any() or not free(p, 4): continue
            if rng.random() < .7: bit('hut', p + [2.4, -4.4], rng.integers(4) * 1.571, rng.uniform(.75, .95))
            for row in range(int(rng.integers(2, 5))):
                for q in range(5): rng.random() < .85 and bit('shrub', p + [-3.0 + row * 1.5, -2.6 + q * 1.5], rng.random() * 6.28, rng.uniform(.35, .7))
for c, r in PARKS: # flower beds, benches along the paths, and more trees than anywhere
    for k in range(int(r[0] * r[1] / 95)):
        p = np.array(c) + np.array(r) * (rng.random(2) * 2 - 1)
        if clear(p[None])[0] > 1.4 and free(p, 1.5): bit(TREE[rng.integers(6)] if rng.random() < .8 else 'tree_p', p, rng.random() * 6.28, rng.uniform(.8, 1.6))
for r in R:
    if r['k'] not in 'pw': continue
    f = r['f']; t = np.gradient(f, axis=0); t /= np.hypot(*t.T)[:, None]; sd = np.c_[-t[:, 1], t[:, 0]]
    if r['k'] == 'p':
        for i in range(9, len(f) - 9, 19): s = 1 if (i // 19) % 2 else -1; o = -sd[i] * s; bit(['bench', 'bed', 'bed', 'bench', 'bin_', 'bed'][(i // 19) % 6], f[i] + sd[i] * s * (r['hw'] + .75), face(o))
        for i in range(4, len(f) - 4, 24): bit('lamp_vic', f[i] - sd[i] * (r['hw'] + .5), face(sd[i]))
    else: # the promenade: railings to seaward, huts and benches behind
        for i in range(6, len(f) - 6, 1):
            if i % 44 > 5: bit('rail', f[i] + sd[i] * (r['hw'] + .1), face(-sd[i]), 1.02)
        for i in range(10, len(f) - 10, 22): bit('bench', f[i] - sd[i] * (r['hw'] - .7), face(sd[i])); bit('lamp_vic', f[i + 8] - sd[i + 8] * (r['hw'] - .4), face(sd[i + 8]))
        for i in range(12, len(f) - 30, 3):
            if (i // 60) % 3 != 2: p = f[i] - sd[i] * (r['hw'] + 1.6); (clear(p[None])[0] > .7) and bit('hut', p, face(sd[i]))
sx = np.arange(1770, 2560, 7.0)
for x in sx:
    z = np.interp(x, coast[:, 0], coast[:, 1]) - rng.uniform(14, 34); p = np.array([x + rng.uniform(-3, 3), z])
    if soil(p[None])[0] < 2.6 and clear(p[None])[0] > 2 and rng.random() < .6: k = rng.random(); bit('parasol' if k < .4 else 'deckchair', p, rng.uniform(-.5, .5) + 3.14, 1); k < .4 and bit('deckchair', p + [1.1, .3], rng.uniform(-.4, .4) + 3.14, 1)
for i in range(3): bit('lifeguard', np.array([1840 + i * 170, np.interp(1840 + i * 170, coast[:, 0], coast[:, 1]) - 20]), 3.14)
c = np.array(HARBOUR['c']); hr = np.array(HARBOUR['r'])
for a in np.arange(-1.1, 1.2, .13): # moorings along the quay side
    for k in (.80, .62): p = c + hr * k * [np.cos(a), np.sin(a)]; soil(p[None])[0] < -2.6 and rng.random() < .8 and bit('boat', p, a + rng.uniform(-.2, .2), rng.uniform(1, 1.5), -1.42)
for r in R: # what you find on any pavement
    if r['k'] != 's': continue
    f = r['f']; t = np.gradient(f, axis=0); t /= np.hypot(*t.T)[:, None]; sd = np.c_[-t[:, 1], t[:, 0]]; shop = any(q['st'] == r['n'] for q in shops)
    for i in range(16, len(f) - 12, 31 if shop else 74):
        s = 1 if rng.random() < .5 else -1; p = f[i] + sd[i] * s * (r['hw'] + .62)
        if clear(p[None])[0] > -2.75: bit(rng.choice(['bin_', 'bench', 'planter', 'cabinet', 'postbox', 'phonebox'] if shop else ['cabinet', 'postbox', 'bin_', 'cabinet', 'bin_', 'phonebox'], p=[.3, .2, .2, .1, .1, .1]), p, face(-sd[i] * s))
for n, x, hl in L['stations']: # canopies, lamps and benches on the platforms, both sides
    p3 = np.array(ln['p3']); f = ln['f']; ds = np.r_[0, np.cumsum(np.hypot(*np.diff(f, axis=0).T))]; m = ds[int(np.abs(f[:, 0] - x).argmin())]; big = n != 'Little Fleece'
    def at(d): i = int(np.clip(np.searchsorted(ds, m + d), 1, len(f) - 2)); u = f[i + 1] - f[i - 1]; u /= np.hypot(*u); return f[i], u, np.array([-u[1], u[0]]), p3[i, 1] + .90
    for s in (-1, 1):
        for d in np.arange(-24 if big else -9, 25 if big else 10, 6.0): c_, u, sd, y = at(d); bit('r:canopy', c_ + sd * s * 6.1, face(-sd * s), 1, y)
        for d in np.arange(-hl + 6, hl - 3, 13.0): c_, u, sd, y = at(d); bit('r:railbench', c_ + sd * s * 7.2, face(-sd * s), 1, y)
        for d in np.arange(-hl + 3, hl, 16.0): c_, u, sd, y = at(d); bit('r:platlamp', c_ + sd * s * 7.9, face(-sd * s), 1, y)
        c_, u, sd, y = at(-3); bit('r:plat1' if s < 0 else 'r:plat2', c_ + sd * s * 6.6, face(u), 1, y); c_, u, sd, y = at(8); bit('r:vending', c_ + sd * s * 7.8, face(-sd * s), 1, y)
        c_, u, sd, y = at(3 if not big else 14); bit('r:clockpost', c_ + sd * s * 5.4, face(u), 1, y)
c_, u, sd, y = at(-50); bit('r:signalbox', c_ + sd * 9, face(-sd), 1); bit('r:buffer', f[-1] - u * 0 + sd * 1.75, face(-u), 1, p3[-1, 1] - .3); bit('r:buffer', f[-1] - sd * 1.75, face(-u), 1, p3[-1, 1] - .3)
json.dump(fuels, open('tools/land/fuels.json', 'w'), separators=(',', ':')); json.dump(parks, open('assets/land/parks.json', 'w'), separators=(',', ':'))
json.dump(bits, open('tools/land/bits.json', 'w'), separators=(',', ':')); print('bits', len(bits), Counter(b[0] for b in bits) if 'Counter' in globals() else '')
def post(n, end, back):
    b2 = n.endswith(' back'); r = [q for q in R if q['n'] == n.replace(' back', '') and q['k'] != 'r'][1 if b2 else 0]; f = r['f']; L_ = len(f); i = L_ - 1 - back if end else back; i = int(np.clip(i, 3, L_ - 4)); d = f[i + 1] - f[i]; d = d / np.hypot(*d); d = d if end else -d
    left = np.array([d[1], -d[0]]); p = f[i] + left * (r['hw'] + 2.3); return dict(x=round(p[0], 2), z=round(p[1], 2), ox=round(-d[0], 4), oz=round(-d[1], 4)) # on the left, facing whoever is coming
sg = [dict(post(n, e, b), t=l, c=c) for n, e, b, l, c in SIGNS] + [dict(post(n, e, b), t=[a, s], c='v') for n, e, b, a, s in NAMES]
for n, x, hl in L['stations']:
    f = ln['f']; p3 = np.array(ln['p3']); ds = np.r_[0, np.cumsum(np.hypot(*np.diff(f, axis=0).T))]; m = ds[int(np.abs(f[:, 0] - x).argmin())]
    for s in (-1, 1):
        for d in (-hl + 8, 0, hl - 9): i = int(np.searchsorted(ds, m + d)); u = f[i + 1] - f[i - 1]; u /= np.hypot(*u); sd = np.array([-u[1], u[0]]) * s; p = f[i] + sd * 8.05; sg.append(dict(x=round(p[0], 2), z=round(p[1], 2), ox=round(-sd[0], 4), oz=round(-sd[1], 4), t=[n], c='r', y=round(p3[i, 1] + .9, 2)))
json.dump(sg, open('tools/land/signs.json', 'w'), separators=(',', ':'))
json.dump(shops, open('assets/land/lots.json', 'w'), separators=(',', ':')); json.dump(homes, open('tools/land/homes.json', 'w'), separators=(',', ':'))
print('homes', len(homes), Counter(h['k'] for h in homes), 'shops', len(shops), 'gardens', sum(h['y'] > 0 for h in homes))
if len(sys.argv) > 1:
    from PIL import Image, ImageDraw
    im = Image.open(sys.argv[1]); d = ImageDraw.Draw(im); k = 2 / S; f = lambda A: [((x - X0) * k, (z - Z0) * k) for x, z in A]
    big_ = im.resize((im.width * 3, im.height * 3)); d = ImageDraw.Draw(big_); f = lambda A: [((x - X0) * k * 3, (z - Z0) * k * 3) for x, z in A]
    C = dict(terr=(170, 90, 70), semi=(210, 150, 110), geo=(230, 220, 190), cott=(240, 240, 220), villa=(250, 250, 250), shop=(250, 200, 40), big=(90, 120, 200))
    for h in homes + shops:
        z0, dd, _ = DIM[h['k']]; dd = h.get('d', dd); d.polygon(f(corners(np.array([h['x'], h['z']]), np.array([h['ox'], h['oz']]), -h['w'] / 2, h['w'] / 2, z0, z0 + dd)), fill=C[h['k']], outline=(40, 40, 50))
    big_.crop((2950, 1000, 4560, 2050)).save(sys.argv[2], quality=88); big_.crop((820, 500, 1700, 1340)).save(sys.argv[2].replace('.jpg', '_g.jpg'), quality=88)

# ================================================================ the printed map of it, and how tall everything on it is
from PIL import Image, ImageDraw
MW, MH, K = 3520, 1768, .8; q2 = 2; X9, Z9 = X0, Z0 # pictures cover x0..x0+4400, z0..z0+2210
hx = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)); MP = np.array([hx(c) for c in ['c9d6bf', 'cbd8c0', 'c6d3bb', 'ccd8c2', 'dad8bc', 'dedcb8', 'd3ccbd', 'd8d4bf', 'afc6a6', 'cdcbb4', 'c9cfca', 'f0e2b7', 'dcdcd4', 'c8d4be', 'c8d4be', 'c8d4be']], float)
nr = int(2210 / S) + 1; hh = H[:nr]; gy, gx9 = np.gradient(hh, S); lit = np.clip(1 + (gx9 * .55 + gy * .35), .86, 1.1); im = MP[np.minimum(pal[:nr], 15)] * lit[..., None]; im = np.where((hh < 0)[..., None], np.array(hx('9ec3d6'), float), im); im = Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)).resize((int(nx * S * K * q2), int(nr * S * K * q2)), Image.BICUBIC).crop((0, 0, MW * q2, MH * q2)); dr = ImageDraw.Draw(im)
px = lambda a: [((x - X0) * K * q2, (z - Z0) * K * q2) for x, z in a]
def lineof(a, w, c): p = px(a); dr.line(p, fill=c, width=max(1, int(w * K * q2)), joint='curve'); r_ = w * K; [dr.ellipse((x - r_, y - r_, x + r_, y + r_), fill=c) for x, y in p[::3] + p[-1:]]
for r in L['rivers']: lineof(np.array(r['p']).reshape(-1, 3)[:, [0, 2]], 7, hx('9ec3d6'))
for c, r in PARKS: dr.ellipse((*px([(c[0] - r[0], c[1] - r[1])])[0], *px([(c[0] + r[0], c[1] + r[1])])[0]), fill=hx('bcd3b4'))
order_ = 'pwctbsram'; col_ = dict(p='e6dcc6', w='e6dcc6', d='e6dcc6', c='f3f1ea', b='ffffff', s='ffffff', r='ffffff', a='ffffff', m='7ea6dc')
def boxes(im_, tall):
    d_ = ImageDraw.Draw(im_); hs = dict(terr=8.2, semi=7.6, geo=12, cott=5.6, villa=8.5, shop=8.5)
    for q in homes + shops:
        p = np.array([q['x'], q['z']]); o = np.array([q['ox'], q['oz']]); z0, dd, _ = DIM[q['k']]; dd = q.get('d', dd); A = corners(p, o, -q['w'] / 2, q['w'] / 2, z0, z0 + dd); d_.polygon(px(A), fill=tall(q.get('h', hs.get(q['k'], 8))) if tall else hx('aab0b5'))
for k in 'dpwctbsram':
    for r in sorted([r for r in R if r['k'] == k], key=lambda r: r['n']):
        a = np.array(r['p']).reshape(-1, 3)[:, [0, 2]]
        if k == 't': lineof(a, 3.2, hx('6d7780')); [dr.line(px([f_ - n_ * 3, f_ + n_ * 3]), fill=hx('6d7780'), width=3) for f_, n_ in ((r['f'][i], np.array([-(r['f'][i + 1] - r['f'][i])[1], (r['f'][i + 1] - r['f'][i])[0]])) for i in range(4, len(r['f']) - 2, 22))]; continue
        if k in 'bcam': lineof(a, dict(c=8, b=11.5, a=13.5, m=13).get(k), hx('a9b4b4') if k != 'm' else hx('5d86bf'))
        lineof(a, dict(p=3.5, w=7, d=10, c=5.6, b=8.6, s=8.6, r=10, a=10.4, m=10)[k], hx(col_[k]))
boxes(im, None); im.resize((MW, MH), Image.LANCZOS).quantize(200, dither=Image.NONE).save('assets/land/map.png', optimize=True)
ta = Image.new('L', (MW * q2, MH * q2), 0); boxes(ta, lambda h_: int(min(max(h_, 3), 23) / 32 * 255)); ta.resize((MW // 2, MH // 2), Image.BOX).save('assets/land/tall.png', optimize=True); print('map', os.path.getsize('assets/land/map.png') // 1024, 'kB')
