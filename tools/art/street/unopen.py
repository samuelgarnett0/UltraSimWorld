"""Takes the painted OPEN plate off every door in shops.bin: the card on a string (doorsign.py) says it now, and changes. Run once after shops.py."""
import json, zlib, struct, numpy as np, os
O = os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/street/'; f = open(O + 'shops.bin', 'rb').read(); n = struct.unpack('<I', f[:4])[0]; man = json.loads(f[4:4 + n]); r = json.load(open(os.path.dirname(os.path.abspath(__file__)) + '/signs.json'))['p_open']; out = b''; tot = 0
for k, e in man.items():
    d = f[4 + n + e['o']:4 + n + e['o'] + e['z']]
    for w in (15, -15):
        try: raw = bytearray(zlib.decompress(d, w)); break
        except zlib.error: pass
    for l in '01':
        a = e['a']
        if 'a' + l + 'V' not in a: continue
        g = lambda q, t: np.frombuffer(raw, t, a['a' + l + q][1] // np.dtype(t).itemsize, a['a' + l + q][0])
        U = g('U', '<f4').reshape(-1, 2); K = g('K', 'u1').reshape(-1, 4)[:, 0]; V = g('V', '<f4').reshape(-1, 3); I = (K == 6) & (U[:, 0] > r[0] - 6e-4) & (U[:, 0] < r[2] + 6e-4) & (U[:, 1] > r[1] - 6e-4) & (U[:, 1] < r[3] + 6e-4)
        if I.any(): V[I] = V[I][0]; tot += int(I.sum())
    c = zlib.compressobj(9, zlib.DEFLATED, w); z = c.compress(bytes(raw)) + c.flush(); e['o'] = len(out); e['z'] = len(z); out += z
h = json.dumps(man).encode(); h += b' ' * (-len(h) % 4); open(O + 'shops.bin', 'wb').write(struct.pack('<I', len(h)) + h + out); print('corners folded away', tot, 'of', len(man), 'shops; bytes', len(f), '->', 4 + len(h) + len(out))
