"""The way into Gull Court: a ground-floor lobby, a flight up to the half landing, another back to the first floor.
python lobby.py -> assets/street/lobby.bin.  x -2.6..2.6, z -4.5 (back) .. 4.5 (street door); first floor at y=3"""
import sys, numpy as np; import rooms; from rooms import *; from shops import glass
import court
K = {}
def part(f): K[f.__name__] = f; return f
X0, Z0, ZL, ZF, R_, T_ = 2.6, 4.5, .6, -2.1, 3. / 18, .30; ST = 'a9a397'; IRN = '39444c'; RAIL = '9b3f3a'; SAGE = '6f8f86'; CRM = 'dcd5c2'
def tiles(m, z0, z1, y, a, b, s=.3, seed=1):
    r = np.random.default_rng(seed); nx = int(round(5.2 / s)); nz = int(round((z1 - z0) / s)); dx = 5.2 / nx; dz = (z1 - z0) / nz
    for i in range(nx):
        for j in range(nz): c = sh(a if (i + j) % 2 else b, r.uniform(.94, 1.04)); x = -2.6 + i * dx; z = z0 + j * dz; g = .004; m.quad((x + g, y, z + g), (x + dx - g, y, z + g), (x + dx - g, y, z + dz - g), (x + g, y, z + dz - g), c)
    m.quad((-2.6, y - .003, z0), (2.6, y - .003, z0), (2.6, y - .003, z1), (-2.6, y - .003, z1), '55524d')
def up(m): # turn anything drawn flat so that it faces the ceiling
    pass
def steps(m, x, y0, z0, dz, w=2.36): # nine steps from z0 heading along dz, starting at y0
    for i in range(9):
        y = y0 + R_ * (i + 1); z = z0 + dz * T_ * (i + .5); m.box((x, y - .03, z), (w, .06, T_ + .02), ST, .006, '', 9); m.box((x, y - R_ / 2 - .03, z - dz * (T_ / 2 - .01)), (w, R_, .03), sh(ST, .74), 0, '', 9)
        m.box((x, y + .001, z - dz * (T_ / 2 - .035)), (w, .008, .05), 'd2b04e' if i in (0, 8) else '6b675f', 0, '-y')
    a = np.array([y0 - .12, z0]); b = np.array([y0 + 1.5 - .12, z0 + dz * 2.7]); s = w / 2 # the sloping underside
    P = [(x - s, a[0], a[1]), (x + s, a[0], a[1]), (x + s, b[0], b[1]), (x - s, b[0], b[1])]; m.quad(*(P if dz > 0 else P[::-1]), 'c3bcab'); m.quad(*(P[::-1] if dz > 0 else P), 'c3bcab')
    for sx in (-1, 1): # stringers
        xx = x + sx * (s - .02); m.kind = 0; Q = [(xx, a[0], a[1]), (xx, a[0] + .30, a[1]), (xx, b[0] + .16, b[1]), (xx, b[0], b[1])]; m.quad(*Q, SAGE); m.quad(*Q[::-1], SAGE)
def rail(m, x, y0, z0, dz, n=18): # square bars and a plastic-topped handrail
    for i in range(n + 1): t = i / n; z = z0 + dz * 2.7 * t; y = y0 + 1.5 * t; m.box((x, y + .50, z), (.014, .98, .014) if i % 6 else (.035, 1.02, .035), IRN, 0)
    m.tube([(x, y0 + .10, z0), (x, y0 + 1.60, z0 + dz * 2.7)], .014, IRN, 4); m.tube([(x, y0 + .96, z0 - dz * .10), (x, y0 + 1.0, z0), (x, y0 + 2.5, z0 + dz * 2.7), (x, y0 + 2.52, z0 + dz * 2.8)], .030, RAIL, 8)
def nameless(m, x, y, z, ry, c, mat=True, gate=False): # a flat's front door, flush to a wall that faces -z before turning
    m.push(x, y, z, ry); [m.box((s * .50, 1.06, -.03), (.09, 2.12, .10), 'd9d3c4', .008) for s in (-1, 1)]; m.box((0, 2.15, -.03), (1.09, .09, .10), 'd9d3c4', .008)
    m.box((0, 1.05, -.012), (.92, 2.08, .05), c, .006); [m.box((0, yy, -.040), (.66, h, .010), sh(c, 1.10), .006) for yy, h in ((.50, .62), (1.50, .84))]; m.box((0, .98, -.045), (.26, .065, .014), 'c9b06a', .003, kind=10); m.box((0, .98, -.054), (.21, .030, .004), '4a4436', 0)
    m.lathe([(0, -.075), (.024, -.072), (.028, -.050), (.012, -.040)], 'c9b06a', 10, (.36, 1.04, 0), True, 2); m.lathe([(0, -.050), (.014, -.048), (.014, -.04)], '2c2c2c', 8, (0, 1.52, 0), True, 2); m.box((.36, 1.22, -.045), (.05, .07, .012), 'b8bcbe', .003, kind=10)
    m.box((0, .10, -.041), (.86, .16, .006), 'a9adae', 0, kind=10); m.box((.60, 1.25, -.02), (.05, .08, .03), 'ece7d8', .006); m.box((.60, 1.26, -.037), (.02, .02, .004), '8a4038', 0)
    if mat: m.box((0, .012, -.42), (.78, .024, .46), '8a6a48', .004, kind=9); m.box((0, .025, -.42), (.66, .002, .34), '6e5338', 0)
    if gate: [m.box((q, 1.05, -.10), (.020, 2.0, .020), '2f363c', 0) for q in np.linspace(-.46, .46, 9)]; [m.box((0, q, -.10), (.96, .04, .03), '2f363c', 0) for q in (.08, 1.05, 2.02)]; m.box((.36, 1.05, -.12), (.12, .18, .05), '4a5258', .006)
    m.pop()
def tube_light(m, x, y, z, L=1.3): m.box((x, y - .03, z), (.16, .06, L), 'e6e4dc', .01); k = m.kind; m.kind = 11; m.aux = .9; m.box((x, y - .075, z), (.09, .04, L - .1), 'fff4dc', .015); m.kind = k; m.aux = 0
def paper(m, x, y, z, ry, w, h, c, rz=0, lines=4, head=None, hcol='2d4250'):
    m.push(x, y, z, ry, 0, rz); m.box((0, 0, -.004), (w, h, .004), c, 0); m.box((0, h * .36, -.007), (w * .8, h * .13, .003), hcol, 0); [m.box((-w * .05 * (i % 2), h * (.18 - i * .15), -.007), (w * (.74 - .1 * (i % 3)), h * .035, .002), '8a8a86', 0) for i in range(lines)]; m.pop()
@part
def low(m):
    r = np.random.default_rng(3)
    tiles(m, ZL, Z0, 0., '8d5f52', 'a77d68'); m.box((0, .012, 3.75), (1.5, .024, .95), '3d4247', .004, kind=9) # coir well by the door
    steps(m, 1.3, 0, ZL, -1); rail(m, .06, 0, ZL, -1)
    m.box((0, 1.44, (ZF - Z0) / 2), (5.2, .12, Z0 + ZF), ST, .004, '', 9); m.quad((-2.6, 1.502, -4.5), (2.6, 1.502, -4.5), (2.6, 1.502, ZF), (-2.6, 1.502, ZF), '9a9488')
    # below the second flight: a panelled cupboard for the meters
    m.box((-1.3, 1.36, ZL - .03), (2.60, 2.72, .06), CRM, 0); m.box((-1.3, .55, ZL + .004), (2.60, 1.10, .012), SAGE, 0); m.box((-1.3, 1.11, ZL + .008), (2.60, .03, .02), '3f5a55', 0)
    for q in (-1.72, -.98): m.box((q, 1.02, ZL + .02), (.72, 2.0, .03), '7f8b8c', .006); m.box((q + (.28 if q < -1.3 else -.28), 1.02, ZL + .045), (.03, .14, .02), 'c5c9ca', .004, kind=10); [m.box((q, 1.72 + i * .05, ZL + .038), (.44, .018, .006), '566062', 0) for i in range(4)]
    m.push(0, 0, 0, 180); m.quad((1.62, 1.18, -.660), (1.82, 1.18, -.660), (1.82, 1.38, -.660), (1.62, 1.38, -.660), 'e0b83c'); m.pop()
    for i in range(9): m.push(-2.05 + r.uniform(-.2, .2), .006 + i * .003, 2.2 + r.uniform(-.5, .8), r.uniform(0, 360)); m.box((0, 0, 0), (.21, .003, .15), ['e9e4d5', 'c9604f', 'f0d27a', '7fa9b8'][i % 4], 0); m.pop() # leaflets
    tube_light(m, 0, 2.78, 2.6)
    m.push(-.66, 0, 1.02, 160); court.backs.K['binbags'](m); m.pop()
    # flight two
    steps(m, -1.3, 1.5, ZF, 1); rail(m, -.06, 1.5, ZF, 1)
    m.box((0, 2.0, ZF + .02), (.05, 1.02, .05), IRN, 0)
@part
def land(m): # the first floor, put away while he is underneath it
    m.box((0, 2.88, (ZL + Z0) / 2), (5.2, .22, Z0 - ZL), 'd9d3c3', 0, '+y'); tiles(m, ZL, Z0, 3.002, '6f7f86', '8b999e', .3, 5); m.box((0, 2.90, ZL - .01), (5.2, .20, .04), SAGE, 0); m.box((-1.3, 3.004, ZL + .03), (2.36, .008, .05), 'd2b04e', 0)
    m.push(-2.28, 3, 3.72); la(m, [(0, 0), (.13, 0), (.17, .26), (.19, .27), (.16, .27), (.15, .23), (0, .23)], '9a5a42'); [leaf(m, (0, .22, 0), .42, a, 1.1, c, .09) for a, c in zip(np.linspace(0, 5.6, 9), ['6f8a5a', '7d9566', '5f7a50'] * 3)]; m.pop()
    m.push(2.28, 3, 1.95); [la(m, [(0, 0), (.036, 0), (.038, .13), (.016, .18), (.018, .21), (0, .21)], 'eef0ec', (q, 0, w), 10) for q, w in ((0, 0), (.09, .05))]; m.pop() # milk
    m.push(-2.30, 3, 1.35, 90); [m.box((x, .05 + k, z), (.10, .09, .27), c, .03) for x, k, z, c in ((-.10, 0, 0, '3a3f48'), (.02, 0, .02, '3a3f48'), (.24, 0, -.03, 'b5554a'), (.36, 0, 0, 'b5554a'))]; m.pop() # shoes left out
@part
def left(m):
    r = np.random.default_rng(3)
    # post boxes on the left: fifteen, dented, one hanging open and one that nobody empties
    m.push(-2.52, 0, 2.55, 90 + 180); m.box((0, 1.30, .02), (1.90, 1.14, .16), '59666b', .008)
    for i in range(5):
        for j in range(3):
            x = -.74 + i * .37; y = .94 + j * .36; op = (i, j) == (3, 1); c = sh('8b999d', r.uniform(.93, 1.05)); z = -.066
            if op: m.box((x, y, z + .004), (.33, .32, .006), '23292c', 0); m.push(x - .165, y, z - .005, -62); m.box((.165, 0, 0), (.33, .32, .012), c, .003); m.pop(); continue
            m.box((x, y, z), (.34, .33, .016), c, .005); m.box((x, y + .085, z - .010), (.24, .030, .004), '262c2f', 0); m.box((x, y - .02, z - .010), (.12, .055, .004), 'ece6d4', 0); m.lathe([(0, z - .016), (.012, z - .015), (.012, z)], 'c8cccd', 8, (x + .11, y - .10, 0), True, 2)
            if (i, j) == (1, 2): [m.push(x + q, y + .085, z - .05, 0, r.uniform(-30, 20), r.uniform(-20, 20)) and (m.box((0, 0, 0), (.18, .11, .006), h, 0), m.pop()) for q, h in ((-.03, 'f2efe6'), (.02, 'c9604f'), (.05, 'e8dfc4'))]
            elif r.random() < .35: m.push(x, y + .085, z - .03, 0, 20); m.box((0, 0, 0), (.17, .004, .08), 'f2efe6', 0); m.pop()
    m.pop()
    # a radiator nobody has seen warm
    m.push(-2.56, 0, 3.98, 270); [m.box((-.36 + i * .08, .42, -.05), (.066, .56, .07), 'd8d3c5', .014) for i in range(10)]; m.pop()
@part
def right(m):
    # the lift, on the right
    m.push(2.60, 0, 1.75, 90); m.box((0, 1.14, -.02), (1.36, 2.28, .08), '7c868a', .01, kind=10); [m.box((s * .27, 1.04, -.066), (.53, 2.04, .02), 'aab2b4', .004, kind=10) for s in (-1, 1)]; m.box((0, 1.04, -.078), (.012, 2.04, .006), '3b4346', 0); [m.box((x, .5 + q * .3, -.079), (.10, .012, .003), '8b9496', 0) for x, q in ((-.3, 0), (.2, 1), (.35, 2))]
    m.box((.86, 1.15, -.03), (.13, .24, .04), '9aa3a6', .006, kind=10); m.lathe([(0, -.062), (.024, -.060), (.028, -.05)], '4a5054', 10, (.86, 1.16, 0), True, 2)
    paper(m, -.02, 1.50, -.082, 0, .44, .32, 'f4f0e2', 2, 0, hcol='a5403a'); paper(m, .10, 1.16, -.083, 0, .22, .16, 'f1df8a', -6, 0); m.pop()
    # notices
    m.push(2.59, 0, 3.45, 90); m.box((0, 1.60, -.015), (1.10, .80, .03), '9a7448', .006, kind=8); m.box((0, 1.60, -.032), (1.02, .72, .006), 'b98f5e', 0, kind=9); m.pop()
    for a, y, w, h, c, z, hc in ((3.10, 1.66, .22, .31, 'f2efe4', 3, '2d5f7a'), (3.36, 1.72, .21, .30, 'f0d98a', -2, 'a5403a'), (3.62, 1.62, .24, .33, 'f2efe4', 1, '3f6f5a'), (3.40, 1.40, .20, .14, 'e6b9b0', 4, '5a3a55'), (3.82, 1.44, .15, .21, 'bcd6dc', -3, '2d4250')): paper(m, 2.555, y, a, 90, w, h, c, z, 4, hcol=hc)
# whatever hangs on a wall goes when that wall is cut away: his own door, 2A, 2C, the post boxes, the lift and the notices
@part
def door_b(m): nameless(m, 2.60, 3, 2.75, 90, '2f5566')
@part
def door_a(m): nameless(m, -2.60, 3, 2.75, 270, '7a3f3c', True, True)
@part
def door_c(m): nameless(m, -1.35, 3, 4.50, 0, '566a4e')
@part
def top(m): # the flight above, which a sofa has been stuck on for years
    steps(m, 1.3, 3, ZL, -1); rail(m, .06, 3, ZL, -1); m.box((0, 4.44, (ZF - Z0) / 2), (5.2, .12, Z0 + ZF), ST, .004, '', 9)
    m.push(1.28, 3.62, -.55, 8, 29, 6); bx(m, (0, .18, 0), (1.92, .26, .80), '7f6a4c', 1, .05); [soft(m, (s * .44, .38, .04), (.84, .20, .68), 'a78f5e') for s in (-1, 1)]; soft(m, (0, .56, -.34), (1.9, .62, .24), '96804f'); [soft(m, (s * .94, .42, .02), (.22, .46, .82), '8f7a4c') for s in (-1, 1)]; m.pop()
    [m.box((1.3, 3.92 + q, .50), (2.44, .07, .006), 'e0bd3e', 0) for q in (0, .34)]; [m.box((.25 + i * .30, 3.92 + q, .505), (.12, .07, .004), '2c2c2c', 0) for q in (0, .34) for i in range(8)]
@part
def pane(m): # the tall window over the half landing
    [m.box((x, 3.05, -4.44), (.08, 1.9, .10), 'd9d3c4', 0) for x in (-1.1, 0, 1.1)]; [m.box((0, y, -4.44), (2.28, .08, .10), 'd9d3c4', 0) for y in (2.1, 3.05, 4.0)]; m.push(0, 0, -4.46, 180); [glass(m, a, a + 1.02, b, b + .87, 0, .3) for a in (-1.06, .04) for b in (2.14, 3.09)]; m.pop(); m.box((0, 2.04, -4.38), (2.5, .05, .22), 'c9c2b0', .01)
@part
def lights(m): tube_light(m, 0, 5.80, 2.6); tube_light(m, 0, 5.80, -3.3)
@part
def door(m): # hung on its left edge: aluminium, wired glass, a push plate
    fr = '5c7480'; [m.box((x, 1.05, 0), (.10, 2.10, .05), fr, .006, kind=10) for x in (.05, .99)]; [m.box((.52, y, 0), (.84, h, .05), fr, .006, kind=10) for y, h in ((.17, .34), (1.02, .10), (2.04, .12))]
    for z, ry in ((-.004, 0), (.004, 180)):
        m.push(.52, 0, z, ry); [glass(m, -.42, .42, a, b, 0, .5) for a, b in ((.34, .97), (1.07, 1.98))]; m.pop()
    [m.box((.10 + i * .105, y, 0), (.004, h, .012), '7d8b90', 0) for i in range(1, 9) for y, h in ((.655, .63), (1.525, .91))]; [m.box((.52, y, 0), (.84, .004, .012), '7d8b90', 0) for y in (.44, .55, .66, .77, .88, 1.17, 1.28, 1.39, 1.5, 1.61, 1.72, 1.83)]; m.tube([(.95, .86, -.05), (.95, 1.26, -.05)], .014, 'c3c8ca', 7)
def make(n): m = Mesh(3); K[n](m); o = {}; [o.update({sf + str(l): d for sf, d in finish(m, Mesh(1), 0).items()}) for l in (0, 1)]; return n, o
if __name__ == '__main__': R = dict(map(make, K)); pack(R, H + '/../../../assets/street/lobby.bin'); print({k: len(o['a0'][6]) for k, o in R.items()})
