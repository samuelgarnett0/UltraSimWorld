class_name MK
extends RefCounted
## Mesh kit: accumulates coloured geometry (optionally skinned) and commits it as one ArrayMesh.

var V := PackedVector3Array()
var N := PackedVector3Array()
var C := PackedColorArray()
var U := PackedVector2Array()
var U2 := PackedVector2Array()
var B := PackedInt32Array()
var W := PackedFloat32Array()
var I := PackedInt32Array()
var skinned := false
var R := PackedInt32Array() # while a town is laid out: which building each point belongs to, -1 if it lies on the ground, -2 and below if it lies on the ground but in line with a building
static var laying := false; static var rid := -1; static var stands: Array[Transform3D] = []
static var rise := NAN: # everything from now on goes up by this much, in one piece
	set(v): rise = v; rid = -1 if is_nan(v) else hold(Transform3D(Basis(), Vector3(0, v, 0)))
static func hold(xf: Transform3D) -> int: stands.append(xf); return stands.size() - 1
## ...and is carried to its place on the ground as one, from the middle of its front
static func seat(pos: Vector3, out: Vector3) -> void: var h := rise; stands[rid] = Transform3D(Basis(), Vector3(0, h, 0)) * Bend.frame(pos, out)
var bone := 0
var kind := 0.0
var noline := 0.0
var xf := Transform3D.IDENTITY
var metres := false # boxes get UVs in metres, for tiling surfaces

func _init(skin := false) -> void:
	skinned = skin

func vert(p: Vector3, n: Vector3, c: Color, uv := Vector2.ZERO, b := -1, b2 := -1, w := 1.0) -> int:
	V.append(xf * p)
	if laying: R.append(rid)
	N.append((xf.basis * n).normalized())
	C.append(c.srgb_to_linear())
	U.append(uv)
	U2.append(Vector2(kind, noline))
	if skinned:
		if b < 0: b = bone
		if b2 < 0: b2 = b
		B.append_array([b, b2, 0, 0])
		W.append_array([w, 1.0 - w, 0.0, 0.0])
	return V.size() - 1

## a,b,c,d counter-clockwise seen from outside.
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, uvs := [], n := Vector3.ZERO) -> void:
	if n == Vector3.ZERO:
		n = (b - a).cross(c - a)
		if n.length_squared() < 1e-12: n = (c - a).cross(d - a)
	var u0 := Vector2(0, 1); var u1 := Vector2(1, 1); var u2 := Vector2(1, 0); var u3 := Vector2(0, 0)
	if uvs.size() == 4:
		u0 = uvs[0]; u1 = uvs[1]; u2 = uvs[2]; u3 = uvs[3]
	var i := vert(a, n, col, u0); vert(b, n, col, u1); vert(c, n, col, u2); vert(d, n, col, u3)
	I.append_array([i, i + 2, i + 1, i, i + 3, i + 2])

func tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a)
	var i := vert(a, n, col); vert(b, n, col); vert(c, n, col)
	I.append_array([i, i + 2, i + 1])

## Box with optional top taper (x,z scale) and corner-smoothed normals for clean outlines.
func box(c: Vector3, s: Vector3, col: Color, taper := Vector2.ONE, top := Color(0, 0, 0, 0), shift := Vector2.ZERO) -> void:
	var h := s * 0.5
	var p := []
	for i in 8:
		var t := i >= 4
		var sx := (1.0 if (i & 1) else -1.0) * h.x * (taper.x if t else 1.0) + (shift.x if t else 0.0)
		var sz := (1.0 if (i & 2) else -1.0) * h.z * (taper.y if t else 1.0) + (shift.y if t else 0.0)
		p.append(c + Vector3(sx, h.y if t else -h.y, sz))
	var tc := top if top.a > 0.0 else col
	var ux := []; var uz := []; var uy := []
	if metres:
		var fu := func(a: float, b: float) -> Array: return [Vector2(0, 0), Vector2(a, 0), Vector2(a, b), Vector2(0, b)]
		ux = fu.call(s.x, s.y); uz = fu.call(s.z, s.y); uy = fu.call(s.x, s.z)
	quad(p[2], p[3], p[7], p[6], col, ux)
	quad(p[1], p[0], p[4], p[5], col, ux)
	quad(p[3], p[1], p[5], p[7], col, uz)
	quad(p[0], p[2], p[6], p[4], col, uz)
	quad(p[6], p[7], p[5], p[4], tc, uy)
	quad(p[0], p[1], p[3], p[2], col, uy)

func cyl(a: Vector3, b: Vector3, r0: float, r1: float, n: int, col: Color, caps := true) -> void:
	var ax := (b - a).normalized()
	var u := ax.cross(Vector3.UP if absf(ax.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := u.cross(ax).normalized()
	for i in n:
		var t0 := TAU * i / n
		var t1 := TAU * (i + 1) / n
		var d0 := u * cos(t0) + v * sin(t0)
		var d1 := u * cos(t1) + v * sin(t1)
		var k := vert(a + d0 * r0, d0, col); vert(a + d1 * r0, d1, col); vert(b + d1 * r1, d1, col); vert(b + d0 * r1, d0, col)
		if (d0.cross(d1)).dot(ax) > 0.0:
			I.append_array([k, k + 2, k + 1, k, k + 3, k + 2])
		else:
			I.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
		if caps:
			tri_out(b, b + d0 * r1, b + d1 * r1, ax, col)
			tri_out(a, a + d0 * r0, a + d1 * r0, -ax, col)

func tri_out(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0: tri(a, b, c, col)
	else: tri(a, c, b, col)

func ball(c: Vector3, r: Vector3, col: Color, n := 10, m := 7) -> void: ## round all the way over, poles and all
	var i0 := V.size(); r = r.max(Vector3.ONE * .0002)
	for i in m + 1:
		var a := PI * i / m; var y := -cos(a); var q := sin(a) if i > 0 and i < m else 0.0
		for j in n + 1:
			var e := TAU * j / n; var d := Vector3(cos(e) * q, y, sin(e) * q); vert(c + d * r, d / r, col, Vector2(float(j) / n, 1.0 - float(i) / m))
	for i in m: for j in n:
		var k := i0 + i * (n + 1) + j; var u := k + n + 1
		if i > 0: I.append_array([k, k + 1, u])
		if i < m - 1: I.append_array([k + 1, u + 1, u])

## rings: [{c, rx, rz, e(superellipse), b, b2, w, u, v}] ; colf(ring, seg)->Color, null alpha skips quad.
func loft(rings: Array, n: int, colf: Callable, uvf := Callable()) -> void:
	var g := []
	for r in rings:
		var row := PackedVector3Array()
		var ua: Vector3 = r.get("u", Vector3.RIGHT)
		var va: Vector3 = r.get("v", Vector3.BACK)
		var e: float = r.get("e", 1.0)
		for j in n:
			var t := TAU * (j + 0.5) / n
			var ct := cos(t); var st := sin(t)
			var x := signf(ct) * pow(absf(ct), e)
			var z := signf(st) * pow(absf(st), e)
			var rz: float = r.rz
			if st < 0.0: rz = r.get("rf", rz)
			row.append(r.c + ua * (x * r.rx) + va * (z * rz))
		g.append(row)
	var nr := []
	var m := rings.size()
	for i in m:
		var row := PackedVector3Array()
		for j in n:
			var a: Vector3 = g[maxi(i - 1, 0)][j]
			var b: Vector3 = g[mini(i + 1, m - 1)][j]
			var c: Vector3 = g[i][(j + n - 1) % n]
			var d: Vector3 = g[i][(j + 1) % n]
			if (d - c).length_squared() < 1e-7:
				var k := i + 1 if i == 0 else i - 1
				c = g[k][(j + n - 1) % n]; d = g[k][(j + 1) % n]
			var nn := (d - c).cross(b - a)
			if nn.length_squared() < 1e-14: nn = g[i][j] - rings[i].c
			if (d - c).length_squared() < 1e-7: nn = b - a
			nn = nn.normalized()
			var out: Vector3 = g[i][j] - rings[i].c
			if out.length_squared() > 1e-7 and nn.dot(out) < 0.0: nn = -nn
			row.append(nn)
		nr.append(row)
	for i in m - 1:
		var ra: Dictionary = rings[i]
		var rb: Dictionary = rings[i + 1]
		for j in n:
			var col: Color = colf.call(i, j)
			if col.a <= 0.0: continue
			var k := (j + 1) % n
			var pts := [g[i][j], g[i][k], g[i + 1][k], g[i + 1][j]]
			var ns := [nr[i][j], nr[i][k], nr[i + 1][k], nr[i + 1][j]]
			var base := V.size()
			for q in 4:
				var r: Dictionary = ra if q < 2 else rb
				var uv := Vector2.ZERO
				if uvf.is_valid(): uv = uvf.call(pts[q])
				if r.has("bl"):
					vert(pts[q], ns[q], col, uv, r.bl if pts[q].x < r.c.x else r.br, r.b2, r.w)
				else:
					vert(pts[q], ns[q], col, uv, r.get("b", bone), r.get("b2", -1), r.get("w", 1.0))
			var fn: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0])
			if fn.length_squared() < 1e-14: fn = (pts[2] - pts[0]).cross(pts[3] - pts[0])
			if fn.dot(ns[0] + ns[1] + ns[2] + ns[3]) > 0.0:
				I.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
			else:
				I.append_array([base, base + 1, base + 2, base, base + 2, base + 3])

## Tapered curved strand (hair, tails, scarves). pts: control points.
func strand(pts: Array, w0: float, w1: float, flat: float, col: Color, n := 5, out := Vector3.ZERO) -> void:
	var rings := []
	var m := pts.size()
	for i in m:
		var t := float(i) / (m - 1)
		var dir: Vector3 = (pts[mini(i + 1, m - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var o := out if out != Vector3.ZERO else Vector3(pts[i].x, 0, pts[i].z)
		var u := dir.cross(o).normalized()
		if u.length_squared() < 0.5: u = dir.cross(Vector3.RIGHT).normalized()
		var v := u.cross(dir).normalized()
		var w := lerpf(w0, w1, pow(t, 1.6)) * (0.75 + 0.25 * minf(1.0, t * 5.0))
		if i == m - 1: w = maxf(w1 * 0.3, 0.0004)
		rings.append({c = pts[i], rx = w, rz = w * flat, u = u, v = v})
	loft(rings, n, func(_i, _j): return col)

func surface(mesh: ArrayMesh, mat: Material) -> void:
	if V.is_empty(): return
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_COLOR] = C
	a[Mesh.ARRAY_TEX_UV] = U
	a[Mesh.ARRAY_TEX_UV2] = U2
	a[Mesh.ARRAY_INDEX] = I
	if skinned:
		a[Mesh.ARRAY_BONES] = B
		a[Mesh.ARRAY_WEIGHTS] = W
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mesh.surface_set_material(mesh.get_surface_count() - 1, mat)

func commit(mat: Material) -> ArrayMesh:
	var m := ArrayMesh.new()
	surface(m, mat)
	return m
