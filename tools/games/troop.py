"""Hard Contact's soldiers: 'Low Poly Soldier with Weapons' (CC0, opengameart.org) given a set of clips. python troop.py soldier.blend out_dir     needs bpy"""
import bpy, sys, math; from mathutils import Matrix as M, Vector as V, Euler
src, out = sys.argv[1:3]; bpy.ops.wm.open_mainfile(filepath=src, load_ui=False, use_scripts=False); D = bpy.data.objects; sc = bpy.context.scene; vl = bpy.context.view_layer; PI = math.pi
A = D['Soldier_Male']; me = D['Soldier_Male_Mesh']; aim = D['Aim_Control_Male']; HL = D['Male_IK_HAND.L']; HR = D['Male_IK_HAND.R']; GP = D['Gun_Position_M']; sc.frame_set(10); vl.update()
OA = A.matrix_world.copy(); OAi = OA.inverted(); aim0 = OAi @ aim.matrix_world; hl0 = aim.matrix_world.inverted() @ HL.matrix_world; hr0 = aim.matrix_world.inverted() @ HR.matrix_world; run = A.animation_data.action
rest = {b.name: b.matrix_local.copy() for b in A.data.bones}; T = M.Translation; Rx = lambda a: M.Rotation(a, 4, 'X'); Ry = lambda a: M.Rotation(a, 4, 'Y'); Rz = lambda a: M.Rotation(a, 4, 'Z')
sn = lambda x: math.sin(x * 2 * PI); cs = lambda x: math.cos(x * 2 * PI); mix = lambda a, b, t: a + (b - a) * t; ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(max(0, min(1, (x - a) / (b - a))))
foot = lambda th, st, li: (st * cs(th), li * max(0, -sn(th)), .55 * max(0, -sn(th - .05)) * -1)
def pose(root=M(), hips=(0, 0, 0), tilt=(0, 0, 0), fr=(0, 0, 0), fl=(0, 0, 0), spread=.0, look=(0, 0, 0), gun=(0, 0, 0), arms=None, chest=(0, 0, 0)):
    A.animation_data.action = None
    for p in A.pose.bones: p.matrix_basis = M()
    P = A.pose.bones; P['ROOT'].matrix = root @ rest['ROOT']; vl.update(); P['ABD'].matrix = root @ T(hips) @ T((0, 0, -.7)) @ Euler(tilt).to_matrix().to_4x4() @ T((0, 0, .7)) @ rest['ABD']; vl.update()
    for s, k, x in ((fr, 'IK_FOOT.R', spread), (fl, 'IK_FOOT.L', -spread)): h = rest[k].translation; P[k].matrix = root @ T((x, s[0], s[1])) @ T(h) @ Rx(s[2]) @ T(-h) @ rest[k]
    c = T((0, 0, .5)) @ Euler(chest).to_matrix().to_4x4() @ T((0, 0, -.5)); aim.matrix_world = OA @ root @ T(hips) @ c @ aim0 @ Euler(look).to_matrix().to_4x4(); vl.update()
    HL.matrix_world = aim.matrix_world @ T(gun) @ hl0; HR.matrix_world = aim.matrix_world @ T(gun) @ hr0
    if arms:
        for e, (p, r) in ((HR, arms[0]), (HL, arms[1])): e.matrix_world = OA @ root @ T(hips) @ T(p) @ Euler(r).to_matrix().to_4x4() @ (hr0 if e is HR else hl0).to_quaternion().to_matrix().to_4x4()
    vl.update()
def grab(up=.75): # and the head stays level, whatever the chest is doing
    dg = bpy.context.evaluated_depsgraph_get(); o = A.evaluated_get(dg); g = {p.name: p.matrix.copy() for p in o.pose.bones}; h = g['HEAD']; root = g['ROOT'] @ rest['ROOT'].inverted(); want = (root @ rest['HEAD']).to_quaternion(); q = h.to_quaternion().slerp(want, up)
    g['HEAD'] = T(h.translation) @ q.to_matrix().to_4x4(); g['VISOR'] = g['HEAD'] @ rest['HEAD'].inverted() @ rest['VISOR']; return g
clips = {}
def clip(n, frames, f, loop=True): clips[n] = [(lambda _: grab())(f(i / frames)) for i in range(frames + 1)]
low = dict(look=(-.55, 0, .45), gun=(.05, -.12, -.35))
def gait(p, st, li, bob, lean, hipz, **k): r = foot(p, st, li); l = foot(p + .5, st, li); pose(hips=(0.03 * sn(p), 0, hipz + bob * abs(sn(p + .06))), tilt=(-lean, 0, .16 * cs(p)), fr=r, fl=l, chest=(-lean * .9, 0, -.10 * cs(p)), **k)
def death(p):
    q = ss(.05, .72, p) ** 1.5; b = max(0, 1 - abs(p - .80) / .10) * .05; feet = V((0, -.1, -2.45)); a = (1.50 * q - b); buckle = ss(0, .35, p) * (1 - ss(.45, .8, p)); root = T(feet) @ Rx(a) @ T(-feet) @ T((0, 0, 0)); root = T((0, 0, .28 * q)) @ root
    w = ss(.1, .6, p); P1 = (V((.55, .8, .35)).lerp(V((1.75, -.05, .75)), w), (0, .6 * w, -.6 * w)); P2 = (V((-.15, 1.2, .35)).lerp(V((-1.55, .1, 1.25)), w), (0, 0, .8 * w))
    pose(root=root, hips=(0, -.12 * buckle, -.55 * buckle), tilt=(.25 * buckle, 0, .2 * q), fr=(.45 * buckle + .1 * q, .25 * q * (1 - q) * 4 * .5, 0), fl=(.2 * buckle, .55 * q * (1 - q) * 4 * .5 + .5 * ss(.7, 1, p) * 0, 0), spread=.22 * q, chest=(.35 * buckle, 0, .12 * q), look=(.3 * buckle, 0, 0), arms=(P1, P2))
if True:
    clip('Idle', 40, lambda p: pose(hips=(0, 0, -.10 + .02 * sn(p)), fr=(-.25, 0, 0), fl=(.3, 0, 0), spread=.16, tilt=(0, 0, -.2), chest=(-.05 + .015 * sn(p), 0, -.1), **low))
    clip('Idle_Shoot', 20, lambda p: pose(hips=(0, .05, -.28 + .012 * sn(p)), fr=(-.55, 0, 0), fl=(.45, 0, 0), spread=.16, tilt=(-.10, 0, -.35), chest=(-.10, 0, 0), look=(.01 * sn(p), 0, 0)))
    clip('Run', 18, lambda p: gait(p, .95, .85, .16, .24, -.30, look=(-.60 + .05 * sn(2 * p), 0, .75 + .08 * sn(p)), gun=(0, -.15, -.30)))
    clip('Run_Gun', 20, lambda p: gait(p, .75, .60, .10, .13, -.34, look=(.02 * sn(2 * p), 0, .03 * sn(p))))
    clip('Duck', 14, lambda p: pose(hips=(0, 0, -.1 - 1.05 * ss(0, 1, p)), fr=(-.85 * ss(0, 1, p), 0, -.7 * ss(0, 1, p)), fl=(.55 * ss(0, 1, p), 0, 0), spread=.16, tilt=(-.12, 0, 0), chest=(-.25 * ss(0, 1, p), 0, 0), look=(-.25 * ss(0, 1, p), 0, .2)))
    clip('Jump_Idle', 16, lambda p: pose(hips=(0, 0, 0), fr=(.25, .75, -.35), fl=(-.45, .40, -.65), tilt=(-.15, 0, 0), spread=.12, chest=(-.12, 0, 0), look=(-.18 + .03 * sn(p), 0, .1)))
    clip('Death', 30, death)
soldier = dict(clips); clips = {}
hang = lambda p, r=1.0: ((V((.42, 1.70 + .08 * sn(p), .30 + .12 * sn(p + .1))), (-.15, 0, .1)), (V((-.42, 1.45 + .10 * sn(p + .4), .05 + .14 * sn(p + .5))), (-.25, 0, -.1)))
clip('Idle', 40, lambda p: pose(hips=(.04 * sn(p), 0, -.16), fr=(-.1, 0, 0), fl=(.25, 0, 0), spread=.12, tilt=(-.2, .05 * sn(p), .15), chest=(-.38, .10 * sn(p), .1), arms=((V((.75, .35, -.75 + .03 * sn(p))), (-.9, 0, 0)), (V((-.72, .5, -.6 + .03 * sn(p + .2))), (-.9, 0, 0)))))
clip('Walk', 44, lambda p: pose(hips=(.10 * sn(p), 0, -.22 + .06 * abs(sn(p))), tilt=(-.20, .08 * sn(p), .22 * cs(p)), fr=foot(p, .62, .30), fl=(.40 * cs(p + .5), .07 * max(0, -sn(p + .5)), 0), spread=.10, chest=(-.32, .12 * sn(p), .1), look=(.1, .1 * sn(p), 0), arms=hang(p)))
clip('Run_Arms', 18, lambda p: gait(p, 1.0, .8, .15, .42, -.34, look=(.15, .08 * sn(p), 0), arms=hang(p)))
clip('Idle_Attack', 22, lambda p: pose(hips=(0, .25 * ss(.2, .45, p) * (1 - ss(.6, 1, p)), -.2), fr=(-.45, 0, 0), fl=(.45, 0, 0), spread=.12, tilt=(-.2, 0, .4 * ss(0, .3, p) - .8 * ss(.3, .5, p) + .4 * ss(.6, 1, p)), chest=(-.3, 0, 0), arms=((V((.8, .5, 1.5)).lerp(V((-.35, 1.6, -.1)), ss(.28, .48, p)).lerp(V((.8, .5, 1.5)), ss(.65, 1, p)), (-.2, 0, 0)), (V((-.42, 1.4, .3)), (-.25, 0, 0)))))
clip('Death', 30, death); clip('HitReact', 10, lambda p: pose(hips=(0, -.1 * sn(p / 2), -.2), chest=(.3 * sn(p / 2) - .2, 0, .2 * sn(p / 2)), fr=(-.2, 0, 0), fl=(.3, 0, 0), spread=.12, arms=hang(0)))
zed = clips; pose(); vl.update(); tp = T(GP.matrix_world.translation) @ GP.matrix_world.to_quaternion().to_matrix().to_4x4(); hand = A.matrix_world @ grab()['HAND.R']; toRest = A.matrix_world @ rest['HAND.R'] @ hand.inverted() @ tp
guns = {'Assault_Rifle': 'AK', 'Submachinegun': 'SMG', 'Shotgun': 'Shotgun', 'Sniper_Rifle': 'Sniper'}; keep = [A, me]
for o, n in guns.items(): # welded to the hand
    g = D[o]; g.parent = None; g.animation_data_clear(); g.matrix_world = toRest @ M.Scale(1.38, 4); g.name = n; vl.update(); g.data.transform(A.matrix_world.inverted() @ g.matrix_world); g.parent = A; g.matrix_parent_inverse = M(); g.matrix_basis = M(); vg = g.vertex_groups.new(name='HAND.R'); vg.add(list(range(len(g.data.vertices))), 1.0, 'REPLACE'); g.modifiers.clear(); md = g.modifiers.new('a', 'ARMATURE'); md.object = A; keep.append(g)
for o in list(D):
    if o not in keep: bpy.data.objects.remove(o)
for p in A.pose.bones:
    for c in list(p.constraints): p.constraints.remove(c)
for b in A.data.bones: b.use_deform = True
me.name = 'Body'; A.name = 'Troop'; A.location = (0, 0, 0); order = [b.name for b in A.data.bones]; drop = [n for n in order if n.startswith('IK_')]; k = 1.80 / 4.39
bpy.context.view_layer.objects.active = A; bpy.ops.object.mode_set(mode='EDIT'); [A.data.edit_bones.remove(A.data.edit_bones[n]) for n in drop]; [setattr(b, 'use_connect', False) for b in A.data.edit_bones]; bpy.ops.object.mode_set(mode='OBJECT'); order = [n for n in order if n not in drop]
A.rotation_euler = (0, 0, PI); A.scale = (k, k, k); A.location = (0, 0, 2.5 * k + .082); vl.update(); print('feet', min((me.matrix_world @ v.co).z for v in me.data.vertices))
for i in bpy.data.images: print(i.name, tuple(i.size))
for m in bpy.data.materials: m.use_nodes = True
def write(cl, path):
    for a in list(bpy.data.actions): bpy.data.actions.remove(a)
    A.animation_data_clear(); A.animation_data_create()
    for n, fr in cl.items():
        a = bpy.data.actions.new(n); A.animation_data.action = a
        for i, m in enumerate(fr):
            for q in order:
                p = A.pose.bones[q]; b = p.bone; par = b.parent; loc = m[q] if not par else m[par.name].inverted() @ m[q]; bas = (b.matrix_local if not par else par.matrix_local.inverted() @ b.matrix_local).inverted() @ loc
                p.rotation_mode = 'QUATERNION'; l, r, s = bas.decompose(); pq = p.rotation_quaternion.copy(); r = -r if pq.dot(r) < 0 else r; p.location = l; p.rotation_quaternion = r; p.scale = (1, 1, 1); p.keyframe_insert('rotation_quaternion', frame=i)
                if q in ('ROOT', 'ABD') or l.length > .02: p.keyframe_insert('location', frame=i)
        t = A.animation_data.nla_tracks.new(); t.name = n; st = t.strips.new(n, 0, a); A.animation_data.action = None
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=False, export_materials='EXPORT', export_image_format='NONE', export_yup=True, export_optimize_animation_size=True, export_skins=True, export_apply=False)
write(soldier, out + '/s_troop.glb'); [bpy.data.objects.remove(g) for g in keep[2:]]; write(zed, out + '/s_undead.glb')
