"""Writes every tune and sound effect in the game from scratch. Usage: python3 tools/synth.py [name ...]"""
import sys, numpy as np, soundfile as sf
from scipy.signal import butter, sosfilt
SR = 44100; OUT = 'assets/audio/'; R = np.random.RandomState(7)
def f(m): return 440.0 * 2 ** ((m - 69) / 12)
def T(d): return np.arange(int(d * SR)) / SR
def flt(x, lo=None, hi=None, o=2):
    if lo: x = sosfilt(butter(o, lo, 'high', fs=SR, output='sos'), x)
    if hi: x = sosfilt(butter(o, hi, 'low', fs=SR, output='sos'), x)
    return x
def env(t, a, d, rel=None, L=None):
    e = np.minimum(1, t / max(a, 1e-4)) * np.exp(-t * d)
    if rel: e *= np.clip((L - t) / rel, 0, 1)
    return e
N = {'C': 0, 'Db': 1, 'D': 2, 'Eb': 3, 'E': 4, 'F': 5, 'Gb': 6, 'G': 7, 'Ab': 8, 'A': 9, 'Bb': 10, 'B': 11}
Q = {'m9': [3, 7, 10, 14], 'm7': [3, 7, 10, 12], '13': [4, 10, 14, 21], '9': [4, 7, 10, 14], 'M9': [4, 7, 11, 14], 'alt': [4, 10, 13, 20], 'm11': [3, 10, 14, 17], 'M7': [4, 7, 11, 16], 'm6': [3, 7, 9, 14], 'sus': [5, 10, 14, 17]}
def chord(s):
    r = s[:2] if s[1:2] == 'b' else s[:1]; q = s[len(r):]; b = N[r]
    v = [48 + b + x for x in Q[q]]; v = [n + 12 if n < 55 else n for n in v]; v = [n - 12 if n > 74 else n for n in v]; return b, sorted(v)
# --- voices
def bass(m, L, v=1, slap=0):
    t = T(L + .06); w = 2 * np.pi * f(m) * t; x = sum(np.sin(w * n + .3 * n) / n * np.exp(-t * (1.6 + n * (1.1 if not slap else .6))) for n in range(1, 13)); x += .5 * np.sin(w) * np.exp(-t * 2)
    if slap: x += .5 * flt(R.randn(len(t)), 1800) * np.exp(-t * 90)
    return np.tanh(x * 1.4) * env(t, .003, .4, .05, L + .06) * v * .42
def rhodes(m, L, v=1):
    t = T(L + .5); w = 2 * np.pi * f(m) * t; x = np.sin(w + 1.5 * v * np.exp(-t * 3.2) * np.sin(w)) + .16 * np.sin(w * 14) * np.exp(-t * 16); return x * env(t, .003, 1.3, .45, L + .5) * (1 + .16 * np.sin(2 * np.pi * 5.2 * t)) * v * .15
def piano(m, L, v=1):
    t = T(L + 1.2); w = 2 * np.pi * f(m) * t; x = sum(np.sin(w * n * (1 + .0004 * n * n)) / n ** 1.5 * np.exp(-t * (.7 + n * .55)) for n in range(1, 10)); return x * env(t, .003, .3, 1.0, L + 1.2) * v * .2
def brass(m, L, v=1):
    t = T(L + .08); x = 0
    for dt in (-.06, .05): w = 2 * np.pi * f(m + dt) * t; x = x + sum(np.sin(w * n) / n * np.clip(1.6 - n * .11 * (1 + 2.5 * np.exp(-t * 26)), 0, 1) for n in range(1, 14))
    return x * env(t, .018, 1.2, .07, L + .08) * v * .085
def vibes(m, L, v=1): t = T(L + .7); w = 2 * np.pi * f(m) * t; return (np.sin(w) + .3 * np.sin(4 * w) * np.exp(-t * 9)) * env(t, .002, 2.2, .5, L + .7) * (1 + .25 * np.sin(2 * np.pi * 6 * t)) * v * .2
def organ(m, L, v=1): t = T(L + .05); w = 2 * np.pi * f(m) * t; vb = .012 * np.sin(2 * np.pi * 6.4 * t) * f(m) / 100; return sum(a * np.sin(w * n + vb * n * 40) for n, a in ((.5, .6), (1, 1), (1.5, .5), (2, .5), (3, .3), (4, .25))) * env(t, .008, .1, .05, L + .05) * v * .085
def pad(m, L, v=1): t = T(L + .6); x = sum(np.sin(2 * np.pi * f(m + d) * t * n) / n ** 1.6 for d in (-.08, 0, .07) for n in (1, 2, 3, 4)); return x * np.minimum(1, t / .5) * np.clip((L + .6 - t) / .6, 0, 1) * v * .035
def lead(m, L, v=1): t = T(L + .1); w = 2 * np.pi * np.cumsum(f(m) * (1 + .006 * np.sin(2 * np.pi * 5.5 * t) * np.minimum(1, t / .25))) / SR; return np.tanh(1.5 * sum(np.sin(w * n) / n for n in range(1, 8, 2))) * env(t, .01, .8, .08, L + .1) * v * .13
def kick(v=1): t = T(.32); return np.sin(2 * np.pi * (46 * t + 26 * (1 - np.exp(-t * 34)) / 8)) * np.exp(-t * 11) * v * .85 + R.randn(len(t)) * np.exp(-t * 400) * .18
def snare(v=1): t = T(.24); return (flt(R.randn(len(t)), 1300, 9000) * np.exp(-t * 19) * .42 + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 28) * .5) * v * .8
def hat(v=1, o=0): t = T(.28 if o else .05); return flt(R.randn(len(t)), 7500) * np.exp(-t * (11 if o else 75)) * v * .20
def rim(v=1): t = T(.06); return np.sin(2 * np.pi * 1650 * t) * np.exp(-t * 90) * v * .3
def scratch(v=1): t = T(.07); return flt(R.randn(len(t)), 900, 2600) * np.exp(-t * 42) * v * .4
def tom(m, v=1): t = T(.3); return np.sin(2 * np.pi * (f(m) * t + 3 * (1 - np.exp(-t * 20)))) * np.exp(-t * 9) * v * .5
VO = dict(bass=bass, rhodes=rhodes, piano=piano, brass=brass, vibes=vibes, organ=organ, pad=pad, lead=lead)
class Song:
    def __init__(s, bpm, bars, sw=.5): s.b = 60 / bpm; s.n = int(bars * 4 * s.b * SR); s.L = np.zeros(s.n); s.R = np.zeros(s.n); s.sw = sw; s.wet = np.zeros(s.n)
    def at(s, beat): # swing the off-sixteenths
        q = beat * 4; i = int(np.floor(q + 1e-6)); fr = q - i; return (((i // 2) * 2 + (0 if i % 2 == 0 else 2 * s.sw)) + fr) / 4 * s.b
    def put(s, x, beat, pan=0., wet=0.):
        i = (int(s.at(beat) * SR) + np.arange(len(x))) % s.n; np.add.at(s.L, i, x * min(1, 1 - pan)); np.add.at(s.R, i, x * min(1, 1 + pan))
        if wet: np.add.at(s.wet, i, x * wet)
    def save(s, name, q=.42):
        for d, g, w in ((.031, .30, 0), (.047, .27, 1), (.071, .22, 0), (.113, .19, 1), (.171, .13, 0), (.233, .10, 1), (s.b * .75, .16, 0), (s.b * 1.5, .09, 1)):
            r = flt(np.roll(s.wet, int(d * SR)), None, 5200) * g * 2.2
            if w: s.R += r; s.L += r * .35
            else: s.L += r; s.R += r * .35
        x = np.stack([s.L, s.R], 1); x = np.tanh(x * 1.25 / np.percentile(np.abs(x), 99.7)) * .82; wr(name, x, q)
def wr(name, x, q=.4): # vorbis in small blocks
    with sf.SoundFile(OUT + name + '.ogg', 'w', SR, 1 if x.ndim == 1 else x.shape[1], format='OGG', subtype='VORBIS', compression_level=1 - q) as h:
        for i in range(0, len(x), 8192): h.write(x[i:i + 8192])
def drums(s, bar, pat, hats=16, v=1.0, fill=False):
    for i, c in enumerate(pat):
        b = bar * 4 + i / 4
        if fill and i >= 12: s.put(tom(50 - (i - 12) * 3, .9), b, (i - 13.5) * .2); s.put(snare(.5), b); continue
        if c in 'kb': s.put(kick(v), b)
        if c in 'sb': s.put(snare(v), b, .05, .12)
        if c == 'g': s.put(snare(v * .22), b)
        if c == 'r': s.put(rim(v), b, .3, .2)
        if hats == 16 or (hats == 8 and i % 2 == 0): s.put(hat(v * (.9 if i % 4 == 2 else .45 + .2 * (i % 2 == 0)), 1 if i == 14 and bar % 2 else 0), b, -.3)
def riff(s, bar, voice, notes, root=0, v=1., pan=0., wet=.2, **k): # [(step16, len16, midi, vel?)]
    for n in notes: s.put(VO[voice](n[2] + root, n[1] / 4 * s.b, v * (n[3] if len(n) > 3 else 1), **k), bar * 4 + n[0] / 4, pan, wet)
def comp(s, bar, ch, hits, voice='rhodes', v=1., pan=.18, wet=.25):
    for st, ln in hits:
        for m in chord(ch)[1]: s.put(VO[voice](m, ln / 4 * s.b, v), bar * 4 + st / 4, pan, wet)
def low(ch, o=28): b = chord(ch)[0] + o; return b if b < 41 else b - 12
def menu():
    s = Song(112, 24, .56); C = ['Dm9', 'G13', 'Cm9', 'F13', 'Bbm9', 'Eb13', 'Em9', 'Aalt']
    mel = {0: [(0, 3, 77), (3, 1, 76), (4, 2, 74), (6, 5, 72), (12, 2, 69), (14, 2, 72)], 1: [(0, 6, 71), (8, 2, 74), (10, 2, 76), (12, 4, 77)], 2: [(0, 3, 75), (3, 1, 74), (4, 2, 72), (6, 6, 70), (13, 1, 67), (14, 2, 70)], 3: [(0, 8, 69), (10, 2, 72), (12, 2, 74), (14, 2, 75)], 4: [(0, 3, 77), (3, 1, 75), (4, 2, 73), (6, 6, 72), (12, 4, 68)], 5: [(0, 4, 67), (4, 4, 70), (8, 4, 73), (12, 4, 77)], 6: [(0, 2, 79), (2, 2, 78), (4, 4, 76), (8, 2, 74), (10, 6, 71)], 7: [(0, 2, 73), (3, 2, 76), (6, 2, 79), (8, 6, 82), (14, 2, 81)]}
    for b in range(24):
        c = C[b % 8]; r = low(c); drums(s, b, 'k-gks-gkg-k-s--g' if b % 2 == 0 else 'k-gks-gkgkk-s-gs', fill=b % 8 == 7)
        riff(s, b, 'bass', [(0, 2, r), (3, 1, r + 12, .7), (4, 1, r + 10, .6), (6, 2, r + 7), (8, 1, r), (10, 2, r + 10, .9), (12, 1, r + 12, .8), (14, 2, low(C[(b + 1) % 8]) - 1)], wet=0, slap=1)
        comp(s, b, c, [(0, 3), (6, 2), (11, 4)] if b % 2 else [(2, 2), (7, 5), (14, 1)]); [s.put(scratch(.8 if i in (2, 6, 10, 14) else .4), b * 4 + i / 4, .45) for i in (1, 2, 5, 6, 9, 10, 13, 14, 15)]
        if b >= 8: riff(s, b, 'vibes' if b < 16 else 'lead', mel[b % 8], v=.9, pan=-.15, wet=.4)
        if b >= 16 or b % 8 in (3, 7): comp(s, b, c, [(3, 1), (6, 1), (12, 3)] if b % 2 else [(14, 2)], 'brass', .8, -.3)
    s.save('menu')
def day():
    s = Song(94, 24, .60); C = ['FM9', 'Em7', 'Am9', 'D9', 'BbM9', 'Am7', 'Gm9', 'C13']
    mel = {0: [(2, 2, 72), (4, 3, 76), (8, 2, 79), (10, 6, 77)], 1: [(4, 2, 76), (6, 2, 74), (8, 6, 71)], 2: [(2, 2, 72), (4, 3, 76), (8, 2, 81), (10, 6, 79)], 3: [(6, 2, 78), (8, 2, 76), (10, 4, 74)], 4: [(0, 4, 77), (4, 4, 74), (10, 2, 72), (12, 4, 74)], 5: [(0, 6, 76), (8, 4, 72)], 6: [(0, 3, 70), (3, 3, 74), (6, 6, 77)], 7: [(0, 4, 76), (6, 2, 74), (8, 6, 69)]}
    for b in range(24):
        c = C[b % 8]; r = low(c); drums(s, b, 'k--gs--k-kg-s--g', 8 if b < 8 else 16, .8, b % 12 == 11); riff(s, b, 'bass', [(0, 3, r), (6, 1, r + 7, .7), (7, 3, r + 12, .8), (10, 2, r + 7, .8), (13, 1, r + 5, .7), (14, 2, low(C[(b + 1) % 8]) + 1, .7)], wet=0)
        comp(s, b, c, [(0, 6), (10, 4)] if b % 2 == 0 else [(3, 5), (12, 3)], v=1.1)
        if b % 16 >= 8: riff(s, b, 'vibes', mel[b % 8], v=.8, pan=-.2, wet=.5)
        elif b >= 16: riff(s, b, 'organ', mel[b % 8], v=.7, pan=.2, wet=.4)
        if b % 4 == 3: [s.put(scratch(.5), b * 4 + i / 4, .4) for i in (2, 6, 10, 14)]
    s.save('day')
def night():
    s = Song(80, 16, .62); C = ['Cm9', 'Abm6', 'Fm9', 'Galt', 'Cm9', 'EbM9', 'DbM9', 'Galt']; mel = [[(4, 3, 75), (7, 5, 74), (13, 3, 70)], [(4, 8, 71)], [(2, 2, 72), (4, 4, 75), (10, 6, 79)], [(4, 3, 77), (7, 3, 75), (10, 6, 71)], [(4, 3, 75), (7, 5, 79), (13, 3, 82)], [(2, 10, 77)], [(4, 4, 75), (8, 4, 72), (12, 4, 68)], [(0, 10, 71)]]
    for b in range(16):
        c = C[b % 8]; r = low(c); drums(s, b, 'k-----k-r--k--r-', 8, .6); riff(s, b, 'bass', [(0, 6, r), (7, 2, r + 7, .6), (10, 5, r + 12, .6)], wet=.05); comp(s, b, c, [(0, 14)], 'pad', 1.1, 0, .4); comp(s, b, c, [(2, 5), (11, 4)], v=.9)
        if b >= 4: riff(s, b, 'vibes' if b < 12 else 'lead', mel[b % 8], v=.7, pan=-.1, wet=.7)
    s.save('night')
def chase():
    s = Song(168, 32, .5); C = ['Em9', 'Em9', 'CM9', 'B9', 'Em9', 'Gm9', 'F13', 'Balt']; mel = [[(0, 2, 83), (2, 2, 81), (4, 2, 79), (6, 4, 76), (12, 4, 78)], [(0, 4, 79), (6, 2, 78), (8, 8, 76)], [(0, 2, 84), (2, 2, 83), (4, 2, 79), (6, 6, 76)], [(0, 4, 75), (4, 4, 78), (8, 4, 81), (12, 4, 84)], [(0, 2, 83), (2, 2, 81), (4, 2, 79), (6, 4, 83), (12, 4, 86)], [(0, 6, 82), (8, 8, 79)], [(0, 4, 81), (4, 4, 77), (8, 8, 74)], [(0, 4, 75), (4, 4, 79), (8, 8, 83)]]
    for b in range(32):
        c = C[b % 8]; r = low(c); drums(s, b, 'k-k-s-k-k-kks-kg', 16, 1, b % 8 == 7); riff(s, b, 'bass', [(i, 1.6, r + (0, 0, 12, 0, 10, 0, 7, 10)[i // 2], .9) for i in range(0, 16, 2)], wet=0, slap=1); comp(s, b, c, [(0, 1), (3, 1), (6, 1), (10, 1), (13, 1)], 'organ', .8)
        if b % 16 >= 8: riff(s, b, 'lead', mel[b % 8], v=1, wet=.35)
        if b % 2: comp(s, b, c, [(4, 1), (10, 1), (12, 3)], 'brass', .9, -.25)
    s.save('chase')
def casino():
    s = Song(126, 24, .64); C = ['Gm9', 'C13', 'Fm9', 'Bb13', 'EbM9', 'Am11', 'Dalt', 'Gm6']; mel = [[(0, 2, 74), (2, 2, 77), (6, 4, 79), (12, 2, 77), (14, 2, 74)], [(0, 6, 76), (10, 2, 74), (12, 4, 70)], [(0, 2, 72), (2, 2, 75), (6, 4, 77), (12, 4, 75)], [(0, 8, 74)], [(0, 3, 70), (3, 3, 74), (6, 6, 79)], [(0, 4, 76), (6, 6, 72)], [(0, 2, 78), (3, 2, 75), (6, 6, 72)], [(0, 10, 74)]]
    for b in range(24):
        c = C[b % 8]; r = low(c); drums(s, b, 'k---r-k-k---r-g-', 8, .75, b % 8 == 7); riff(s, b, 'bass', [(0, 3.6, r), (4, 3.6, r + 4 if '13' in c or 'M' in c else r + 3), (8, 3.6, r + 7), (12, 3.6, low(C[(b + 1) % 8]) + 1)], wet=0); comp(s, b, c, [(3, 1), (6, 2), (14, 1)], 'rhodes', 1.2)
        if b >= 8: riff(s, b, 'vibes' if b < 16 else 'brass', mel[b % 8], v=.9, pan=.1, wet=.4)
        if b % 4 == 3: comp(s, b, c, [(8, 1), (11, 1), (14, 2)], 'brass', .7, -.3)
    s.save('casino')
def sad():
    s = Song(66, 12, .5); C = ['Am9', 'FM9', 'CM9', 'Em7', 'Dm9', 'Esus']; mel = [[(0, 6, 76), (8, 2, 74), (10, 6, 72)], [(4, 8, 69)], [(0, 6, 79), (8, 2, 76), (10, 6, 74)], [(4, 10, 71)], [(0, 4, 72), (4, 4, 74), (8, 8, 77)], [(2, 12, 76)]]
    for b in range(12):
        c = C[b % 6]; r = low(c, 36); a = chord(c)[1]; riff(s, b, 'piano', [(i * 2, 4, [r, a[0], a[1], a[2], a[3], a[2], a[1], a[0]][i], .55 if i else .9) for i in range(8)], wet=.5); comp(s, b, c, [(0, 15)], 'pad', 1.0, 0, .5)
        if b >= 2: riff(s, b, 'piano', mel[b % 6], v=.9, wet=.6)
    s.save('sad')
# --- effects
def nz(d, lo, hi): return flt(R.randn(int(d * SR)), lo, hi)
def seq(ns, step, voice, L=.12, v=1):
    o = np.zeros(int((len(ns) * step + 1.3) * SR))
    for i, m in enumerate(ns):
        for q in (m if isinstance(m, tuple) else (m,)): x = VO[voice](q, L, v); k = int(i * step * SR); o[k:k + len(x)] += x
    return o
def fx():
    t = T(.05); S = {}
    S['tick'] = np.sin(2 * np.pi * 1500 * t) * np.exp(-t * 140) * .5; S['ok'] = seq([(76, 81), (83, 88)], .05, 'vibes', .05); S['back'] = seq([76, 69], .05, 'vibes', .04); S['no'] = seq([(46, 47), (45, 46)], .1, 'brass', .08, 1.6); t = T(.22)
    S['open'] = nz(.22, 700, 6000) * np.sin(np.pi * t / .22) ** 2 * .35 + np.pad(vibes(81, .03, .6), (0, len(t)))[:len(t)]; S['wipe'] = nz(.4, 500, 7000) * np.exp(-((T(.4) - .16) / .09) ** 2) * .55; t = T(1.1)
    S['slam'] = np.sin(2 * np.pi * (50 * t + 8 * (1 - np.exp(-t * 18)))) * np.exp(-t * 5) * .9 + nz(1.1, 200, 3500) * np.exp(-t * 14) * .5 + np.pad(sum(brass(m, .35, .9) for m in (50, 57, 62, 65, 69)), (0, SR * 2))[:len(t)]
    S['time'] = sum(np.pad(np.roll(rim(.8 - i * .06), 0), (int(i * .13 * SR), SR * 2))[:int(1.5 * SR)] for i in range(10)); t = T(.045); S['blip'] = np.sign(np.sin(2 * np.pi * 330 * t)) * np.exp(-t * 45) * .13; t = T(.11); S['beep'] = np.sin(2 * np.pi * 1950 * t) * np.clip((.11 - t) * 80, 0, 1) * .32
    S['good'] = seq([79, 84, 88], .06, 'vibes', .08); S['level'] = seq([(62, 65), (65, 69), (69, 72), (74, 77, 81)], .08, 'brass', .14, 1.3); S['goal'] = seq([(60, 64, 67), (60, 64, 67), (65, 69, 72), (67, 71, 74, 79)], .11, 'brass', .2, 1.1) + 0; t = T(.7)
    S['cash'] = sum(np.pad(np.sin(2 * np.pi * q * T(.5)) * np.exp(-T(.5) * 11), (int(d * SR), SR))[:len(t)] * .22 for q, d in ((2637, 0), (3322, .06), (4186, .12))) + nz(.7, 3000, 12000) * np.exp(-t * 32) * .25; S['till'] = nz(.3, 300, 2500) * np.exp(-T(.3) * 26) * .5 + np.pad(np.sin(2 * np.pi * 2093 * T(.25)) * np.exp(-T(.25) * 13) * .3, (int(.05 * SR), 0))[:int(.3 * SR)]
    t = T(.22); S['hit'] = np.sin(2 * np.pi * (75 * t + 5 * (1 - np.exp(-t * 60)))) * np.exp(-t * 20) * .95 + nz(.22, 400, 4200) * np.exp(-t * 50) * .8; S['stab'] = nz(.2, 1800, 9000) * np.exp(-T(.2) * 32) * .5 + np.sin(2 * np.pi * 110 * T(.2)) * np.exp(-T(.2) * 26) * .6; t = T(.7); S['shot'] = np.tanh(nz(.7, 60, 7000) * np.exp(-t * 15) * 3 + np.sin(2 * np.pi * 55 * t) * np.exp(-t * 12) * 1.4) * .85
    t = T(.28); S['hurt'] = np.tanh(sum(np.sin(2 * np.pi * n * np.cumsum(165 - 190 * t) / SR) / n for n in range(1, 9)) * 1.6) * env(t, .01, 9) * .5; S['whoosh'] = nz(.2, 500, 3200) * np.sin(np.pi * T(.2) / .2) ** 2 * .45; S['jump'] = nz(.12, 300, 1800) * np.exp(-T(.12) * 30) * .4; t = T(.35); S['fall'] = np.sin(2 * np.pi * 60 * t) * np.exp(-t * 14) * .8 + nz(.35, 100, 1400) * np.exp(-t * 18) * .7
    t = T(.35); S['door'] = nz(.35, 120, 1600) * (np.exp(-t * 60) + np.where(t > .13, np.exp(-(t - .13) * 34), 0)) * .9; S['step'] = nz(.07, 180, 1500) * np.exp(-T(.07) * 70) * .4; t = T(1.6); S['alarm'] = np.sign(np.sin(2 * np.pi * np.where((t * 5) % 1 < .5, 1250, 960) * t)) * .13; t = T(.45); S['horn'] = np.tanh(sum(np.sin(2 * np.pi * q * n * t) / n for q in (392, 494) for n in range(1, 6))) * env(t, .02, 0, .05, .45) * .4
    t = T(.9); S['crash'] = np.tanh(nz(.9, 80, 6000) * np.exp(-t * 8) * 2) * .7 + sum(np.sin(2 * np.pi * q * t) * np.exp(-t * 14) for q in (817, 1343, 2210)) * .1; S['cuffs'] = sum(np.pad(nz(.04, 2500, 9000) * np.exp(-T(.04) * 90), (int(d * SR), SR))[:int(.6 * SR)] for d in (0, .05, .09, .3, .34, .37)) * .8; t = T(1.1)
    S['gull'] = sum(np.pad(np.sin(2 * np.pi * np.cumsum(1500 + 700 * np.sin(np.pi * T(.26) / .26)) / SR) * np.sin(np.pi * T(.26) / .26), (int(d * SR), SR * 2))[:len(t)] for d in (0, .3, .58)) * .16
    S['flap'] = sum(np.pad(nz(.07, 350, 3800) * np.sin(np.pi * T(.07) / .07) ** 2 * (.9 - .075 * i), (int((.085 * i + .006 * (i % 3)) * SR), SR))[:int(1.0 * SR)] for i in range(10)) * .55; cu = lambda d, f0: np.sin(2 * np.pi * np.cumsum(f0 + 55 * np.sin(np.pi * T(d) / d)) / SR) * np.sin(np.pi * T(d) / d) ** .7 * (1 + .35 * np.sin(2 * np.pi * 27 * T(d))); S['coo'] = np.concatenate([cu(.26, 330), np.zeros(int(.05 * SR)), cu(.52, 395), np.zeros(int(.06 * SR)), cu(.30, 335)]) * .20
    for k, x in S.items(): wr('s_' + k, np.clip(x, -1, 1), .4)
def beasts(): # barks, purrs, knocks, windows
    S = {}; t = T(.30); g = np.exp(-((t - .045) / .045) ** 2) + .16 * np.exp(-((t - .12) / .06) ** 2); fr = 250 + 330 * np.exp(-((t - .04) / .05) ** 2); w = 2 * np.pi * np.cumsum(fr) / SR
    x = sum(np.sin(w * n + n * n) / n ** .55 for n in range(1, 16)) * .5 + R.randn(len(t)) * .9; S['bark'] = np.tanh((flt(x, 420, 1150) * 1.5 + flt(x, 1500, 3200) * .8) * g * 1.5) * .62
    t = T(1.0); S['purr'] = flt(R.randn(len(t)), 60, 620) * (.35 + .65 * np.abs(np.sin(np.pi * 24 * t)) ** 3) * np.sin(np.pi * t) ** .6 * (.75 + .25 * np.sin(2 * np.pi * 2 * t)) * .8
    t = T(.75); S['hiss'] = flt(R.randn(len(t)), 2600, 9000) * np.minimum(1, t / .04) * np.exp(-t * 3.4) * .5; t = T(1.3); S['pant'] = flt(R.randn(len(t)), 700, 3600) * np.abs(np.sin(np.pi * 3.4 * t)) ** 2.2 * np.sin(np.pi * t / 1.3) ** .4 * .32
    t = T(.62); w = 2 * np.pi * np.cumsum(560 + 240 * np.sin(np.pi * np.clip(t / .5, 0, 1)) - 180 * t) / SR; x = sum(np.sin(w * n) / n ** (1.1 - .6 * np.sin(np.pi * np.clip(t / .55, 0, 1))) for n in range(1, 9)); S['meow'] = flt(x, 400, 4200) * np.sin(np.pi * np.clip(t / .6, 0, 1)) ** .7 * .20
    tap = lambda v: (np.sin(2 * np.pi * 172 * T(.16)) * np.exp(-T(.16) * 42) + .6 * np.sin(2 * np.pi * 391 * T(.16)) * np.exp(-T(.16) * 60) + flt(R.randn(len(T(.16))), 500, 3000) * np.exp(-T(.16) * 150) * .9) * v; S['knock'] = sum(np.pad(tap(v), (int(d * SR), SR))[:int(.75 * SR)] for d, v in ((.0, .55), (.17, .6), (.34, .7)))
    t = T(1.1); S['glass'] = (flt(R.randn(len(t)), 2500, 12000) * np.exp(-t * 26) * .9 + sum(np.pad(np.sin(2 * np.pi * q * T(.35)) * np.exp(-T(.35) * 20), (int(d * SR), SR * 2))[:len(t)] * .12 for q, d in zip(R.uniform(2400, 7800, 22), R.uniform(0, .55, 22)))) * .7
    t = T(.7); S['slide'] = flt(R.randn(len(t)), 250, 1900) * np.sin(np.pi * t / .7) ** .5 * (.6 + .4 * np.sin(2 * np.pi * 31 * t)) * .22 + np.pad(tap(.35), (int(.52 * SR), SR))[:len(t)]; t = T(.5); S['wood'] = np.pad(tap(.5), (0, SR))[:len(t)] + np.pad(tap(.3), (int(.19 * SR), SR))[:len(t)]
    for k, x in S.items(): wr('s_' + k, np.clip(x, -1, 1), .4)
def loops():
    n = SR * 8; t = np.arange(n) / SR
    def lp(x, c=SR // 2): y = x[:n].copy(); k = np.linspace(0, 1, c); y[:c] = y[:c] * k + x[n:n + c] * (1 - k); return y
    z = lambda lo, hi: lp(nz(9, lo, hi)); sw = .5 - .5 * np.cos(2 * np.pi * t / 8); sw2 = .5 - .5 * np.cos(2 * np.pi * (t / 4 + .3)); wr('l_sea', np.stack([z(60, 900) * (.25 + sw) + z(1200, 5000) * sw ** 3 * .5, z(60, 900) * (.3 + sw2) + z(1200, 5000) * sw2 ** 3 * .4], 1) * .5, .3); wr('l_rain', np.stack([z(900, 9000), z(900, 9000)], 1) * .28, .3)
    t2 = np.arange(SR * 2) / SR; e = sum(np.sin(2 * np.pi * 45 * k * t2 + k * k) / k ** .8 * (1 + .3 * np.sin(2 * np.pi * 22.5 * t2)) for k in range(1, 14)); wr('l_engine', np.tanh(e * .5) * .4, .4); t4 = np.arange(SR * 4) / SR; fr = 900 + 420 * (.5 - .5 * np.cos(2 * np.pi * t4 / 2)); ph = 2 * np.pi * np.cumsum(fr) / SR; ph *= np.round(ph[-1] / 2 / np.pi) * 2 * np.pi / ph[-1]; wr('l_siren', np.tanh(np.sin(ph) * 1.5 + .4 * np.sin(2 * ph)) * .3, .4)
def rail(): # platform chime, a train running, a whistle, doors
    S = {}; t = T(1.9); x = np.zeros(len(t))
    for i, m in enumerate((76, 72, 67)): q = np.maximum(0, t - i * .42); x += (np.sin(2 * np.pi * f(m) * q) + .35 * np.sin(4 * np.pi * f(m) * q) * np.exp(-q * 5) + .12 * np.sin(6 * np.pi * f(m) * q) * np.exp(-q * 9)) * np.exp(-q * 2.6) * (t >= i * .42)
    S['chime'] = x * .22; t = T(.9); S['whistle'] = (sum(np.sin(2 * np.pi * q * t + 2.2 * np.sin(2 * np.pi * 26 * t)) for q in (2150, 2420, 2710)) * .16 + flt(R.randn(len(t)), 1800, 6000) * .10) * np.minimum(1, t / .03) * np.minimum(1, (.9 - t) / .12)
    t = T(1.3); S['hiss'] = flt(R.randn(len(t)), 1500, 9000) * np.minimum(1, t / .05) * np.exp(-t * 3.2) * .35 + np.pad(np.sin(2 * np.pi * 70 * T(.2)) * np.exp(-T(.2) * 26) * .5, (int(1.0 * SR), SR))[:len(t)]
    for k, x in S.items(): wr('s_' + k, np.clip(x, -1, 1), .4)
    n = SR * 4; t = np.arange(n) / SR; b = nz(4.5, 35, 260); k = np.linspace(0, 1, SR // 2); y = b[:n].copy(); y[:SR // 2] = y[:SR // 2] * k + b[n:n + SR // 2] * (1 - k); h = sum(np.sin(2 * np.pi * q * t) / (i + 1) for i, q in enumerate((118, 236, 355, 471))) * .10; clack = np.zeros(n)
    for a in np.arange(0, 4, 1.0): 
        for d in (0, .14): j = int((a + d) * SR); c = nz(.09, 120, 1700) * np.exp(-T(.09) * 60); clack[j:j + len(c)] += c[:max(0, n - j)]
    wr('l_train', np.tanh(y * .9 + h + clack * .8) * .5, .35)
def bumps(): # sheet metal, a wire trolley, hollow plastic
    S = {}; t = T(.9); S['clang'] = sum(a * np.sin(2 * np.pi * q * t + k) * np.exp(-t * d) for k, (q, a, d) in enumerate(((214, .5, 9), (387, .42, 11), (623, .30, 12), (911, .22, 15), (1480, .15, 19), (2310, .10, 26)))) * .8 + flt(R.randn(len(t)), 300, 4000) * np.exp(-t * 70) * .8
    t = T(.8); x = flt(R.randn(len(t)), 900, 6000) * np.exp(-t * 60) * .5
    for d in np.sort(R.uniform(0, .42, 16)): q = np.maximum(0, t - d); x += (t >= d) * np.sin(2 * np.pi * R.uniform(1500, 4200) * q) * np.exp(-q * 55) * .32 * np.exp(-d * 4)
    S['rattle'] = x; t = T(.4); S['clunk'] = (np.sin(2 * np.pi * 148 * t) * np.exp(-t * 26) * .8 + np.sin(2 * np.pi * 305 * t) * np.exp(-t * 34) * .5 + flt(R.randn(len(t)), 200, 1800) * np.exp(-t * 60) * 1.1) * .8 + np.pad(np.sin(2 * np.pi * 190 * T(.12)) * np.exp(-T(.12) * 45) * .25, (int(.13 * SR), SR))[:len(t)]
    for k, x in S.items(): wr('s_' + k, np.clip(x, -1, 1), .4)
def gig(): # a plucked string and a sung note at A3, and a room full of people
    S = {}; n = int(1.5 * SR); P = int(round(SR / 220.0)); y = np.zeros(n); y[:P] = flt(R.randn(P * 4), 150, 5000)[P:2 * P] * .9; y[:P] -= np.roll(y[:P], P // 5) * .8
    for i in range(P + 1, n): y[i] += .996 * (.52 * y[i - P] + .48 * y[i - P - 1])
    b = flt(y, 80, 260) * .5; S['pluck'] = (y + b) * np.minimum(1, (n - np.arange(n)) / (.2 * SR)) * .8 / np.abs(y).max()
    t = T(1.0); ph = 2 * np.pi * np.cumsum(220 * (1 + .010 * np.sin(2 * np.pi * 5.4 * t) * np.minimum(1, t / .3))) / SR; g = sum(np.sin(ph * k) / k ** .9 for k in range(1, 26)); v = sum(a * flt(g, lo, hi) for lo, hi, a in ((150, 420, .8), (620, 860, 1.), (1050, 1280, .55), (2500, 2900, .16))) + flt(R.randn(len(t)), 2000, 6000) * .012
    S['aah'] = v / np.abs(v).max() * np.minimum(1, t / .05) * np.minimum(1, (1.0 - t) / .25) * .7
    def one(d=.03): c = T(.10); return flt(R.randn(len(c)), R.uniform(700, 1100), R.uniform(2400, 4200)) * np.exp(-c * R.uniform(45, 80))
    def claps(L, m, fade): # lots of hands, each with its own speed
        x = np.zeros(int((L + .3) * SR))
        for _ in range(m):
            at = R.uniform(0, .35); st = R.uniform(.17, .27); g = R.uniform(.3, 1.0); end = R.uniform(L * .55, L)
            while at < end: c = one() * g * min(1, (L - at) / fade) * R.uniform(.7, 1); j = int(at * SR); x[j:j + len(c)] += c; at += st * R.uniform(.9, 1.1)
        return x / np.abs(x).max() * .8
    S['clap'] = claps(2.6, 26, 1.0); S['claplet'] = claps(1.6, 4, .6)
    def ha(L, m, pitch, fall=.0): # voices: bursts of a vowel
        x = np.zeros(int((L + .4) * SR))
        for _ in range(m):
            f0 = R.uniform(*pitch); at = R.uniform(0, .45); st = R.uniform(.15, .21); g = R.uniform(.35, 1.0); k = 0; end = R.uniform(L * .4, L)
            while at < end:
                c = T(st * .75); w = 2 * np.pi * np.cumsum(f0 * (1.12 - .25 * c / c[-1] - .012 * k) * np.ones(len(c))) / SR; q = sum(np.sin(w * h) / h for h in range(1, 14)); q = flt(q, 500, 1500) + .35 * flt(R.randn(len(c)), 800, 3500); q *= np.sin(np.pi * np.minimum(1, c / c[-1])) ** .6; j = int(at * SR); x[j:j + len(q)] += q * g * .96 ** k; at += st; k += 1
        return x / np.abs(x).max() * .75
    S['laugh'] = ha(1.9, 16, (130, 330)); S['titter'] = ha(.9, 4, (180, 340))
    L = 1.7; t = T(L); x = np.zeros(len(t))
    for _ in range(12): f0 = R.uniform(95, 210); w = 2 * np.pi * np.cumsum(f0 * (1.05 - .18 * t / L)) / SR; x += flt(sum(np.sin(w * h + R.uniform(0, 6)) / h for h in range(1, 12)), 220, 760) * np.exp(-((t - R.uniform(.5, .8)) / .5) ** 2) * R.uniform(.4, 1)
    S['groan'] = x / np.abs(x).max() * .6; t = T(.7); S['cough'] = sum(np.where(t > d, flt(R.randn(len(t)), 350, 1900) * np.exp(-np.maximum(0, t - d) * 26), 0) for d in (.02, .26)) * .9
    for k, x in S.items(): wr('s_' + k, np.clip(x, -1, 1), .4)
def sport(): # out on the grass
    S = {}; t = T(.30); n = lambda lo, hi: flt(R.randn(len(t)), lo, hi)
    thump = lambda f0, f1, d: np.sin(2 * np.pi * (f1 * t + (f0 - f1) * (1 - np.exp(-t * 40)) / 40)) * np.exp(-t * d)
    S['thud'] = thump(150, 62, 17) * .85 + n(120, 900) * np.exp(-t * 45) * .5
    S['punt'] = thump(230, 88, 24) * .8 + n(500, 2600) * np.exp(-t * 85) * .45 # a boot through a ball
    S['willow'] = sum(a * np.sin(2 * np.pi * q * t) * np.exp(-t * d) for q, a, d in ((410, .55, 44), (930, .5, 62), (1720, .32, 95), (2900, .16, 130))) + n(1200, 7000) * np.exp(-t * 210) * .7
    S['drive'] = sum(a * np.sin(2 * np.pi * q * t) * np.exp(-t * d) for q, a, d in ((1180, .5, 46), (2430, .42, 58), (3900, .3, 75), (5600, .14, 100))) + n(1800, 11000) * np.exp(-t * 260) * .9 + thump(260, 130, 60) * .3
    S['iron'] = n(900, 7000) * np.exp(-t * 170) * .8 + thump(240, 95, 38) * .5 + n(300, 2200) * np.exp(-((t - .035) / .03) ** 2) * .22 # ball, then turf
    S['tap'] = sum(a * np.sin(2 * np.pi * q * t) * np.exp(-t * d) for q, a, d in ((1450, .4, 90), (2600, .25, 120))) + n(1500, 6000) * np.exp(-t * 300) * .3
    x = np.zeros(int(.75 * SR)); at = 0.0; g = 1.0
    for k in range(6): # rattles round the cup and settles
        c = T(.12); q = sum(a * np.sin(2 * np.pi * h * c) * np.exp(-c * d) for h, a, d in ((620 + 25 * k, .6, 48), (1390, .3, 70))) + flt(R.randn(len(c)), 900, 4000) * np.exp(-c * 200) * .3; j = int(at * SR); x[j:j + len(c)] += q * g; at += .125 * .74 ** k; g *= .74
    S['cup'] = x * .9
    S['click'] = (np.sin(2 * np.pi * 1900 * t) * np.exp(-t * 170) * .5 + n(2500, 9000) * np.exp(-t * 330) * .5)[:int(.08 * SR)]
    c = T(.6); S['coin'] = sum(np.where(c > d, np.sin(2 * np.pi * q * c) * np.exp(-np.maximum(0, c - d) * 11) * a, 0) for d, q, a in ((0, 2480, .3), (0, 3950, .18), (.075, 3310, .34), (.075, 5270, .16)))
    c = T(1.1); S['ding'] = sum(np.sin(2 * np.pi * q * c) * np.exp(-c * d) * a for q, d, a in ((1760, 4.2, .42), (3540, 6.5, .2), (5320, 10, .1)))
    S['drop'] = thump(330, 120, 30) * .5 + n(700, 4000) * np.exp(-t * 120) * .35 + np.where(t > .09, n(700, 4200) * np.exp(-np.maximum(0, t - .09) * 130), 0) * .16
    def cheer(L, m, lift): # a lot of people pleased at slightly different moments
        c = T(L); x = np.zeros(len(c))
        for _ in range(m):
            f0 = R.uniform(125, 340); s = R.uniform(0, .32); u = np.clip((c - s) / (L - s), 0, 1); g = np.minimum(1, np.maximum(0, c - s) / .10) * np.exp(-u * R.uniform(1.4, 3.6)) * (1 - u ** 4); w = 2 * np.pi * np.cumsum(f0 * (1 + lift * np.sin(np.pi * np.minimum(1, u * 1.7))) * (1 + .012 * np.sin(2 * np.pi * R.uniform(4, 6.5) * c + s * 40))) / SR
            v = sum(np.sin(w * h + s * h) / h ** .8 for h in range(1, 16)); a = R.uniform(480, 760); x += (flt(v, a * .8, a * 1.35) + .5 * flt(v, 1050, 1700) + .16 * flt(R.randn(len(c)), 1500, 5000)) * g * R.uniform(.35, 1)
        return x / np.abs(x).max()
    q = cheer(2.7, 30, .22); k = claps0(2.6, 22, 1.2); q[:len(k)] += k[:len(q)] * .32; S['cheer'] = q / np.abs(q).max() * .8
    S['ooh'] = cheer(1.5, 22, -.16) * .6 # nearly
    for k, x in S.items(): wr('s_' + k, np.clip(x * np.minimum(1, (len(x) - np.arange(len(x))) / 400), -1, 1), .4)
    c = np.arange(SR * 8) / SR; x = np.zeros(len(c)) # a ground full of people with nothing much happening
    for _ in range(46):
        f0 = R.uniform(100, 260); ph = R.uniform(0, 6); r = R.randint(1, 6); w = 2 * np.pi * np.round(f0 * 8) / 8 * c + .8 * np.sin(2 * np.pi * r / 8 * c + ph); v = sum(np.sin(w * h) / h for h in range(1, 9)); x += v * np.maximum(0, np.sin(2 * np.pi * (r + 3) / 8 * c + ph)) ** 2
    m = np.concatenate([x, x, x]); z = flt(m, 260, 1100) + .02 * flt(R.randn(len(m)), 300, 2400) * np.abs(m).max(); n8 = len(c); y = z[n8:2 * n8].copy(); fd = SR // 2; r = np.linspace(0, 1, fd); y[-fd:] = y[-fd:] * (1 - r) + z[n8 - fd:n8] * r
    wr('l_crowd', y / np.abs(y).max() * .5, .3)
def claps0(L, m, fade):
    x = np.zeros(int((L + .3) * SR))
    for _ in range(m):
        at = R.uniform(0, .5); st = R.uniform(.17, .27); g = R.uniform(.3, 1.0); end = R.uniform(L * .55, L)
        while at < end: c = T(.10); c = flt(R.randn(len(c)), R.uniform(700, 1100), R.uniform(2400, 4200)) * np.exp(-c * R.uniform(45, 80)) * g * min(1, (L - at) / fade); j = int(at * SR); x[j:j + len(c)] += c; at += st * R.uniform(.9, 1.1)
    return x / np.abs(x).max()
A = dict(sport=sport, gig=gig, bumps=bumps, rail=rail, menu=menu, day=day, night=night, chase=chase, casino=casino, sad=sad, fx=fx, beasts=beasts, loops=loops)
def foil(): # a coin on a scratch card: short grainy strokes
    c = T(.16); x = flt(R.randn(len(c)), 2200, 9000) * (.45 + .55 * np.abs(np.sin(2 * np.pi * 46 * c + 1.5 * np.sin(2 * np.pi * 9 * c)))) * np.sin(np.pi * np.minimum(1, c / .16)) ** .6
    wr('s_scratch', x / np.abs(x).max() * .5, .4)
A['foil'] = foil
def ball(): # the roulette ball: round the rim, slower and slower, and a hum from the wheel under it
    L = 5.2; t = T(L); rate = 3.4 * np.exp(-t * .34); ph = np.cumsum(rate) / SR; x = flt(R.randn(len(t)), 700, 3400) * (.45 + .55 * np.cos(2 * np.pi * ph) ** 2) * np.exp(-t * .30); x += flt(R.randn(len(t)), 90, 260) * .5 * np.exp(-t * .12)
    for k in range(1, int(ph[-1] * 8)): i = np.searchsorted(ph, k / 8); n = min(260, len(x) - i); x[i:i + n] += np.sin(2 * np.pi * 2100 * t[:n]) * np.exp(-t[:n] * 700) * .5 * np.exp(-t[i] * .2) # the frets of the track
    wr('s_ballroll', x / np.abs(x).max() * .5 * np.minimum(1, t / .05) * np.clip((L - t) / 1.2, 0, 1), .35)
A['ball'] = ball
def mouth(): # eating, drinking and having a puff
    for j in range(3): # a bite: a handful of little cracks close together, and a softer chew after
        x = np.zeros(int(.5 * SR))
        for k in range(9 + j * 3): i = int((.01 + R.random() ** 1.6 * .13) * SR); n = int(R.uniform(.004, .018) * SR); x[i:i + n] += flt(R.randn(n + 400), 500, 3600 - j * 500)[:n] * np.exp(-np.arange(n) / n * 3) * R.uniform(.3, 1)
        for k in range(2): i = int((.24 + k * .11) * SR); n = int(.05 * SR); x[i:i + n] += flt(R.randn(n + 400), 200, 1100)[:n] * np.hanning(n) * .22
        wr('r_bite_%d' % j, x / np.abs(x).max() * .5, .4)
    for j in range(2): # a swallow: a low bubble that slides up
        t = T(.34); f = (170 + 30 * j) * (1 + 1.1 * t / .34); x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-((t - .07) / .035) ** 2) + .7 * np.sin(2 * np.pi * np.cumsum(f * 1.3) / SR) * np.exp(-((t - .19) / .03) ** 2); x += flt(R.randn(len(t)), 300, 1500) * .12 * np.exp(-((t - .05) / .05) ** 2)
        wr('r_gulp_%d' % j, x / np.abs(x).max() * .34, .4)
    t = T(1.5); x = flt(R.randn(len(t)), 600, 3600) * (np.clip(t / .25, 0, 1) * np.clip((.55 - t) / .1, 0, 1) * .5 + np.clip((t - .75) / .06, 0, 1) * np.exp(-(t - .75).clip(0) * 4)); wr('s_puff', x / np.abs(x).max() * .2, .35)
A['mouth'] = mouth
for k in (sys.argv[1:] or A): A[k]()
