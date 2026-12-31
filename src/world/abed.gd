class_name Abed
extends SkeletonModifier3D
## The whole body, from standing by the bed to lying in it and back, as one movement. Worked out in the bed's own space (x across, -z the foot,
## +z the pillows, y up from the floor) for somebody getting in from the +x side; the other side is the same thing in a mirror.
## Angles in degrees. Facing 0 is towards the foot, -90 is out into the room. Lean 0 is upright, 90 flat on the back.
var h: Human; var bed := Transform3D.IDENTITY; var item := "bed_d"; var sd := 1.0; var c := {}; var w := 0.0; var quilt: Quilt
var caps_a := PackedVector4Array(); var caps_b := PackedVector4Array(); var under := 0.0; var breath := 0.0; var _t := 0.0; var arms := 1.0
const COVER := .76 # how far up he pulls them
var score := {}; var off := -1.0; var end := 0.0; var T := .5; var E := .7; var lane := 0.0

static func on(who: Human) -> Abed:
	var a: Abed = who.get_meta("abed") if who.has_meta("abed") else null
	if a == null: a = Abed.new(); a.h = who; who.skel.add_child(a); who.set_meta("abed", a)
	var f := 0 # after everything that poses the body, before the hair and the cloth
	for n in who.skel.get_children(): if n is Flex or n is Pockets or n is Seat.Perch: f = n.get_index()
	if a.get_index() < f: who.skel.move_child(a, f)
	elif a.get_index() > f + 1: who.skel.move_child(a, f + 1)
	a.active = true; return a

# ---------------------------------------------------------------- the movements
## Every number has its own track: [time, value] pairs, eased so that a hand that is put down stays down.
static func tracks(keys: Array) -> Dictionary:
	var o := {}
	for k in keys: for n in k[1]:
		if not o.has(n): o[n] = []
		o[n].append([float(k[0]), float(k[1][n])])
	for n in o: # in order of time, and the later word on any moment stands
		var l: Array = o[n]; l.sort_custom(func(a, b): return a[0] < b[0]); var q := []
		for e in l:
			if not q.is_empty() and e[0] - q[-1][0] < .02: q[-1][1] = e[1]
			else: q.append(e)
		o[n] = q
	return o
static func read(l: Array, t: float) -> float:
	var n := l.size(); if t <= l[0][0] or n == 1: return l[0][1]
	if t >= l[n - 1][0]: return l[n - 1][1]
	var i := 0; while l[i + 1][0] < t: i += 1
	var a: Array = l[i]; var b: Array = l[i + 1]; var dt: float = b[0] - a[0]; var d: float = (b[1] - a[1]) / dt; var m0 := 0.0; var m1 := 0.0
	if i > 0: var e: float = (a[1] - l[i - 1][1]) / (a[0] - l[i - 1][0]); m0 = 0.0 if e * d <= 0.0 else 2.0 * e * d / (e + d)
	if i + 2 < n: var e2: float = (l[i + 2][1] - b[1]) / (l[i + 2][0] - b[0]); m1 = 0.0 if e2 * d <= 0.0 else 2.0 * e2 * d / (e2 + d)
	var u: float = (t - a[0]) / dt; var u2 := u * u; var u3 := u2 * u
	return a[1] * (2.0 * u3 - 3.0 * u2 + 1.0) + b[1] * (3.0 * u2 - 2.0 * u3) + dt * (m0 * (u3 - 2.0 * u2 + u) + m1 * (u3 - u2))
func at(t: float) -> Dictionary:
	var o := {}; for n in score: o[n] = read(score[n], t)
	return o
func size(it: String, side: float) -> void:
	item = it; sd = side; var D: Array = Quilt.BED.get(Plan.mesh_of(it), Quilt.BED.bed_d); T = D[0]; E = D[1]; lane = minf(.36, maxf(0.0, E - .44))
func stand() -> float: return E + .33 # how far out he stands, and where his feet are when he sits
## Lying down: hips, and everything that follows from where they are
func _lying() -> Dictionary:
	var k := Seat.frame(h).basis.get_scale().y; var hz := .70 - .71 * k; var P: float = Bedding.of(item)[3][0][1] - T
	return {hx = lane, hy = T + .088 * k, hz = hz, yaw = 0, lean = 90, roll = 0, curl = 6, twist = 0, nod = 14 + P * 120.0, turn = 0, tip = 0,
		rx = lane + .105, ry = T + .040, rz = hz - .785 * k, rp = 62, rw = -14, lx = lane - .10, ly = T + .040, lz = hz - .79 * k, lp = 64, lw = 12, ks = .03}
const SIDE := {Rf = -90, Rq = -12, Rr = 0, Lf = -90, Lq = -12, Lr = 0}
## From his feet into bed. yaw0: which way he is facing to begin with; made: the covers are still up and have to be thrown back
func get_in(yaw0: float, made: bool, shoes: bool) -> float:
	var S := stand(); var hs := T + .062; var z := .10; var L := _lying(); var k := Seat.frame(h).basis.get_scale().y; var t := 0.0; var K := []; var up := .92 * k
	var an := .088 * k; K.append([0.0, {hx = S, hy = up, hz = z + (.14 if made else .0), yaw = yaw0, lean = 0, roll = 0, curl = 0, twist = 0, nod = 0, turn = 0, tip = 0, rp = 0, lp = 0, ks = 0, Rw = 0, Lw = 0, Rg = 0, Lg = 0, cov = 0, q = 1.0 if made else .10}])
	if made: # facing the foot of the bed, he takes hold of the edge by the pillow and sweeps it away down the bed
		K.append([.30, {hy = up - .05, yaw = 14, lean = -14, curl = 24, nod = 14, turn = 26, Lw = .7, Lg = 1, Lx = E - .16, Ly = T + .06, Lz = .46, Lf = 10, Lq = -30, Lr = 0, q = 1.0}])
		K.append([.50, {hy = up - .13, yaw = 12, lean = -30, curl = 40, nod = 12, turn = 24, Lw = 1, Lg = 1, q = .97, hz = z + .12}])
		K.append([1.02, {hy = up - .10, yaw = -4, lean = -34, curl = 34, nod = 8, turn = 14, Lw = 1, Lg = 1, q = .20, hz = z + .02}])
		K.append([1.20, {hy = up - .03, yaw = -22, lean = -12, curl = 14, nod = 8, turn = 8, Lw = .25, Lg = .6, q = .06}]); t = 1.02
	# the turn and the sitting down are one thing: his feet come round under him while his weight goes back and a hand feels for the mattress
	K.append([t + .34, {hx = S - .02, hy = up - .10, hz = z, yaw = -66 if not made else -48, lean = -13, curl = 14, nod = -4, turn = 16, twist = 6, Rw = 0, Lw = 0, Rg = 0, Lg = 0, q = .04 if made else .10}])
	K.append([t + .66, {hx = lerpf(S, E, .55), hy = lerpf(hs, up, .50), hz = z, yaw = -84, lean = -30, curl = 24, nod = -34, turn = 14, twist = 6, Rw = .55, Rx = E - .10, Ry = T + .07, Rz = z + .36, Rf = -96, Rq = -10, Rr = 0, Lw = .3, Lx = E - .06, Ly = T + .08, Lz = z - .33, Lf = -86, Lq = -10, Lr = 0}])
	K.append([t + .98, {hx = E - .185, hy = hs - .014, hz = z, yaw = -90, lean = -15, curl = 22, nod = -18, turn = 4, twist = 0, Rw = 1, Rx = E - .24, Ry = T + .036, Rz = z + .33, Rf = -92, Rq = -8, Lw = 1, Lx = E - .23, Ly = T + .036, Lz = z - .32, Lf = -88, Lq = -8}])
	K.append([t + 1.16, {hy = hs + .012, lean = -8, curl = 17}]); K.append([t + 1.30, {hx = E - .19, hy = hs, lean = -7, curl = 16, nod = -4, turn = 0}])
	if T < .35: K.append([t + .66, {Rw = .2, Lw = .2}]); K.append([t + .98, {Rx = E + .12, Ry = .47, Rz = z + .13, Rf = -84, Rq = -34, Rr = 10, Lx = E + .12, Ly = .47, Lz = z - .12, Lf = -96, Lq = -34, Lr = 10, Rw = .9, Lw = .9}])
	# feet: planted where he stands, one at a time through the turn
	var hx0 := S; var fz := z + (.14 if made else 0.0); var y0 := deg_to_rad(yaw0); var r0 := Basis(Vector3.UP, y0) * Vector3(.095, 0, .012); K.append([0.0, {rx = hx0 + r0.x, ry = an, rz = fz + r0.z, rw = yaw0 - 8, lx = hx0 - r0.x, ly = an, lz = fz - r0.z, lw = yaw0 + 8}])
	if made: K.append([.95, {rx = hx0 + r0.x, ry = an, rz = fz + r0.z, rw = yaw0 - 8, lx = hx0 - r0.x, ly = an, lz = fz - r0.z, lw = yaw0 + 8}])
	K.append([t + .04, {rx = hx0 + r0.x, ry = an, rz = fz + r0.z, rw = yaw0 - 8}]); K.append([t + .18, {ry = an + .055, rp = -14}]); K.append([t + .33, {rx = S + .01, ry = an, rz = z + .115, rw = -98, rp = 0}])
	K.append([t + .26, {lx = hx0 - r0.x, ly = an, lz = fz - r0.z, lw = yaw0 + 8}]); K.append([t + .40, {ly = an + .055, lp = -14}]); K.append([t + .54, {lx = S + .01, ly = an, lz = z - .105, lw = -82, lp = 0}])
	t += 1.30; var bend := remap(clampf(T, .2, .6), .2, .6, 17.0, 35.0) # the lower the bed, the nearer his feet are
	if shoes: # down to his heels, and off with them
		K.append([t, {ry = an, rp = 0, ly = an, lp = 0, rx = S + .01, lx = S + .01}])
		K.append([t + .42, {hx = E - .165, lean = -bend, curl = bend + 18.0, nod = -10, turn = 0, Rx = S - .075, Ry = an + .085, Rz = z + .185, Rf = -70, Rq = -62, Rr = 60, Lx = S - .075, Ly = an + .085, Lz = z - .175, Lf = -110, Lq = -62, Lr = 60, hy = hs - .006}])
		K.append([t + .52, {ry = an, rp = 0, ly = an, lp = 0}]); K.append([t + .66, {ry = an + .030, rp = -24, ly = an + .030, lp = -24, lean = -bend - 1.0, Ry = an + .105, Ly = an + .105}]); K.append([t + .82, {ry = an + .012, rp = -4, ly = an + .012, lp = -4}])
		K.append([t + .80, {lean = -bend + 3.0, curl = bend + 12.0, Rx = S - .10, Ry = an + .14, Lx = S - .10, Ly = an + .14}])
		K.append([t + 1.22, {hx = E - .20, hy = hs, lean = 2, curl = 14, nod = -6, Rx = E - .27, Ry = T + .030, Rz = z + .36, Rf = -128, Rq = -8, Rr = 0, Lx = E - .25, Ly = T + .030, Lz = z - .31, Lf = -84, Lq = -8, Lr = 0}]); t += 1.18; off = t - .50
		if T < .35: K.append([t + .04, {Rx = E + .10, Ry = .47, Rz = z + .13, Rf = -84, Rq = -34, Rr = 10, Lx = E + .10, Ly = .47, Lz = z - .12, Lf = -96, Lq = -34, Lr = 10}])
	K.append([t, {ry = an + .0, rp = 0, ly = an + .0, lp = 0, rx = S + .01, rz = z + .115, lx = S + .01, lz = z - .105, rw = -98, lw = -82, yaw = -90, ks = 0}])
	# round on his backside: weight on the hand behind him, both legs up and over the edge together, the one nearer the foot going first
	var m := lerpf(E - .19, lane, .5)
	K.append([t + .20, {lean = 16, curl = 22, yaw = -84, hx = E - .20, hy = hs, hz = z, nod = 6, lx = S - .02, ly = an + .16, lz = z - .15, lp = -8, rx = S + .02, ry = an + .05, rz = z + .09, rp = -12}])
	K.append([t + .50, {hx = m, hy = hs + .014, hz = lerpf(z, L.hz + .05, .45), yaw = -46, lean = 28, curl = 26, nod = 8, lx = E + .02, ly = T + .24, lz = -.24, lp = 8, lw = -46, rx = E + .20, ry = T + .15, rz = -.05, rp = 0, rw = -56, Rx = E - .25, Rz = z + .36, Rf = -120, Rw = 1, Lw = 1, Lx = E - .20, Ly = T + .03, Lz = z - .28}])
	K.append([t + .62, {Lw = .3, Ly = T + .16, Lx = m - .22, Lz = z - .02, Lf = -40}])
	K.append([t + .82, {hx = lane + .02, hy = hs + .004, hz = L.hz + .07, yaw = -10, lean = 27, curl = 24, nod = 8, lx = lane - .10, ly = T + .105, lz = L.hz - .37, lp = 6, lw = -4, rx = lane + .15, ry = T + .20, rz = L.hz - .33, rp = 4, rw = -18, Lw = 1, Lx = lane - .33, Ly = T + .032, Lz = L.hz + .31, Lf = 40, Lq = -8, Rx = minf(E - .06, lane + .36), Rz = L.hz + .33, Rf = -50, cov = 0}])
	K.append([t + 1.04, {hx = lane, hy = hs - .004, hz = L.hz + .04, yaw = 0, lean = 24, curl = 26, ly = T + .058, lz = L.hz - .40, lp = 4, lw = 6, rx = lane + .115, ry = T + .058, rz = L.hz - .385, rp = 4, rw = -8, lx = lane - .11, cov = .2, Rf = -40}])
	# feet down under the covers, then forward for the edge of them
	K.append([t + 1.52, {hz = L.hz + .015, lean = 12, curl = 34, nod = 12, ry = T + .046, rz = L.hz - .66, rp = 34, ly = T + .046, lz = L.hz - .70, lp = 36, cov = 1, Rw = .85, Rg = .4, Rx = lane + .20, Ry = T + .20, Rz = L.hz - .10, Rf = 4, Rq = -26, Lw = .85, Lg = .4, Lx = lane - .20, Ly = T + .20, Lz = L.hz - .10, Lf = -4, Lq = -26, q = .06 if made else .10, ks = .02}])
	K.append([t + 1.80, {lean = 3, curl = 44, nod = 14, Rg = 1, Lg = 1, Rw = 1, Lw = 1, q = .10}])
	# and back, bringing them with him
	K.append([t + 2.16, {hy = T + .068, hz = L.hz, lean = 26, curl = 44, nod = 22, q = .36, rz = L.rz + .03, rp = 56, lz = L.lz + .03, lp = 58, ry = L.ry, ly = L.ly}])
	K.append([t + 2.66, {hy = L.hy + .004, lean = 68, curl = 34, nod = 40, q = .70}]); K.append([t + 3.00, {hy = L.hy - .012, lean = 88, curl = 10, nod = L.nod + 6, q = COVER - .02, Rg = 1, Lg = 1, Rw = 1, Lw = 1}])
	K.append([t + 3.22, L.merged({hy = L.hy + .003, q = COVER})])
	# settles: one arm under, one hand on top, his head goes over to the side
	K.append([t + 3.20, {Lg = 1, Lw = 1, Rg = 1, Rw = 1, turn = 0, tip = 0}]); K.append([t + 3.62, {Lg = .5, Lw = 0, Rg = 0, Rw = 1, Rx = lane + .02, Rz = L.hz + .13, Ry = 0, Rf = 62, Rq = -4, Rr = 0, turn = -9}])
	K.append([t + 3.95, {hx = lane, hy = L.hy, lean = 90, turn = -20, tip = -4, ks = .03, Lw = 0, Rw = 1, over = 1, q = COVER}]); K.append([t + 3.2, {over = 0}]); score = tracks(K); end = t + 3.95; return end
## Up: the covers go down first, then he sits up on his hands and his legs come round and out
func get_out(shoes: bool, reach_q: float) -> float:
	var S := stand(); var hs := T + .062; var z := .10; var L := _lying(); var k := Seat.frame(h).basis.get_scale().y; var up := .92 * k; var an := .088 * k; var K := []
	K.append([0.0, L.merged({turn = -20, tip = -4, q = reach_q, cov = 1, Rw = 1, Rg = 0, Rx = lane + .02, Ry = 0, Rz = L.hz + .13, Rf = 62, Rq = -4, Rr = 0, Lw = 0, Lg = 0, over = 1, Lx = lane - .20, Ly = T + .2, Lz = L.hz, Lf = -4, Lq = -26, Lr = 0}, true)])
	K.append([.34, {turn = 0, tip = 0, nod = L.nod + 8, Rg = 1, Lg = 1, Lw = 1, over = 0, q = reach_q, Rf = 4, Rq = -26, lean = 90, curl = 8}])
	K.append([.86, {hy = T + .074, lean = 52, curl = 44, nod = 34, q = minf(reach_q, .46), rz = L.rz, lz = L.lz, rp = 58, lp = 60}])
	K.append([1.20, {hy = hs, hz = L.hz + .02, lean = 14, curl = 42, nod = 16, q = .12, Rg = 1, Lg = 1, Rw = 1, Lw = 1, rz = L.hz - .72, lz = L.hz - .74, rp = 40, lp = 40, ry = L.ry, ly = L.ly, cov = 1}])
	K.append([1.56, {lean = 25, curl = 24, nod = 6, Rg = 0, Lg = 0, Rx = minf(E - .06, lane + .36), Ry = T + .032, Rz = L.hz + .30, Rf = -46, Rq = -8, Lx = lane - .32, Ly = T + .032, Lz = L.hz + .31, Lf = 40, Lq = -8, ry = T + .075, rz = L.hz - .38, rp = 4, rw = -16, rx = lane + .13, ly = T + .06, lz = L.hz - .42, lp = 6, lw = 0, lx = lane - .10, yaw = 0, hx = lane, q = .05, cov = .5, ks = 0}])
	K.append([1.88, {hx = lerpf(lane, E - .19, .5), hy = hs + .014, hz = .06, yaw = -44, lean = 25, curl = 24, nod = 6, cov = 0, rx = E + .16, ry = T + .21, rz = -.04, rp = 4, rw = -56, lx = E - .02, ly = T + .23, lz = -.26, lp = 8, lw = -40, Rw = 1, Rf = -100, Rx = minf(E - .14, lane + .30), Lw = .4, Ly = T + .12}])
	K.append([2.24, {hx = E - .19, hy = hs - .008, hz = z, yaw = -88, lean = 2, curl = 22, nod = 8, rx = S + .01, ry = an + .03, rz = z + .115, rw = -98, rp = -4, lx = S - .02, ly = an + .13, lz = z - .14, lw = -84, lp = -8, Rx = E - .24, Rz = z + .34, Rf = -92, Lw = 1, Lx = E - .23, Ly = T + .030, Lz = z - .32, Lf = -88}])
	K.append([2.44, {yaw = -90, hy = hs, lean = -8, curl = 24, nod = 6, rx = S + .01, ry = an, rp = 0, lx = S + .01, ly = an, lz = z - .105, lw = -82, lp = 0}]); off = 2.42
	K.append([2.86, {lean = -14, curl = 26, nod = 4, hy = hs - .004}])
	K.append([3.16, {hx = E - .10, hy = hs + .03, lean = -36, curl = 24, nod = -34, Rw = 1, Lw = 1, Ry = T + .03, Ly = T + .03}])
	K.append([3.50, {hx = S - .06, hy = lerpf(hs, up, .72), lean = -22, curl = 16, nod = -18, Rw = .1, Lw = .1, Ry = T + .10, Ly = T + .10}]); K.append([3.86, {hx = S, hy = up, hz = z, yaw = -90, lean = 0, curl = 0, nod = 0, Rw = 0, Lw = 0, rx = S + .01, lx = S + .01, ry = an, ly = an, rz = z + .095, lz = z - .095}])
	score = tracks(K); end = 3.86; return end

# ---------------------------------------------------------------- every frame
func hem(i: int) -> Vector3: ## where hand i (0 right, 1 left) takes hold of the edge of the covers, in the bed's own space
	if quilt == null or not is_instance_valid(quilt): return Vector3(0, T + .05, 0)
	var x: float = float(c.get("hx", 0.0)) * sd + (.17 if i == 0 else -.17); if float(c.get("cov", 0.0)) <= 0.0: x = (E - .16) * sd
	var p := quilt.edge(x); p.y += lift(p); return p
func lift(p: Vector3) -> float: ## the shader's own sum for how high the covers are here over whoever is under them
	var y := T + .030
	for i in caps_a.size():
		var wt := caps_b[i].w; if wt <= 0.0: continue
		var a := Vector2(caps_a[i].x, caps_a[i].z); var d := Vector2(caps_b[i].x, caps_b[i].z) - a; var q := Vector2(p.x, p.z); var t := clampf((q - a).dot(d) / maxf(d.length_squared(), .0001), 0.0, 1.0); var dd := q.distance_to(a + d * t); var r := caps_a[i].w + .012
		y = maxf(y, lerpf(T - .05, lerpf(caps_a[i].y, caps_b[i].y, t) + r + .012 - (sqrt(dd * dd + r * r) - r) * 1.05, wt))
	return y - T - .030
func _v(x: float, y: float, z: float) -> Vector3: return Vector3(x * sd, y, z)
func _process_modification() -> void:
	if w <= 0.0 or c.is_empty() or h == null: return
	var s := get_skeleton(); if s == null: return
	_t += get_process_delta_time(); var g := s.global_transform.affine_inverse() * bed; var gb := g.basis.orthonormalized(); var was := []; for b in 17: was.append(s.get_bone_pose_rotation(b))
	var was_p := s.get_bone_pose_position(0); var D := PI / 180.0; var br: float = sin(_t * 1.35) * breath
	var H := Basis(Vector3.UP, c.yaw * D * sd) * Basis(Vector3.RIGHT, c.lean * D) * Basis(Vector3.BACK, c.roll * D * sd); var hip := _v(c.hx, c.hy, c.hz)
	s.set_bone_global_pose(0, Transform3D(gb * H, g * hip + gb * H * Vector3(0, .03, 0)))
	var cu: float = c.curl * D; var tw: float = c.twist * D * sd; s.set_bone_pose_rotation(1, Quaternion.from_euler(Vector3(-cu * .5, tw * .5, 0))); s.set_bone_pose_rotation(2, Quaternion.from_euler(Vector3(-cu * .5 + br * .022, tw * .5, 0)))
	var nd := Vector3(-c.nod * D * .5 - br * .010, c.turn * D * .5 * sd, c.tip * D * .5 * sd); s.set_bone_pose_rotation(3, Quaternion.from_euler(nd)); s.set_bone_pose_rotation(4, Quaternion.from_euler(nd))
	var fw := gb * H * Vector3(0, .28, -1)
	for i in 2: # legs: 0 is his right one, which is the outside one only when he gets in from this side
		var n: String = "r" if (i == 0) == (sd > 0.0) else "l"; var ft := _v(c[n + "x"], c[n + "y"], c[n + "z"]); var B := Basis(Vector3.UP, c[n + "w"] * D * sd) * Basis(Vector3.RIGHT, c[n + "p"] * D); var out := 1.0 if i == 0 else -1.0
		Pockets.put(s, 11 + i * 3, g * ft, gb * B, fw + gb * H * Vector3(out * (.10 + float(c.ks) * 3.0), 0, 0))
	var hang: float = (float(c.lean) - float(c.curl)) * D * (1.0 - smoothstep(20.0, 60.0, float(c.lean))) # an arm with nothing to do hangs straight down, whatever his back is doing
	if absf(hang) > .01: for i in 2: s.set_bone_pose_rotation(5 + i * 3, Quaternion(Vector3.RIGHT, clampf(-hang * .85, -.3, 1.3)) * s.get_bone_pose_rotation(5 + i * 3))
	if arms > 0.0: for i in 2:
		var n: String = "R" if (i == 0) == (sd > 0.0) else "L"; var k: float = c.get(n + "w", 0.0) * arms; if k <= .001 or not c.has(n + "x"): continue
		var sx := 1.0 if i == 0 else -1.0; var p := _v(c[n + "x"], c[n + "y"], c[n + "z"]); var f := Basis(Vector3.UP, float(c[n + "f"]) * D * sd) * Basis(Vector3.RIGHT, float(c[n + "q"]) * D) * Vector3(0, 0, -1); var nor := Basis(f, float(c.get(n + "r", 0.0)) * D * sx) * Vector3.DOWN
		if n == "R" and float(c.get("over", 0.0)) > 0.0: var on := Vector3(p.x, T, p.z); p.y = lerpf(p.y if p.y > .01 else T + .3, T + .118 + lift(on) + br * .004, c.over) # on top of the covers
		var gr: float = c.get(n + "g", 0.0)
		if gr > 0.0: var e := hem(i); p = p.lerp(e + Vector3(0, .035, .085), gr); f = f.lerp(Vector3(0, -.42, -1.0).normalized(), gr).normalized(); nor = nor.lerp(Vector3(0, -1, .1), gr)
		var up := 5 + i * 3; var W0 := s.get_bone_global_pose(up + 2); var ch := s.get_bone_global_pose(2).basis; var to := g * p; var hb := gb * Act.hand(f, nor, sx); var e := smoothstep(0.0, 1.0, k)
		var pole := ch * Vector3(sx * .62, -.45, .42).lerp(Vector3(sx * .80, -.42, -.34), float(c.get("over", 0.0)) if n == "R" else 0.0); pole = (s.get_bone_global_pose(up + 1).origin - s.get_bone_global_pose(up).origin).normalized().lerp(pole.normalized(), e)
		Pockets.put(s, up, W0.origin.lerp(to, e), Basis(W0.basis.get_rotation_quaternion().slerp(hb.get_rotation_quaternion(), e)), pole)
	if w < 1.0:
		var e := smoothstep(0.0, 1.0, w); s.set_bone_pose_position(0, was_p.lerp(s.get_bone_pose_position(0), e)); for b in 17: s.set_bone_pose_rotation(b, (was[b] as Quaternion).slerp(s.get_bone_pose_rotation(b), e))
	_press(s, g.affine_inverse())
func _press(s: Skeleton3D, inv: Transform3D) -> void:
	var P := func(b: int, o := Vector3.ZERO) -> Vector3: return inv * (s.get_bone_global_pose(b) * o)
	var cov: float = clampf(c.get("cov", 0.0), 0.0, 1.0) * w; caps_a.clear(); caps_b.clear()
	var put := func(a: Vector3, b: Vector3, r: float, cv: float) -> void: 
		if minf(a.y, b.y) - r > T + .5 or maxf(absf(a.x), absf(b.x)) > E + .5 or maxf(a.y, b.y) < T - .10: return
		a.y = maxf(a.y, T + r - .045); b.y = maxf(b.y, T + r - .045) # what hangs down beside the bed does not pull it down
		caps_a.append(Vector4(a.x, a.y, a.z, r)); caps_b.append(Vector4(b.x, b.y, b.z, cv if absf(a.x) < E + .1 and absf(b.x) < E + .1 else 0.0))
	put.call(P.call(0, Vector3(.06, -.02, 0)), P.call(0, Vector3(-.06, -.02, 0)), .112, cov); put.call(P.call(0, Vector3(0, .02, .0)), P.call(2, Vector3(0, .10, .0)), .108, cov); put.call(P.call(5, Vector3(.01, -.03, .01)), P.call(8, Vector3(-.01, -.03, .01)), .078, 0.0); put.call(P.call(4, Vector3(0, .10, .015)), P.call(4, Vector3(0, .14, .015)), .108, 0.0)
	for i in 2: put.call(P.call(11 + i * 3), P.call(12 + i * 3), .074, cov); put.call(P.call(12 + i * 3), P.call(13 + i * 3), .052, cov); put.call(P.call(13 + i * 3, Vector3(0, -.045, .03)), P.call(13 + i * 3, Vector3(0, -.05, -.17)), .040, cov)
	for i in 2:
		var n: String = "R" if (i == 0) == (sd > 0.0) else "L"; var top := maxf(clampf(float(c.get(n + "w", 0.0)), 0.0, 1.0), 1.0 - arms); put.call(P.call(6 + i * 3), P.call(7 + i * 3, Vector3(0, -.10, 0)), .034, cov * (1.0 - top))
	if caps_a.size() > 14: caps_a.resize(14); caps_b.resize(14)
	Bedding.press(item, caps_a, caps_b)
func let_go() -> void: w = 0.0; c = {}; active = false; caps_a.clear(); caps_b.clear(); Bedding.press(item, caps_a, caps_b); if h: h.shut = 0.0
