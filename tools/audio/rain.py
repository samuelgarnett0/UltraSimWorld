"""Rain from recordings (CC0, opengameart.org): python rain.py SRC_DIR OUT_DIR
Three strengths and the window. A bed of steady rain with splashes laid over it from recordings where single drops can be heard:
without those it is only hiss. The rise and fall of the recording is left in."""
import subprocess, sys, numpy as np
from scipy.signal import butter, sosfiltfilt
R = 32000
def load(f, a=0.0, n=0.0): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-ss', str(a), '-i', f] + (['-t', str(n)] if n else []) + ['-ac', '2', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32).reshape(-1, 2).astype(float)
def eq(a, pts):  # gain in dB against frequency
    F = np.fft.rfft(a, axis=0); f = np.fft.rfftfreq(len(a), 1 / R); g = np.interp(np.log2(f + 1), [np.log2(p[0] + 1) for p in pts], [p[1] for p in pts]); return np.fft.irfft(F * (10 ** (g / 20))[:, None], len(a), axis=0)
def loop(a, secs, fade=3.0):
    n = int(secs * R); x = int(fade * R); b = a[:n + x].copy(); assert len(b) == n + x, (len(a) / R, secs); t = np.linspace(0, np.pi / 2, x)[:, None]; b[:x] = b[:x] * np.sin(t) + b[n:n + x] * np.cos(t); return b[:n]
def tile(a, secs, fade=2.0):  # a short one gone round until it is long enough
    n = len(a) - int(fade * R); b = loop(a, n / R, fade); return np.tile(b, (int(np.ceil(secs * R / n)), 1))[:int(secs * R)]
def norm(a, db): return a * 10 ** (db / 20) / np.sqrt((a ** 2).mean())
def splash(a, more=1.6):  # the drops brought up out of the wash: whatever jumps above its own surroundings
    y = sosfiltfilt(butter(2, 500, 'high', fs=R, output='sos'), a, axis=0); e = np.abs(y).max(1); k = int(.004 * R); f = np.convolve(e, np.ones(k) / k, 'same'); k = int(.25 * R); s = np.convolve(e, np.ones(k) / k, 'same') + 1e-7
    return a * np.clip((f / s) ** more, .35, 3.0)[:, None]
def out(a, f, rms=-26.0):
    a = norm(a, rms); pk = .8; a = np.where(np.abs(a) > pk * .5, np.sign(a) * (pk * .5 + pk * .5 * np.tanh((np.abs(a) - pk * .5) / (pk * .5))), a)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f], input=a.astype(np.float32).tobytes(), check=True)
if __name__ == '__main__':
    s, d = sys.argv[1:3]; warm = [(0, -20), (90, -8), (220, -1), (2500, 0), (4500, -3), (8000, -8), (16000, -16)]
    gut = load(s + '/gutter.mp3', .4, 60.5); drip = load(s + '/ove.ogg', 24, 40); one = load(s + '/loop1.ogg', 1, 86); two = load(s + '/loop2.ogg', 26, 60); near = load(s + '/four.ogg', .5, 36.5)
    N = 41.0  # each a different length, so two at once never line up twice
    light = norm(eq(tile(splash(near, 1.0), N), warm), -26) + norm(eq(tile(splash(drip, 1.2), N), warm), -29); out(loop(light, 38), d + '/l_drizzle.ogg')
    mid = norm(eq(one[:int(47 * R)], warm), -27) + norm(eq(tile(splash(gut, .7), 47), warm), -28); out(loop(mid, 44), d + '/l_rain.ogg')
    deep = [(0, -12), (70, -3), (220, 1), (1500, 0), (4000, -4), (8000, -9), (16000, -17)]
    hard = norm(eq(two[:int(53 * R)], deep), -26) + norm(eq(tile(splash(gut[::-1], 1.0), 53), warm), -29); out(loop(hard, 50), d + '/l_pour.ogg')
    out(loop(eq(load(s + '/window.wav'), [(0, -10), (80, -2), (400, 0), (1500, -2), (4000, -8), (12000, -18)]), 9.2, 1.5), d + '/l_pane.ogg')
