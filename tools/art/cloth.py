"""Cuts garments out of the body shape and lets Blender's cloth solver drape them. Returns numpy meshes in game space."""
import bpy, bmesh, numpy as np, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from body import *
_cache = {}
def avg(sex):
    if sex not in _cache: _cache[sex] = retarget(shape(sex, 'average', 'average'), sex)
    return _cache[sex]
def slim(sex): # the figure clothes are draped on: a touch slimmer than average
    k = 's' + sex
    if k not in _cache:
        a = avg(sex); _cache[k] = a + .35 * (retarget(shape(sex, 'average', 'min'), sex) - a)
    return _cache[k]
TF = [f for f, g in zip(F, G) if g == 'helper-tights']
W = weights()
ARM = {s: [BN.index(b + s) for b in ('ua_', 'fa_', 'ha_', 'f1_', 'f2_', 't1_', 't2_')] for s in 'rl'}
LEG = {s: [BN.index(b + s) for b in ('th_', 'sh_', 'ft_', 'to_')] for s in 'rl'}
def arm_t(P, sex, s): # metres down the arm from the shoulder joint, and offset from its axis
    R, T = bind(sex); i = BN.index('ua_' + s); d = R[i] @ np.array([0, -1, 0.]); r = P - T[i]; t = r @ d; return t, r - t[:, None] * d
def mk(name, V, Fc):
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(v) for v in V], [], [tuple(int(i) for i in f) for f in Fc]); m.update(); o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); return o
def np_mesh(o, ev=False):
    if ev: d = bpy.context.evaluated_depsgraph_get(); o2 = o.evaluated_get(d); m = o2.to_mesh()
    else: m = o.data
    V = np.empty(len(m.vertices) * 3, 'f'); m.vertices.foreach_get('co', V); return V.reshape(-1, 3).astype(float), [tuple(p.vertices) for p in m.polygons]
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def body_ob(sex, fat=.0):
    V = slim(sex).copy()
    if fat:
        N = np.zeros_like(V); T3 = np.array([[f[0], f[1], f[2]] for f in TF]); n = np.cross(V[T3[:, 1]] - V[T3[:, 0]], V[T3[:, 2]] - V[T3[:, 0]])
        for k in range(3): np.add.at(N, T3[:, k], n)
        N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); V += N * (fat * np.clip((1.03 - V[:, 1]) / .05, 0, 1))[:, None]
    used = sorted({i for f in TF for i in f}); r = {v: k for k, v in enumerate(used)}
    return mk('body', V[used], [[r[i] for i in f] for f in TF]), used
def tidy(bm, it=30, short=.0075, keep=None):
    """Merge slivers, then even the mesh out along the surface so the solver sees uniform cloth."""
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bmesh.ops.dissolve_degenerate(bm, dist=1e-4, edges=bm.edges)
    for _ in range(3):
        es = sorted((e for e in bm.edges if e.calc_length() < short), key=lambda e: e.calc_length()); used = set(); pick = []
        for e in es:
            if any(v in used for v in e.verts) or (e.verts[0].is_boundary != e.verts[1].is_boundary and not e.is_boundary and False): continue
            pick.append(e); used.update(e.verts)
            for v in e.verts: used.update(x.other_vert(v) for x in v.link_edges)
        if not pick: break
        for e in pick:
            a, b = e.verts
            if a.is_boundary and not b.is_boundary: b.co = a.co
            elif b.is_boundary and not a.is_boundary: a.co = b.co
        bmesh.ops.collapse(bm, edges=pick, uvs=False)
    bm.verts.ensure_lookup_table(); bm.normal_update(); tree = BVHTree.FromBMesh(bm); idx = {v: i for i, v in enumerate(bm.verts)}
    for _ in range(it):
        new = []
        for v in bm.verts:
            if v.is_boundary: nb = [e.other_vert(v).co for e in v.link_edges if e.is_boundary]
            else: nb = [e.other_vert(v).co for e in v.link_edges]
            c = sum(nb, Vector()) / max(1, len(nb)); d = (c - v.co) * .5; new.append(v.co + d - v.normal * d.dot(v.normal))
        for v, c in zip(bm.verts, new): v.co = c
        if _ % 5 == 4 or _ == it - 1:
            for v in bm.verts:
                q = tree.find_nearest(v.co)
                if q[0] is not None: v.co = q[0]
    # drop stray islands
    seen = set(); best = []
    for v in bm.verts:
        if v in seen: continue
        st = [v]; seen.add(v); isl = []
        while st:
            x = st.pop(); isl.append(x)
            for e in x.link_edges:
                o = e.other_vert(x)
                if o not in seen: seen.add(o); st.append(o)
        if len(isl) > len(best): best = isl
    bs = set(best); bmesh.ops.delete(bm, geom=[v for v in bm.verts if v not in bs], context='VERTS')
def trim(bm, f):
    """Remove everything where f(P) > 0, cutting cleanly along f = 0."""
    bm.verts.ensure_lookup_table(); P = np.array([v.co for v in bm.verts]); d = f(P); d[np.abs(d) < 8e-4] = 0; val = {v: float(x) for v, x in zip(bm.verts, d)}
    for e in list(bm.edges):
        a, b = e.verts; x, y = val[a], val[b]
        if x * y < 0: t = x / (x - y); ne, nv = bmesh.utils.edge_split(e, a, t); val[nv] = 0.0
    for fc in list(bm.faces):
        z = [v for v in fc.verts if val[v] == 0]
        if len(z) >= 2 and any(val[v] > 0 for v in fc.verts) and any(val[v] < 0 for v in fc.verts):
            for i in range(len(z)):
                done = False
                for j in range(i + 1, len(z)):
                    if bm.edges.get((z[i], z[j])) is None:
                        try: bmesh.utils.face_split(fc, z[i], z[j]); done = True; break
                        except ValueError: pass
                if done: break
    bmesh.ops.delete(bm, geom=[fc for fc in bm.faces if sum(val[v] for v in fc.verts) > 0], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
def cut(sex, cuts, levels=1, it=30, extend=None):
    """Surface patch of the bodysuit left after the given cuts (functions of position, positive = remove)."""
    V = slim(sex); used = sorted({i for f in TF for i in f}); bm = bmesh.new(); dl = bm.verts.layers.deform.verify(); vs = {}
    for i in used:
        v = bm.verts.new(V[i]); vs[i] = v
        for b in np.nonzero(W[i] > .002)[0]: v[dl][int(b)] = float(W[i, b])
    for f in TF:
        try: bm.faces.new([vs[i] for i in f])
        except ValueError: pass
    m = bpy.data.meshes.new('g'); bm.to_mesh(m); bm.free(); o = bpy.data.objects.new('g', m); bpy.context.scene.collection.objects.link(o)
    for b in BN: o.vertex_groups.new(name=b)
    if levels:
        bpy.context.view_layer.objects.active = o; o.select_set(True); md = o.modifiers.new('s', 'SUBSURF'); md.levels = levels; bpy.ops.object.modifier_apply(modifier='s')
    bm = bmesh.new(); bm.from_mesh(m)
    for c in cuts: trim(bm, c)
    tidy(bm, it)
    if extend: extend(bm)
    bm.to_mesh(m); bm.free(); m.update(); return o
# ---- cut lines
def c_sleeve(sex, L):
    def f(P):
        out = np.full(len(P), -1.0)
        for s, k in (('r', 1), ('l', -1)):
            t, r = arm_t(P, sex, s); on = (P[:, 0] * k > .10) & (t > -.03) & (np.linalg.norm(r, axis=1) < .16); out = np.where(on, np.maximum(out, t - L), out)
        return out
    return f
def c_hem(y, bow=0.0): return lambda P: (y + bow * (P[:, 2] * -4) - P[:, 1]) if True else 0
def armt(P, sex, rad=.12): # metres along whichever arm a point belongs to, else -1
    out = np.full(len(P), -1.0)
    for s, k in (('r', 1), ('l', -1)):
        t, r = arm_t(P, sex, s); on = (P[:, 0] * k > .10) & (np.linalg.norm(r, axis=1) < np.where(t < .12, .09, rad)); out = np.where(on, np.maximum(out, t), out)
    return out
def c_torso_hem(sex, y, bow=0.0):
    return lambda P: np.where((armt(P, sex, .10) > .10) & (P[:, 1] > .93), -1.0, y + bow * np.clip(P[:, 2] * -6, -1, 1) - P[:, 1])
def c_neck(rx=.080, rz=.074, zc=.006, v=0.0, vw=.062):
    """Round neckline; v = depth of a V cut in front, vw = its half width at the collar."""
    def f(P):
        x, y, z = P.T; e = 1 - np.sqrt((x / rx) ** 2 + ((z - zc) / np.where(z < zc, rz * 1.05, rz)) ** 2); e = np.where(y > 1.40, e * rx, -1.0); e = np.maximum(e, np.where(y > 1.40, y - 1.480, -1.0))
        if v: yb = 1.432 - v; k = (np.clip((y - yb) / v, -1, 1) * vw - np.abs(x)) * .8; e = np.maximum(e, np.where((z < .01) & (y > yb - .05), k, -1.0))
        return e
    return f
def c_top(y): return lambda P: P[:, 1] - y
def c_armhole(sex, inset=.0): # sleeveless
    def f(P): return np.where((P[:, 1] > 1.18), np.abs(P[:, 0]) - (SX[sex]['sx'] - .018 - inset - .02 * np.clip((1.36 - P[:, 1]) / .1, 0, 1) * 0), -1.0)
    return f
def drape(o, sex, ease, grow, pin, tight=None, frames=36, bend=.6, stiff=12, gap=.004, gravity=1.0, press=0.0, selfc=True, fat=0.0):
    """ease: starting offset. grow: how much bigger than the body the cloth is cut. pin(P)->0..1 held; tight(P)->0..1 elastic."""
    m = o.data; n = len(m.vertices); P, _ = np_mesh(o); N = np.empty(n * 3, 'f'); m.vertices.foreach_get('normal', N); N = N.reshape(-1, 3)
    e = ease(P) if callable(ease) else np.full(n, ease); rest0 = P.copy(); m.vertices.foreach_set('co', (P + N * e[:, None]).ravel()); m.update()
    b, _u = body_ob(sex, fat); c = b.modifiers.new('c', 'COLLISION'); b.collision.thickness_outer = gap; b.collision.cloth_friction = 6; b.collision.damping = .6
    pg = o.vertex_groups.new(name='PIN'); w = pin(rest0)
    for i in range(n):
        if w[i] > .001: pg.add([i], float(w[i]), 'REPLACE')
    md = o.modifiers.new('cl', 'CLOTH'); s = md.settings; s.quality = 7; s.mass = .25; s.tension_stiffness = s.compression_stiffness = stiff; s.shear_stiffness = stiff * .5; s.bending_stiffness = bend; s.air_damping = 2.5; s.vertex_group_mass = 'PIN'; s.pin_stiffness = 1.0
    s.effector_weights.gravity = gravity; s.shrink_min = -grow
    if press: s.use_pressure = True; s.uniform_pressure_force = press
    if tight is not None:
        tg = o.vertex_groups.new(name='TI'); tw = tight(rest0); s.vertex_group_shrink = 'TI'; s.shrink_max = .06
        for i in range(n): tg.add([i], float(tw[i]), 'REPLACE')
    md.collision_settings.use_collision = True; md.collision_settings.collision_quality = 3; md.collision_settings.distance_min = gap; md.collision_settings.use_self_collision = selfc; md.collision_settings.self_distance_min = .004
    sc = bpy.context.scene; sc.gravity = (0, -9.8, 0); sc.frame_start = 1; sc.frame_end = frames; md.point_cache.frame_end = frames
    for f in range(1, frames + 1): sc.frame_set(f)
    V, Fc = np_mesh(o, True); gw = np.zeros((n, len(BN)))
    for v in m.vertices:
        for g in v.groups:
            if g.group < len(BN): gw[v.index, g.group] = g.weight
    gw /= np.maximum(gw.sum(1, keepdims=True), 1e-6); bpy.data.objects.remove(b); bpy.data.objects.remove(o)
    return dict(V=V, F=Fc, P=rest0, W=gw)

def skirt(y1, flare, step=.026):
    """Grow the lowest boundary loop down to y1, spreading outwards; weights slide towards the thighs."""
    def go(bm):
        dl = bm.verts.layers.deform.verify(); es = [e for e in bm.edges if e.is_boundary and max(v.co.y for v in e.verts) < .95 and abs(e.verts[0].co.x) < .3]; y0 = np.mean([v.co.y for e in es for v in e.verts]); n = int(round((y0 - y1) / step))
        c = Vector((0, 0, .005))
        for k in range(1, n + 1):
            r = bmesh.ops.extrude_edge_only(bm, edges=es)['geom']; vs = [g for g in r if isinstance(g, bmesh.types.BMVert)]; es = [g for g in r if isinstance(g, bmesh.types.BMEdge)]; y = y0 + (y1 - y0) * k / n
            for v in vs:
                d = Vector((v.co.x, 0, v.co.z)) - c; d.normalize(); v.co += d * flare(k / n) * (y0 - y1) / n; v.co.y = y; q = min(1.0, (y0 - y) / .22) * .62; s = min(1, max(0, .5 + v.co.x / .12))
                v[dl].clear(); v[dl][BN.index('hips')] = 1 - q; v[dl][BN.index('th_r')] = q * s + 1e-4; v[dl][BN.index('th_l')] = q * (1 - s) + 1e-4
        bm.normal_update(); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return go
