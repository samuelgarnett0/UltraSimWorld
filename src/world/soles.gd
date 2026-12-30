class_name Soles
extends MultiMeshInstance3D
## The soft dark patch where people meet the ground, so nobody ever looks as if they float. One draw for the whole street.

const MOST := 96
const SH := """shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
void vertex() { vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); v.xyz *= 1.0 - 0.0030; POSITION = PROJECTION_MATRIX * v; } // nearer in depth only: lifted any higher it would lie across bare toes
void fragment() { float r = length(UV * 2.0 - 1.0); ALBEDO = vec3(0.045, 0.055, 0.11); ALPHA = COLOR.a * smoothstep(1.0, 0.0, r); }
"""
var w: World
var _y := 0.0

func setup(ww: World) -> void:
	w = ww; process_priority = 90; var p := PlaneMesh.new(); p.size = Vector2.ONE; var s := Shader.new(); s.code = SH; var m := ShaderMaterial.new(); m.shader = s; m.render_priority = -2; p.material = m
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_colors = true; multimesh.mesh = p; multimesh.instance_count = MOST; multimesh.visible_instance_count = 0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-4000, -400, -4000), Vector3(8000, 800, 8000))

func _process(_d: float) -> void:
	var cam := w.cam; if cam == null or not cam.is_current(): multimesh.visible_instance_count = 0; return
	var c := cam.global_position; var fw := -cam.global_basis.z; var n := 0; var here := get_world_3d()
	for h: Human in Human.all:
		if n > MOST - 3: break
		var g := h.global_position; var to := g - c; var d := to.length(); if d > 34.0 or (d > 3.0 and to.dot(fw) < 0.0) or not h.is_visible_in_tree() or h.get_world_3d() != here: continue
		var ground := g.y; var lift := 0.0
		if w.inside == null: ground = maxf(ground, Town.height(g.x, g.z)) if absf(g.y - Town.height(g.x, g.z)) < .06 else ground
		if h == w.player.h:
			if w.player.car: continue
			if w.player.grounded: _y = g.y
			ground = maxf(_y, Town.height(g.x, g.z)) if w.inside == null and absf(_y - Town.height(g.x, g.z)) < .06 else _y; lift = clampf((g.y - ground) / 1.4, 0.0, 1.0); if g.y < ground - .4: continue
		var up := Vector3.UP; if w.inside == null and d < 18.0: up = Vector3(Town.height(g.x - .4, g.z) - Town.height(g.x + .4, g.z), .8, Town.height(g.x, g.z - .4) - Town.height(g.x, g.z + .4)).normalized(); if up.y < .85: up = Vector3.UP
		var x := h.global_basis.x.slide(up).normalized(); var b := Basis(x, up, x.cross(up)); var a := smoothstep(34.0, 24.0, d) * (1.0 - lift * .7); var k := h.skel
		multimesh.set_instance_transform(n, Transform3D(Basis(b.x * .82, b.y, b.z * .66), Vector3(g.x, ground, g.z) + up * .003)); multimesh.set_instance_color(n, Color(0, 0, 0, a * .46)); n += 1
		if d < 13.0 and lift < .1 and k:
			for q in ["ft_r", "ft_l"]:
				var i := k.find_bone(q); if i < 0: continue
				var f := k.global_transform * k.get_bone_global_pose(i); var p := f.origin; var hi := (p - Vector3(g.x, ground, g.z)).dot(up) - .09; var t := 1.0 - clampf(hi / .16, 0.0, 1.0); if t <= 0.0: continue
				var z := (-f.basis.z).slide(up); if z.length_squared() < .05: continue
				z = z.normalized(); var s := z.cross(up); var at := p - up * (p - Vector3(g.x, ground, g.z)).dot(up) + z * .045 + up * .004
				multimesh.set_instance_transform(n, Transform3D(Basis(s * .34, up, z * .54), at)); multimesh.set_instance_color(n, Color(0, 0, 0, a * .72 * t)); n += 1
	multimesh.visible_instance_count = n
