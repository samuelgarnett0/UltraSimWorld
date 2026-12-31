"""Puts the buildings along the streets of the county -> assets/land/lots.json (shops, built with the town) and tools/land/homes.json (everything else, built by tools/land/raise.tscn).
Run after bake.py."""
import json, zlib, sys, os, numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import map_coordinates
sys.path.insert(0, os.path.dirname(__file__)); from county import *
L = json.load(open('assets/land/land.json')); nx, nz = L['nx'], L['nz']; raw = zlib.decompress(open('assets/land/land.bin', 'rb').read()); H = np.frombuffer(raw[:nx * nz * 2], '<u2').reshape(nz, nx) * .01 - 20
info = json.load(open('assets/street/shops.json')); rng = np.random.default_rng(7); soil = lambda p: map_coordinates(H, [(p[:, 1] - Z0) / S, (p[:, 0] - X0) / S], order=1, mode='nearest')
def fine(p, st=1.0): p = np.asarray(p, float); d = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]; q = np.arange(0, d[-1], st); return np.c_[np.interp(q, d, p[:, 0]), np.interp(q, d, p[:, 1])], q
R = []
for r in L['roads']: p = np.array(r['p']).reshape(-1, 3)[:, [0, 2]]; f, q = fine(p); r['f'] = f; r['pv'] = 2.7 if r['k'] == 's' else 1.2; R.append(r)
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
def isl(n): return any(q['n'] == n for q in PLACES)
json.dump(shops, open('assets/land/lots.json', 'w'), separators=(',', ':')); json.dump(homes, open('tools/land/homes.json', 'w'), separators=(',', ':'))
from collections import Counter; print('homes', len(homes), Counter(h['k'] for h in homes), 'shops', len(shops), 'gardens', sum(h['y'] > 0 for h in homes))
if len(sys.argv) > 1:
    from PIL import Image, ImageDraw
    im = Image.open(sys.argv[1]); d = ImageDraw.Draw(im); k = 2 / S; f = lambda A: [((x - X0) * k, (z - Z0) * k) for x, z in A]
    big_ = im.resize((im.width * 3, im.height * 3)); d = ImageDraw.Draw(big_); f = lambda A: [((x - X0) * k * 3, (z - Z0) * k * 3) for x, z in A]
    C = dict(terr=(170, 90, 70), semi=(210, 150, 110), geo=(230, 220, 190), cott=(240, 240, 220), villa=(250, 250, 250), shop=(250, 200, 40), big=(90, 120, 200))
    for h in homes + shops:
        z0, dd, _ = DIM[h['k']]; dd = h.get('d', dd); d.polygon(f(corners(np.array([h['x'], h['z']]), np.array([h['ox'], h['oz']]), -h['w'] / 2, h['w'] / 2, z0, z0 + dd)), fill=C[h['k']], outline=(40, 40, 50))
    big_.crop((2950, 1000, 4560, 2050)).save(sys.argv[2], quality=88); big_.crop((820, 500, 1700, 1340)).save(sys.argv[2].replace('.jpg', '_g.jpg'), quality=88)
