"""Rain from recordings (CC0, opengameart.org): python rain.py OUTDOORS.ogg HEAVY.ogg WINDOW.wav OUTDIR
Levels the slow drift, takes the edge off the top, joins the end to the start with an equal-power fade, and sets all three equally loud."""
import subprocess, sys, numpy as np
R = 32000
def load(f): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-ac', '2', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32).reshape(-1, 2).astype(float)
def eq(a, pts):  # gain in dB against frequency
    F = np.fft.rfft(a, axis=0); f = np.fft.rfftfreq(len(a), 1 / R); g = np.interp(np.log2(f + 1), [np.log2(p[0] + 1) for p in pts], [p[1] for p in pts]); return np.fft.irfft(F * (10 ** (g / 20))[:, None], len(a), axis=0)
def level(a, win=1.5):
    p = (a ** 2).mean(1); n = int(win * R); k = np.hanning(n); k /= k.sum(); m = len(p) + n; e = np.fft.irfft(np.fft.rfft(np.pad(p, n // 2, mode='reflect'), 2 * m) * np.fft.rfft(k, 2 * m), 2 * m)[n - 1:n - 1 + len(p)]
    return a * np.clip(np.sqrt(p.mean() / np.maximum(e, 1e-9)), .5, 2)[:, None]
def loop(a, secs, fade=2.0):
    n = int(secs * R); x = int(fade * R); s = int(.6 * R); b = a[s:s + n + x].copy(); t = np.linspace(0, np.pi / 2, x)[:, None]; b[:x] = b[:x] * np.sin(t) + b[n:n + x] * np.cos(t); return b[:n]
def out(a, f, rms=-26.0):
    a = a * 10 ** (rms / 20) / np.sqrt((a ** 2).mean()); pk = .8; a = np.where(np.abs(a) > pk * .5, np.sign(a) * (pk * .5 + pk * .5 * np.tanh((np.abs(a) - pk * .5) / (pk * .5))), a)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f], input=a.astype(np.float32).tobytes(), check=True)
soft = [(0, -14), (90, -5), (250, -2), (3000, 0), (5000, -2.5), (9000, -6), (16000, -12)]
d = sys.argv[4]; out(loop(level(eq(load(sys.argv[1]), soft)), 26), d + '/l_rain.ogg'); out(loop(level(eq(load(sys.argv[2]), soft)), 20), d + '/l_pour.ogg')
out(loop(level(eq(load(sys.argv[3]), [(0, -10), (80, -2), (400, 0), (1500, -2), (4000, -8), (12000, -18)])), 8.2, 1.6), d + '/l_pane.ogg')
