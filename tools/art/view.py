"""Quick clay previews of meshes with Cycles. render(path, [(verts, faces, colour)], cams)"""
import bpy, numpy as np, math
from mathutils import Vector
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def add(name, V, F, col=(.8, .8, .8), smooth=True, cols=None):
    m = bpy.data.meshes.new(name); V = np.asarray(V); m.from_pydata([(v[0], -v[2] * -1, v[1]) if False else (v[0], v[2], v[1]) for v in V], [], [tuple(int(i) for i in reversed(f)) for f in F]); m.update()
    if smooth: m.polygons.foreach_set('use_smooth', [True] * len(m.polygons))
    o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o)
    a = bpy.data.materials.new(name); a.use_nodes = True; b = a.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Roughness'].default_value = .7
    if cols is not None:
        ca = m.color_attributes.new('c', 'FLOAT_COLOR', 'POINT'); ca.data.foreach_set('color', np.c_[cols, np.ones(len(cols))].astype('f').ravel()); n = a.node_tree.nodes.new('ShaderNodeVertexColor'); n.layer_name = 'c'; a.node_tree.links.new(n.outputs[0], b.inputs['Base Color'])
    m.materials.append(a); return o
def shoot(path, eye, look, res=(500, 800), fov=28, spp=24):
    s = bpy.context.scene; c = bpy.data.cameras.new('c'); c.angle = math.radians(fov); o = bpy.data.objects.new('c', c); s.collection.objects.link(o)
    e, l = Vector((eye[0], eye[2], eye[1])), Vector((look[0], look[2], look[1])); o.location = e; o.rotation_euler = (l - e).to_track_quat('-Z', 'Y').to_euler(); s.camera = o
    if not any(x.type == 'LIGHT' for x in s.objects):
        for r, en in (((.9, .2, .6), 3.2), ((1.2, 0, -2.2), 1.0)):
            L = bpy.data.lights.new('s', 'SUN'); L.energy = en; L.angle = .1; q = bpy.data.objects.new('s', L); q.rotation_euler = r; s.collection.objects.link(q)
        w = bpy.data.worlds.new('w'); s.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.5, .55, .7, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .5
    s.render.engine = 'CYCLES'; s.cycles.samples = spp; s.cycles.use_denoising = False; s.render.resolution_x, s.render.resolution_y = res; s.render.filepath = path; s.view_settings.view_transform = 'Standard'
    bpy.ops.render.render(write_still=True)
