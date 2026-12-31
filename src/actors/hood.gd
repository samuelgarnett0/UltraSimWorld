class_name Hood
extends RefCounted
## A coat's hood, up, to the user's four-view drawing: a soft teardrop, widest by the jaw, drawn in at the nape and sewn on where the jacket's collar is. The edge leans back from the brow to the chin.
## Seams, piping and folds are drawn by hood.gdshader; hair is squeezed in under it by hero_hair.gdshader, from table()
const C := Vector3(0, 1.640, .012) # the middle of the head
const TOP := .172; const RINGS := 44; const ROUND := 56; const SEW := 1.464 # the height it's sewn on at
const MID := .035 # the middle of the hood, front to back
const NECK := [.092, .094, .097, .101, .108, .114, .116, .117, .115, .109, .103, .097, .093] # how far out it is there, every 15 degrees from the front (t_neckline)
# height from the middle of the head, and there: half the width; how far back; how far forward where it's shut at the front
const WIDE := [[-.19, .098], [-.165, .099], [-.140, .104], [-.120, .117], [-.095, .1330], [-.065, .1405], [-.035, .1405], [0.0, .1360], [.040, .1265], [.075, .1130], [.105, .0960], [.130, .0760], [.150, .0545], [.164, .0320], [.170, .0160], [.172, .0005]]
const BACK := [[-.19, .070], [-.165, .072], [-.140, .080], [-.115, .100], [-.085, .1200], [-.050, .1300], [0.0, .1310], [.040, .1240], [.080, .1080], [.110, .0930], [.135, .0730], [.153, .0530], [.165, .0320], [.170, .0170], [.172, .0005]]
const FORE := [[.112, .1500], [.119, .1420], [.130, .1230], [.142, .1010], [.154, .0740], [.165, .0420], [.170, .0200], [.172, .0005]]
static var _m := {}
static func _on(T: Array, u: float) -> float:
	if u <= T[0][0]: return T[0][1]
	for i in T.size() - 1:
		if u <= T[i + 1][0]:
			var p: Array = T[maxi(i - 1, 0)]; var q: Array = T[i]; var r: Array = T[i + 1]; var s: Array = T[mini(i + 2, T.size() - 1)]
			return lerpf(lerpf(q[1], r[1], (u - q[0]) / (r[0] - q[0])), cubic_interpolate_in_time(q[1], r[1], p[1], s[1], (u - q[0]) / (r[0] - q[0]), r[0] - q[0], p[0] - q[0], s[0] - q[0]), 1.0 if i > 0 and i < T.size() - 2 else 0.0)
	return T[-1][1]
static func edge(u: float) -> float: return lerpf(-.106 + (.108 - maxf(u, -.105)) * .50, -.050, smoothstep(-.105, -.165, u)) ## how far forward the edge is at a height
static func gape(u: float) -> float: ## how wide it's open there, 0 to 180 degrees round from the front
	if u >= .119: return 0.0
	if u > .02: return deg_to_rad(53.0) * sqrt(maxf(0.0, 1.0 - pow((u - .02) / .099, 2.2)))
	return deg_to_rad(lerpf(lerpf(53.0, 58.0, smoothstep(.02, -.06, u)), 47.0, smoothstep(-.07, -.165, u)))
static func _fore(u: float) -> float: return _on(FORE, u) if u >= .112 else (MID - edge(u)) / cos(gape(u))
static func table() -> PackedVector4Array: ## for the hair: every 2 cm up from -.14: half the width, how far back, where the edge is, how wide it's open there
	var t := PackedVector4Array(); for i in 17: var u := -.14 + .02 * i; t.append(Vector4(_on(WIDE, u), _on(BACK, u), edge(minf(u, .118)), sin(gape(u)) * _on(WIDE, u)))
	return t
static func _at(y: float, a: float, sex: int, out := 0.0) -> Vector3:
	var u := maxf(y, SEW) - C.y; var c := cos(a); var aa := absf(wrapf(a, -PI, PI)); var bk := smoothstep(1.3, 2.4, aa); var fit := .97 if sex == 1 else 1.0
	var ro := out + bk * .0035 * sin((u + .165) * 150.0 + aa * 2.0) * smoothstep(-.165, -.15, u) * (1.0 - smoothstep(-.120, -.095, u)) # gathers at the nape
	var p := Vector3(sin(a) * (_on(WIDE, u) * fit + ro), y, MID - c * ((_fore(u) if c > 0.0 else _on(BACK, u)) + ro))
	var k := pow(clampf(1.0 - (y - SEW) / .046, 0.0, 1.0), 1.6)
	if k > 0.0: # sits on the shoulders
		var i := rad_to_deg(aa) / 15.0; var j := mini(int(i), 11); var q: float = lerpf(NECK[j], NECK[j + 1], i - j) * (.955 if sex == 1 else 1.0) + .0015 + out - (.016 if y < SEW - .004 else 0.0); p = p.lerp(Vector3(sin(a) * q, y, C.z - c * q), k)
	p.y += .019 * exp(-pow((aa - 1.6) / .6, 2.0)) * (1.0 - smoothstep(SEW, 1.55, y)); return p # up over the shoulders
static func mesh(ix: Dictionary, sex: int) -> ArrayMesh:
	if _m.has(sex): return _m[sex]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var hd: int = ix["head"]; var nk: int = ix.get("neck", hd); var ch: int = ix.get("chest", nk)
	var put := func(p: Vector3, col: Color) -> void:
		var k := smoothstep(1.490, 1.570, p.y); var e := 1.0 - smoothstep(1.458, 1.505, p.y); st.set_bones(PackedInt32Array([hd, nk, ch, 0])); st.set_weights(PackedFloat32Array([k, (1.0 - k) * (1.0 - e), (1.0 - k) * e, 0])); st.set_color(col); st.set_uv(Vector2(p.x, p.y)); st.set_uv2(Vector2(p.z, atan2(absf(p.x), -(p.z - C.z)))); st.add_vertex(p)
	var body := Color(1, 1, 1); var pipe := Color(1, 1, 1, 0); var ys := []; for i in RINGS + 1: ys.append(lerpf(1.452, C.y + TOP * .9995, sin(i / float(RINGS) * PI * .5) * .55 + i / float(RINGS) * .45))
	for i in RINGS:
		var o0: float = gape(ys[i] - C.y); var o1: float = gape(ys[i + 1] - C.y)
		for j in ROUND:
			var a0 := lerpf(o0, TAU - o0, j / float(ROUND)); var a1 := lerpf(o0, TAU - o0, (j + 1) / float(ROUND)); var b0 := lerpf(o1, TAU - o1, j / float(ROUND)); var b1 := lerpf(o1, TAU - o1, (j + 1) / float(ROUND))
			var P: Vector3 = _at(ys[i], a0, sex); var Q: Vector3 = _at(ys[i], a1, sex); var R: Vector3 = _at(ys[i + 1], b0, sex); var S: Vector3 = _at(ys[i + 1], b1, sex)
			for v: Vector3 in [P, Q, R, R, Q, S]: put.call(v, body)
	# the rolled edge: up one side of the face, over the brow and down the other
	var line := []; for i in RINGS + 1: if gape(ys[i] - C.y) > .02: line.append(_at(ys[i], gape(ys[i] - C.y), sex, .001))
	var left := []; for p: Vector3 in line: left.append(Vector3(-p.x, p.y, p.z))
	left.reverse(); line.append(_at(C.y + .119, 0.0, sex, .001)); line.append_array(left); const N := 6
	for i in line.size() - 1:
		var t0: Vector3 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized(); var t1: Vector3 = (line[mini(i + 2, line.size() - 1)] - line[i]).normalized()
		for j in N:
			var ring := func(p: Vector3, t: Vector3, a: float) -> Vector3:
				var o := (p - Vector3(0, p.y * .6 + C.y * .4, C.z)); o = (o - t * o.dot(t)).normalized(); return p + (o * cos(a) + t.cross(o) * sin(a)) * lerpf(.0015, .0066, smoothstep(1.518, 1.532, p.y))
			var A: Vector3 = ring.call(line[i], t0, TAU * j / N); var B: Vector3 = ring.call(line[i], t0, TAU * (j + 1) / N); var c: Vector3 = ring.call(line[i + 1], t1, TAU * j / N); var D: Vector3 = ring.call(line[i + 1], t1, TAU * (j + 1) / N)
			for v: Vector3 in [A, c, B, B, c, D]: put.call(v, pipe if line[i].y > 1.526 else body)
	st.index(); st.generate_normals(); var m := st.commit(); _m[sex] = m; return m
