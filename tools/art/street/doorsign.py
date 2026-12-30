"""The card hanging in a shop door (OPEN / CLOSED / OPEN 24 HOURS) and the Night Owl's fascia. python doorsign.py -> assets/street/doorsign.png, nightowl.png. Also where the door glass is on every shop front -> doorglass.json"""
import json, zlib, struct, numpy as np, signs as S
from PIL import Image
B = S.B
def card(t, sm, bg, c):
    b = B(.64, .32, 'f6f1e4', 400); b.rect(.012, .012, .628, .308, bg, 0, .03); b.border(.030, c, .007); b.text(t, .32, .135 if sm else .16, .145, 'slab', c, .54, .004); sm and b.text(sm, .32, .245, .052, 'sans', c, .52, .004); b.save('x'); return S.R.pop('x')
L = [card('OPEN', 'COME ON IN', '2a6f86', 'f6f1e4'), card('CLOSED', 'SEE YOU TOMORROW', '8f3b3f', 'f6f1e4'), card('OPEN', '24 HOURS, 7 DAYS', '2b2f63', 'f7d978'), card('CLOSED', 'NOT OPEN SUNDAYS', '8f3b3f', 'f6f1e4')]
A = Image.new('RGB', (256, 512)); [A.paste(q.resize((256, 128), Image.LANCZOS), (0, i * 128)) for i, q in enumerate(L)]; A.save(S.OUT + 'doorsign.png')
b = B(14.4, 1.55, '1f2350', 110); b.poly([(0, 1.36), (14.4, 1.36), (14.4, 1.42), (0, 1.42)], 'f3c64a'); x, y = 3.0, .74
for s in (-1, 1): b.poly([(x + s * .16, y - .34), (x + s * .44, y - .60), (x + s * .42, y - .16)], 'e2a93a')
b.disc(x, y, .46, 'f3c64a', 0, .52); b.disc(x, y + .16, .28, 'f8e6b4', 0, .30)
for s in (-1, 1): b.disc(x + s * .19, y - .12, .185, 'ffffff'); b.disc(x + s * .19, y - .12, .10, '1f2350'); b.disc(x + s * .16, y - .155, .035, 'ffffff')
b.poly([(x - .07, y + .02), (x + .07, y + .02), (x, y + .17)], 'd9713a'); [b.line([(x + i * .11 - .05, y + .18 + j * .1), (x + i * .11, y + .23 + j * .1), (x + i * .11 + .05, y + .18 + j * .1)], 'd9a63a', .02) for j in range(2) for i in (-1, 0, 1)]
b.text('NIGHT OWL', 6.6, .60, .82, 'slab', 'fbf3dc', None, .03, '12153a'); b.text('SUPERMARKET', 6.6, 1.14, .24, 'sans', 'f3c64a', None, .10); b.rect(10.6, .24, 13.9, 1.16, 'f3c64a', 0, .16); b.text('24 / 7', 12.25, .58, .56, 'cond', '1f2350', 3.0); b.text('NEVER SHUT', 12.25, .98, .19, 'sans', '1f2350', 2.9, .03); b.save('x'); q = S.R.pop('x'); q.resize((1024, 110), Image.LANCZOS).save(S.OUT + 'nightowl.png')
f = open(S.OUT + 'shops.bin', 'rb').read(); n = struct.unpack('<I', f[:4])[0]; man = json.loads(f[4:4 + n]); inf = json.load(open(S.OUT + 'shops.json')); J = json.load(open('signs.json')); O = {}
for k, e in man.items():
    if k not in inf: continue
    raw = zlib.decompress(f[4 + n + e['o']:4 + n + e['o'] + e['z']], -15) if 0 else None
    d = f[4 + n + e['o']:4 + n + e['o'] + e['z']]
    for w in (15, -15, 31):
        try: raw = zlib.decompress(d, w); break
        except zlib.error: pass
    best = None; x0 = inf[k]['door']; hit = {}
    for sf in ('a0', 'g0'):
        if sf + 'V' not in e['a']: continue
        g = lambda q, t: np.frombuffer(raw[e['a'][sf + q][0]:e['a'][sf + q][0] + e['a'][sf + q][1]], t)
        V = g('V', '<f4').reshape(-1, 3); T = V[g('I', '<i4').reshape(-1, 3)]
        for x in (x0 - .16, x0, x0 + .16):
            for y in (1.40, 1.55):
                a, b_, c = T[:, 0], T[:, 1], T[:, 2]; D = (b_[:, 1] - c[:, 1]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b_[:, 0]) * (a[:, 1] - c[:, 1]); ok = np.abs(D) > 1e-9; D = np.where(ok, D, 1)
                u = ((b_[:, 1] - c[:, 1]) * (x - c[:, 0]) + (c[:, 0] - b_[:, 0]) * (y - c[:, 1])) / D; v = ((c[:, 1] - a[:, 1]) * (x - c[:, 0]) + (a[:, 0] - c[:, 0]) * (y - c[:, 1])) / D; m = ok & (u >= 0) & (v >= 0) & (u + v <= 1)
                if m.any(): z = (u * a[:, 2] + v * b_[:, 2] + (1 - u - v) * c[:, 2])[m]; z = z[z > -.35]; hit.setdefault((x, y), []).append((float(z.min()), sf[0])) if len(z) else None
        if k == 'super' and sf == 'a0': U = g('U', '<f4').reshape(-1, 2); r = J['f_super']; I = (U[:, 0] > r[0] - 2e-4) & (U[:, 0] < r[2] + 2e-4) & (U[:, 1] > r[1] - 2e-4) & (U[:, 1] < r[3] + 2e-4) & (g('K', 'u1').reshape(-1, 4)[:, 0] == 6); O['fascia'] = [*V[I].min(0).round(3).tolist(), *V[I].max(0).round(3).tolist()]
        if k == 'super' and sf == 'a0': r = J['h_super']; I = (U[:, 0] > r[0] - 2e-4) & (U[:, 0] < r[2] + 2e-4) & (U[:, 1] > r[1] - 2e-4) & (U[:, 1] < r[3] + 2e-4) & (g('K', 'u1').reshape(-1, 4)[:, 0] == 6); O['hang'] = [*V[I].min(0).round(3).tolist(), *V[I].max(0).round(3).tolist()]
    z = [min(q) for q in hit.values()]; O[k] = round(min(q[0] for q in z), 3) if z else 0.; print(k, O[k], ''.join(q[1] for q in z), [round(q[0], 2) for q in z][:6], end=' | ')
print(O['fascia'], O['hang']); json.dump(O, open(S.OUT + 'doorglass.json', 'w'))
