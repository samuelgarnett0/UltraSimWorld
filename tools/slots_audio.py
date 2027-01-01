"""A voice for every fruit machine: go, stop, note, tease, bonus, big. Instruments are made here; the knocks and clinks start from the
CC0 recordings listed in assets/games/CREDITS.txt. Usage: python3 tools/slots_audio.py <folder of unpacked packs> <out folder> [machine ...]"""
import sys, os, glob, numpy as np, soundfile as sf
from scipy.signal import butter, sosfilt, resample_poly
sys.argv, ARG = sys.argv[:1] + ['none'], sys.argv[1:]
SR = 44100; SRC, OUT = ARG[0], ARG[1]; R = np.random.RandomState(11); os.makedirs(OUT, exist_ok=True)
T = lambda d: np.arange(int(d * SR)) / SR
f = lambda m: 440.0 * 2 ** ((m - 69) / 12)
def flt(x, lo=None, hi=None, o=2):
    if lo: x = sosfilt(butter(o, lo, 'high', fs=SR, output='sos'), x)
    if hi: x = sosfilt(butter(o, hi, 'low', fs=SR, output='sos'), x)
    return x
def rec(name, pitch=1.0, cut=None): # one of the recordings, trimmed, mono
    p = [q for q in glob.glob(SRC + '/*/x/**/' + name + '.*', recursive=True) if q[-4:] in ('.ogg', '.wav')][0]; x, sr = sf.read(p); x = x if x.ndim == 1 else x.mean(1)
    if sr != SR: x = resample_poly(x, SR, sr)
    if pitch != 1.0: x = np.interp(np.arange(0, len(x) - 1, pitch), np.arange(len(x)), x)
    k = np.flatnonzero(np.abs(x) > .02 * np.abs(x).max()); x = x[max(0, k[0] - 60):k[-1]]
    if cut: x = x[:int(cut * SR)]; x = x * np.clip((len(x) - np.arange(len(x))) / (.25 * len(x)), 0, 1)
    return x / (np.abs(x).max() + 1e-9)
def mix(L, *q): # [(start s, sound, loudness)]
    o = np.zeros(int(L * SR))
    for t, x, v in q: i = int(t * SR); n = min(len(x), len(o) - i); o[i:i + n] += x[:n] * v
    return o
fade = lambda t, L, r=.04: np.clip((L - t) / r, 0, 1)
def h(m, L, amps, dec, a=.002, inh=0.0, vib=0.0): # harmonics, each dying at its own rate
    t = T(L); w = 2 * np.pi * np.cumsum(f(m) * (1 + vib * np.sin(2 * np.pi * 5.6 * t) * np.minimum(1, t / .2))) / SR
    return sum(A * np.sin(w * (n * (1 + inh * n * n))) * np.exp(-t * dec * (1 + .35 * n)) for n, A in amps) * np.minimum(1, t / a) * fade(t, L)
V = dict(
    bell=lambda m, L: h(m, L + .5, [(1, .6), (2.0, .5), (2.76, .35), (5.4, .22), (8.9, .1)], 2.6),
    box=lambda m, L: h(m + 12, L + .5, [(1, .9), (3.01, .25), (6.3, .12)], 3.6),
    chip=lambda m, L: np.sign(np.sin(2 * np.pi * f(m) * T(L))) * .5 * fade(T(L), L, .02) * np.exp(-T(L) * 2.5),
    brass=lambda m, L: flt(h(m, L + .1, [(n, 1.0 / n) for n in range(1, 12)], .8, .025, 0, .004), None, 3800),
    steel=lambda m, L: h(m, L + .35, [(1, 1), (2.0, .6), (3.0, .22), (4.07, .18)], 3.2, .002, 0, .0015),
    vibe=lambda m, L: h(m, L + .6, [(1, 1), (4, .28), (10, .05)], 2.4, .003, 0, .002),
    kalimba=lambda m, L: h(m, L + .3, [(1, 1), (5.4, .25), (11, .07)], 5.0) + np.pad(flt(R.randn(int(.01 * SR)), 1200) * .2, (0, int((L + .3) * SR) - int(.01 * SR))),
    reed=lambda m, L: flt(sum(h(m + d, L + .05, [(n, (1.0 if n % 2 else .5) / n) for n in range(1, 14)], .25, .03) for d in (-.07, .07)), 200, 4200),
    deep=lambda m, L: h(m - 12, L + .9, [(1, .7), (2.0, .6), (2.4, .4), (3.0, .3), (4.5, .2)], 1.8),
    twang=lambda m, L: string(m - 12, L + .5, .994, 3200),
    sitar=lambda m, L: np.tanh(string(m - 5, L + .6, .997, 6000) * 2.2) * .7 + string(m + 7, L + .6, .996, 5000) * .25,
    pizz=lambda m, L: string(m - 5, L + .12, .972, 2400),
    glock=lambda m, L: h(m + 12, L + .35, [(1, 1), (2.76, .3), (5.4, .15)], 5.0),
    uke=lambda m, L: string(m, L + .3, .988, 3800),
    piano=lambda m, L: h(m, L + .5, [(n, 1.0 / n ** 1.35) for n in range(1, 10)], 1.9, .002, .0004) + h(m + .12, L + .5, [(n, .5 / n ** 1.4) for n in range(1, 8)], 2.0, .002, .0004),
    xylo=lambda m, L: h(m, L + .12, [(1, 1), (3.0, .45), (6.1, .15)], 11),
    funk=lambda m, L: np.tanh(flt(h(m - 12, L + .05, [(n, 1.0 / n) for n in range(1, 16)], 3.5), None, 2600) * 2.0) * .8,
    show=lambda m, L: h(m, L + .05, [(.5, .5), (1, 1), (2, .6), (3, .4), (4, .3)], .3, .01, 0, .006),
    soft=lambda m, L: h(m, L + .3, [(1, 1), (2, .25), (3, .08)], 3.0, .006))
def string(m, L, damp, bright): # a plucked string
    n = int(SR / f(m)); b = flt(R.randn(n), None, bright); o = np.zeros(int(L * SR)); o[:n] = b
    for i in range(n, len(o), n): j = min(n, len(o) - i); p = o[i - n:i]; o[i:i + j] = (damp * (.5 * p + .5 * np.roll(p, 1)))[:j]
    return o * 1.2 / (np.abs(o).max() + 1e-9) * fade(T(L)[:len(o)], L, .08)
def tune(v, ns, step, hold=1.0, low=None): # [(midi or chord, steps)]
    at = 0.0; q = []
    for m, n in ns:
        for k in (m if isinstance(m, tuple) else (m,)):
            if k: q.append((at, V[v](k, n * step * hold), .8 if not isinstance(m, tuple) else .5))
            if k and low: q.append((at, V[low](k - 12, n * step * hold), .3))
        at += n * step
    return mix(at + .7, *q)
def whirr(L, lo, hi, rate, dep=.7): t = T(L); return flt(R.randn(len(t)), lo, hi) * (1 - dep + dep * np.abs(np.sin(np.pi * rate * t))) * np.minimum(1, t / .02) * fade(t, L, L * .6)
def sweep(a, b, L, sq=False): t = T(L); w = 2 * np.pi * np.cumsum(a * (b / a) ** (t / L)) / SR; return (np.sign(np.sin(w)) * .5 if sq else np.sin(w)) * fade(t, L, L * .5)
def horn(m, L): return h(m, L, [(n, 1.0 / n ** .8) for n in range(1, 9)], .1, .12, 0, .002)
def ric(L=.5): t = T(L); return np.sin(2 * np.pi * np.cumsum(3200 * np.exp(-t * 2.6) + 300 * np.sin(2 * np.pi * 38 * t)) / SR) * np.exp(-t * 6)
def drip(a=700): t = T(.12); return np.sin(2 * np.pi * np.cumsum(a + 5200 * t) / SR) * np.exp(-t * 30)
def sizzle(L): return flt(R.randn(int(L * SR)), 4500) * (.5 + .5 * (flt(R.randn(int(L * SR)), None, 40) > 0)) * fade(T(L), L, L * .7)
def oink(): t = T(.22); return flt(np.sign(np.sin(2 * np.pi * np.cumsum(190 - 250 * t + 40 * np.sin(2 * np.pi * 27 * t)) / SR)), 300, 2200) * np.sin(np.pi * t / .22)
M = { # voice, the knock of a reel stopping, the go, the tease, the bonus tune, the big tune
 'mackerel': ('bell', lambda: rec('metal_03', .9, .14), lambda: mix(.5, (0, rec('tools_02', 1.0, .2), .8), (.1, whirr(.4, 300, 2600, 26), .5)), lambda: V['bell'](76, .5), [((72, 76), 1), ((76, 79), 1), ((72, 76), 1), ((79, 84), 3)], [(72, 1), (72, 1), (79, 2), (76, 1), (79, 1), (84, 4)], .13),
 'handbag': ('box', lambda: rec('Cloth_02', 1.3, .12), lambda: mix(.4, (0, rec('Velcro_02', 1.1, .3), .7), (.12, V['box'](67, .1), .25)), lambda: mix(.7, (0, V['box'](79, .2), .6), (.09, V['box'](83, .4), .6)), [(67, 1), (71, 1), (74, 1), (79, 1), (83, 1), (86, 3)], [(74, 2), (79, 1), (81, 1), (83, 1), (84, 1), (86, 2), (79, 1), (91, 3)], .12),
 'rat': ('chip', lambda: sweep(300, 120, .06, True), lambda: np.concatenate([sweep(200 * 1.26 ** i, 260 * 1.26 ** i, .035, True) for i in range(6)]), lambda: np.concatenate([V['chip'](m, .05) for m in (72, 79, 84, 79)]), [(m, 1) for m in (60, 64, 67, 72, 64, 67, 72, 76, 67, 72, 76, 84)], [(72, 1), (0, 1), (72, 1), (72, 1), (76, 1), (79, 2), (77, 1), (81, 1), (84, 4)], .075),
 'geezer': ('brass', lambda: rec('glass_02', 1.5, .1), lambda: mix(.5, (0, whirr(.45, 900, 6000, 18), .5), (0, V['brass'](60, .08), .4)), lambda: mix(.8, *[(i * .05, V['glock'](84 + k, .3), .4) for i, k in enumerate((0, 4, 7, 12))]), [((60, 64, 67), 1), ((60, 64, 67), 1), ((65, 69, 72), 2), ((67, 71, 74), 3)], [((60, 64, 67), 2), ((60, 64, 67), 1), ((62, 65, 70), 1), ((64, 67, 72), 2), ((67, 71, 74), 1), ((67, 72, 76), 5)], .14),
 'gull': ('steel', lambda: rec('wooden_02', 1.5, .1), lambda: mix(.6, (0, whirr(.55, 400, 2600, 3, .5), .6), (.0, V['steel'](67, .1), .3)), lambda: mix(.6, *[(i * .16, flt(sweep(1500, 950, .15, True), 700, 3800), .5) for i in range(3)]), [(72, 1), (76, 1), (79, 1), (76, 1), (81, 2), (79, 3)], [(72, 2), (76, 1), (79, 2), (81, 1), (79, 2), (76, 1), (84, 1), (79, 1), (84, 4)], .12),
 'trawl': ('vibe', lambda: drip(500), lambda: mix(.6, (0, whirr(.55, 200, 1200, 2, .6), .8)), lambda: mix(1.0, (0, horn(45, .5), .5), (.2, V['vibe'](74, .4), .5)), [(62, 2), (65, 2), (69, 2), (72, 2), (74, 4)], [(62, 1), (69, 1), (74, 2), (72, 1), (77, 1), (81, 2), ((74, 77, 81), 5)], .13),
 'temple': ('kalimba', lambda: rec('sfx100v2_stones_02', 1.2, .16), lambda: mix(.5, (0, rec('sfx100v2_stones_01', .9, .3), .7), (.05, V['kalimba'](57, .2), .5)), lambda: rec('gong_01', 1.6, .9), [(57, 1), (60, 1), (62, 1), (64, 1), (67, 1), (69, 1), (72, 3)], [(69, 1), (72, 1), (74, 1), (76, 2), (74, 1), (72, 1), (79, 2), (81, 5)], .13),
 'smuggler': ('reed', lambda: rec('wooden_01', .9, .14), lambda: mix(.5, (0, rec('sfx100v2_wood_02', 1.0, .25), .6), (.05, V['reed'](57, .25), .35)), lambda: V['reed'](76, .35), [((57, 60, 64), 2), ((57, 60, 64), 1), ((56, 59, 64), 3), ((57, 60, 64), 3)], [(69, 2), (71, 1), (72, 2), (71, 1), (69, 2), (68, 1), (69, 1), (76, 1), (81, 4)], .12),
 'locker': ('deep', lambda: rec('slam_03', 1.3, .16), lambda: mix(.6, (0, rec('metal_07', .6, .4), .5), (0, whirr(.5, 80, 500, 2), .9)), lambda: V['deep'](67, .6), [(55, 2), (58, 2), (62, 2), ((55, 62, 67), 5)], [((55, 62), 2), ((58, 65), 1), ((60, 67), 1), ((62, 69), 2), ((65, 72), 1), ((67, 74), 6)], .17),
 'noon': ('twang', lambda: rec('shot_01', 1.8, .09), lambda: mix(.55, (0, rec('sfx100v2_metal_02', 1.2, .2), .4), (.03, V['twang'](64, .3), .6)), lambda: ric(.5), [(64, 1), (69, 1), (64, 1), (69, 1), (64, 4), (67, 2), (62, 4)], [(69, 1), (69, 1), (69, 1), (69, 1), (72, 1), (76, 2), (74, 1), (72, 1), (74, 1), (69, 2), ((64, 69, 76), 5)], .11),
 'barry': ('sitar', lambda: rec('sfx100v2_stones_03', .9, .15), lambda: mix(.5, (0, rec('paper_02', 1.1, .4), .9)), lambda: mix(.9, (0, V['sitar'](69, .3), .6), (.12, V['sitar'](70, .5), .6)), [(62, 1), (63, 1), (66, 2), (67, 1), (69, 1), (70, 1), (74, 4)], [(74, 1), (75, 1), (78, 2), (75, 1), (74, 1), (70, 1), (69, 1), (67, 1), (66, 1), (63, 1), (62, 1), (74, 4)], .12),
 'pigs': ('pizz', lambda: rec('plop_01', .8, .12), lambda: mix(.45, (0, V['pizz'](60, .1), .7), (.11, V['pizz'](55, .1), .7), (.22, V['pizz'](60, .1), .7)), lambda: mix(.7, (0, oink(), .6), (.26, oink(), .8)), [(60, 1), (64, 1), (67, 1), (64, 1), (60, 1), (67, 1), (72, 2)], [(72, 1), (71, 1), (72, 1), (67, 1), (64, 1), (67, 1), (72, 1), (76, 1), (79, 1), (77, 1), (76, 1), (74, 1), ((60, 72, 76), 3)], .11),
 'rock': ('glock', lambda: rec('plop_02', 1.4, .1), lambda: mix(.5, *[(i * .05, V['glock'](76 + k, .1), .35) for i, k in enumerate((0, 3, 5, 8, 12))]), lambda: mix(.7, *[(i * .06, V['glock'](88 - k, .2), .4) for i, k in enumerate((0, 4, 0, 7))]), [(72, 1), (74, 1), (76, 1), (79, 1), (81, 1), (84, 3)], [(84, 1), (83, 1), (84, 1), (79, 1), (81, 1), (79, 1), (76, 1), (79, 1), (84, 1), (86, 1), (88, 4)], .1),
 'marge': ('uke', lambda: rec('tools_04', 1.5, .09), lambda: mix(.6, (0, whirr(.5, 1500, 7000, 34, .95), .6)), lambda: mix(.7, (0, rec('splash_01', 1.3, .5), .8), (.1, V['uke'](79, .3), .4)), [((60, 64, 67, 72), 1), ((60, 64, 67, 72), 1), ((65, 69, 72), 1), ((67, 71, 74), 2), ((60, 64, 67, 72), 3)], [(67, 1), (72, 1), (76, 1), (74, 1), (72, 1), (69, 1), (67, 2), (72, 1), (74, 1), ((60, 67, 72, 76), 4)], .13),
 'orders': ('piano', lambda: rec('glass_04', .9, .12), lambda: mix(.45, (0, rec('glass_01', 1.0, .2), .5), (.05, V['piano'](60, .2), .4)), lambda: V['bell'](81, .7), [((48, 64), 1), ((60, 67), 1), ((55, 64), 1), ((60, 67), 1), ((48, 72), 2)], [((48, 72), 1), ((60, 76), 1), ((55, 79), 2), ((53, 81), 1), ((60, 79), 1), ((55, 77), 1), ((59, 74), 1), ((48, 64, 72), 4)], .14),
 'fryup': ('xylo', lambda: rec('dishes_02', 1.2, .12), lambda: mix(.6, (0, sizzle(.55), .55), (0, rec('Kitchen_08', 1.0, .2), .4)), lambda: mix(.8, (0, rec('spring_03', 1.3, .2), .6), (.1, V['bell'](84, .5), .6)), [(67, 1), (67, 1), (72, 1), (71, 1), (74, 1), (72, 1), (79, 2)], [(67, 1), (72, 1), (72, 1), (74, 1), (76, 1), (72, 1), (77, 1), (76, 1), (79, 1), (77, 1), (83, 1), (84, 3)], .095),
 'binday': ('funk', lambda: rec('slam_06', 1.5, .12), lambda: mix(.55, (0, rec('metal_10', .8, .25), .5), (0, whirr(.5, 90, 900, 11), .9)), lambda: mix(.7, *[(i * .2, V['show'](84, .1), .4) for i in range(3)]), [(60, 1), (0, 1), (60, 1), (63, 1), (65, 1), (66, 1), (67, 2), (72, 3)], [(60, 1), (72, 1), (0, 1), (60, 1), (63, 1), (65, 2), (67, 1), (70, 1), (72, 1), (0, 1), (75, 1), (72, 4)], .1),
 'tins': ('show', lambda: rec('metal_05', .7, .2), lambda: mix(.5, (0, rec('microwave_door_open', 1.0, .3), .8)), lambda: mix(.9, (0, V['show'](63, .18), .5), (.2, V['show'](66, .5), .5)), [((60, 64), 1), ((62, 65), 1), ((64, 67), 1), ((65, 69), 1), ((67, 71, 76), 4)], [((60, 64, 67), 1), ((60, 64, 67), 1), ((60, 64, 67), 1), ((65, 69, 72), 2), ((67, 71, 74), 2), ((72, 76, 79), 5)], .13),
 'vpoker': ('soft', lambda: rec('card-place-2', 1.0), lambda: rec('card-slide-3', 1.0), lambda: V['soft'](79, .2), [((60, 64, 67), 1), ((62, 65, 69), 1), ((64, 67, 71), 3)], [(67, 1), (72, 1), (76, 1), (79, 2), ((72, 76, 79, 83), 5)], .13),
 'vroul': ('vibe', lambda: rec('die-throw-1', 1.3, .1), lambda: whirr(.5, 600, 3000, 24, .8), lambda: V['vibe'](81, .3), [(69, 1), (72, 1), (76, 1), (79, 1), (83, 3)], [(72, 1), (76, 1), (79, 1), (83, 1), (86, 2), ((72, 79, 88), 5)], .11),
 'vbj': ('piano', lambda: rec('card-place-4', 1.0), lambda: rec('card-slide-6', 1.0), lambda: V['piano'](74, .3), [((57, 60, 64, 67), 2), ((62, 66, 69, 72), 1), ((55, 59, 62, 66), 4)], [((57, 64, 72), 1), ((59, 66, 74), 1), ((60, 67, 76), 1), ((62, 69, 78), 1), ((55, 71, 79), 5)], .15),
 'keno': ('steel', lambda: rec('plop_01', 1.3, .1), lambda: mix(.5, *[(i * .07, drip(500 + 90 * i), .5) for i in range(5)]), lambda: horn(57, .4), [(67, 1), (71, 1), (74, 1), (79, 3)], [(67, 1), (69, 1), (71, 1), (74, 2), (79, 1), (83, 4)], .12),
 'bingo': ('glock', lambda: rec('plop_02', 1.0, .1), lambda: mix(.6, *[(i * .045 + .01 * (i % 3), rec('die-throw-3', 1.5, .06), .35) for i in range(10)]), lambda: V['glock'](79, .3), [((72, 76), 1), ((76, 79), 1), ((79, 84), 3)], [(72, 1), (76, 1), (79, 1), (76, 1), (79, 1), (84, 1), ((76, 84, 88), 5)], .11),
 'quiz': ('show', lambda: rec('switch_01', 1.2, .1), lambda: V['show'](67, .1), lambda: V['show'](60, .25), [(64, 1), (67, 1), (72, 2)], [((60, 64, 67), 1), ((62, 67, 71), 1), ((64, 67, 72), 1), ((67, 72, 76), 4)], .14)}
def out(n, x, peak): # every machine the same loudness, measured over its loudest tenth of a second
    x = flt(np.asarray(x, float), 45); x = x[:len(x) - 1]; e = np.sqrt(np.convolve(x ** 2, np.ones(4410) / 4410, 'same').max() + 1e-12); x = np.tanh(x * peak / e * .9) ; m = np.abs(x).max(); x = x * min(1.0, .92 / m); n_ = min(220, len(x)); x[-n_:] *= np.linspace(1, 0, n_)
    with sf.SoundFile(OUT + '/' + n + '.ogg', 'w', SR, 1, format='OGG', subtype='VORBIS', compression_level=.7) as g:
        for i in range(0, len(x), 8192): g.write(x[i:i + 8192])
for k, (v, stop, go, tease, bon, big, st) in M.items():
    if ARG[2:] and not k in ARG[2:]: continue
    for n, x, p in [('stop', stop(), .10), ('go', go(), .09), ('tease', tease(), .17), ('note', V[v](72, .22), .15), ('bonus', tune(v, bon, st, 1.1), .20), ('big', tune(v, big, st, 1.15, 'piano' if v in ('pizz', 'glock', 'box', 'uke') else None), .22)]: out('m_%s_%s' % (k, n), x, p)
