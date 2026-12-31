class_name Hood
extends RefCounted
## A coat's hood, up. Rings of cloth round the head, open at the face, a rolled edge round the opening, and a skirt that goes down inside the collar.
const C := Vector3(0, 1.640, .012) # the middle of the head
const TOP := .184; const RINGS := 26; const ROUND := 44
static var _m := {}
## Half the width, how far forward and how far back at a height, and how wide the face is open there (0 to 180 degrees round from the front)
static func _ring(y: float, sex: int) -> Array:
	var u := y - C.y; var s := 1.0; var w := .141; var f := .127; var b := .153
	if u > 0.0: s = sqrt(maxf(0.0, 1.0 - pow(u / TOP, 2.3)))
	else: s = lerpf(1.0, .87, smoothstep(0.0, -.115, u)); s = lerpf(s, .90, smoothstep(-.14, -.195, u))
	var open := deg_to_rad(66.0) if u < .02 else deg_to_rad(66.0) * sqrt(maxf(0.0, 1.0 - pow((u - .02) / .112, 2.0)))
	if u < -.07: open = deg_to_rad(lerpf(66.0, 30.0, smoothstep(-.07, -.17, u)))
	return [w * s * (.96 if sex == 1 else 1.0), f * s, b * s * (1.0 + .10 * smoothstep(.02, .13, u)), open]
static func _at(y: float, a: float, sex: int, out := 0.0) -> Vector3:
	var r := _ring(y, sex); var c := cos(a); var z: float = -(r[1] + out) * c if c > 0.0 else -(r[2] + out) * c; var crease := .0022 * sin(a * 9.0 + y * 60.0) * smoothstep(.6, 1.6, absf(a))
	return Vector3(sin(a) * (r[0] + out + crease), y, C.z + z)
static func mesh(ix: Dictionary, sex: int) -> ArrayMesh:
	if _m.has(sex): return _m[sex]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var hd: int = ix["head"]; var nk: int = ix.get("neck", hd)
	var put := func(p: Vector3, col: Color) -> void:
		var k := smoothstep(1.455, 1.545, p.y); st.set_bones(PackedInt32Array([hd, nk, 0, 0])); st.set_weights(PackedFloat32Array([k, 1.0 - k, 0, 0])); st.set_color(col); st.add_vertex(p)
	var body := Color(1, 1, 1); var rim := Color(.80, .80, .84); var ys := []; for i in RINGS + 1: ys.append(lerpf(1.442, C.y + TOP * .9995, pow(i / float(RINGS), .82)))
	for i in RINGS:
		var o0: float = _ring(ys[i], sex)[3]; var o1: float = _ring(ys[i + 1], sex)[3]
		for j in ROUND:
			var a0 := lerpf(o0, TAU - o0, j / float(ROUND)); var a1 := lerpf(o0, TAU - o0, (j + 1) / float(ROUND)); var b0 := lerpf(o1, TAU - o1, j / float(ROUND)); var b1 := lerpf(o1, TAU - o1, (j + 1) / float(ROUND))
			var P: Vector3 = _at(ys[i], a0, sex); var Q: Vector3 = _at(ys[i], a1, sex); var R: Vector3 = _at(ys[i + 1], b0, sex); var S: Vector3 = _at(ys[i + 1], b1, sex)
			for v: Vector3 in [P, Q, R, R, Q, S]: put.call(v, body)
	# the rolled edge: up one side of the face, over the brow and down the other
	var line := []; for i in RINGS + 1: if _ring(ys[i], sex)[3] > .02: line.append(_at(ys[i], _ring(ys[i], sex)[3], sex, .001))
	var left := []; for p: Vector3 in line: left.append(Vector3(-p.x, p.y, p.z))
	left.reverse(); line.append(_at(C.y + .131, 0.0, sex, .001)); line.append_array(left); const N := 6
	for i in line.size() - 1:
		var t0: Vector3 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized(); var t1: Vector3 = (line[mini(i + 2, line.size() - 1)] - line[i]).normalized()
		for j in N:
			var ring := func(p: Vector3, t: Vector3, a: float) -> Vector3:
				var o := (p - Vector3(0, p.y * .6 + C.y * .4, C.z)); o = (o - t * o.dot(t)).normalized(); return p + (o * cos(a) + t.cross(o) * sin(a)) * .0062
			var A: Vector3 = ring.call(line[i], t0, TAU * j / N); var B: Vector3 = ring.call(line[i], t0, TAU * (j + 1) / N); var c: Vector3 = ring.call(line[i + 1], t1, TAU * j / N); var D: Vector3 = ring.call(line[i + 1], t1, TAU * (j + 1) / N)
			for v: Vector3 in [A, c, B, B, c, D]: put.call(v, rim)
	st.index(); st.generate_normals(); var m := st.commit(); _m[sex] = m; return m
