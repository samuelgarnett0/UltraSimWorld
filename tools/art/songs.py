"""Four tunes for the music machines, written here from nothing. Each comes out as a backing, a lead on its own (so it can drop out when he misses), and a chart taken from the notes.
Run: python songs.py [name ...]"""
import numpy as np, json, sys, os, subprocess, tempfile
import soundfile as sf
from scipy.signal import lfilter, butter, fftconvolve
SR = 44100; OUT = os.path.join(os.path.dirname(__file__), "../../assets/songs"); R = np.random.default_rng(5)
hz = lambda m: 440.0 * 2 ** ((m - 69) / 12)
def env(n, a, d, s, r):
    a, d, r = [max(1, int(x * SR)) for x in (a, d, r)]; e = np.ones(n) * s; k = min(a, n); e[:k] = np.linspace(0, 1, k); k2 = min(a + d, n)
    if k2 > a: e[a:k2] = np.linspace(1, s, k2 - a)
    k = min(r, n); e[-k:] *= np.linspace(1, 0, k); return e
def lp(x, f, o=2): b, a = butter(o, min(.95, f / (SR / 2))); return lfilter(b, a, x)
def hp(x, f, o=2): b, a = butter(o, f / (SR / 2), "high"); return lfilter(b, a, x)
def saw(f, n, det=0.0): t = np.arange(n) / SR; p = (f * (1 + det) * t + R.random()) % 1; return 2 * p - 1 - blep(p, f / SR)
def blep(p, dt):
    y = np.zeros_like(p); a = p < dt; q = p[a] / dt; y[a] = q + q - q * q - 1; b = p > 1 - dt; q = (p[b] - 1) / dt; y[b] = q * q + q + q + 1; return y
def pluck(f, n, bright=.5, damp=.996): # a string: a burst of noise going round and round, losing its edge
    P = SR / f - .5; N = int(P); fr = P - N; ex = np.zeros(n); b = R.uniform(-1, 1, N); b = lp(b, 1200 + bright * 9000); ex[:N] = b
    a = np.zeros(N + 3); a[0] = 1; c = damp * .5; a[N] -= c * (1 - fr); a[N + 1] -= c * (1 - fr) + c * fr; a[N + 2] -= c * fr; return lfilter([1], a, ex)
def amp(x, drive, tone=3800): y = np.tanh(hp(x, 110) * drive); y = np.tanh(y * 1.6 + .12) - .12; return lp(hp(y, 90), tone, 3)
def kick(l=.34): n = int(l * SR); t = np.arange(n) / SR; f = 46 + 130 * np.exp(-t * 38); return np.tanh(np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 9) * 1.7) + .25 * hp(R.normal(size=n), 2500) * np.exp(-t * 260)
def snare(l=.26, tone=190): n = int(l * SR); t = np.arange(n) / SR; return .55 * np.sin(2 * np.pi * tone * t * (1 + .3 * np.exp(-t * 60))) * np.exp(-t * 24) + .62 * hp(R.normal(size=n), 1300) * np.exp(-t * 17)
def clap(): n = int(.24 * SR); t = np.arange(n) / SR; e = sum(np.exp(-np.abs(t - d) * 190) * (t >= d) for d in (0, .011, .022)) + np.exp(-t * 16) * .55; b, a = butter(2, [900 / (SR / 2), 4200 / (SR / 2)], "band"); return lfilter(b, a, R.normal(size=n)) * e * .8
def hat(l=.05): n = int(max(l * 3, .05) * SR); t = np.arange(n) / SR; return hp(R.normal(size=n), 7500) * np.exp(-t / l) * .42
def crash(): n = int(1.9 * SR); t = np.arange(n) / SR; return hp(R.normal(size=n), 4200) * np.exp(-t * 2.6) * .40
def tom(f): n = int(.3 * SR); t = np.arange(n) / SR; return np.sin(2 * np.pi * np.cumsum(f * (1 + .6 * np.exp(-t * 28))) / SR) * np.exp(-t * 10) * .9
class Mix:
    def __init__(s, secs): s.b = np.zeros((int(secs * SR) + SR * 2, 2))
    def add(s, x, t, g=1.0, pan=0.0):
        i = int(t * SR); x = x[:max(0, len(s.b) - i)]; s.b[i:i + len(x), 0] += x * g * np.sqrt(.5 - pan * .5) * 1.414; s.b[i:i + len(x), 1] += x * g * np.sqrt(.5 + pan * .5) * 1.414
def room(b, wet=.16, l=.9, br=5200):
    n = int(l * SR); t = np.arange(n) / SR; o = b.copy()
    for c in range(2): ir = lp(R.normal(size=n), br) * np.exp(-t * 5.5 / l); ir[:int(.012 * SR)] = 0; ir /= np.sqrt((ir ** 2).sum()); o[:, c] += fftconvolve(b[:, c], ir)[:len(b)] * wet
    return o
MIN = [0, 2, 3, 5, 7, 8, 10]; MAJ = [0, 2, 4, 5, 7, 9, 11]; DOR = [0, 2, 3, 5, 7, 9, 10]
def deg(root, sc, d): return root + 12 * (d // 7) + sc[d % 7]
def tune(s): # "4:2 5:2 .:4 7:8" -> steps of a sixteenth, notes by where they sit in the scale
    o = []; at = 0
    for w in s.split():
        d, l = w.split(":"); l = int(l)
        if d != ".": o.append((at, l, int(d)))
        at += l
    return o, at
SONGS = {
 "pier": dict(name="PIER PRESSURE", by="THE SOGGY BOTTOMS", bpm=152, root=57, sc=MIN, form="IAABBAABBCBBE", kit="punk",
   A=("0 5 2 6", "7:2 7:2 9:2 7:2 6:2 4:2 6:4 | 7:2 7:2 9:2 11:2 9:4 7:4 | 9:2 9:2 11:2 9:2 7:2 6:2 4:4 | 6:2 6:2 7:2 6:2 4:8"),
   B=("5 6 0 0", "12:4 11:2 9:2 11:4 9:4 | 11:4 9:2 8:2 9:8 | 7:2 9:2 11:2 7:2 9:2 11:2 14:4 | 14:2 13:2 11:2 9:2 11:8"),
   C=("0 6 5 4", "7:1 9:1 11:2 7:1 9:1 11:2 14:2 11:2 9:2 7:2 | 6:1 8:1 10:2 6:1 8:1 10:2 13:2 10:2 8:2 6:2 | 5:1 7:1 9:2 12:2 9:2 14:2 12:2 11:2 9:2 | 11:4 12:4 13:4 15:4")),
 "tide": dict(name="LOW TIDE", by="MARGARET'S BOATHOUSE", bpm=98, root=55, sc=MAJ, form="IABACBE", kit="indie",
   A=("0 4 5 3", "4:4 7:2 8:2 9:6 8:2 | 8:4 6:4 7:8 | 7:2 9:4 9:2 11:4 9:4 | 8:4 7:2 5:2 7:8"),
   B=("3 4 0 5", "12:4 11:2 9:2 11:6 9:2 | 11:4 10:2 8:2 9:8 | 9:2 11:2 13:4 12:4 11:4 | 9:3 8:3 7:2 9:8"),
   C=("5 3 0 4", "9:2 11:2 12:2 11:2 9:4 7:4 | 10:2 9:2 7:2 5:2 7:8 | 11:2 13:2 14:2 13:2 11:4 9:4 | 8:4 9:4 11:8")),
 "flake": dict(name="NINETY-NINE FLAKE", by="DJ MISTER WHIPPY", bpm=128, root=53, sc=MIN, form="IAABBCAABBE", kit="house",
   A=("0 5 3 6", "7:3 7:3 9:2 7:2 6:2 4:4 | 7:3 7:3 9:2 11:4 9:4 | 10:3 10:3 9:2 7:2 5:2 7:4 | 8:3 8:3 6:2 8:4 9:4"),
   B=("5 6 0 2", "14:2 .:1 14:1 12:2 11:2 9:2 11:2 12:4 | 13:2 .:1 13:1 11:2 10:2 8:2 10:2 11:4 | 14:2 .:1 14:1 11:2 9:2 7:2 9:2 11:4 | 9:2 11:2 13:2 11:2 9:8"),
   C=("0 0 5 6", "7:8 11:8 | 9:8 7:8 | 12:8 9:8 | 10:4 11:4 13:4 15:4")),
 "upwey": dict(name="LAST TRAIN FROM UPWEY", by="BRANCH LINE", bpm=170, root=52, sc=DOR, form="IAABBCAABBCBE", kit="dnb",
   A=("0 3 0 6", "7:4 9:2 11:4 9:2 7:4 | 10:4 9:2 7:4 5:2 7:4 | 7:4 9:2 11:4 13:2 14:4 | 13:4 11:2 10:2 8:8"),
   B=("5 6 0 0", "14:2 12:2 11:2 9:2 12:4 11:4 | 13:2 11:2 10:2 8:2 11:4 10:4 | 11:2 9:2 7:2 9:2 11:2 13:2 14:4 | 16:4 14:4 11:8"),
   C=("3 3 0 0", "10:8 12:8 | 14:6 12:2 10:8 | 11:8 9:8 | 7:4 9:4 11:4 14:4")),
}
def make(key):
    S = SONGS[key]; q = 60 / S["bpm"] / 4; bar = q * 16; form = S["form"]; bars = [(c, i) for c in form for i in range(4 if c in "ABC" else 2)]; T = len(bars) * bar + 1.5; bk = Mix(T); ld = Mix(T); notes = []; kit = S["kit"]; root = S["root"]; sc = S["sc"]
    D = dict(k=kick(), s=snare(), c=clap(), h=hat(.03), o=hat(.12), x=crash(), t1=tom(150), t2=tom(110), t3=tom(82)); sn = {"punk": snare(.30, 200), "indie": snare(.30, 170), "house": D["c"], "dnb": snare(.20, 230)}[kit]; duck = np.ones(len(bk.b)); lead = Mix(T); pads = Mix(T); bass = Mix(T); gtr = Mix(T); lastc = ""
    for n, (sec, i) in enumerate(bars):
        t0 = n * bar + .5; big = sec in "BC" ; prog = [int(x) for x in S[sec if sec in "ABC" else "A"][0].split()]; ch = prog[i % 4] if sec not in "IE" else prog[0]; dl = deg(root, sc, ch); last = sec == "E" and i == 1
        if last: # one big finish
            bk.add(D["x"], t0, .9); bk.add(D["k"], t0, .9); bk.add(sn, t0, .7)
            for v in (0, 7, 12): gtr.add(amp(pluck(hz(root - 12 + v), int(2.4 * SR), .7, .9985), 9) * env(int(2.4 * SR), .001, .1, .9, 1.2), t0, .30, (v - 6) / 14)
            continue
        if n == 0 or (sec != lastc and i == 0): bk.add(D["x"], t0, .7, .25)
        lastc = sec
        for st in range(16): # drums
            t = t0 + st * q; sw = 0
            fill = i == 3 and sec in "ABC" and st >= 12 and kit != "house"
            if kit == "punk": K = st in ((0, 6, 8, 10) if not big else (0, 3, 8, 11)); Sn = st in (4, 12); H = st % 2 == 0
            elif kit == "indie": K = st in (0, 7, 10); Sn = st in (4, 12); H = st % 2 == 0
            elif kit == "house": K = st % 4 == 0; Sn = st in (4, 12); H = st % 4 == 2
            else: K = st in (0, 10); Sn = st in (4, 12) or (st == 7 and i % 2); H = st % 2 == 0
            if sec == "I" and i == 0 and kit != "house": K = Sn = False
            if sec == "C" and kit in ("house",): K = i == 3 and st % 2 == 0; Sn = i == 3 and st >= 8
            if fill and kit != "dnb": bk.add([D["t1"], D["t1"], D["t2"], D["t3"]][st - 12], t, .75, (st - 13) * .25); K = K and st == 12; Sn = False
            if K: bk.add(D["k"], t, .55); j = int(t * SR); m = int(.20 * SR); duck[j:j + m] = np.minimum(duck[j:j + m], np.linspace(.25 if kit == "house" else .62, 1, len(duck[j:j + m])))
            if Sn: bk.add(sn, t, .80 if kit != "dnb" else .85)
            if H: bk.add(D["o"] if (kit == "house" or (big and kit != "dnb" and st % 4 == 2)) else D["h"], t, (.62 if st % 4 == 0 else .42) * R.uniform(.85, 1.1), .28)
            elif kit in ("house", "dnb"): bk.add(D["h"], t, .22 * R.uniform(.7, 1.2), -.2)
        b0 = dl - 24 if dl - 24 >= 28 else dl - 12 # bass
        pat = {"punk": [(s, 2, 0) for s in range(0, 16, 2)], "indie": [(0, 6, 0), (6, 2, 0), (8, 4, 0), (12, 2, 7), (14, 2, 12)], "house": [(s, 2, 0 if s % 8 < 6 else 12) for s in range(2, 16, 4)] + [(7, 1, 0), (15, 1, 12)], "dnb": [(0, 5, 0), (6, 3, 0), (10, 4, 7), (14, 2, 12)]}[kit]
        for st, l, up in pat:
            m = int(l * q * SR * .95); f = hz(b0 + up); x = saw(f, m) * .5 + np.sin(2 * np.pi * f * np.arange(m) / SR) * .8
            if kit == "dnb": x = np.tanh((saw(f, m, .006) + saw(f, m, -.006)) * .8 + np.sin(2 * np.pi * f * np.arange(m) / SR) * 1.2)
            bass.add(lp(x, 700 if kit != "dnb" else 520 + 500 * (i % 2)) * env(m, .004, .08, .8, .02), t0 + st * q, .19)
        tri = [deg(root, sc, ch + k) for k in (0, 2, 4)] # chords
        if kit == "punk" or (kit == "indie" and big):
            for st in range(0, 16, 2 if kit == "punk" else 4):
                m = int((2 if kit == "punk" else 4) * q * SR * (.93 if big else .55)); 
                for sd, pn in ((0, -.75), (1, .75)): x = sum(pluck(hz(dl - 12 + v) * (1 + sd * .002), m, .75, .997) for v in (0, 7, 12)); gtr.add(amp(x, 7) * env(m, .001, .05, .9, .02), t0 + st * q, .20 if kit == "punk" else .15, pn)
        if kit == "indie":
            for k, st in enumerate(range(0, 16, 2)): m = int(4 * q * SR); v = [tri[0], tri[2], tri[1] + 12, tri[2], tri[0] + 12, tri[2], tri[1] + 12, tri[2]][k]; gtr.add(pluck(hz(v), m, .45, .9975) * env(m, .001, .3, .7, .1), t0 + st * q, .34, -.35)
        if kit == "house":
            for st in (0, 3, 6, 10, 13) if sec != "C" else ():
                m = int(2.2 * q * SR); x = sum(np.sin(2 * np.pi * hz(v) * np.arange(m) / SR + 1.6 * np.sin(2 * np.pi * hz(v) * 2 * np.arange(m) / SR) * np.exp(-np.arange(m) / SR * 9)) for v in [*tri, tri[0] + 12]); pads.add(x * env(m, .002, .16, .35, .04), t0 + st * q, .15)
        if kit in ("house", "dnb") or sec in "BC":
            m = int(bar * SR * 1.02); x = np.zeros(m)
            for v in tri: 
                for dt in (-.006, .004, .0085): x += saw(hz(v), m, dt)
            pads.add(lp(x, 2600 if sec == "C" else 1500) * env(m, .05 if kit != "house" else .01, .2, .8, .08), t0, .050 if kit == "punk" else .075, 0)
        if sec in "ABC" and i == 0: # the tune, and the chart with it
            for k, part in enumerate(S[sec][1].split("|")):
                nn, ln = tune(part); assert ln == 16, (key, sec, k, ln)
                for at, l, d in nn: notes.append([t0 + k * bar + at * q, l * q, deg(root, sc, d), l])
    prev = None
    for t, l, p, st in notes:
        m = int((l * .96 + .05) * SR); f = hz(p); vib = np.arange(m) / SR; ph = np.cumsum(f * (1 + .006 * np.sin(2 * np.pi * 5.6 * vib) * np.clip((vib - .18) * 4, 0, 1))) / SR
        if kit in ("punk", "indie"): x = pluck(f, m, .8, .9988); y = amp(x + .5 * pluck(f * 1.003, m, .7, .9988), 12 if kit == "punk" else 5, 4600) * env(m, .001, .1, .9, .03); lead.add(y, t, .42 if kit == "punk" else .46)
        elif kit == "house": x = sum(2 * ((ph * (1 + dt)) % 1) - 1 for dt in (-.007, 0, .007)) / 3; lead.add(lp(x, 5200) * env(m, .004, .12, .65, .04), t, .34)
        else: x = np.sign(np.sin(2 * np.pi * ph)) * .5 + (2 * (ph * 1.004 % 1) - 1) * .5; lead.add(lp(x, 3600) * env(m, .004, .1, .7, .04), t, .32)
    d2 = duck[:, None]; b = bk.b + bass.b * d2 + pads.b * d2 + gtr.b * (1 if kit == "punk" else d2); b = room(b, .10, .7); L = room(lead.b, .22, 1.0)
    if kit != "punk": dl_ = int(3 * q * SR); e = np.zeros_like(L); e[dl_:] = L[:-dl_] * .28; e[dl_ * 2:] += L[:-dl_ * 2] * .11; L = L + e[:, ::-1]
    for c in range(2): b[:, c] = hp(b[:, c], 42) - .50 * lp(b[:, c], 120, 1); b[:, c] += .55 * hp(b[:, c], 1500, 1)
    b *= 10 ** (-15 / 20) / np.sqrt((b ** 2).mean()); L *= 10 ** (-15.5 / 20) / np.sqrt((L ** 2).mean())
    g = .92 / np.percentile(np.abs(b + L), 99.9); lim = lambda x: np.tanh(x * 1.25) / np.tanh(1.25) * .62; b, L = lim(b * g), lim(L * g); n = int((T + .3) * SR); fade = np.ones(n); fade[-SR:] = np.linspace(1, 0, SR); os.makedirs(OUT, exist_ok=True)
    for nm, x in ((key, b), (key + "_lead", L)):
        w = tempfile.mktemp(".wav"); sf.write(w, x[:n] * fade[:, None], SR); subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", w, "-ar", "32000" if nm != key else "44100", "-c:a", "libvorbis", "-q:a", "2", f"{OUT}/{nm}.ogg"], check=True); os.remove(w)
    ps = sorted({n_[2] for n_ in notes}); out = []; pl = 0; pp = None
    for t, l, p, st in notes: # lanes follow the shape of the tune: up is right, and a new note never sits on the last one
        want = round(ps.index(p) / max(1, len(ps) - 1) * 3)
        if pp is not None and p != pp and want == pl: want = min(3, pl + 1) if p > pp else max(0, pl - 1); want = (2 if p > pp else 1) if want == pl else want
        if pp == p: want = pl
        out.append([round(t, 4), want, round(l, 3) if st >= 6 else 0, st]); pl, pp = want, p
    sec_at = [[round(n * bar + .5, 3), c] for n, (c, i) in enumerate(bars) if i == 0 and (n == 0 or True)]
    return dict(name=S["name"], by=S["by"], bpm=S["bpm"], secs=round(T, 2), start=.5, notes=out, parts=sec_at)
if __name__ == "__main__":
    p = os.path.join(OUT, "songs.json"); J = json.load(open(p)) if os.path.exists(p) else {}
    for k in sys.argv[1:] or SONGS: J[k] = make(k); print(k, J[k]["secs"], len(J[k]["notes"]))
    json.dump(J, open(p, "w"), separators=(",", ":"))
