"""A cow and a sheep, from scratch: a buzzing throat through a moving mouth. python farm.py outdir"""
import numpy as np, sys, subprocess
from scipy.io import wavfile
sr = 44100; R = np.random.default_rng(4)
def voice(f0, forms, breath, tilt=.55): # f0 per sample; forms: [(freq per sample, width, gain)]
    ph = 2 * np.pi * np.cumsum(f0) / sr; o = np.zeros(len(f0))
    for n in range(1, 46):
        f = f0 * n; g = sum(a / (1 + ((f - c) / w) ** 2) for c, w, a in forms) / n ** tilt; o += np.sin(ph * n + n * 1.7) * g * (f < 9000)
    return o + np.convolve(R.normal(size=len(f0)), np.ones(9) / 9, 'same') * breath
def env(n, a, r): t = np.arange(n) / sr; return np.clip(t / a, 0, 1) ** .7 * np.clip((n / sr - t) / r, 0, 1) ** 1.2
def curve(n, *p): x, y = zip(*p); return np.interp(np.linspace(0, 1, n), x, y)
n = int(1.7 * sr); t = np.arange(n) / sr; wob = np.convolve(R.normal(size=n), np.hanning(3000) / 1500, 'same')
moo = voice(curve(n, (0, 92), (.25, 128), (.6, 136), (1, 88)) * (1 + .01 * np.sin(2 * np.pi * 5.2 * t) + .02 * wob), [(curve(n, (0, 230), (.35, 380), (.7, 430), (1, 260)), 90, 1.), (curve(n, (0, 600), (.35, 760), (.7, 900), (1, 620)), 130, curve(n, (0, .1), (.35, .6), (.8, .5), (1, .1))), (2300, 300, .05)], .01, 1.15) * env(n, .16, .45)
n = int(.95 * sr); t = np.arange(n) / sr; q = 2 * np.pi * np.cumsum(curve(n, (0, 7.4), (1, 6.4))) / sr
baa = voice(curve(n, (0, 235), (.15, 292), (.7, 270), (1, 215)) * (1 + .045 * np.sin(q)), [(curve(n, (0, 420), (.18, 760), (1, 690)), 160, 1.), (curve(n, (0, 1100), (.18, 1650), (1, 1500)), 220, .8), (2700, 350, .4)], .05) * env(n, .05, .28) * (.62 + .38 * np.sin(q + 1.2))
for nm, x in (('moo', moo), ('baa', baa)):
    x = np.tanh(x / np.abs(x).max() * 1.6) * .8; p = sys.argv[1] + '/s_' + nm; wavfile.write(p + '.wav', sr, (x * 32767).astype(np.int16)); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', p + '.wav', '-ac', '1', '-c:a', 'libvorbis', '-q:a', '3', p + '.ogg'], check=True); F = np.abs(np.fft.rfft(x)); f = np.fft.rfftfreq(len(x), 1 / sr); print(nm, 'middle of the sound %d Hz, loudness %.3f' % ((F * f).sum() / F.sum(), np.sqrt((x ** 2).mean())))
