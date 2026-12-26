class_name Beast
extends Node3D
## One dog or cat. The legs are solved every frame so the feet plant and stay put; pace, posture and mood blend smoothly.
static var _i := {}
static var _base := 0
static var _m := {}
static var _mat: ShaderMaterial
var info := {}; var sk: Skeleton3D; var mi: MeshInstance3D; var lo: MeshInstance3D; var kind := ""; var cat := false; var H := .5; var J: Array[Vector3] = []
var speed := 0.0; var ph := 0.0; var t := randf() * 9.0; var gs := 0.0
# posture, each 0..1, eased towards what is wanted
var w := {sit = 0.0, lie = 0.0, sniff = 0.0, cock = 0.0, scratch = 0.0, groom = 0.0, arch = 0.0, beg = 0.0, low = 0.0, wag = .4, up = .5}; var want := {sit = 0.0, lie = 0.0, sniff = 0.0, cock = 0.0, scratch = 0.0, groom = 0.0, arch = 0.0, beg = 0.0, low = 0.0, wag = .4, up = .5}
var look = null; var hy := 0.0; var hp := 0.0; var bark_t := 0.0; var shake_t := 0.0; var turn := 0.0; var _y0 := 0.0; var ear := 0.0; var ev := 0.0; var air := 0.0; var _q := []

static func _open() -> FileAccess:
	var f := FileAccess.open("res://assets/beast/beasts.bin", FileAccess.READ)
	if _i.is_empty(): var n := f.get_32(); _i = JSON.parse_string(f.get_buffer(n).get_string_from_utf8()); _base = 4 + n
	return f
static func coats(k: String) -> Array: _open(); return _i[k].info.coats
static func mesh(k: String, coat: String, lod: int) -> ArrayMesh:
	var key := "%s/%s/%d" % [k, coat, lod]
	if not _m.has(key):
		var f := _open(); var e: Dictionary = _i[k]; f.seek(_base + int(e.o)); var raw := f.get_buffer(int(e.z)).decompress(int(e.n), FileAccess.COMPRESSION_DEFLATE); var a: Dictionary = e.lods[lod]
		var g := func(n: String) -> PackedByteArray: return raw.slice(int(a[n][0]), int(a[n][0]) + int(a[n][1]))
		var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = g.call("V").to_vector3_array(); r[Mesh.ARRAY_NORMAL] = g.call("N").to_vector3_array(); r[Mesh.ARRAY_BONES] = g.call("B").to_int32_array(); r[Mesh.ARRAY_WEIGHTS] = g.call("W").to_float32_array(); r[Mesh.ARRAY_INDEX] = g.call("I").to_int32_array()
		var cb: PackedByteArray = g.call("C_" + coat); var c := PackedColorArray(); c.resize(cb.size() / 4); for i in c.size(): c[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
		r[Mesh.ARRAY_COLOR] = c; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); _m[key] = m
	return _m[key]

static func make(k: String, coat := "", size := 1.0) -> Beast:
	var b := Beast.new(); b.kind = k; var cs := coats(k); if coat == "": coat = cs.pick_random()
	if _mat == null: _mat = ShaderMaterial.new(); _mat.shader = Mats.shader("beast"); _mat.set_shader_parameter("surf", load("res://assets/town/surf.png"))
	b.info = _i[k].info; b.cat = int(b.info.cat) == 1; b.H = b.info.H; for j in b.info.joints: b.J.append(Vector3(j[0], j[1], j[2]))
	b.sk = Skeleton3D.new(); b.add_child(b.sk); var skin := Skin.new()
	for i in b.J.size():
		b.sk.add_bone("b%d" % i); var p: int = b.info.par[i]; if p >= 0: b.sk.set_bone_parent(i, p)
		b.sk.set_bone_rest(i, Transform3D(Basis(), b.J[i] - (b.J[p] if p >= 0 else Vector3.ZERO))); skin.add_bind(i, Transform3D(Basis(), -b.J[i]))
	b.sk.reset_bone_poses(); b.scale = Vector3.ONE * size
	for l in 2: var q := MeshInstance3D.new(); q.mesh = mesh(k, coat, l); q.skin = skin; q.material_override = _mat; b.sk.add_child(q); q.skeleton = NodePath(".."); if l == 0: b.mi = q; q.visibility_range_end = 14.0
	else: b.lo = q; q.visibility_range_begin = 14.0; q.visibility_range_end = 75.0
	b._q.resize(b.J.size()); b._y0 = 0.0; return b

func pose(d: Dictionary) -> void: for k in want: want[k] = d.get(k, {wag = .35, up = .5}.get(k, 0.0))
func collar() -> Vector3: # where the lead clips on
	var c: Array = info.collar; var q: Dictionary = _q[3] if _q[3] != null else {}; return to_global(q.o + q.g * (Vector3(c[0], c[1], c[2]) - J[3])) if not q.is_empty() else global_position + Vector3(0, H * .8, 0)
func bark() -> void: bark_t = .34
func shake() -> void: shake_t = 1.1
func snap() -> void: for k in w: w[k] = want[k]

const SW := [0.0, .5, .25, .75] # order the feet land in, walking: bl br fl fr
const TR := [0.0, .5, .5, 0.0]
const GA := [0.0, .10, .46, .58]
func _phase(i: int) -> float: return lerpf(lerpf(SW[i] if i < 2 else (SW[i]), TR[i] + (1.0 if i == 3 else 0.0), clampf(gs, 0, 1)), GA[i], clampf(gs - 1.0, 0, 1))

## Moves the body for one frame. v is the real ground speed, so the feet never slide.
static var eye: Camera3D; var _ow := 0.0
func tick(dt: float, v: float) -> void:
	_ow += dt
	if eye and is_instance_valid(eye) and is_inside_tree(): # far away or behind you, it only needs working out now and then
		var far := global_position.distance_squared_to(eye.global_position); var n := 1 if far < 170.0 else (2 if far < 800.0 else 3); if far > 30.0 and not eye.is_position_in_frustum(global_position + Vector3(0, .3, 0)): n = 8
		if n > 1 and (Engine.get_process_frames() + get_index()) % n != 0: return
	dt = minf(_ow, .25); _ow = 0.0
	t += dt; speed = lerpf(speed, v, 1.0 - exp(-dt * 8.0)); var s := scale.x; var V := speed / s; var fr := V * V / (9.8 * H * .85)
	var g := smoothstep(.55, 1.0, fr) + smoothstep(3.2, 5.0, fr); gs = lerpf(gs, g, 1.0 - exp(-dt * 7.0)); var lam := maxf(.55, 2.4 * pow(maxf(fr, .001), .34)) * H * .85; var go := smoothstep(.02, .16, speed); ph = fposmod(ph + V / lam * dt, 1.0)
	for k in w: w[k] = lerpf(w[k], want[k], 1.0 - exp(-dt * (6.0 if not k in ["cock", "beg"] else 5.0)))
	var yr := rotation.y; turn = lerpf(turn, clampf(wrapf(yr - _y0, -PI, PI) / maxf(dt, .001) * .16, -.5, .5), 1.0 - exp(-dt * 6.0)); _y0 = yr
	bark_t = maxf(0, bark_t - dt); shake_t = maxf(0, shake_t - dt); var bk := sin(clampf(bark_t / .34, 0, 1) * PI); var sh := sin(t * 46.0) * smoothstep(0, .25, shake_t) * smoothstep(1.1, .9, shake_t) if shake_t > 0 else 0.0
	var tr := clampf(1.0 - absf(gs - 1.0), 0, 1) * go; var gl := clampf(gs - 1.0, 0, 1) * go; var wk := clampf(1.0 - gs, 0, 1) * go; var a := ph * TAU
	# trunk
	var sit: float = w.sit; var lie: float = w.lie; var duty := lerpf(lerpf(.64, .46, clampf(gs, 0, 1)), .30, clampf(gs - 1, 0, 1)); var br := sin(t * 1.9) * .006 * H * (1.0 - go)
	var fsh := J[2].z - J[0].z; var hipy := J[0].y; var drop: float = maxf(w.low * .28, 0.0)
	var py := H * (.030 * tr * cos(a * 2.0) + .012 * wk * cos(a * 2.0) + .055 * gl * sin(a + .6)) + br; var root := Vector3(0, hipy + py, J[0].z); var pitch := gl * .11 * sin(a + 2.4)
	root.y = lerpf(root.y, H * .34, sit); pitch = lerpf(pitch, asin(clampf((H * .80 - H * .34) / absf(fsh), -.9, .9)) * .92, sit); root.y = lerpf(root.y, H * (.40 if not cat else .38), lie); pitch = lerpf(pitch, .02, lie); root.y -= H * drop; root.z += sit * H * .10 + absf(fsh) * .10 * sit
	root.y -= H * .06 * w.sniff; pitch -= .10 * w.sniff; root.y += H * .10 * w.arch; pitch += w.beg * .5
	var flex: float = gl * .30 * sin(a + 1.0) - .55 * w.arch - .16 * sit; var RB: Basis = Basis(Vector3.UP, sin(a) * .05 * wk) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.BACK, sin(a) * .05 * wk + .20 * w.cock + sh * .20)
	_root(0, RB, root)
	var q1 := Basis(Vector3.UP, turn * .35) * Basis(Vector3.RIGHT, -flex * .5); var q2 := Basis(Vector3.UP, turn * .45) * Basis(Vector3.RIGHT, flex * 1.0) * Basis(Vector3.BACK, sh * .18); _rot(1, q1); _rot(2, q2)
	# head: looks where it wants, bobs with the walk, goes down to sniff
	var ty := turn * .7; var tp := 0.0
	if look != null and is_instance_valid(look):
		var p: Vector3 = to_local((look.global_position if not look is Human else look.global_position) + Vector3(0, 1.35 if look is Player or look is Ped else .3, 0)) - J[4]; ty = clampf(atan2(-p.x, -p.z), -1.25, 1.25); tp = clampf(atan2(p.y, Vector2(p.x, p.z).length()), -.7, .75)
	elif go < .3 and w.sniff < .4: ty += sin(t * .43) * .5 + sin(t * .17 + 2.0) * .3; tp += sin(t * .31) * .10
	hy = lerp_angle(hy, ty, 1.0 - exp(-dt * 6.0)); hp = lerpf(hp, tp, 1.0 - exp(-dt * 6.0)); var bd := RB * q1 * q2; var comp := bd.get_euler().x
	var nod: float = .07 * wk * cos(a * 2.0 + .5) + .05 * tr * cos(a * 2.0) + sin(t * 9.0) * .06 * w.sniff - .12 * bk; var down: float = (-1.25 if not cat else -1.1) * w.sniff - .55 * lie * (0.0 if want.lie < .9 else .0) + .18 * smoothstep(.5, 1.0, w.up) - .25 * gl - .30 * w.low
	_rot(3, Basis(Vector3.UP, hy * .45) * Basis(Vector3.RIGHT, -comp * .75 + down + nod + hp * .4 + w.groom * -.5)); _rot(4, Basis(Vector3.UP, hy * .55 + w.groom * .35) * Basis(Vector3.RIGHT, -comp * .25 - down * .45 + hp * .6 + bk * .35 + w.groom * (-.35 + sin(t * 7.0) * .16)) * Basis(Vector3.BACK, sh * .35 + sin(t * .37) * .06 * (1.0 - go)))
	var pant := (.10 + .07 * sin(t * 15.0)) * (0.0 if cat else clampf(speed * .22 + w.wag * .35 - .10, 0, 1)); _rot(5, Basis(Vector3.RIGHT, -pant - bk * .55 + w.groom * -.08))
	# ears lag behind the head
	var et: float = clampf(-py * 9.0 / H * .05 + gl * .5 + w.arch * .9, -.5, .9); var ed := minf(dt, .04); ev += ((et - ear) * 160.0 - ev * 11.0) * ed; ear = clampf(ear + ev * ed, -1.2, 1.4); for i in 2: var sg := -1.0 if i == 0 else 1.0; _rot(6 + i, Basis(Vector3.RIGHT, ear * .8) * Basis(Vector3.BACK, sg * (ear * .35) + sh * .7 + (maxf(0.0, sin(t * 1.3 + i * 2.0) - .97) * 9.0 if cat else 0.0)))
	# tail
	for i in 3:
		var wg: float = sin(t * (13.0 if not cat else 2.2) - i * (.7 if not cat else 1.0)) * (w.wag * (.42 if not cat else .30)) * (1.0 + i * .25); var lift: float = lerpf(-.35, .75 if not cat else 1.05, w.up) * (1.0 if i == 0 else .34) - sit * (.75 if i == 0 else -.10) - lie * (.55 if i == 0 else 0.0) + w.arch * (.9 if i == 0 else 0.0) + gl * .25 * sin(a - i * .8); _rot(8 + i, Basis(Vector3.UP, wg - turn * .5 + (lie + sit) * (.0 if not cat else .55)) * Basis(Vector3.RIGHT, lift + sin(t * .9 - i * .8) * (.03 if not cat else .10)))
	# legs
	for i in 4:
		var front := i >= 2; var rt := i % 2 == 1; var sg := 1.0 if rt else -1.0; var b0 := (11 if not rt else 14) if front else (17 if not rt else 20); var u := fposmod(ph + _phase(i), 1.0); var z := 0.0; var y := 0.0; var amp := lam * duty * .5; var tilt := 0.0
		if u < duty: z = lerpf(-amp, amp, u / duty)
		else: var k := (u - duty) / (1.0 - duty); var e := k * k * (3.0 - 2.0 * k); z = lerpf(amp, -amp, e); y = sin(k * PI) * H * (.13 + .10 * tr + .16 * gl) * (1.0 if not front else 1.1); tilt = sin(k * PI) * (.9 if front else .55)
		z *= go; y *= go; tilt *= go; var bz: float = info.foot.f if front else info.foot.b; var F := Vector3(J[b0 + 2].x * (1.0 - .25 * gl), H * .04 + y, bz + z)
		if front: F.z += lie * -H * (.34 if not cat else -.10) + sit * H * .16; F.y += w.beg * H * .62 + (w.groom * H * .62 if rt else 0.0); F.z += w.beg * -H * .10 - (w.groom * H * .02 if rt else 0.0); F.x -= sg * (w.groom * H * .10 if rt else 0.0); tilt += w.beg * 1.2 + (w.groom * 1.4 if rt else 0.0)
		else:
			F.z += -sit * H * .34 - lie * H * .30; F.x += sg * (sit * .10 + lie * .14) * H
			if rt: F += Vector3(H * .34, H * .42, H * .06) * w.cock + Vector3(H * .10, H * .52 + sin(t * 40.0) * H * .06, -H * .42) * w.scratch
		_leg(b0, front, F, tilt, maxf(sit, lie) * (1.0 if not front else (lie if not cat else lie * .8)))
	for i in J.size(): sk.set_bone_pose_rotation(i, _q[i].l)

func _root(i: int, b: Basis, o: Vector3) -> void: _q[i] = {g = b, o = o, l = b.get_rotation_quaternion()}; sk.set_bone_pose_position(i, o)
func _rot(i: int, l: Basis) -> void: var p: int = info.par[i]; var P: Dictionary = _q[p]; _q[i] = {g = P.g * l, o = P.o + P.g * (J[i] - J[p]), l = l.get_rotation_quaternion()}
func _aim(i: int, o: Vector3, rest: Vector3, dir: Vector3) -> void: var g := Basis(Quaternion(rest.normalized(), dir.normalized())); _q[i] = {g = g, o = o, l = (_q[int(info.par[i])].g.inverse() * g).get_rotation_quaternion()}
func _leg(b: int, front: bool, F: Vector3, tilt: float, flat: float) -> void:
	var P: Dictionary = _q[info.par[b]]; var A: Vector3 = P.o + P.g * (J[b] - J[info.par[b]]); var l1 := J[b].distance_to(J[b + 1]); var l2 := J[b + 1].distance_to(J[b + 2]); var rf := Vector3(J[b + 2].x, H * .04, info.foot.f if front else info.foot.b); var pr := rf - J[b + 2]; var pl := pr.length()
	var ang := (atan2(pr.z, -pr.y)) + (tilt if front else tilt * .8) ; ang = lerpf(ang, -1.45 if front else -1.40, flat) # the last joint: upright standing, along the ground when sitting or lying
	var C := F - Vector3(0, -cos(ang), sin(ang)) * pl; var d := C - A; var L := clampf(d.length(), absf(l1 - l2) + .001, (l1 + l2) * .998); d = d.normalized() * L; var ca := clampf((l1 * l1 + L * L - l2 * l2) / (2.0 * l1 * L), -1, 1); var aa := acos(ca) * (-1.0 if front else 1.0)
	var ax := Vector3.RIGHT; var u := d.normalized().rotated(ax, aa); var K := A + u * l1; var C2 := A + d; _aim(b, A, J[b + 1] - J[b], u); _aim(b + 1, K, J[b + 2] - J[b + 1], C2 - K); _aim(b + 2, C2, pr, F - C2)
