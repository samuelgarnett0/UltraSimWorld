"""The beds with nothing on them but the sheet and the pillows, for homes: the quilt there is a real one that he folds back and pulls up (src/world/quilt.gd).
Run after rooms.py and trade_kit.py.   python beds.py"""
import json; import rooms as R, trade_kit as T; from rooms import *
def none(*a, **k): pass
def bare(n):
    def f(m):
        old = (R.duvet, R.soft); keep = old[1]
        def s2(m_, c, d, q, *a, **k): # leaves out throws and loose cushions, which lie on top of the quilt
            if (c[1] < .5 and d[2] > 1.6) or (abs(d[1] - .16) < .001 and abs(d[2] - .40) < .001): return # the mattress and the pillows: those give under him (src/world/quilt.gd)
            thin = d[1] < .20 and c[2] < .60 and not (c[1] < .5 and d[2] > 1.6)
            if n == 'bed_mat' and c[2] < -.1: return
            if n != 'bed_mat' and c[1] > .49 and thin and d[2] > .3: return
            return keep(m_, c, d, q, *a, **k)
        R.duvet = none; R.soft = s2; b0 = R.bx
        def b2(m_, c, d, *a, **k): return None if n == 'bed_iron' and abs(c[1] - .592) < .01 else b0(m_, c, d, *a, **k)
        R.bx = b2
        try: R.K[n](m)
        finally: R.duvet, R.soft, R.bx = old[0], old[1], b0
    return f
T.K.clear()
for n in ('bed_mat', 'bed_s', 'bed_d', 'bed_iron', 'bed_k', 'bed_four'): T.K[n + '_n'] = bare(n)
if __name__ == '__main__':
    import sys, struct; o = T.H + '/../../../assets/street/'; plain = '/home/user/art/bins/rooms.bin'; Z = [T.make(n) for n in T.K]; tmp = '/home/user/art/out/beds_part.bin'; T.pack({n: d for n, d, _ in Z}, tmp)
    def rd(p): f = open(p, 'rb').read(); n = struct.unpack('<I', f[:4])[0]; return json.loads(f[4:4 + n]), f[4 + n:]
    a, ab = rd(plain if T.os.path.exists(plain) else o + 'rooms.bin'); b, bb = rd(tmp); out, blob = {}, b''
    for J, B_ in ((a, ab), (b, bb)):
        for k, e in J.items():
            if J is a and k in b: continue
            out[k] = {**e, 'o': len(blob)}; blob += B_[e['o']:e['o'] + e['z']]
    j = json.dumps(out, separators=(',', ':')).encode(); [open(p, 'wb').write(struct.pack('<I', len(j)) + j + blob) for p in (o + 'rooms.bin', plain)]
    print({n: (len(d['a0'][6]), q) for n, d, q in Z})
