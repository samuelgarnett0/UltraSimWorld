"""Every sound the game asks for by name, checked against the sounds there are. python3 tools/sounds.py"""
import re, glob, os, collections
A = 'assets/audio/'; src = open('src/core/audio.gd').read()
real = dict((k, int(v)) for k, v in re.findall(r'(\w+) = (\d+)', re.search(r'const REAL := \{(.*?)\}', src).group(1)))
made = re.findall(r'"(\w+)"', re.search(r'for k in \[("ballroll".*?)\]', src).group(1)); bad = 0
for k, n in real.items():
    for f in ([k] if n == 1 else ['%s_%d' % (k, i) for i in range(n)]):
        if not os.path.exists(A + 'r_%s.ogg' % f): print('no file r_' + f); bad += 1
for k in made:
    if k in real: print('made and recorded both:', k); bad += 1
    if not os.path.exists(A + 's_%s.ogg' % k): print('no file s_' + k); bad += 1
use = collections.defaultdict(list)
for p in glob.glob('src/**/*.gd', recursive=True):
    for i, l in enumerate(open(p), 1):
        for m in re.finditer(r'Au\.play\(', l):
            d = 1; j = m.end()
            while j < len(l) and d and not (d == 1 and l[j] == ','): d += (l[j] in '([{') - (l[j] in ')]}'); j += 1
            a = l[m.end():j - (1 if d == 0 else 0)]; a = re.sub(r'\bif\b.*?\belse\b', ' ', a)
            for n in re.findall(r'"([a-z_]+)"', a): use[n].append('%s:%d' % (p[4:], i))
for m in re.findall(r'\w+ = \[((?:"\w+"(?:, )?)+)\]', src[src.index('const DURING'):src.index('func during')]):
    for n in re.findall(r'"(\w+)"', m): use[n].append('during')
for n in sorted(use):
    if not n in real and not n in made: print('NOT THERE:', n, use[n][:4]); bad += 1
print('never used:', *sorted(k for k in list(real) + made if not k in use and not k.startswith('step')))
print(len(use), 'sounds used,', bad, 'wrong'); raise SystemExit(bad > 0)
