"""Street pieces: litter bin, post box, bollard, lamp, trolleys, roll cages, signs, gulls, yachts, the clock tower and the wharves across the water. python bits.py -> assets/street/bits.bin"""
import sys, numpy as np; from parts import *; import shops as S; from shops import IRON, WH, STONE, crate, finish, PACK
K = {}
def part(f): K[f.__name__] = f; return f
GAL = 'aab2b8'
@part
def bin2(m): # square black litter bin with a hood
    c = '2c3034'; m.box((0, .05, 0), (.66, .10, .66), sh(c, .8), .015); w = .60
    for ry in (0, 90, 180, 270):
        m.push(0, 0, 0, ry); m.quad((-.29, .10, -.29), (.29, .10, -.29), (.31, .86, -.31), (-.31, .86, -.31), c); m.quad((-.22, .16, -.300), (.22, .16, -.300), (.235, .80, -.318), (-.235, .80, -.318), sh(c, 1.12)); [m.tube([(-.31, y, -.300 - q), (.31, y, -.300 - q)], .006, 'b98f45', 4) for y, q in ((.20, .003), (.79, .017))]
        [m.box((s * .285, 1.02, -.285), (.07, .32, .07), c, .008) for s in (-1,)]; m.quad((-.25, .88, -.20), (.25, .88, -.20), (.25, 1.18, -.20), (-.25, 1.18, -.20), 'b4b9ba' if ry in (0, 180) else sh(c, .6)); m.sign('l_text', 0, .66, .40, -.322); m.sign('l_icon', 0, .42, .15, -.313); m.pop()
    m.box((0, .87, 0), (.66, .05, .66), sh(c, 1.15), .012); m.box((0, 1.20, 0), (.70, .07, .70), sh(c, 1.15), .015); V = [(-.35, 1.235, -.35), (.35, 1.235, -.35), (.35, 1.235, .35), (-.35, 1.235, .35), (-.17, 1.33, -.17), (.17, 1.33, -.17), (.17, 1.33, .17), (-.17, 1.33, .17)]; [m.quad(V[a], V[b], V[b + 4], V[a + 4], sh(c, 1.25)) for a, b in ((0, 1), (1, 2), (2, 3), (3, 0))]; m.quad(V[4], V[5], V[6], V[7], sh(c, 1.35))
def _tint(m, k0, fn): # painted light and wear: fn(points, normals) gives how bright each corner is
    for i in range(k0, len(m.V)): m.C[i] = np.clip(m.C[i] * np.asarray(fn(m.V[i], m.N[i]))[:, None], 0, 1)
def _arc(m, y, a0, a1, r, w, c, n=9): m.tube([(np.cos(np.radians(-90 + a)) * r, y, np.sin(np.radians(-90 + a)) * r) for a in np.linspace(a0, a1, n)], w, c, 4)
@part
def pillarbox(m): # red pillar box: black foot, a door on its hinges, a collection card, a deep mouth under a hooded lip, a toothed cap
    c = 'b8352f'; k0 = len(m.V); R = .245; m.lathe([(.285, 0), (.285, .05), (.272, .07), (.272, .26), (.262, .285), (.24, .30), (.20, .30)], '232528', 32)
    m.lathe([(.225, .27), (.252, .285), (.254, .305), (R, .325), (R, .55), (R, .80), (R, 1.05), (R, 1.27), (.250, 1.285), (.262, 1.295), (.262, 1.325), (.252, 1.335), (.252, 1.36), (.268, 1.375)], c, 32)
    m.lathe([(.262, 1.365), (.296, 1.385), (.302, 1.40), (.302, 1.475), (.312, 1.485), (.312, 1.502), (.298, 1.512)], c, 32); m.lathe([(.300, 1.508), (.292, 1.535), (.262, 1.560), (.20, 1.590), (.11, 1.612), (0, 1.618)], sh(c, 1.05), 32)
    for a in np.linspace(0, 360, 25)[:-1]: m.push(0, 1.437, 0, a); m.box((0, 0, -.305), (.040, .058, .022), sh(c, 1.10), .006); m.pop()
    # the door, let in a little, with its hinges
    for y in (.40, 1.235): _arc(m, y, -42, 42, R + .001, .0045, sh(c, .52))
    for a in (-42, 42): m.tube([(np.cos(np.radians(-90 + a)) * (R + .001), y, np.sin(np.radians(-90 + a)) * (R + .001)) for y in (.40, 1.235)], .0045, sh(c, .52), 4)
    for y in (.52, 1.10): m.push(0, y, 0, 42); m.box((0, 0, -R - .008), (.030, .085, .026), sh(c, .86), .006); m.pop()
    # mouth
    m.box((0, 1.150, -.232), (.270, .115, .050), sh(c, 1.06), .014); m.box((0, 1.146, -.2575), (.215, .046, .006), '120d0e', 0); m.box((0, 1.187, -.268), (.255, .020, .036), sh(c, 1.14), .006); m.box((0, 1.112, -.262), (.235, .012, .018), sh(c, 1.10), .004)
    # card in its frame, lock, plate
    m.box((0, .935, -.240), (.190, .245, .026), sh(c, .80), .006); m.sign('l_post', 0, .935, .155, -.2545); m.box((0, 1.052, -.256), (.196, .012, .012), sh(c, 1.1), .003); m.push(.0, 0, 0, 30); m.lathe([(0, 0), (.021, 0), (.021, .010), (.012, .016), (0, .016)], 'c9a350', 12, (0, .86, -R - .001), True, 2); m.box((0, .857, -R - .019), (.004, .014, .003), '2a2016', 0); m.pop()
    m.sign('l_box', 0, .66, .235, -.2545); m.lathe([(0, 0), (.044, 0), (.048, .006), (.040, .012), (.030, .009), (0, .011)], sh(c, 1.12), 20, (0, .545, -.241), True, 2)
    def light(V, N): # one soft bright band down the near left, sides falling away, grubby at the foot, a scuff or two
        a = np.degrees(np.arctan2(V[:, 0], -V[:, 2])); f = .90 + .20 * np.exp(-((a - 30) / 20) ** 2) + .07 * np.exp(-((a + 66) / 12) ** 2) - .20 * np.clip((np.abs(a) - 62) / 80, 0, 1); f *= .80 + .20 * np.clip((V[:, 1] - .28) / .55, 0, 1); return np.where(V[:, 1] < .27, 1., f)
    _tint(m, k0, light)
@part
def bollard(m): # fluted heritage bollard, gold rings and a crown
    c = '2f3439'; g = 'b8954a'; m.lathe([(.125, 0), (.125, .07), (.112, .09), (.112, .13), (.094, .16), (.078, .19)], c, 18); m.lathe([(.070, .19), (.066, .72), (.080, .745)], c, 18); [m.tube([(.071 * np.cos(a), .20, .071 * np.sin(a)), (.067 * np.cos(a), .71, .067 * np.sin(a))], .0085, sh(c, 1.22), 4) for a in np.arange(9) * 2 * np.pi / 9]
    m.lathe([(.080, .745), (.098, .765), (.098, .81), (.080, .83), (.066, .85)], c, 18); [m.lathe([(r, y - .008), (r + .006, y), (r, y + .008)], g, 18) for r, y in ((.098, .787), (.113, .11), (.0775, .905))]; m.lathe([(.066, .85), (.076, .88), (.082, .92), (.078, .965), (.058, 1.0), (.030, 1.018), (0, 1.022)], c, 18); m.lathe([(.030, 1.016), (.022, 1.035), (.016, 1.05), (0, 1.054)], g, 12)
@part
def signpost(m): # no vehicles + loading plate
    m.lathe([(.075, 0), (.075, .95), (.042, 1.0), (.042, 3.32), (0, 3.35)], '4b4f54', 10); [m.box((0, y, -.05), (.12, .05, .05), '6d7277', 0) for y in (2.55, 3.05, 2.12)]; m.box((0, 2.80, -.078), (.62, .86, .02), '8d9398', .006); m.sign('s_ped', 0, 2.80, .60, -.090); m.box((0, 2.18, -.078), (.60, .30, .02), '8d9398', .006); m.sign('s_load', 0, 2.18, .58, -.090)
@part
def lamppost(m): # black heritage lantern
    c = '2f3337'; m.lathe([(.17, 0), (.17, .12), (.13, .16), (.12, .62), (.15, .66), (.15, .72), (.075, .80), (.055, 1.5), (.07, 1.53), (.05, 1.57), (.042, 3.55), (.07, 3.60), (.07, 3.66), (.03, 3.72)], c, 12); m.tube([(-.32, 3.42, 0), (.32, 3.42, 0)], .016, c, 5); [m.ball((s * .33, 3.42, 0), .032, c, 6, 5) for s in (-1, 1)]
    m.lathe([(.09, 3.72), (.13, 3.76), (.13, 3.79)], c, 4); a = np.pi / 4; [m.tube([(np.cos(a + i * np.pi / 2) * .13, 3.78, np.sin(a + i * np.pi / 2) * .13), (np.cos(a + i * np.pi / 2) * .21, 4.22, np.sin(a + i * np.pi / 2) * .21)], .012, c, 4) for i in range(4)]; m.kind = 11; m.aux = .35; m.lathe([(.115, 3.80), (.19, 4.20)], 'f4e3b4', 4); m.kind = 0; m.aux = 0; m.push(0, 0, 0, 45); m.pop(); m.lathe([(.25, 4.21), (.25, 4.25), (.12, 4.42), (.07, 4.44), (.06, 4.52), (0, 4.60)], c, 8)
def _plate(m, n): # cast plate in a raised rim, four screws, rust run from two of them
    h = m.sign(n, 0, 0, 1.30, -.032, None, .02); [m.box((0, s * (h / 2 + .006), -.0175), (1.336, .018, .034), 'c9ccc9', .004) for s in (-1, 1)]; [m.box((s * .659, 0, -.0175), (.018, h + .012, .034), 'c9ccc9', .004) for s in (-1, 1)]
    for sx in (-1, 1):
        for sy in (-1, 1): m.lathe([(0, .008), (.011, .006), (.013, 0)], '6f655a', 8, (sx * .622, sy * (h / 2 - .032), -.040), True, 2)
        m.box((sx * .622, -(h / 2 - .012), -.0335), (.008, .030, .001), 'b98a66', 0)
def _street(n): # low plate on two posts at the back of the pavement, as on any corner in the country
    def f(m):
        [m.box((s * .56, .40, .012), (.065, .80, .045), '2b2f33', .008) for s in (-1, 1)]; m.push(0, .66, 0); _plate(m, 'n_' + n); m.pop()
    K['st_' + n] = f
from signs import ROADS
[_street(n) for n in ['mary', 'market', 'king', 'quay'] + [q[0] for q in ROADS]]
@part
def wallvent(m): # louvred grille let into the brick, a rust streak under it
    m.push(0, 1.0, 0); m.box((0, 0, -.006), (.36, .28, .022), '6b6a66', .005); m.box((0, 0, -.0185), (.30, .22, .004), '1c1d1f', 0)
    for i in range(6): m.push(0, .088 - i * .035, -.024, 0, 38); m.box((0, 0, 0), (.30, .030, .006), '7f7d78', 0); m.pop()
    m.box((-.09, -.20, .003), (.016, .12, .004), '8a5b45', 0); m.box((.07, -.18, .003), (.010, .08, .004), '8a5b45', 0); m.pop()
@part
def nameplate(m): _plate(m, 'n_mary')
@part
def nameplate2(m): _plate(m, 'n_market')
def trolley(m, z):
    m.push(0, 0, z); r = .009; y0, y1 = .52, .98; F = lambda t, y: .20 + .06 * (y - y0) / (y1 - y0) # half width
    zf, zb = -.42, .38
    for y in np.linspace(y0, y1, 6): q = (y - y0) / (y1 - y0); w = .20 + .06 * q; a = zf - .06 * q; m.tube([(-w, y, zb), (-w, y, a), (w, y, a), (w, y, zb)], r * (1.5 if y == y1 else .6), GAL, 3)
    for t in np.linspace(0, 1, 7): z_ = zb + (zf - zb) * t; [m.tube([(s * .20, y0, z_), (s * .26, y1, z_ - .06 * t)], r * .5, GAL, 3) for s in (-1, 1)]
    for t in np.linspace(-1, 1, 5): m.tube([(t * .20, y0, zf), (t * .26, y1, zf - .06)], r * .5, GAL, 3); m.tube([(t * .20, y0, zf), (t * .20, y0, zb)], r * .5, GAL, 3)
    [m.tube([(s * .24, .10, zf + .04), (s * .24, .14, zb), (s * .23, .50, zb + .02), (s * .27, 1.00, zb + .12)], r * 1.5, GAL, 4) for s in (-1, 1)]; m.tube([(-.28, 1.01, zb + .13), (.28, 1.01, zb + .13)], .020, 'b8413c', 6); m.box((0, .82, zb + .01), (.28, .16, .01), 'b8413c', 0)
    [m.lathe([(0, -.012), (.055, -.012), (.055, .012), (0, .012)], '2b2d30', 8, (s * .24, .055, z_), True, 0) for s in (-1, 1) for z_ in (zf + .04, zb)]; m.pop()
@part
def trolleys(m): # a nested line in its rail
    [trolley(m, i * .27) for i in range(6)]
    for s in (-1, 1): m.tube([(s * .46, 0, 1.95), (s * .46, .84, 1.95), (s * .46, .95, 1.84), (s * .46, .95, -.62), (s * .46, .84, -.74), (s * .46, 0, -.74)], .030, 'b9c0c4', 7); m.tube([(s * .46, .48, 1.95), (s * .46, .48, -.74)], .020, 'b9c0c4', 5); m.tube([(s * .46, .95, .6), (s * .46, 0, .6)], .026, 'b9c0c4', 6)
def cage(m, w, d, h_, n): # wire sided cage on castors
    c = '9aa3a9'; [m.tube([(x, .12, z), (x, h_, z)], .017, c, 5) for x in (-w / 2, w / 2) for z in (-d / 2, d / 2)]; [m.tube([(-w / 2, y, z), (w / 2, y, z)], .013, c, 4) for y in (.14, h_ - .02) for z in (-d / 2, d / 2)]; [m.tube([(x, y, -d / 2), (x, y, d / 2)], .013, c, 4) for y in (.14, h_ - .02) for x in (-w / 2, w / 2)]
    for x in (-w / 2, w / 2): [m.tube([(x, .14, z), (x, h_, z)], .005, c, 3) for z in np.linspace(-d / 2, d / 2, 8)[1:-1]]; [m.tube([(x, y, -d / 2), (x, y, d / 2)], .005, c, 3) for y in np.linspace(.14, h_, n)[1:-1]]
    [m.tube([(x, .14, d / 2), (x, h_, d / 2)], .005, c, 3) for x in np.linspace(-w / 2, w / 2, 9)[1:-1]]
    m.box((0, .13, 0), (w, .03, d), sh(c, .8), 0); [m.lathe([(0, -.018), (.055, -.018), (.055, .018), (0, .018)], '2b2d30', 9, (x, .055, z), True, 0) for x in (-w / 2 + .06, w / 2 - .06) for z in (-d / 2 + .06, d / 2 - .06)]
def packs(m, w, d, y, hmax, cols, seed):
    r = np.random.default_rng(seed); nx = max(2, int(w / .21))
    for i in range(nx):
        for j in range(2): q = r.uniform(.65, 1) * hmax; c = cols[r.integers(len(cols))]; x, z = -w / 2 + (i + .5) * w / nx, (j - .5) * d / 2; m.push(x, y, z, r.uniform(-10, 10), 0, r.uniform(-4, 4)); m.box((0, q / 2, 0), (w / nx - .03, q, d / 2 - .04), c, .02); m.box((0, q * .52, -(d / 4 - .02) - .002), (w / nx * .55, q * .40, .004), sh(c, 1.35), 0); m.pop()
@part
def rollcage(m): # tall cage of groceries
    w, d = .86, .72; cage(m, w, d, 1.78, 9)
    for i, y in enumerate((.15, .66, 1.18)): m.box((0, y + .005, 0), (w - .03, .02, d - .03), '8d959b', 0); packs(m, w - .06, d - .06, y + .02, .36, [['c79a55', 'b98a4f', '9f7a4a'], ['7f9f4a', 'c9803a', 'd9b04a', '5f86b0'], ['8fae5a', 'c9604a', 'd9a04a', '7f9f4a']][i], 5 + i)
@part
def lowcage(m): w, d = .92, .62; cage(m, w, d, .92, 7); packs(m, w - .06, d - .06, .15, .30, ['8fae5a', 'c9803a', 'd9b04a', 'b9603f'], 3); packs(m, w - .08, d - .08, .45, .32, ['9fbf62', 'd9893f', 'c9604a', 'b8c97a'], 8)
@part
def aboard(m):
    for s in (-1, 1): m.push(0, 0, s * .16, 0 if s < 0 else 180, 11); m.box((0, .52, 0), (.60, .96, .025), '6b4a34', .006); m.sign('p_chalk', 0, .53, .50, -.015); [m.box((x, .47, -.004), (.055, 1.04, .04), '8a6246', .006) for x in (-.29, .29)]; [m.box((0, y, -.004), (.60, .055, .04), '8a6246', .006) for y in (.05, 1.0)]; m.pop()
@part
def bench(m): [m.box((s * .72, .22, .02), (.06, .44, .50), '34373b', .01) for s in (-1, 1)]; [m.box((0, .46, -.18 + i * .11), (1.72, .035, .085), '9a6f4a', .008, '', 8) for i in range(4)]; [m.push(0, .58 + i * .125, .25 + i * .035, 0, 14).box((0, 0, 0), (1.72, .09, .03), '9a6f4a', .008, '', 8).__class__ if False else (m.push(0, .58 + i * .125, .25 + i * .035, 0, -14), m.box((0, 0, 0), (1.72, .09, .03), '9a6f4a', .008, '', 8), m.pop()) for i in range(3)]; [m.tube([(s * .72, .44, -.20), (s * .72, .68, -.20), (s * .72, .70, .22)], .022, '34373b', 5) for s in (-1, 1)]; [m.tube([(s * .72, .42, .22), (s * .72, .94, .38)], .022, '34373b', 5) for s in (-1, 1)]
@part
def tub(m): # stone flower tub
    m.kind = 9; m.lathe([(.30, 0), (.34, .06), (.36, .40), (.42, .46), (.42, .54), (.36, .55)], 'b9ab96', 14); m.kind = 0; plant(m, (0, .60, 0), .43, ['4c7a42', '5f9150', '3f6b3c', '74a35c'], 6, 150, ['d9566a', 'f0c14a', 'f1ecf4', '8a6ac0', 'e8873e'], 34, (1, .62, 1), .34, .050, .5)
@part
def flygull(m): # wings along X; the shader beats them (kind 14)
    m.kind = 14; m.ball((0, 0, .02), (.075, .070, .23), 'f3f2ec', 9, 7); m.ball((0, .035, -.21), (.050, .048, .062), 'f6f5f0', 8, 6); m.lathe([(.017, 0), (0, .07)], 'e0a63a', 5, (0, .028, -.265), True, 2); [m.ball((s * .038, .050, -.235), .009, '1b1c20', 5, 3) for s in (-1, 1)]; m.add([(-.05, 0, .20), (.05, 0, .20), (.10, .005, .38), (-.10, .005, .38)], [(0, 1, 2), (0, 2, 3), (0, 2, 1), (0, 3, 2)], 'e9e8e2')
    for s in (-1, 1):
        X = [.05, .30, .55, .80]; lead = [-.10, -.17, -.10, .10]; trail = [.12, .10, .10, .14]; cols = ['c9ced2', 'aab2b9', '98a1a9', '3a3f45']
        for i in range(3): a, b = (s * X[i], .03, lead[i]), (s * X[i + 1], .03, lead[i + 1]); c, d = (s * X[i + 1], .025, trail[i + 1]), (s * X[i], .025, trail[i]); m.add([a, b, c, d], [(0, 1, 2), (0, 2, 3)] if s > 0 else [(0, 2, 1), (0, 3, 2)], cols[i + (i == 2)]); m.add([a, b, c, d], [(0, 2, 1), (0, 3, 2)] if s > 0 else [(0, 1, 2), (0, 2, 3)], 'eceae4' if i < 2 else '5a6067')
    m.kind = 0
def bird(m, body, back, neck, wing, tip, beak, leg, eye='1b1c20', bars=None, tail=None, plump=1.): # standing on the ground, facing -Z; the shader folds and beats the wings (kind 15). aux: .5 head, 1 wing, 1.5 legs
    m.kind = 15; m.aux = 0.; m.push(0, .158, .012, 0, -12); m.ball((0, 0, 0), (.058 * plump, .060 * plump, .128), body, 11, 8); m.pop(); m.push(0, .186, .03, 0, -10); m.ball((0, 0, 0), (.046 * plump, .040, .105), back, 9, 6); m.pop(); m.ball((0, .178, -.070), (.046 * plump, .054, .054), neck, 9, 7)
    t = tail or tip; [m.add([(-.024, .150 + d, .09), (.024, .150 + d, .09), (.040, .118 + d, .235), (-.040, .118 + d, .235)], F, t) for d, F in ((.004, [(0, 1, 2), (0, 2, 3)]), (0, [(0, 2, 1), (0, 3, 2)]))]
    m.aux = .5; m.ball((0, .222, -.082), (.031, .046, .033), neck, 8, 6); m.ball((0, .258, -.100), (.029, .028, .034), body if body == 'f6f5f0' else sh(neck, .92), 9, 7); m.push(0, .252, -.128, 0, 0); m.lathe([(.0095, 0), (.007, .018), (0, .036)], beak, 5, (0, 0, 0), True, 2); m.pop(); [m.ball((q * .0265, .264, -.110), (.004, .0065, .0065), eye, 5, 4) for q in (-1, 1)]
    m.aux = 1.5; [(m.tube([(q * .024, .115, .015), (q * .026, .055, .022), (q * .026, .006, .010)], .0052, leg, 4), m.tube([(q * .026, .005, .026), (q * .026, .005, -.030)], .0042, leg, 3), m.tube([(q * .044, .004, -.022), (q * .026, .005, .006), (q * .010, .004, -.022)], .0036, leg, 3)) for q in (-1, 1)]
    m.aux = 1.; S_ = [0, .25, .5, .75, 1.]; X = [.045, .125, .205, .280, .345]; lead = [-.055, -.085, -.080, -.040, .030]; ch = [.150, .150, .135, .105, .035]
    for q in (-1, 1):
        for i in range(4):
            for j in range(3):
                c0, c1 = j / 3, (j + 1) / 3; P = [(q * X[k], .195 - .004 * c, lead[k] + ch[k] * c) for k, c in ((i, c0), (i + 1, c0), (i + 1, c1), (i, c1))]; U = [(S_[k], c) for k, c in ((i, c0), (i + 1, c0), (i + 1, c1), (i, c1))]; f = [(0, 1, 2), (0, 2, 3)] if q > 0 else [(0, 2, 1), (0, 3, 2)]
                col = tip if i == 3 or (i == 2 and j > 0) else (bars if bars and j == 2 and i in (0, 1) else sh(wing, [1.06, 1., .93][j])); m.add(P, f, col, None, U); m.add([(x, y - .003, z) for x, y, z in P], [(a_, c_, b_) for a_, b_, c_ in f], sh(wing, 1.12) if i < 3 else sh(tip, 1.2), None, U)
    m.kind = 0; m.aux = 0.
@part
def pigeon(m): bird(m, '9aa3ae', 'aab2bc', '5f7a78', 'a7afb9', '4b515b', '4a4644', 'c0645c', 'c9702e', '3f454f')
@part
def pigeon2(m): bird(m, '7b7470', '8d8681', '574f5c', '948c86', '3a3634', '4a4644', 'c0645c', 'c9702e', '554c48')
@part
def gull(m): bird(m, 'f6f5f0', 'c3c9ce', 'f6f5f0', 'b0b8bf', '30343a', 'e3a83c', 'd9a08c', tail='f1f0ea', plump=.95)
@part
def sparrow(m): bird(m, 'c9b9a2', '8a6a4c', '7d7166', '8f6b4a', '5b4636', '4a423c', '8a6a58', bars='d8c7ac', plump=1.12)
@part
def leaf(m): # a curled dry leaf, about 9 cm
    P = [(0, .006, -.050), (.022, .016, -.028), (.030, .020, .002), (.018, .014, .030), (0, .004, .046), (-.018, .014, .030), (-.030, .020, .002), (-.022, .016, -.028)]; F = [(0, 1, 7), (1, 6, 7), (1, 2, 6), (2, 5, 6), (2, 3, 5), (3, 4, 5)]; m.add(P, F, 'b0713a'); m.add([(x, y - .001, z) for x, y, z in P], [f[::-1] for f in F], '8f5a30'); m.tube([(0, .004, .044), (.006, .012, .066)], .0016, '6a4527', 3)
@part
def leaf2(m): # a round one, still a bit green
    n = 9; A_ = np.linspace(0, 6.283, n + 1)[:-1]; P = [(0, 0, 0)] + [(np.cos(a) * .030, .010 + .006 * np.sin(a * 2), np.sin(a) * .038) for a in A_]; F = [(0, 1 + (i + 1) % n, 1 + i) for i in range(n)]; m.add(P, F, 'a8953f'); m.add([(x, y - .001, z) for x, y, z in P], [f[::-1] for f in F], '7f7434')
@part
def packet(m): # an empty crisp packet
    V = [(-.055, .004, -.075), (.055, .010, -.075), (.060, .004, 0), (.054, .012, .075), (-.055, .003, .075), (-.060, .012, 0), (0, .034, 0)]; F = [(0, 6, 1), (1, 6, 2), (2, 6, 3), (3, 6, 4), (4, 6, 5), (5, 6, 0)]; F = [f[::-1] for f in F]; m.add(V, F, '3f7fb0'); m.add([(x, -y * .4, z) for x, y, z in V], [f[::-1] for f in F], 'c9ced2'); [m.add([(-.055, .0045, z - .008), (.055, .0105, z - .008), (.055, .0105, z + .008), (-.055, .0045, z + .008)], [(0, 1, 2), (0, 2, 3), (0, 2, 1), (0, 3, 2)], 'e9e4d4') for z in (-.080, .080)]; m.ball((.004, .022, .008), (.026, .013, .026), 'e8c04a', 7, 4)
@part
def receipt(m): # till receipt
    X = np.linspace(-.06, .06, 6); Y = .006 + .012 * np.sin(np.linspace(0, 5.5, 6)); [(m.add([(-.026, Y[i], X[i]), (.026, Y[i], X[i]), (.026, Y[i + 1], X[i + 1]), (-.026, Y[i + 1], X[i + 1])], [(0, 1, 2), (0, 2, 3), (0, 2, 1), (0, 3, 2)], 'ece8dc'), m.add([(-.018, Y[i] + .0008, X[i] + .006), (.012, Y[i] + .0008, X[i] + .006), (.012, Y[i] + .0010, X[i] + .010), (-.018, Y[i] + .0010, X[i] + .010)], [(0, 2, 1), (0, 3, 2)], '8d8f94')) for i in range(5)]
@part
def swan(m): # rides on the water line, y = 0
    w = 'f5f4ee'; m.push(0, .13, .05, 0, -5); m.ball((0, 0, 0), (.24, .20, .52), w, 12, 8); m.pop(); m.tube([(0, .16, -.36), (0, .34, -.50), (0, .56, -.47), (0, .74, -.40), (0, .86, -.44), (0, .87, -.52)], .052, w, 8); m.ball((0, .865, -.55), (.050, .050, .085), w, 9, 7); m.push(0, .845, -.62, 0, 12); m.lathe([(.032, 0), (.030, .05), (.014, .12), (0, .125)], 'e08a3a', 6, (0, 0, 0), True, 2); m.pop(); m.ball((0, .872, -.612), (.026, .022, .030), '24252a', 6, 5); [m.ball((q * .040, .878, -.585), .010, '1b1c20', 5, 4) for q in (-1, 1)]
    for q in (-1, 1): m.push(q * .16, .26, .10, q * -7, -10, q * 16); m.ball((0, 0, 0), (.080, .165, .42), 'fbfaf5', 10, 8); [m.ball((q * .02, .02 - .05 * i, .18 + .05 * i), (.055, .06, .30), sh(w, .97 - .03 * i), 7, 5) for i in range(3)]; m.pop()
    m.push(0, .20, .55, 0, -22); m.ball((0, 0, 0), (.10, .045, .17), w, 8, 5); m.pop()
def hull(m, L, bw, col, deck='b99a72'):
    n = 9; T = np.linspace(0, 1, n); V = [];
    for t in T: w = bw * np.sin(np.pi * (t * .86 + .14) ** .75) ** .8 if t < .999 else .02; w = max(w, .03); h_ = .85 + .35 * t ** 2; z = L * (.5 - t); V.append([(-w, h_, z), (-w * .92, h_ * .45, z + .1), (-w * .30, -.35, z + .3 * t), (w * .30, -.35, z + .3 * t), (w * .92, h_ * .45, z + .1), (w, h_, z)])
    V = np.array(V); Q = V.reshape(-1, 3); F = [t for i in range(n - 1) for j in range(5) for t in ((i * 6 + j, i * 6 + j + 1, (i + 1) * 6 + j + 1), (i * 6 + j, (i + 1) * 6 + j + 1, (i + 1) * 6 + j))]; N = np.zeros_like(Q); N[:] = Q - np.array([0, .4, 0]); N[:, 2] *= .1; N /= np.linalg.norm(N, axis=1, keepdims=True); m.add(Q, face(Q, N, F), col, N); D_ = [t for i in range(n - 1) for t in ((i * 2, i * 2 + 1, i * 2 + 3), (i * 2, i * 2 + 3, i * 2 + 2))]; DV = np.array([p for r_ in V for p in ((r_[0][0] * .94, r_[0][1] - .05, r_[0][2]), (r_[5][0] * .94, r_[5][1] - .05, r_[5][2]))]); m.add(DV, face(DV, np.tile([0, 1., 0], (len(DV), 1)), D_), deck, np.tile([0, 1., 0], (len(DV), 1))); [m.tube([(s * r_[5][0], r_[5][1], r_[5][2]) for r_ in V], .035, 'f1f0ea', 4) for s in (-1, 1)]; m.box((0, V[0][0][1] * .5, L * .5), (V[0][5][0] * 1.7, V[0][0][1], .05), sh(col, .92), 0)
@part
def yacht(m):
    hull(m, 8.4, 1.25, 'eef0ee'); m.box((0, 1.12, .3), (1.5, .45, 2.8), 'f3f3ee', .08); [m.box((s * .755, 1.17, .3), (.02, .18, 2.0), '39464f', 0) for s in (-1, 1)]; m.lathe([(.06, .9), (.05, 11.6), (0, 11.7)], 'd3d8da', 6, (0, 0, -.6)); m.tube([(0, 2.05, -.6), (0, 2.0, 2.9)], .05, 'd3d8da', 5); m.lathe([(.11, 0), (.14, .8), (.12, 2.4), (.05, 3.2)], '3f5f86', 7, (0, 2.16, -.3), True, 2) if False else m.box((0, 2.18, 1.1), (.20, .24, 3.2), '3f5f86', .08); m.tube([(-1.0, 7.6, -.6), (1.0, 7.6, -.6)], .02, 'd3d8da', 4); [m.tube(P, .010, '6d7479', 3) for P in ([(0, 11.5, -.6), (0, 1.1, -4.1)], [(0, 11.5, -.6), (0, 1.0, 4.1)], [(0, 11.4, -.6), (-1.0, 7.6, -.6), (-1.1, .95, -.4)], [(0, 11.4, -.6), (1.0, 7.6, -.6), (1.1, .95, -.4)])]
@part
def trawler(m):
    hull(m, 9.6, 1.6, '3f6284'); m.box((0, 1.9, 1.5), (1.9, 1.9, 2.0), 'eceae2', .05); m.box((0, 2.30, 1.5), (1.94, .5, 2.04), '39464f', 0); m.box((0, 2.92, 1.5), (2.2, .12, 2.4), 'b8504a', .03); m.lathe([(.07, .9), (.05, 6.4)], '6d7277', 6, (0, 0, .2)); m.tube([(0, 5.4, .2), (0, 3.2, -3.4)], .05, '6d7277', 5); [m.tube(P, .010, '4a4f54', 3) for P in ([(0, 6.3, .2), (0, 1.3, -4.6)], [(0, 6.3, .2), (0, 1.0, 4.6)])]; [m.box((x, 1.1, z), (.6, .35, .5), c, .02) for x, z, c in ((-.7, -1.4, 'c9803a'), (.6, -1.8, '4f8f98'), (.1, -2.6, 'c9803a'))]
@part
def dinghy(m): hull(m, 4.2, .85, '8a5a42'); [m.box((0, .74, z), (1.4, .05, .28), 'b99a72', 0, '', 8) for z in (-.6, .5, 1.4)]
@part
def marquee(m): # white pointed pavilion with a striped skirt
    [m.tube([(x, 0, z), (x, 2.4, z)], .04, 'd9dcdb', 5) for x in (-1.9, 1.9) for z in (-1.9, 1.9)]
    for ry in (0, 90, 180, 270):
        m.push(0, 0, 0, ry); m.quad((-2.05, 2.42, -2.05), (2.05, 2.42, -2.05), (.5, 3.2, -.5), (-.5, 3.2, -.5), 'f1f2ee'); m.quad((-.5, 3.2, -.5), (.5, 3.2, -.5), (.03, 4.4, -.03), (-.03, 4.4, -.03), 'e7e9e6'); n = 12; [m.quad((-2.05 + 4.1 * i / n, 2.12, -2.06), (-2.05 + 4.1 * (i + 1) / n, 2.12, -2.06), (-2.05 + 4.1 * (i + 1) / n, 2.42, -2.05), (-2.05 + 4.1 * i / n, 2.42, -2.05), 'f1f2ee' if i % 2 else '5f86a6') for i in range(n)]; m.pop()
    m.box((0, .5, -1.2), (3.2, 1.0, .7), '5f86a6', .02); [crate(m, -1.1 + i * .73, 1.0, -1.2, .62, .5, [['c9694c', 'd99a3e'], ['8fae5a', '7d9f4c'], ['d9c06a', 'c98a4a'], ['b0a0b8', '7f5f86']][i], 40 + i) for i in range(4)]
@part
def clocktower(m): # stone tower with four faces
    c = 'c9b99c'; m.kind = 9; m.box((0, .6, 0), (3.4, 1.2, 3.4), sh(c, .85), .04); m.box((0, 1.3, 0), (3.0, .2, 3.0), c, .03); m.box((0, 5.2, 0), (2.5, 7.6, 2.5), c, .03); [m.box((s * 1.2, 5.2, z * 1.2), (.34, 7.7, .34), sh(c, 1.06), .02) for s in (-1, 1) for z in (-1, 1)]; m.box((0, 9.1, 0), (3.0, .30, 3.0), sh(c, 1.08), .03); m.box((0, 10.4, 0), (2.6, 2.3, 2.6), c, .03); m.box((0, 11.7, 0), (3.1, .30, 3.1), sh(c, 1.08), .03)
    for ry in (0, 90, 180, 270):
        m.push(0, 0, 0, ry); m.kind = 11; m.aux = .85; m.lathe([(.86, 0), (.86, .03), (0, .03)], 'f2eedd', 24, (0, 10.45, -1.31), True, 2); m.aux = 0; m.kind = 0; m.lathe([(.86, .0), (.98, .02), (.98, .07), (.88, .07)], '4a4036', 24, (0, 10.45, -1.30), True, 2); [m.box((np.cos(a) * .70, 10.45 + np.sin(a) * .70, -1.345), (.05, .05, .01), '2a2c2f', 0) for a in np.linspace(0, 6.283, 13)[:-1]]; m.push(0, 10.45, -1.36, 0, 0, 25); m.box((0, .24, 0), (.06, .56, .01), '2a2c2f', 0); m.pop(); m.push(0, 10.45, -1.37, 0, 0, -80); m.box((0, .33, 0), (.045, .74, .01), '2a2c2f', 0); m.pop()
        for y, h_ in ((3.0, 1.5), (6.0, 1.7)): m.box((0, y, -1.24), (.62, h_, .06), '3d4a54', 0); m.kind = 9; m.box((0, y - h_ / 2 - .08, -1.32), (.9, .14, .2), c, .01); m.poly([(-.46, y + h_ / 2), (.46, y + h_ / 2), (.46, y + h_ / 2 + .12), (0, y + h_ / 2 + .42), (-.46, y + h_ / 2 + .12)], -1.36, -1.2, sh(c, 1.05)); m.kind = 0
        m.kind = 3; m.add([(-1.5, 11.85, -1.5), (1.5, 11.85, -1.5), (0, 14.6, 0)], [(0, 1, 2)], '5f6b73', None, [(0, 0), (3, 0), (1.5, 3)]); m.kind = 0; m.pop()
    m.kind = 0; m.tube([(0, 14.5, 0), (0, 16.0, 0)], .04, 'b99a50', 5); m.ball((0, 15.1, 0), .12, 'c9a350', 7, 5); m.box((.22, 15.7, 0), (.44, .06, .02), 'b99a50', 0)
def wharf(m, w, fl, col, gab, seed, lod, brick=1, bay=3): # tall gabled quayside building
    r = np.random.default_rng(seed); H_ = fl * 2.9 + .5; hw = w / 2; holes, wins = [], []
    for f in range(fl):
        for i in range(bay):
            if f == 0 and i == bay // 2: continue
            cx = -hw + w * (i + .5) / bay; ht = 1.55 if f else 1.9; ys = f * 2.9 + (.85 if f else .55); holes.append((cx - .5, cx + .5, ys, ys + ht)); wins.append((cx, ys, 1.0, ht))
    k = 1 if brick else 2; m.wall(-hw, hw, 0, H_, holes if not lod else [], col, k, seed, 1. if not lod else 9.); [S.sash(m, *q, lod, col, (1, 1), 'd3cab6', 'flat', WH, -.05 if lod else 0.) for q in wins]
    dx = -hw + w * (bay // 2 + .5) / bay; dc = ['31506a', '6d3a36', '3a5a4c', '2f3338'][seed % 4]; m.box((dx, 1.10, -.05), (1.06, 2.20, .10), dc, .01); [m.box((dx + x * .24, y, -.11), (.34, h_, .02), sh(dc, 1.12), .008) for x in (-1, 1) for y, h_ in ((.55, .72), (1.42, .78))]; m.box((dx, 2.34, -.05), (1.06, .22, .08), '4a5a66', 0); m.kind = 9; m.box((dx, 2.56, -.09), (1.5, .20, .20), 'd3cab6', .01); m.box((dx, .06, -.25), (1.5, .12, .50), 'c2b8a4', .01); [m.box((dx + s * .64, 1.24, -.06), (.18, 2.48, .14), 'd3cab6', .01) for s in (-1, 1)]; m.kind = 0
    for s in (-1, 1): m.push(s * hw, 0, 5, 90 if s < 0 else -90); m.wall(-5, 5, 0, H_, [], sh(col, .96), k, seed + s, 9.); m.pop()
    m.push(0, 0, 10, 180); m.wall(-hw, hw, 0, H_, [], col, k, 0, 9.); m.pop(); m.kind = k
    if gab: rh = w * .46; m.add([(-hw, H_, 0), (hw, H_, 0), (0, H_ + rh, 0)], [(0, 1, 2)], col, None, [(0, H_), (w, H_), (hw, H_ + rh)]); m.kind = 3; sl = np.hypot(hw, rh); [m.quad((s * (hw + .2), H_ - .15, -.25 if s < 0 else 10.2), (s * (hw + .2), H_ - .15, 10.2 if s < 0 else -.25), (0, H_ + rh + .05, 10.2 if s < 0 else -.25), (0, H_ + rh + .05, -.25 if s < 0 else 10.2), '6f757c', [(0, 0), (10.4, 0), (10.4, sl), (0, sl)]) for s in (-1, 1)]; m.kind = 0; S.sash(m, 0, H_ + .55, 1.0, 1.5, 1 if lod else 1, col, (1, 1), 'd3cab6', 'flat', WH, -.05); [m.tube([(s * (hw + .2), H_ - .15, -.26), (0, H_ + rh + .05, -.26)], .09, 'd9d4c8', 4) for s in (-1, 1)]
    else: m.kind = 3; rh = 3.0; m.quad((-hw, H_, -.25), (hw, H_, -.25), (hw, H_ + rh, 5), (-hw, H_ + rh, 5), '737a80', [(0, 0), (w, 0), (w, 6), (0, 6)]); m.quad((hw, H_, 10.2), (-hw, H_, 10.2), (-hw, H_ + rh, 5), (hw, H_ + rh, 5), '737a80', [(0, 0), (w, 0), (w, 6), (0, 6)]); m.kind = k; [m.add([(s * hw, H_, 0), (s * hw, H_, 10), (s * hw, H_ + rh, 5)], [(0, 1, 2)] if s > 0 else [(0, 2, 1)], col, None, [(0, 0), (10, 0), (5, rh)]) for s in (-1, 1)]; m.kind = 9; m.box((0, H_ - .05, -.14), (w, .22, .30), 'd3cab6', 0); m.kind = 0
    S.chimney(m, hw * .5, 6, H_ + (w * .20 if gab else 2.6), col if brick else 'a5664f', lod, 3)
def _w(*a): return lambda m, lod=0: wharf(m, *a[:5], lod, *a[5:])
K.update(wharf_a=_w(8.6, 4, 'ab7259', 1, 4), wharf_b=_w(10.4, 4, 'a2664e', 0, 9, 1, 4), wharf_c=_w(8.0, 3, 'ddd3c0', 1, 14, 0), wharf_d=_w(9.6, 5, 'b27c64', 1, 21), wharf_e=_w(9.0, 3, 'cfd3d1', 0, 27, 0))
def make(n):
    o = {}
    for lod in (0, 1):
        m = Mesh(sum(map(ord, n)))
        if n.startswith('wharf'): K[n](m, lod)
        elif lod == 0: K[n](m)
        else: break
        for sf, d in finish(m, Mesh(1), lod).items(): o[sf + str(lod)] = d
    return n, o
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    names = sys.argv[1:] or list(K)
    with ProcessPoolExecutor(4) as ex: R = dict(ex.map(make, names))
    pack(R, H + '/../../../assets/street/bits.bin'); print({k: len(o['a0'][6]) for k, o in R.items()})
