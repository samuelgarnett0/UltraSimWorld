"""Swap a few parts in a packed file and leave all the others exactly as they are."""
import struct, json, os
from parts import pack
def rd(p): f = open(p, 'rb').read(); n = struct.unpack('<I', f[:4])[0]; return json.loads(f[4:4 + n]), f[4 + n:]
def swap(path, R):
    old, blob = rd(path); pack(R, path + '.new'); new, nb = rd(path + '.new'); os.remove(path + '.new'); out, body = {}, b''
    for k in list(old) + [k for k in new if k not in old]:
        e, src = (new[k], nb) if k in new else (old[k], blob); e = dict(e); z = src[e['o']:e['o'] + e['z']]; e['o'] = len(body); out[k] = e; body += z
    j = json.dumps(out, separators=(',', ':')).encode(); open(path, 'wb').write(struct.pack('<I', len(j)) + j + body); print('swapped', list(R), 'of', len(out))
