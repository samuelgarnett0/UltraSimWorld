class_name Bend
## The town is drawn on squared paper and then bent into shape: this says where each point of the paper ends up on the ground, and which point of the paper is under your feet.
## Made by tools/town/bend.py from the plan in docs/town_map.jpg. Past z 397 (the road to Portland) nothing moves.
const X0 := -762.5; const Z0 := -722.5; const S := 5.0; const NX := 217; const NZ := 226; const END := 397.0
static var f := PackedFloat32Array(); static var g := PackedFloat32Array()
static var live := false # once the town is built, everybody talks about real places and not the paper
static func open() -> void:
	live = false; if not f.is_empty(): return
	var a := FileAccess.get_file_as_bytes("res://assets/town/bend.bin"); var n := NX * NZ * 8; f = a.slice(8, 8 + n).to_float32_array(); g = a.slice(8 + n, 8 + n * 2).to_float32_array()
static func _look(t: PackedFloat32Array, x: float, z: float) -> Vector2:
	if not (absf(x) < 1e5 and absf(z) < 1e5): return Vector2.ZERO
	if z > END or t.is_empty(): return Vector2(x, z)
	var u := clampf((x - X0) / S, 0.0, NX - 1.001); var v := clampf((z - Z0) / S, 0.0, NZ - 1.001); var i := int(u); var j := int(v); u -= i; v -= j; var k := (j * NX + i) * 2; var q := k + NX * 2; var a := (1.0 - u) * (1.0 - v); var b := u * (1.0 - v); var c := (1.0 - u) * v; var d := u * v
	return Vector2(x + t[k] * a + t[k + 2] * b + t[q] * c + t[q + 2] * d, z + t[k + 1] * a + t[k + 3] * b + t[q + 1] * c + t[q + 3] * d)
static func w(x: float, z: float) -> Vector2: return _look(f, x, z) # paper to ground
static func back(x: float, z: float) -> Vector2: return _look(g, x, z) # ground to paper
static func at(p: Vector3) -> Vector3: var q := _look(f, p.x, p.z); return Vector3(q.x, p.y, q.y)
static func un(p: Vector3) -> Vector3: var q := _look(g, p.x, p.z); return Vector3(q.x, p.y, q.y)
## A step in this direction, taken from here, once bent. Longer or shorter than it was by how much the paper is stretched.
static func dir(x: float, z: float, d: Vector3, e := 2.0) -> Vector3:
	if z > END: return d
	var a := _look(f, x - d.x * e, z - d.z * e); var b := _look(f, x + d.x * e, z + d.z * e); return Vector3((b.x - a.x) / (e * 2.0), d.y, (b.y - a.y) / (e * 2.0))
## How far something stood here turns, if it has to stay in line with whatever runs this way
static func yaw(x: float, z: float, along: Vector3) -> float: var d := dir(x, z, along); return angle_difference(atan2(-along.z, along.x), atan2(-d.z, d.x))
## A thing on its own: carried to its place and turned with the street it lines, its own shape untouched
static func stand(xf: Transform3D) -> Transform3D:
	var o := xf.origin; if o.z > END: return xf
	var r := xf.basis.x; r.y = 0.0; if r.length_squared() < 1e-6: r = xf.basis.z; r.y = 0.0
	return Transform3D(Basis(Vector3.UP, yaw(o.x, o.z, r.normalized())) * xf.basis, at(o))
## The one move that carries a whole building, taken from the middle of its front
static func frame(pos: Vector3, out: Vector3) -> Transform3D:
	var side := Vector3(out.z, 0, -out.x); var b := Basis(Vector3.UP, yaw(pos.x, pos.z, side)); var q := at(pos); return Transform3D(b, q - b * pos)
static func wide(pos: Vector3, out: Vector3) -> float: return dir(pos.x, pos.z, Vector3(out.z, 0, -out.x)).length() # how much longer the street is here than on paper
