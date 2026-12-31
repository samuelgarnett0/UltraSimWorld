class_name Locks
extends MeshInstance3D
## A head of hair that moves. Loose chains hang from the head and carry the mesh with them; any person with a head bone can wear one.
## Every bead on a chain is a damped spring pulled to where the haircut wants it, tugged by gravity, wind and the head's own movement, kept at a
## fixed distance from the bead above and pushed out of the head, neck and shoulders. Steps are cut to 1/75 s, so it behaves the same at 20 or 120 frames a second.
## To add more (capes, straps, tails): put chains in the file (tools/art/hero/cutpack.py) or fill `balls` / `rods` with other things to bump into.

const DIR := "res://assets/hero/hair/"
static var _kept := {} # the last few haircuts loaded
static var gust := Vector3.ZERO # wind out of doors, set by the weather

var skel: Skeleton3D
var head := 4
var cut := "" # which file is on
var links := 1
var on := true
var give := 1.0 # 0 stiff, 1 as cut, 2 very loose
var shade: MeshInstance3D # throws the shadow
var _rid: RID
var _par := PackedInt32Array() # bead above, -1 for one fixed to the head
var _home := PackedVector3Array() # where the cut wants it, standing at rest
var _len := PackedFloat32Array()
var _w := PackedFloat32Array() # how fast it springs back, radians a second
var _far := PackedFloat32Array() # as far as it may stray
var _pos := PackedVector3Array()
var _vel := PackedVector3Array()
var _bone := PackedInt32Array() # the link that ends at this bead
var _long := PackedByteArray() # part of a long lock: hangs like rope with a little spring in it, rather than being held to a shape
var _bend := PackedFloat32Array() # how much of its own bend it takes back in a second, by how near the root
var _near := [] # per bead: how close it already sits to each thing it can bump into
var _was := Transform3D()
var _hv := Vector3.ZERO
var _fresh := true
var _t := 0.0

## Things to bump into: [bone, from, to, radius] in the body's own standing space.
var rods := [["head", Vector3(0, 1.655, .004), Vector3(0, 1.655, .004), .094], ["head", Vector3(0, 1.585, -.030), Vector3(0, 1.585, -.030), .066], ["chest", Vector3(0, 1.545, .016), Vector3(0, 1.445, .016), .092],
	["chest", Vector3(.060, 1.418, .012), Vector3(.150, 1.392, .012), .058], ["chest", Vector3(-.060, 1.418, .012), Vector3(-.150, 1.392, .012), .058], ["chest", Vector3(0, 1.36, .000), Vector3(0, 1.26, .000), .118]]
var _rb := PackedInt32Array()

static func file(k: String) -> Dictionary:
	if _kept.has(k): return _kept[k]
	var f := FileAccess.open(DIR + k + ".bin", FileAccess.READ)
	if f == null: return {}
	var j: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8()); var raw := f.get_buffer(f.get_length() - f.get_position()).decompress(int(j.raw), FileAccess.COMPRESSION_DEFLATE); var n := int(j.n)
	var at := func(q: String) -> PackedByteArray: return raw.slice(int(j[q][0]), int(j[q][0]) + int(j[q][1]))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = _open(at.call("V"), n, Image.FORMAT_RGBH, Image.FORMAT_RGBF).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = _open(at.call("N"), n, Image.FORMAT_RGBH, Image.FORMAT_RGBF).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = _open(at.call("U"), n, Image.FORMAT_RGH, Image.FORMAT_RGF).to_vector2_array()
	a[Mesh.ARRAY_CUSTOM0] = _open(at.call("C"), n, Image.FORMAT_RGBA8, Image.FORMAT_RGBAF).to_float32_array(); a[Mesh.ARRAY_BONES] = (at.call("B") as PackedByteArray).to_int32_array(); a[Mesh.ARRAY_WEIGHTS] = _open(at.call("W"), n, Image.FORMAT_RGBA8, Image.FORMAT_RGBAF).to_float32_array(); a[Mesh.ARRAY_INDEX] = (at.call("I0") as PackedByteArray).to_int32_array()
	var lods := {}; for i in range(1, int(j.lods)): lods[[.0010, .009, .022][mini(i - 1, 2)]] = (at.call("I%d" % i) as PackedByteArray).to_int32_array()
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var P: PackedInt32Array = (at.call("P") as PackedByteArray).to_int32_array(); var b := []; b.resize(Mesh.ARRAY_MAX); for q in Mesh.ARRAY_INDEX: if a[q] != null: b[q] = Hero.pick(a[q], P)
	b[Mesh.ARRAY_INDEX] = (at.call("Q0") as PackedByteArray).to_int32_array(); lods = {}; for i in range(1, int(j.plays)): lods[[.010, .026][i - 1]] = (at.call("Q%d" % i) as PackedByteArray).to_int32_array()
	var m2 := ArrayMesh.new(); m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b, [], lods, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var s := []; s.resize(Mesh.ARRAY_MAX); var sv: PackedByteArray = at.call("SV"); var sn := sv.size() / 6; s[Mesh.ARRAY_VERTEX] = _open(sv, sn, Image.FORMAT_RGBH, Image.FORMAT_RGBF).to_vector3_array(); s[Mesh.ARRAY_BONES] = (at.call("SB") as PackedByteArray).to_int32_array(); s[Mesh.ARRAY_WEIGHTS] = _open(at.call("SW"), sn, Image.FORMAT_RGBA8, Image.FORMAT_RGBAF).to_float32_array(); s[Mesh.ARRAY_INDEX] = (at.call("SI") as PackedByteArray).to_int32_array()
	var sm := ArrayMesh.new(); sm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s); var fr := ImageTexture.create_from_image(Image.create_from_data(int(j.size), int(j.size), false, Image.FORMAT_L8, at.call("F")))
	var d := {mesh = m, play = m2, cast = sm, fringe = fr, chains = j.chains, links = int(j.links)}
	if _kept.size() > 5: _kept.erase(_kept.keys()[0])
	_kept[k] = d; return d
static func _open(b: PackedByteArray, n: int, from: int, to: int) -> PackedByteArray: # small numbers to full ones, quickly, by way of a picture 1024 wide
	var per := b.size() / n; var h := ceili(n / 1024.0); b.resize(h * 1024 * per); var i := Image.create_from_data(1024, h, false, from, b); i.convert(to); var o := i.get_data(); return o.slice(0, o.size() / (h * 1024) * n)

func _init(s: Skeleton3D, head_bone := 4) -> void:
	name = "H"; skel = s; head = head_bone; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-1.3, -.3, -1.3), Vector3(2.6, 2.7, 2.6))
	shade = MeshInstance3D.new(); shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; shade.visibility_range_end = 42.0; shade.custom_aabb = custom_aabb; add_child(shade)
	for r in rods: _rb.append(s.find_bone(r[0]))
	s.skeleton_updated.connect(_follow); tree_entered.connect(_attach, CONNECT_DEFERRED)
func _notification(w: int) -> void:
	if w == NOTIFICATION_PREDELETE and _rid.is_valid(): RenderingServer.free_rid(_rid)
func _attach() -> void:
	if _rid.is_valid() and is_inside_tree(): RenderingServer.instance_attach_skeleton(get_instance(), _rid); RenderingServer.instance_attach_skeleton(shade.get_instance(), _rid)

func wear(k: String) -> Dictionary:
	var d := file(k)
	if d.is_empty() or cut == k: return d
	cut = k; mesh = d.mesh if fine else d.play; shade.mesh = d.cast; links = maxi(1, d.links)
	if not _rid.is_valid(): _rid = RenderingServer.skeleton_create()
	RenderingServer.skeleton_allocate_data(_rid, links); _par.clear(); _home.clear(); _len.clear(); _w.clear(); _far.clear(); _bone.clear(); _long.clear(); _bend.clear(); _near = []; var b := 1
	for c in d.chains:
		var down := 0.0; var kind: String = c.kind; var all := 0.0
		for i in range(1, c.p.size()): all += Vector3(c.p[i][0], c.p[i][1], c.p[i][2]).distance_to(Vector3(c.p[i - 1][0], c.p[i - 1][1], c.p[i - 1][2]))
		for i in c.p.size():
			var p := Vector3(c.p[i][0], c.p[i][1], c.p[i][2]); _home.append(p); _par.append(_home.size() - 2 if i > 0 else -1); var l := 0.0 if i == 0 else p.distance_to(_home[_home.size() - 2]); down += l; _len.append(l); _bone.append(b if i > 0 else 0); if i > 0: b += 1
			_long.append(1 if all > .16 else 0); _bend.append(lerpf(30.0, 5.5 if kind == "tail" else 7.0, smoothstep(.0, .55, down / maxf(all, .01)))); var L := maxf(down, .02); _w.append(minf(30.0, sqrt(9.8 / L + pow((1.15 if kind == "front" else .95) / L, 2.0))) * (1.25 if kind == "up" else 1.0)); _far.append((.30 if kind == "front" else .42) * L + .22 * L * smoothstep(.10, .30, L)); var nr := PackedFloat32Array()
			for r in rods: nr.append(minf(r[3], _gap(p, r[1], r[2]) - .001))
			_near.append(nr)
	_tou.resize(_home.size()); _down.resize(_home.size()); var rr := RandomNumberGenerator.new(); rr.seed = hash(k); var way := Vector3.ZERO
	for i in _home.size():
		if _par[i] < 0: # every lock has its own idea; one in five sticks up
			var out := Vector3(_home[i].x, 0, _home[i].z + .02).normalized(); var side := out.cross(Vector3.UP); var tuft := rr.randf() < .32; var sw := .50 if _home[i].z < -.03 else .95
			way = side * rr.randf_range(-sw, sw) + out * rr.randf_range(.0, .34) + Vector3(0, rr.randf_range(.70, 1.15) if tuft else rr.randf_range(-.05, .24), 0); _down[i] = 0.0
		else: _down[i] = _down[_par[i]] + _len[i]
		_tou[i] = way * _down[i]
	_settle()
	_pos.resize(_home.size()); _vel.resize(_home.size()); reset(); _attach(); _pose(); return d
## How the hair is today. A slept-on lock keeps its length and its root and lies the wrong way; a wet one hangs straight and close.
var _tou := PackedVector3Array(); var _aim := PackedVector3Array(); var _mess := 0.0; var _wet := 0.0
func today(mess: float, wet: float) -> void:
	if absf(mess - _mess) < .02 and absf(wet - _wet) < .03 and _aim.size() == _home.size(): return
	_mess = mess; _wet = wet; _settle()
func _settle() -> void:
	_aim = _home.duplicate()
	for i in _home.size(): var m := _mess * (1.0 - _wet); var r := _down[i]; _aim[i] = _home[i] + _tou[i] * m + Vector3(-_home[i].x * .10, -.16 * r, -_home[i].z * .06) * _wet * minf(1.0, r * 9.0)
var _down := PackedFloat32Array() # how far along its lock each bead is, metres
func reset() -> void: _fresh = true
var fine := true # every strand up close, fewer a few metres off
func detail(f: bool) -> void:
	fine = f; var d := file(cut); if not d.is_empty(): mesh = d.mesh if f else d.play; _attach()
static func _gap(p: Vector3, a: Vector3, b: Vector3) -> float: return p.distance_to(Geometry3D.get_closest_point_to_segment(p, a, b)) if a != b else p.distance_to(a)

func _follow() -> void:
	if not is_inside_tree() or cut == "" or not is_visible_in_tree(): _fresh = true; return
	step(clampf(get_process_delta_time(), 0.0, .10))

var hood := false
func _headpose() -> Transform3D: return skel.get_bone_global_pose(head) * skel.get_bone_global_rest(head).affine_inverse()
## Sat in something that moves: the hair goes along with it, and only answers to his own head. Whoever sits him there says so every frame.
var _cab: Node3D; var _cab_f := -9; var _cab_was := Transform3D()
func aboard(c: Node3D) -> void:
	if c != _cab or Engine.get_process_frames() - _cab_f > 3: _cab = c; _cab_was = c.global_transform; _fresh = true
	_cab_f = Engine.get_process_frames()
func step(dt: float) -> void:
	var inside := _cab != null and is_instance_valid(_cab) and Engine.get_process_frames() - _cab_f <= 3
	if inside:
		var by := _cab.global_transform * _cab_was.affine_inverse(); _cab_was = _cab.global_transform; _was = by * _was; _hv = by.basis * _hv
		for i in _pos.size(): _pos[i] = by * _pos[i]; _vel[i] = by.basis * _vel[i]
	var g := skel.global_transform; var hd := _headpose(); var now := g * hd; var n := _home.size()
	if _fresh or now.origin.distance_to(_was.origin) > .8 + dt * 40.0 or not on:
		for i in n: _pos[i] = now * _aim[i]; _vel[i] = Vector3.ZERO
		_was = now; _hv = Vector3.ZERO; _fresh = false; _pose(); return
	if dt > .0001 and n > 0:
		_t += dt; var k := maxi(1, ceili(dt * 75.0 - .02)); var h := dt / k; var sc := g.basis.get_scale().y; var pv := now * Vector3(0, 1.62, 0); var hv := (pv - _was * Vector3(0, 1.62, 0)) / dt; hv = _hv.lerp(hv, 1.0 - exp(-dt * 30.0)); _hv = hv
		var tip := (now.basis.orthonormalized() * Vector3(0, -1, 0)); var pull := (Vector3(0, -1, 0) - tip) * 9.8 * .8 # upright, the cut already hangs as it should; only a tilted head adds weight
		var wind := Vector3.ZERO if inside else gust * (.55 + .45 * sin(_t * 1.7) * sin(_t * .63 + 1.0)); var air := hv * .86 + wind; var A := []; var B := []; var fl := sin(_t * 9.0) * .16 * minf(1.0, (hv - wind).length() * .25)
		for i in rods.size(): var bx := g * skel.get_bone_global_pose(_rb[i]) * skel.get_bone_global_rest(_rb[i]).affine_inverse(); A.append(bx * (rods[i][1] as Vector3)); B.append(bx * (rods[i][2] as Vector3))
		var drag := exp(-(5.5 + 3.0 * _wet) * h); var blow := hv * .60 + wind * .7; var fall := Vector3(0, -9.8, 0) * h; var hb := now.basis.orthonormalized()
		for s in k:
			var x := _was.interpolate_with(now, float(s + 1) / k)
			for i in n:
				var to := x * _aim[i]; var p := _par[i]
				if p < 0: _pos[i] = to; continue
				if _long[i]: # a rope of beads: weight, air, and a pull back to the angle it was cut at to the link above
					var o0 := _pos[i]; var pp := _par[p]; var top := _pos[p]; var rest := (_aim[i] - _aim[p]); var want: Vector3 = hb * rest
					if pp >= 0: want = Quaternion((hb * (_aim[p] - _aim[pp])).normalized(), (top - _pos[pp]).normalized()) * want
					var v0 := blow + (_vel[i] + fall - blow) * drag + Vector3(fl, 0, -fl) * h * 5.0; var q0 := o0 + v0 * h; q0 = q0.lerp(top + want * sc, 1.0 - exp(-_bend[i] / maxf(.2, give) * h * (4.0 if pp < 0 else 1.0))); var free := q0; q0 = top + (q0 - top).normalized() * _len[i] * sc; q0 = _turn(q0 - top, want, .55 if pp < 0 else .30) * _len[i] * sc + top; q0 = _out(q0, _near[i], A, B, sc); q0 = top + (q0 - top).normalized() * _len[i] * sc
					_pos[i] = q0; _vel[i] = ((q0 - o0) / h).limit_length(9.0 + hv.length()); if pp >= 0: _vel[p] -= (q0 - free) * (.88 / h) * .5 # the pull of the link below goes back up, or it would whip
					continue
				var w := _w[i] / sqrt(maxf(.2, give)); var v := _vel[i]; var old := _pos[i]; var c := w * .95; v += ((to - old) * w * w + pull) * h; v = air + (v - air) * exp(-c * h) + Vector3(fl, 0, -fl) * h * 9.0; var q := old + v * h
				var off := q - to; var far := _far[i] * sc * give; if off.length_squared() > far * far: q = to + off.normalized() * far
				var P := _pos[p]; q = P + (q - P).normalized() * _len[i] * sc; var nr: PackedFloat32Array = _near[i]
				q = _out(q, nr, A, B, sc)
				_pos[i] = q; _vel[i] = ((q - old) / h).limit_length(14.0)
	_was = now; _pose()
static func _turn(v: Vector3, w: Vector3, most: float) -> Vector3: ## v's direction, brought to within so many radians of w: hair bends, it does not fold
	var a := v.normalized(); var b := w.normalized(); var g := a.angle_to(b)
	return a if g <= most else b.slerp(a, most / g).normalized()
static func _out(q: Vector3, nr: PackedFloat32Array, A: Array, B: Array, sc: float) -> Vector3: ## pushed clear of head, neck, chest and shoulders
	for j in A.size():
		var r := nr[j] * sc
		if r <= .004: continue
		var a: Vector3 = A[j]; var ab: Vector3 = B[j] - a; var u := 0.0 if ab.length_squared() < 1e-7 else clampf((q - a).dot(ab) / ab.length_squared(), 0.0, 1.0); var m := a + ab * u; var e := q - m; var el := e.length()
		if el < r: q = m + (e / el if el > .0001 else Vector3.UP) * r
	return q

## Turn each link from where it was cut to where it is now.
func _pose() -> void:
	if not _rid.is_valid(): return
	var hd := _headpose(); RenderingServer.skeleton_bone_set_transform(_rid, 0, hd); if hood and material_override: (material_override as ShaderMaterial).set_shader_parameter("hood_inv", Projection(hd.affine_inverse())); (material_override as ShaderMaterial).set_shader_parameter("hood_mat", Projection(hd))
	if _fresh:
		for i in range(1, links): RenderingServer.skeleton_bone_set_transform(_rid, i, hd)
		return
	var iv := skel.global_transform.affine_inverse()
	for i in _home.size():
		var p := _par[i]
		if p < 0: continue
		var a := iv * _pos[p]; var d0 := (hd.basis * (_home[i] - _home[p])).normalized(); var d1 := (iv * _pos[i] - a).normalized(); var b := Basis(Quaternion(d0, d1)) * hd.basis if d0.dot(d1) < .99999 else hd.basis; RenderingServer.skeleton_bone_set_transform(_rid, _bone[i], Transform3D(b, a - b * _home[p]))
