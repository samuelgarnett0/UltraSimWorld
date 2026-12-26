"""The picture's colour grade: five looks (day, dusk, night, rain, indoors), each a small cube of colours, measured against the reference painting.
out = brightness curve, softer strong colours, and a tint that goes from cool slate in the shade to warm parchment in the light. Written to assets/town/grade.bin, N^3 rgb per look."""
import os, sys, numpy as np; from skimage import color
N = 17; OUT = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/town/grade.bin'
LOOKS = dict( # brightness in -> out, colourfulness (plain, strong), tint a and b at brightness 5 25 50 72 95, hue pull
    day=dict(L=[(0, 9), (2, 11.5), (10, 18), (22, 30), (33, 41), (58, 60.5), (78, 75.5), (92, 90), (100, 98)], C=(.92, 62), a=(.3, .2, .2, .7, -.7), b=(-2.6, -2.4, .8, 2.6, -2.4)),
    dusk=dict(L=[(0, 9), (2, 11), (10, 17), (22, 27), (33, 37), (58, 57), (78, 75), (92, 90), (100, 98)], C=(1.0, 80), a=(1.6, 1.4, 2.2, 3.0, .8), b=(-6.0, -4.0, 1.5, 6.0, 3.5)),
    night=dict(L=[(0, 5), (2, 6.5), (10, 13), (22, 24), (33, 35), (58, 59), (78, 79), (100, 99)], C=(1.0, 95), a=(.6, -.4, -.8, .4, 0), b=(-5.0, -5.0, -2.5, 1.5, 1.5)),
    rain=dict(L=[(0, 9), (2, 11), (10, 18), (22, 29), (33, 40), (58, 59), (78, 73), (92, 86), (100, 95)], C=(.80, 55), a=(-.2, -.4, -.6, -.5, -.8), b=(-4.0, -3.6, -1.6, -.6, -3.0)),
    indoor=dict(L=[(0, 8), (2, 10), (10, 17), (22, 28), (33, 39), (58, 61), (78, 78), (92, 91), (100, 98)], C=(.96, 75), a=(.4, .4, .6, .8, .2), b=(-2.0, -1.0, 1.6, 3.0, 1.0)))
def look(rgb, k): # rgb 0..1, any shape
    o = LOOKS[k]; lab = color.rgb2lab(rgb); L, a, b = lab[..., 0], lab[..., 1], lab[..., 2]; x, y = zip(*o['L']); from scipy.interpolate import PchipInterpolator
    C = np.hypot(a, b); pl, kn = o['C']; dip = (1 - pl) + (1 - .80) * 62 / kn * np.exp(-((C - 21) / 11) ** 2) * 1.0; s = 1 - dip * np.where(C < 21, 1, np.exp(-np.maximum(C - 21, 0) / 14)); # middling colours are calmed most, the strongest (post box, his piping) hardly at all
    w = np.clip(L / 12, .35, 1) * 1.; at = [5, 25, 50, 72, 95]
    calm = np.exp(-(C / 26) ** 2) * .55 + .45 # greys and walls take the tint, strong colours keep their own
    out = np.stack([PchipInterpolator(x, y)(L), a * s + np.interp(L, at, o['a']) * calm * w, b * s + np.interp(L, at, o['b']) * calm * w], -1); return np.clip(color.lab2rgb(out), 0, 1)
if __name__ == '__main__':
    if len(sys.argv) > 1: # grade.py picture look out : try it on a photograph
        from PIL import Image; Image.fromarray((look(np.asarray(Image.open(sys.argv[1]).convert('RGB')) / 255., sys.argv[2]) * 255).round().astype('u1')).save(sys.argv[3]); sys.exit()
    g = np.linspace(0, 1, N); b, gr, r = np.meshgrid(g, g, g, indexing='ij'); q = np.stack([r, gr, b], -1); open(OUT, 'wb').write(b''.join((look(q, k) * 255).round().astype('u1').tobytes() for k in LOOKS)); print(OUT, os.path.getsize(OUT))
