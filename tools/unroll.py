#!/usr/bin/env python3
"""Opens one-line GDScript blocks out into proper indented ones, and points at anything after a loop that looks as if it was meant to come after it.
   unroll.py list FILE…   what a one-line loop has swallowed that never mentions the loop   |   unroll.py do FILE…   rewrite in place.   ';|' in a line means: step out of the innermost loop here."""
import re, sys
HDR = re.compile(r'^(for|while|if|elif|else|match)\b')
def scan(s, stop):
    """index of the first char in `stop` at depth 0 outside strings/comments/lambdas"""
    d = 0; i = 0; q = None
    while i < len(s):
        c = s[i]
        if q:
            if c == '\\': i += 1
            elif c == q: q = None
        elif c in '"\'': q = c
        elif c == '#': return -1
        elif c in '([{': d += 1
        elif c in ')]}': d -= 1
        elif d == 0 and c in stop: return i
        i += 1
    return -1
def head(s):
    """split 'for x: float in y: body' at the colon that opens the body"""
    off = 0
    if s.startswith('for '):
        m = re.match(r'for\s+\w+\s*(:\s*\w+)?\s+in\b', s); off = m.end() if m else 0
    i = scan(s[off:], ':')
    return (s[:off+i], s[off+i+1:].strip()) if i >= 0 else (s, '')
def stmts(s):
    out = []
    while s:
        if HDR.match(s) or re.match(r'^(static\s+)?func\b', s): out.append(s); break
        i = scan(s, ';')
        if i < 0: out.append(s); break
        out.append(s[:i].strip()); s = s[i+1:].strip()
        if s.startswith('|'): out.append('|'); s = s[1:].strip()
    return [x for x in out if x]
BR = re.compile(r'^("[^"]*"|-?\d+|_)(\s*,\s*("[^"]*"|-?\d+))*\s*:(?!=)')
def emit(s, ind, out, last=None):
    """gives back where an else that follows would go, and where anything indented further would go"""
    cur = ind; rest = s; loops = []; first = True; opened = False
    while rest:
        if rest.startswith('#'): out.append('\t'*cur + rest); break
        br = BR.match(rest) if first else None
        if HDR.match(rest) or br:
            h, body = head(rest) if not br else (rest[:br.end()-1], rest[br.end():].strip())
            out.append('\t'*cur + h + ':')
            if re.match(r'(if|elif|else)\b', rest): last = cur
            if h.startswith(('for','while')): loops.append(cur)
            cur += 1; first = False
            if not body or body.startswith('#'):
                if body: out[-1] += ' ' + body
                opened = True; break
            rest = body; continue
        first = False
        i = scan(rest, ';'); st = rest if i < 0 else rest[:i].rstrip(); out.append('\t'*cur + st)
        if i < 0: break
        rest = rest[i+1:].strip()
        while rest.startswith('|'): rest = rest[1:].strip(); cur = loops.pop() if loops else ind
    return last, (cur if opened else ind + 1)
def depth(l): return len(l) - len(l.lstrip('\t'))
def joined(lines):
    """keep lines that carry on inside brackets together"""
    out = []; buf = ''; d = 0
    for l in lines:
        t = l; q = None; i = 0
        while i < len(t):
            c = t[i]
            if q:
                if c == '\\': i += 1
                elif c == q: q = None
            elif c in '"\'': q = c
            elif c == '#': break
            elif c in '([{': d += 1
            elif c in ')]}': d -= 1
            i += 1
        buf = buf + '\n' + l if buf else l
        if d <= 0: out.append(buf); buf = ''; d = 0
    return out
def do(src):
    out = []; sh = []; last = None; lastsrc = 0; end = 0 # sh: [source depth it starts at, how far everything from there on has moved]
    for l in joined(src.split('\n')):
        if not l.strip(): out.append(l); continue
        d = depth(l); s = l.strip(); hung = (s.startswith('elif') or s.startswith('else')) and last is not None and d > lastsrc
        if hung: last, end = emit(s, last, out); continue
        while sh and sh[-1][0] > d: sh.pop()
        if d > lastsrc and out and end: sh.append((d, end - d))
        ind = d + (sh[-1][1] if sh else 0); lastsrc = d; m = re.match(r'^(static\s+)?func\s+\w+\(', s)
        if m:
            i = scan(s, ':'); h, body = s[:i], s[i+1:].strip(); last = None; end = ind + 1
            if body and not body.startswith('#') and (HDR.match(body) or re.search(r';\s*(for|while|if|match)\b', body)): out.append('\t'*ind + h + ':'); last, end = emit(body, ind+1, out); end = ind + 1 if end == ind + 2 and not out[-1].rstrip().endswith(':') else end
            else: out.append('\t'*ind + s)
            continue
        if re.match(r'^(class|const|signal|static var|@|extends|class_name|enum)\b', s) or ('\n' in s and 'func(' in s): out.append('\t'*ind + s); last = None; end = ind + 1; continue
        last, end = emit(s, ind, out) if HDR.match(s) or BR.match(s) or re.search(r';\s*(for|while|if|elif|match)\b', s) or ';|' in s else (out.append('\t'*ind + s), (None, ind + 1))[1]
    return '\n'.join(out)
def listing(f):
    for n, l in enumerate(open(f).read().split('\n'), 1):
        for m in re.finditer(r'(?:^|[\s;:])for (\w+)(?:\s*:\s*\w+)? in ', l):
            s = l[m.start():].strip(' ;:\t'); h, b = head(s); sw = stmts(b); known = {m.group(1)}; seen = []
            for st in sw:
                v = re.match(r'var (\w+)', st); uses = bool(known & set(re.findall(r'\w+', re.sub(r'"[^"]*"', '', st))))
                if v: known.add(v.group(1))
                if st == '|': break
                if not uses and seen: print(f'{f}:{n}: for {m.group(1)} … ; {st[:110]}')
                seen.append(st)
mode = sys.argv[1]
for f in sys.argv[2:]:
    if mode == 'list': listing(f)
    else: t = do(open(f).read()); open(f, 'w').write(t)
