class_name Fronts
extends RefCounted
## What is on the front of the machines standing in a room: the same names, colours and pictures they have once he is at them, and a lit
## sign on top of the ones that want his attention most. One mesh and one material a game.
static var mats := {}; static var shapes := {}
static func _mat(k: String) -> ShaderMaterial:
	if mats.has(k): return mats[k]
	var m := ShaderMaterial.new(); m.shader = Mats.shader("cabscreen"); mats[k] = m; m.set_shader_parameter("seed", float(hash(k) % 1000) * .137)
	if k in Retro.ALL:
		m.set_shader_parameter("mode", 2); m.set_shader_parameter("hue", Color(Retro.HUE[k][0])); m.set_shader_parameter("logo", load("res://assets/retro/%s_a.png" % k)); m.set_shader_parameter("tube_b", load("res://assets/retro/%s_b.png" % k)); return m
	Cab.art(); var d: Dictionary = Digi.GAME[k] if Digi.GAME.has(k) else Slot.M[k]; var l := Marquee.stars(d); var at := PackedInt32Array(); for i in 5: at.append(int(Cab.ix.get(l[i % l.size()], 0)))
	m.set_shader_parameter("mode", 1 if Digi.GAME.has(k) else 0); m.set_shader_parameter("hue", Color(d.hue)); m.set_shader_parameter("cast", at); m.set_shader_parameter("cells", Vector2(Cab.across, Cab.sheet.get_height() / 192)); m.set_shader_parameter("sym", Cab.sheet)
	m.set_shader_parameter("logo", load("res://assets/slots/logo_%s.webp" % k)); m.set_shader_parameter("bg", load("res://assets/slots/bg_%s.webp" % k)); return m
static func _quad(s: SurfaceTool, x: Transform3D, w: float, h: float, v: float) -> void:
	var c := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]; for i in [0, 1, 2, 0, 2, 3]: s.set_uv(Vector2(.5 - c[i].x * .499, v + .5 - c[i].y * .499)); s.set_normal(x.basis * Vector3(0, 0, -1)); s.add_vertex(x * Vector3(c[i].x * w * .5, c[i].y * h * .5, 0))
static func shape(k: String) -> ArrayMesh:
	if shapes.has(k): return shapes[k]
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
	if k == "arcade": _quad(s, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-12.0)), Vector3(0, 1.32, .04)) * Transform3D(Basis(), Vector3(0, 0, -.031)), .53, .43, 0.0); _quad(s, Transform3D(Basis(), Vector3(0, 1.70, -.2225)), .61, .15, 1.0)
	else:
		_quad(s, Transform3D(Basis(), Vector3(0, 1.37, -.139)), .67, .88, 0.0)
		if k == "slot_top": # the box on top, and the sign on its front
			var a := Vector3(-.35, 1.82, -.10); var b := Vector3(.35, 2.08, .02); for q: Array in [[Vector3(0, 1.95, -.112), 0.0, .70, .26], [Vector3(0, 1.95, .02), PI, .70, .26], [Vector3(.35, 1.95, -.046), -PI * .5, .132, .26], [Vector3(-.35, 1.95, -.046), PI * .5, .132, .26]]: _quad(s, Transform3D(Basis(Vector3.UP, q[1]), q[0]), q[2], q[3], 1.0 if q[1] == 0.0 or q[1] == PI else 2.0)
			_quad(s, Transform3D(Basis(Vector3.RIGHT, PI * .5), Vector3(0, b.y, (a.z + b.z) * .5 - .006)), .70, .132, 2.0)
	shapes[k] = s.commit(); return shapes[k]
static func put(room: Interior, it: Array, game: String, n: int) -> void:
	var mi := MeshInstance3D.new(); mi.mesh = shape("arcade" if game in Retro.ALL else ("slot_top" if hash([game, n]) % 5 < 3 else "slot")); mi.material_override = _mat(game); mi.transform = Plan.xf(it[1], it[2], it[3]); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_instance_shader_parameter("who", float(n)); room.add_child(mi)
