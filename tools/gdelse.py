"""Finds an `else` that belongs to the wrong `if`: a one-line `if a: x; if b: y` followed by else/elif pairs it with the LAST if. python3 tools/gdelse.py file..."""
import sys, re
sys.path.insert(0, __file__.rsplit('/', 1)[0]); sys.argv, A = sys.argv[:1], sys.argv[1:]
from gdsplit import colon
def ifs(b): # how many if statements (not ternaries) sit in this one line
    n = 0
    while True:
        m = re.match(r'(if|elif|else|for|while|func|static func|match)\b', b)
        if m:
            c = colon(b)
            if c < 0: return n
            if m.group(1) in ('if', 'elif'): n += 1
            b = b[c + 1:].strip(); continue
        d = 0; q = None; cut = -1
        for i, ch in enumerate(b):
            if q:
                if ch == q: q = None
            elif ch in '"\'': q = ch
            elif ch in '([{': d += 1
            elif ch in ')]}': d -= 1
            elif ch == ';' and d == 0: cut = i; break
        if cut < 0: return n
        b = b[cut + 1:].strip()
for f in A:
    L = open(f).read().split('\n')
    for i, l in enumerate(L[:-1]):
        nx = L[i + 1]; ind = len(l) - len(l.lstrip('\t'))
        if re.match(r'(else|elif)\b', nx.strip()) and len(nx) - len(nx.lstrip('\t')) == ind and ifs(l.strip()) > 1: print(f"{f}:{i + 1}: {l.strip()[:150]}")
