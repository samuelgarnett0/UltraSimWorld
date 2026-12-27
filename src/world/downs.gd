class_name Downs extends RefCounted
## The hills beyond the edge of town: shape, and the trees that break the skyline. The paint is in downs.gdshader.
const H := [[-640, -560, 440, 88], [-250, -790, 480, 102], [150, -720, 350, 70], [-770, -120, 350, 88], [-750, 330, 380, 76]] # x, z, across, high
static var _n: FastNoiseLite
static func at(h: Array, x: float, z: float) -> float:
	if _n == null: _n = FastNoiseLite.new(); _n.seed = 11; _n.frequency = .0062; _n.fractal_octaves = 3
	var r := Vector2((x - h[0]) / h[2], (z - h[1]) / (h[2] * .72)).length(); if r >= 1.0: return -8.0
	var k := pow(.5 + .5 * cos(PI * r), .66); return k * h[3] * (1.0 + .24 * _n.get_noise_2d(x, z)) - 8.0 + 4.0 * k * (1.0 - k) * 4.0 * _n.get_noise_2d(x * 2.3 + 90.0, z * 2.3)
static func build(to: Node3D) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var R := 22; var S := 56; var n := 0
	for h: Array in H:
		for i in R + 1:
			for j in S:
				var r := pow(float(i) / R, .85); var a := TAU * j / S; var x: float = h[0] + cos(a) * r * h[2]; var z: float = h[1] + sin(a) * r * h[2] * .72; st.add_vertex(Vector3(x, at(h, x, z), z))
		for i in R:
			for j in S: var a := n + i * S + j; var b := n + i * S + (j + 1) % S; for q: int in [a, a + S, b, b, a + S, b + S]: st.add_index(q)
		n += (R + 1) * S
	st.generate_normals(); var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = Mats.named("downs"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(m)
	var r := RandomNumberGenerator.new(); r.seed = 88; var xs: Array[Transform3D] = []; var cs := []
	for q in 74: # copses, mostly on the side the town can see
		var h: Array = H[q % 5]; var a := r.randf() * TAU; var d := sqrt(r.randf()) * .74; var c := Vector2(h[0] + cos(a) * d * h[2], h[1] + sin(a) * d * h[2] * .72); var line := r.randf() < .5; var way := Vector2.from_angle(r.randf() * TAU)
		for e in r.randi_range(4, 9):
			var p := c + (way * e * r.randf_range(7.0, 10.0) if line else Vector2(r.randf_range(-16, 16), r.randf_range(-12, 12))); var y := -8.0
			for g: Array in H: y = maxf(y, at(g, p.x, p.y))
			if y < 4.0: continue
			var s := r.randf_range(3.4, 6.4); xs.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis.from_scale(Vector3(s, s * r.randf_range(.85, 1.15), s)), Vector3(p.x, y + s * .50, p.y))); cs.append(Color(.20, .36, .20).lerp(Color(.33, .50, .24), r.randf()))
	var ball := SphereMesh.new(); ball.radius = 1.0; ball.height = 1.7; ball.radial_segments = 7; ball.rings = 4; ball.material = Mats.named("downs_tree")
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = ball; mm.instance_count = xs.size()
	for i in xs.size(): mm.set_instance_transform(i, xs[i]); mm.set_instance_color(i, cs[i])
	var t := MultiMeshInstance3D.new(); t.multimesh = mm; t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(t)
static func air(c: Color, thick: float) -> void:
	for k in ["downs", "downs_tree"]: Mats.named(k).set_shader_parameter("haze", Color(c.r, c.g, c.b, clampf(thick, 0.0, .97)))
