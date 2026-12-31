class_name Bedding
extends RefCounted
## The mattress and the pillows of a bed at home: made here rather than drawn, so that they give under whoever is on them (src/gfx/bedsoft.gdshaderinc).
const M := { # mattress: middle of it, size, colour. pillows: [x, y, z, how wide, turned, tilted]
	bed_mat = [Vector3(0, .110, .02), Vector3(.96, .21, 1.90), "d9d4c4", [[-.03, .275, .70, .62, 6.0, 12.0]]],
	bed_s = [Vector3(0, .430, 0), Vector3(.96, .22, 1.92), "efece4", [[0.0, .60, .71, .64, 0.0, 13.0]]],
	bed_d = [Vector3(0, .420, 0), Vector3(1.46, .25, 1.92), "efece4", [[-.36, .61, .71, .66, 3.0, 13.0], [.36, .61, .71, .66, -3.0, 13.0]]],
	bed_iron = [Vector3(0, .420, 0), Vector3(1.42, .22, 1.90), "efece4", [[-.35, .595, .70, .64, 3.0, 13.0], [.35, .595, .70, .64, -3.0, 13.0]]],
	bed_k = [Vector3(0, .460, 0), Vector3(1.86, .28, 1.96), "f3f1ea", [[-.45, .675, .71, .74, 2.0, 15.0], [.45, .675, .71, .74, -2.0, 15.0]]],
	bed_four = [Vector3(0, .480, 0), Vector3(1.64, .28, 1.90), "f3f1ea", [[-.40, .69, .70, .70, 2.0, 14.0], [.40, .69, .70, .70, -2.0, 14.0]]]}
const EDGE := .055
static var _mesh := {}; static var _mat := {}
static func of(it: String) -> Array: return M.get(Plan.mesh_of(it), M.bed_d)
static func add(room: Node3D, it: String, x: Transform3D) -> void:
	for i in 2: var mi := MeshInstance3D.new(); mi.mesh = mesh(Plan.mesh_of(it), i); mi.material_override = mat(it, i); mi.transform = x; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin = .3; room.add_child(mi)
## One material for each soft thing, shared by every bed of the kind. i: 0 mattress, 1 pillows, 2 quilt
static func mat(it: String, i: int) -> ShaderMaterial:
	var nm := Plan.mesh_of(it); var k := "%s%d" % [nm, i]; if _mat.has(k): return _mat[k]
	var m := ShaderMaterial.new(); m.shader = Mats.shader("bed"); var o := ShaderMaterial.new(); o.shader = Mats.shader("bed_ink"); o.set_shader_parameter("width", [.0030, .0034, .0035][i]); m.next_pass = o
	for q: ShaderMaterial in [m, o]: q.set_shader_parameter("soft", i); q.set_shader_parameter("bed_top", Quilt.top(it)); q.set_shader_parameter("bed_half", float(Quilt.BED.get(nm, Quilt.BED.bed_d)[1]))
	_mat[k] = m; return m
## Whoever is on it: the rounded sticks he is made of. Nobody: an empty list
static func press(it: String, a: PackedVector4Array, b: PackedVector4Array) -> void:
	for i in 3: var m := mat(it, i); for q: ShaderMaterial in [m, m.next_pass]: q.set_shader_parameter("cap_n", a.size()); if not a.is_empty(): q.set_shader_parameter("cap_a", a); q.set_shader_parameter("cap_b", b)
## Somebody else asleep in it: flat on their back at x, covers up
static func sleeper(it: String, x: float, there: bool) -> void:
	var T := Quilt.top(it); var a := PackedVector4Array(); var b := PackedVector4Array()
	if there: for q in [[Vector3(x, T + .085, -.02), Vector3(x, T + .10, .36), .11, 1.0], [Vector3(x - .15, T + .08, .47), Vector3(x + .15, T + .08, .47), .08, 0.0], [Vector3(x, T + .16, .70), Vector3(x, T + .16, .74), .108, 0.0], [Vector3(x + .09, T + .05, -.05), Vector3(x + .10, T + .04, -.80), .062, 1.0], [Vector3(x - .09, T + .05, -.05), Vector3(x - .10, T + .04, -.80), .062, 1.0], [Vector3(x + .10, T + .05, -.80), Vector3(x + .12, T + .18, -.84), .04, 1.0], [Vector3(x - .10, T + .05, -.80), Vector3(x - .12, T + .18, -.84), .04, 1.0]]:
		a.append(Vector4(q[0].x, q[0].y, q[0].z, q[2])); b.append(Vector4(q[1].x, q[1].y, q[1].z, q[3]))
	press(it, a, b)
static func mesh(nm: String, i: int) -> ArrayMesh:
	var k := "%s%d" % [nm, i]; if _mesh.has(k): return _mesh[k]
	var D: Array = M.get(nm, M.bed_d); var o := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedInt32Array()]
	if i == 0: _box(o, D[0], D[1], Color(D[2]))
	else: for p in D[3]: _pillow(o, p, Color("f1eee6"))
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = o[0]; ar[Mesh.ARRAY_NORMAL] = o[1]; ar[Mesh.ARRAY_COLOR] = o[2]; ar[Mesh.ARRAY_INDEX] = o[3]; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); _mesh[k] = m; return m
static func _cuts(h: float, step: float) -> PackedFloat32Array: ## close together round the edge, evenly over the rest
	var o := PackedFloat32Array([-h, -h + EDGE * .4, -h + EDGE]); var n := maxi(1, ceili((h - EDGE) * 2.0 / step)); for i in range(1, n): o.append(lerpf(-h + EDGE, h - EDGE, float(i) / n))
	o.append_array([h - EDGE, h - EDGE * .4, h]); return o
static func _box(o: Array, c: Vector3, s: Vector3, col: Color) -> void:
	var h := s * .5; var inn := h - Vector3.ONE * EDGE; var xs := _cuts(h.x, .055); var zs := _cuts(h.z, .055); var ys := _cuts(h.y, .05)
	var side := func(us: PackedFloat32Array, vs: PackedFloat32Array, at: Callable, out: Vector3) -> void:
		var b: int = o[0].size()
		for v in vs:
			for u in us:
				var p: Vector3 = at.call(u, v); var q := p.clamp(-inn, inn); var n := (p - q).normalized(); p = q + n * EDGE; o[0].append(c + p); o[1].append(n)
				var pipe := absf(absf(p.y) - (h.y - EDGE * .62)) < .010 and n.y < .9 # the piping round the top and the bottom
				o[2].append(col.darkened(.16) if pipe else (col if n.y > .5 else col.darkened(.05)))
		var w := us.size(); var A: PackedInt32Array = o[3]
		for j in vs.size() - 1: for i in w - 1:
			var k := b + j * w + i; var P: PackedVector3Array = o[0]; var f := (P[k + 1] - P[k]).cross(P[k + w] - P[k]).dot(out) + (P[k + w + 1] - P[k + 1]).cross(P[k + w] - P[k + 1]).dot(out)
			if f < 0.0: A.append_array([k, k + 1, k + w, k + 1, k + w + 1, k + w])
			else: A.append_array([k, k + w, k + 1, k + 1, k + w, k + w + 1])
		o[3] = A
	side.call(xs, zs, func(u, v): return Vector3(u, h.y, v), Vector3.UP)
	for sx: float in [-1.0, 1.0]: side.call(zs, ys, func(u, v): return Vector3(sx * h.x, v, u), Vector3(sx, 0, 0)); side.call(xs, ys, func(u, v): return Vector3(u, v, sx * h.z), Vector3(0, 0, sx))
static func _pillow(o: Array, p: Array, col: Color) -> void: ## stuffed in the middle, thin at the seam, with its corners pulled out
	var X := Transform3D(Basis(Vector3.UP, deg_to_rad(p[4])) * Basis(Vector3.RIGHT, -deg_to_rad(p[5])), Vector3(p[0], p[1], p[2])); var nx := 22; var nz := 16; var hw := Vector2(float(p[3]) * .5, .215)
	var at := func(u: float, v: float, up: float) -> Vector3:
		var t := pow((1.0 - pow(absf(u), 3.0)) * (1.0 - pow(absf(v), 3.0)), .52); return Vector3(u * hw.x * (1.0 - .055 * (1.0 - v * v) * absf(u)), up * .082 * t + .006 * sin(u * 9.0 + v * 4.0) * t, v * hw.y * (1.0 - .07 * (1.0 - u * u) * absf(v)))
	for up: float in [1.0, -1.0]:
		var b: int = o[0].size(); var A: PackedInt32Array = o[3]
		for j in nz + 1:
			for i in nx + 1:
				var u := sin((float(i) / nx * 2.0 - 1.0) * PI * .5); var v := sin((float(j) / nz * 2.0 - 1.0) * PI * .5); var e := .02; var q: Vector3 = at.call(u, v, up)
				var n: Vector3 = ((at.call(clampf(u, -1, 1 - e) + e, v, up) - at.call(clampf(u, -1, 1 - e), v, up)) as Vector3).cross(at.call(u, clampf(v, -1, 1 - e) + e, up) - at.call(u, clampf(v, -1, 1 - e), up)) * -up
				o[0].append(X * q); o[1].append((X.basis * n).normalized()); o[2].append(col if up > 0 else col.darkened(.08))
		for j in nz: for i in nx:
			var k := b + j * (nx + 1) + i; if up > 0: A.append_array([k, k + 1, k + nx + 1, k + 1, k + nx + 2, k + nx + 1])
			else: A.append_array([k, k + nx + 1, k + 1, k + 1, k + nx + 1, k + nx + 2])
		o[3] = A
