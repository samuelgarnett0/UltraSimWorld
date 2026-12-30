class_name Fronts
extends RefCounted
## What is on the front of the machines standing in a room: the same names, colours and pictures they have once he is at them, and a lit
## sign on top of the ones that want his attention most. One mesh and one material a game.
static var mats := {}; static var shapes := {}
## Which line of the lettering, its colours, where the sign is on the model [middle, width, height, turned] and any screen it has
const SIGN := {pusher = [0, "a8327e", "ffd257", [[Vector3(0, 1.88, .589), 1.34, .17, PI], [Vector3(0, 1.88, -.589), 1.34, .17, 0.0]]], pusher10 = [1, "2468a8", "bfe6ff", [[Vector3(0, 1.88, .589), 1.34, .17, PI], [Vector3(0, 1.88, -.589), 1.34, .17, 0.0]]],
	hoops = [2, "d2552a", "ffd257", [[Vector3(0, 2.32, .140), .96, .27, 0.0]]], punchb = [3, "b8202c", "ffd257", [[Vector3(0, 2.28, .060), .72, .225, 0.0]]], skee = [4, "7a3ab0", "7af0ff", [[Vector3(0, 2.02, .860), .86, .225, 0.0]]],
	dancem = [5, "c02a8a", "7af0ff", [[Vector3(0, 2.10, .240), 1.16, .225, 0.0]], [Vector3(0, 1.45, .250), .90, .60, 0.0]], racer = [6, "d8303c", "ffd257", [[Vector3(0, 1.90, .380), .72, .165, 0.0]], [Vector3(0, 1.42, .48), .68, .50, -8.0]], guitarc = [7, "6a3ac0", "ff9a5a", [[Vector3(0, 1.98, -.040), .96, .185, 0.0]], [Vector3(0, 1.44, -.116), .86, .60, 0.0]],
	shootr = [8, "2f7a44", "ff8a5a", [[Vector3(0, 2.03, .0), 1.0, .205, 0.0]]], whack = [9, "1f86b0", "ffd257", [[Vector3(0, 1.62, .346), 1.0, .30, 0.0]]], claw = [10, "b0408a", "ffd257", [[Vector3(0, 1.88, -.451), .74, .14, 0.0]]],
	airh = [11, "2a5ad0", "ff9a5a", [[Vector3(.319, 1.82, 0), .90, .16, -PI * .5], [Vector3(-.319, 1.82, 0), .90, .16, PI * .5]]], vrpod = [12, "3a5ae0", "6af0d8", [], [Vector3(0, 2.0, .820), .70, .40, 0.0]], quizm = [12, "c43f3c", "ffd257", [[Vector3(0, 1.93, -.059), .60, .145, 0.0]]], changem = [13, "c43f3c", "ffd257", [[Vector3(0, 1.66, -.279), .54, .165, 0.0]]]}
static func over(room: Interior, it: Array, n: int) -> void: ## the name over anything else that takes a coin
	if not SIGN.has(it[0]): return
	if (it[0] as String).begins_with("pusher"): falls(room, it, n)
	var d: Array = SIGN[it[0]]; var k: String = "sign_" + it[0]
	if not mats.has(k): var m := ShaderMaterial.new(); m.shader = Mats.shader("cabscreen"); mats[k] = m; m.set_shader_parameter("mode", 3); m.set_shader_parameter("line", float(d[0])); m.set_shader_parameter("hue", Color(d[1])); m.set_shader_parameter("two", Color(d[2])); m.set_shader_parameter("logo", load("res://assets/slots/signs.png")); m.set_shader_parameter("seed", d[0] * 2.3)
	if not shapes.has(k):
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in d[3]: _quad(s, Transform3D(Basis(Vector3.UP, q[3]), q[0]), q[1], q[2], 1.0)
		if d.size() > 4: var q: Array = d[4]; _quad(s, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(q[3])), q[0]) * Transform3D(Basis(), Vector3(0, 0, -.095 if q[3] != 0.0 else 0.0)), q[1], q[2], 0.0)
		shapes[k] = s.commit()
	var mi := MeshInstance3D.new(); mi.mesh = shapes[k]; mi.material_override = mats[k]; mi.transform = Plan.xf(it[1], it[2], it[3]); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_instance_shader_parameter("who", float(n)); room.add_child(mi)
static func _mat(k: String) -> ShaderMaterial:
	if mats.has(k): return mats[k]
	var m := ShaderMaterial.new(); m.shader = Mats.shader("cabscreen"); mats[k] = m; m.set_shader_parameter("seed", float(hash(k) % 1000) * .137)
	if k in Retro.ALL:
		m.set_shader_parameter("mode", 2); m.set_shader_parameter("hue", Color(Retro.HUE[k][0])); m.set_shader_parameter("bg", load("res://assets/slots/signs.png")); m.set_shader_parameter("line", 14.0 + ["chomp", "crates", "squad", "bat", "wall", "conger"].find(k)); m.set_shader_parameter("logo", load("res://assets/retro/%s_a.png" % k)); m.set_shader_parameter("tube_b", load("res://assets/retro/%s_%s.png" % [k, "b" if ResourceLoader.exists("res://assets/retro/%s_b.png" % k) else "a"])); return m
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
## A coin pusher across the room: painted glass, strips of lights, and the coins themselves, the same ones he plays with.
static func falls(room: Interior, it: Array, n: int) -> void:
	var silver: bool = it[0] == "pusher10"; var hue := Color("1c5f86") if silver else Color("8d2c74"); var two := Color("d8ecff") if silver else Color("ffd25a"); var xf := Plan.xf(it[1], it[2], it[3]); var up := Vector3.UP
	for q: Array in [[0, "glass", 1.37 / .80, [[Vector3(0, 1.335, .312), 1.37, .80, 0.0], [Vector3(0, 1.335, .368), 1.37, .80, PI]]], [3, "side", 1.0, [[Vector3(0, .40, -.5525), 1.47, .76, 0.0], [Vector3(0, .40, .5525), 1.47, .76, PI], [Vector3(.7525, .40, 0), 1.07, .76, -PI * .5], [Vector3(-.7525, .40, 0), 1.07, .76, PI * .5], [Vector3(.7825, 1.88, 0), 1.13, .22, -PI * .5], [Vector3(-.7825, 1.88, 0), 1.13, .22, PI * .5]]], [2, "lights", 44.0, [[Vector3(0, .83, -.5925), 1.55, .034, 0.0], [Vector3(0, .975, -.1025), 1.34, .032, 0.0], [Vector3(0, .83, .5925), 1.55, .034, PI]]]]:
		var k := "falls_%s_%s" % [q[1], silver]
		if not mats.has(k): var m := ShaderMaterial.new(); m.shader = Mats.shader("falls"); m.set_shader_parameter("part", q[0]); m.set_shader_parameter("aspect", q[2]); m.set_shader_parameter("a", hue); m.set_shader_parameter("b", two); mats[k] = m
		if not shapes.has(k):
			var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); for e in q[3]: _quad(s, Transform3D(Basis(up, e[3]), e[0]), e[1], e[2], 0.0)
			shapes[k] = s.commit()
		var mi := MeshInstance3D.new(); mi.mesh = shapes[k]; mi.material_override = mats[k]; mi.transform = xf; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; room.add_child(mi)
	var ck := "coins_%s" % silver
	if not mats.has(ck): var m := ShaderMaterial.new(); m.shader = Mats.shader("coin"); m.set_shader_parameter("face", load("res://assets/slots/coins.png")); m.set_shader_parameter("glow", hue); mats[ck] = m; if silver: m.set_shader_parameter("base", Color("b9c3cd")); m.set_shader_parameter("tail", 2.0); m.set_shader_parameter("mill", 1.0)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; if not shapes.has("disc"): shapes.disc = Pusher.disc()
	mm.mesh = shapes.disc; mm.instance_count = 150; var r := RandomNumberGenerator.new(); r.seed = n * 7 + 3
	for i in 150:
		var top := i >= 116; var l := (i * 3) / 116 if not top else (i - 116) / 24; var p := Vector3(r.randf_range(-.64, .64), (1.031 if top else .921) + l * .0085 + .004, r.randf_range(-.06, .26) if top else r.randf_range(-.49, -.14))
		var b := Basis(up, r.randf() * TAU) * Basis(Vector3.RIGHT, r.randf_range(-.12, .12) * float(l > 0)); mm.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * .82), p)); mm.set_instance_custom_data(i, Color(r.randf(), float(r.randf() > .5), .80 + .10 * mini(l, 2), 0))
	var cn := MultiMeshInstance3D.new(); cn.multimesh = mm; cn.material_override = mats[ck]; cn.transform = xf; cn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; room.add_child(cn)
