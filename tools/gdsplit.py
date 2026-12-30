"""Tidies GDScript written tightly: a one-line `func/for/if/while x: body` that is followed by deeper lines gets its body moved on to a line of its own. python3 tools/gdsplit.py file..."""
import sys, re
def colon(s):
    d = 0; q = None; i = 0; n = 0
    while i < len(s):
        c = s[i]
        if q:
            if c == '\\': i += 1
            elif c == q: q = None
        elif c in '"\'': q = c
        elif c == '#': return -1
        elif c in '([{': d += 1
        elif c in ')]}': d -= 1
        elif c == ':' and d == 0 and s[i:i + 2] != ':=':
            pre = s[:i].strip()
            if re.match(r'(for|var)\s+\w+$', pre): i += 1; continue # a typed loop variable
            return i
        i += 1
    return -1
for f in sys.argv[1:]:
    L = open(f).read().split('\n'); o = []; k = 0
    for i, l in enumerate(L):
        ind = len(l) - len(l.lstrip('\t')); b = l.strip(); nx = next((x for x in L[i + 1:] if x.strip()), ''); ni = len(nx) - len(nx.lstrip('\t'))
        if ni > ind and re.match(r'(static func|func|for|if|elif|else|while)\b', b):
            c = colon(b)
            if c > 0 and b[c + 1:].strip() and not b[c + 1:].strip().startswith('#') and not b.rstrip().endswith((':', '{', '[', '(', ',')):
                o.append('\t' * ind + b[:c + 1]); o.append('\t' * (ind + 1) + b[c + 1:].strip()); k += 1; continue
        o.append(l)
    open(f, 'w').write('\n'.join(o)); print(f, k)
