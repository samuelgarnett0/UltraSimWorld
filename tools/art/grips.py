"""Works out how the hand closes on everything people hold: each finger shuts until it touches, never further. python grips.py [kind …] -> hand.json"""
import sys, json, os; import numpy as np; import handkit as K; from scipy.optimize import differential_evolution
H = K.hand(); un = K.un; P = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/people/hand.json'; sub = np.arange(0, len(H['V']), 3); W_, V_ = H['W'][sub], H['V'][sub]; own = W_.argmax(1); fin = np.where(own == 0, -1, (own - 1) // 3); seg = np.where(own == 0, -1, (own - 1) % 3); P0 = np.r_[[[0, 0, 0]], H['pos']]
def rot(a, t): a = un(np.asarray(a, float)); M = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]]); return np.eye(3) + np.sin(t) * M + (1 - np.cos(t)) * M @ M
def bones(i, a, sp=0., sw=0., sw2=0.):
    R = np.eye(3); p = np.zeros(3); last = np.zeros(3); o = []
    for k in range(3):
        q = P0[1 + i * 3 + k]; p = p + R @ (q - last); last = q; r = rot(H['axis'][i * 3 + k], a[k])
        if k == 0: r = (rot((0, 1, 0), sw) @ rot((1, 0, 0), sw2) if i == 0 else rot((1, 0, 0), sp)) @ r
        R = R @ r; o.append((R, p))
    return o
def finger(i, B): # the points of one finger
    m = fin == i; o = W_[m][:, :1] * V_[m]; oth = 1 - W_[m][:, :1].sum(1)
    for k in range(3): R, p = B[k]; j = 1 + i * 3 + k; o = o + W_[m][:, j:j + 1] * ((V_[m] - P0[j]) @ R.T + p)
    t = W_[m][:, 0] + W_[m][:, 1 + i * 3:4 + i * 3].sum(1); return o / t[:, None], seg[m]
def cap(a, b, r): a, b = np.asarray(a, float), np.asarray(b, float); return lambda X: np.linalg.norm(X - a - np.clip(((X - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1)[:, None] * (b - a), axis=1) - r
def box(c, h, R=np.eye(3)): c, h = np.asarray(c, float), np.asarray(h, float); return lambda X: (lambda q: np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(1), 0))(np.abs((X - c) @ R) - h)
def shut(d, spread=(0, .03, 0, -.03, -.06), thumb=True, over=None):
    A = np.zeros((5, 3)); S = list(spread); sw = sw2 = 0.
    for i in range(1, 5):
        def e(x): X, s = finger(i, bones(i, (x[0], x[1], x[1] * .66), S[i])); q = d(X); return (np.maximum(.0004 - q, 0) ** 2).sum() * 3e6 + sum((q[s == k].min() * 1e3) ** 2 * w for k, w in ((0, .25), (1, .6), (2, 1.))) + (x[0] - .8) ** 2 * .3
        r = differential_evolution(e, [(0, 1.5), (.05, 1.75)], popsize=14, maxiter=60, seed=1, tol=1e-6); A[i] = (r.x[0], r.x[1], r.x[1] * .66)
    fg = np.concatenate([finger(i, bones(i, A[i], S[i]))[0] for i in (1, 2)]); from scipy.spatial import cKDTree; kt = cKDTree(fg)
    def e(x):
        B = bones(0, (x[2], x[3], x[3] * .8), 0, x[0], x[1]); X, s = finger(0, B); q = d(X); tip = X[s == 2]; f = kt.query(tip)[0].min(); return (np.maximum(.0004 - q, 0) ** 2).sum() * 3e6 + (min(q[s == 2].min(), max(0, f - .008)) * 1e3) ** 2 + max(0, .0085 - f) ** 2 * 4e6 + (x[1] * 2) ** 2 + (x[0] - .7) ** 2 * 2 + (x[2] - .2) ** 2 * 2
    r = differential_evolution(e, [(-.1, 1.4), (-.5, .5), (-.3, .8), (.0, 1.2)], popsize=14, maxiter=90, seed=1, tol=1e-6); x = r.x; A[0] = (x[2], x[3], x[3] * .8); return A, S, x[0], x[1]
palm = V_[(fin == -1) & (V_[:, 1] < -.03)]
def against(mk, lo=-.09, hi=.02): # slide a thing towards the palm until it touches
    for x in np.arange(lo, hi, .0005):
        if mk(x)(palm).min() < .0003: return x
    return hi
out = {}
def put(k, A, S, sw, sw2, R, t): out[k] = dict(a=[round(float(v), 3) for v in np.ravel(A)], s=[round(float(v), 3) for v in S], w=round(float(sw), 3), w2=round(float(sw2), 3), at=[round(float(v), 4) for v in np.r_[np.ravel(R.T), t]]); print(k, out[k]['a'], out[k]['w'], out[k]['at'][9:], flush=True)
def handle(k, r, tilt=.16, y=-.088, axis=(0, 0, 1), z=-.01): # a bar across the palm, slightly aslant
    R = rot((1, 0, 0), tilt) @ np.eye(3); ax = R @ np.asarray(axis, float); mk = lambda x: cap(np.array([x, y, z]) - ax * .12, np.array([x, y, z]) + ax * .10, r); x = against(mk); put(k, *shut(mk(x)), R, (x, y, z))
def main(want):
    go = lambda k: not want or k in want
    for k in ('phone', 'handset', 'brick'):
        if go(k):
            f = os.path.dirname(os.path.abspath(__file__)) + ('/grip_brick.json' if k == 'brick' else '/grip_phone.json')
            x = np.array(json.load(open(f))) if os.path.exists(f) else None
            if x is None: continue
            a0 = rot((1, 0, 0), x[3]) @ [0, 0, -1.]; n = rot((0, 1, 0), x[4]) @ [-1., 0, 0]; al = rot((0, 1, 0), x[4]) @ a0; n = rot(al, x[5]) @ n; ac = np.cross(n, al); s = 1 if ac[1] < 0 else -1; A = np.zeros((5, 3)); A[1:, 0] = x[6:10]; A[1:, 1] = x[10:14]; A[1:, 2] = x[10:14] * .62; A[0] = (x[16], x[17], x[17] * 1.1); sp = np.array([0, x[18], x[18] * .4, -x[18] * .3, -x[18]]); R = np.stack([np.cross(al, n), al, n], 1); put(k, A, sp, x[14], x[15], R, x[:3])
    for k, r in (('bat', .016), ('crowbar', .012), ('knife', .012), ('baton', .014), ('spade', .014), ('axe', .015)):
        if go(k): handle(k, r)
    if go('can'): handle('can', .008, 0.)
    if go('rod'): handle('rod', .013, 0., axis=(0, -.87 * .3, -.50))
    if go('cig'):
        A = np.array([[.10, .25, .25], [.30, .42, .25], [.34, .50, .30], [.75, 1.05, .65], [.95, 1.15, .70]]); S = [0, .05, -.05, -.05, -.08]; B1, B2 = bones(1, A[1], S[1]), bones(2, A[2], S[2]); f = lambda B, i: B[2][0] @ (.35 * (H['tip'][i] - H['pos'][i * 3 + 2])) + B[2][1]; a, b = f(B1, 1), f(B2, 2); c = (a + b) / 2; d = un(B1[2][0] @ (H['tip'][1] - H['pos'][5])); side_ = un(b - a); up = un(np.cross(d, side_)); up = up if up[0] > 0 else -up; R = np.stack([side_, up, np.cross(side_, up)], 1); put('cig', A, S, .35, 0., R, c)
    if go('pistol'): # barrel along the pointing finger's side of the hand
        mk = lambda x: box((x, -.085, -.012), (.012, .021, .045)); x = against(mk); A, S, sw, sw2 = shut(mk(x)); A[1] = (.18, .75, .45); put('pistol', A, S, sw, sw2, np.eye(3), (x, -.085, -.012))
    J = json.load(open(P)); J['grips'].update(out); json.dump(J, open(P, 'w'), separators=(',', ':'))
main(sys.argv[1:])
