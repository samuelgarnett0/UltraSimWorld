"""UK outline for the big map. Source: Natural Earth 1:10m (public domain), via the world-atlas npm package.  python nation.py countries-10m.json assets/map/uk.json"""
import json, sys, math
src, dst = sys.argv[1:3]; d = json.load(open(src)); sc, tr = d['transform']['scale'], d['transform']['translate']; arcs = []
for a in d['arcs']:
    x = y = 0; o = []
    for dx, dy in a: x += dx; y += dy; o.append((x * sc[0] + tr[0], y * sc[1] + tr[1]))
    arcs.append(o)
KX = math.cos(math.radians(54.6)) * 111.32; KY = 111.32; km = lambda lon, lat: ((lon + 11.0) * KX, (61.2 - lat) * KY)
def ring(r):
    o = []
    for i in r: a = arcs[i] if i >= 0 else arcs[~i][::-1]; o += a if not o else a[1:]
    return o
def simp(p, e): # Douglas-Peucker
    if len(p) < 3: return p
    (ax, ay), (bx, by) = p[0], p[-1]; L = math.hypot(bx - ax, by - ay) or 1e-9; best, k = 0, 0
    for i in range(1, len(p) - 1):
        px, py = p[i]; q = abs((bx - ax) * (ay - py) - (ax - px) * (by - ay)) / L if L > 1e-6 else math.hypot(px - ax, py - ay)
        if q > best: best, k = q, i
    return [p[0], p[-1]] if best < e else simp(p[:k + 1], e)[:-1] + simp(p[k:], e)
def area(p): return abs(sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p)))) / 2
def clip(p, X0, Y0, X1, Y1): # Sutherland-Hodgman, keeps France and Ireland inside the sheet
    for ax, v, s in ((0, X0, 1), (0, X1, -1), (1, Y0, 1), (1, Y1, -1)):
        o = []
        for i in range(len(p)):
            a, b = p[i - 1], p[i]; ia, ib = (a[ax] - v) * s >= 0, (b[ax] - v) * s >= 0
            if ia != ib: t = (v - a[ax]) / (b[ax] - a[ax]); o.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
            if ib: o.append(b)
        p = o
        if not p: return p
    return p
out = {'uk': [], 'other': [], 'kx': KX, 'ky': KY, 'lon0': -11.0, 'lat0': 61.2}
for g in d['objects']['countries']['geometries']:
    nm = g['properties']['name']; k = 'uk' if nm == 'United Kingdom' else 'other' if nm in ('Ireland', 'France', 'Isle of Man', 'Belgium', 'Netherlands', 'Jersey', 'Guernsey') else None
    if not k: continue
    for poly in (g['arcs'] if g['type'] == 'MultiPolygon' else [g['arcs']]):
        p = [km(*q) for q in ring(poly[0])][:-1]; p = clip(p, -200, -60, 1250, 1500)
        if len(p) < 4 or area(p) < (25 if k == 'uk' else 60): continue
        h = max(range(len(p)), key=lambda i: math.hypot(p[i][0] - p[0][0], p[i][1] - p[0][1])); e = 1.1 if k == 'uk' else 3.0
        q = simp(p[:h + 1], e)[:-1] + simp(p[h:] + p[:1], e)[:-1]
        if len(q) > 3: out[k].append([round(v, 1) for c in q for v in c])
out['uk'].sort(key=lambda p: -len(p)); json.dump(out, open(dst, 'w'), separators=(',', ':')); print({k: [len(p) // 2 for p in out[k]][:12] for k in ('uk', 'other')})
