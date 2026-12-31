class_name Flex
extends SkeletonModifier3D
## Everything the body does on top of its current clip: feet find the ground, eyes follow people, knocks ripple through, small gestures play.

const ACTS := { # seconds, fade in, fade out
	fend_r = [.70, .14, .42], fend_l = [.70, .14, .42], barge_r = [.55, .20, .45], barge_l = [.55, .20, .45], stumble = [.85, .15, .55], graze_r = [.5, .2, .5], graze_l = [.5, .2, .5], clutch = [1.5, .16, .72], back_look = [1.8, .2, .72], flinch = [.60, .18, .45], land = [.42, .25, .40], sorry = [1.3, .2, .7], shrug = [1.2, .25, .7],
	watch = [2.4, .18, .78], scratch = [2.0, .18, .78], stretch = [3.0, .22, .75], yawn = [2.8, .22, .78], shiver = [2.6, .2, .8], sigh = [2.0, .3, .6], roll = [2.0, .2, .8], pant = [2.8, .15, .8],
	dust = [1.7, .18, .78], wave = [1.7, .2, .75], point = [1.5, .22, .7], rant = [1.6, .2, .75], nod = [.9, .2, .7], shake = [1.1, .2, .75], around = [3.0, .2, .8], peek = [2.6, .18, .8], cover = [1.0, .2, .65], tap = [1.6, .2, .75]}

var h: Human
var acts := [] # [name, time, strength]
var knock := Vector2.ZERO # x sideways, y forwards
var knock_v := Vector2.ZERO
var tilt := Vector2.ZERO # lean from speeding up, slowing down and turning
var dip := 0.0
var dip_v := 0.0
var whip := Vector2.ZERO # the head follows the body a moment later
var whip_v := Vector2.ZERO
var st := {} # steps being taken to stay upright
var aim: Node3D # who or what the head turns towards
var gaze := Vector2.ZERO
var feet := true
var bars := Transform3D.IDENTITY # handlebars turned under his hands, in body space
var floor_y := NAN # flat floor when indoors
var cold := 0.0
var stair := {} # the flight he is on, set by whoever moves him
var climb := Climb.new()
var puff := 0.0 # out of breath
var _f := [0.0, 0.0]
var _drop := 0.0
var _lp := Vector3.ZERO
var _lv := Vector3.ZERO
var _ly := 0.0
var _t := 0.0

func act(n: String, k := 1.0) -> void:
	for a in acts: if a[0] == n and a[1] < ACTS[n][0] * .6: return
	if acts.size() < 4: acts.append([n, 0.0, k])
func busy() -> bool: return not acts.is_empty()
func stop() -> void: acts.clear()
## Push the body from a direction (world space). About 1 is a nudge, 3 is a clout.
func shove(dir: Vector3, k: float) -> void:
	var l := h.global_basis.inverse() * dir; knock_v += Vector2(l.x, -l.z).normalized() * k * 3.2
## Catch your balance: real steps in the direction of the push. The owner moves by what carry() returns, so planted feet stay put.
func stagger(dir: Vector3, dist: float, dur := .5) -> void:
	dir.y = 0; if dir.length() < .01 or dist < .04: return
	var l := h.global_basis.inverse() * dir; var first := (0 if l.x > 0 else 1) if absf(l.x) > absf(l.z) * .35 else (0 if _t - floorf(_t) < .5 else 1)
	st = {w = dir.normalized(), d = dist, dur = dur, t = 0.0, n = clampi(ceili(dist / .40), 1, 3), a = first}
static func _ease(x: float) -> float: return 1.0 - (1.0 - x) * (1.0 - x)
func carry(dt: float) -> Vector3:
	if st.is_empty(): return Vector3.ZERO
	var a: float = st.t / st.dur; st.t += dt; var b: float = minf(1.0, st.t / st.dur); var m: Vector3 = st.w * st.d * (_ease(b) - _ease(a))
	if st.t > st.dur * 1.0: st = {}
	return m
func _step(i: int) -> Vector3: # how far foot i is from where the clip wants it, in body space
	if st.is_empty(): return Vector3.ZERO
	var t: float = clampf(st.t / st.dur, 0, 1); var N: int = st.n + 1; var at := 0.0; var up := 0.0
	for j in N:
		if (int(st.a) + j) % 2 != i: continue
		var u := t * N - j; var to: float = st.d * minf(1.0, float(j + 1) / st.n)
		if u >= 1.0: at = to
		elif u > 0.0: at = lerpf(at, to, smoothstep(0.0, 1.0, u)); up = sin(u * PI) * (.05 + .10 * minf(1.0, st.d / st.n))
	return h.global_basis.orthonormalized().inverse() * (st.w * (at - st.d * _ease(t))) + Vector3(0, up, 0)
func land(v: float) -> void: dip_v -= clampf(v * .22, .3, 2.2); act("land", clampf(v / 9.0, .3, 1.0))

var load_ := Vector2.ZERO; var _lw := Vector2.ZERO; var wide := 0.0 # something stiff in the hand is held clear of the leg
const LOADED := ["idle", "idle2", "walk", "walk_f", "walk_cold", "walk_bag", "jog", "run", "sprint", "sneak", "walk_limp", "talk", "talk2", "listen", "sad", "neck", "browse"]
func _process_modification() -> void:
	var s := get_skeleton(); if s == null or h == null: return
	var dt := clampf(get_process_delta_time(), 0.0, .05); _t += dt; var g := h.global_transform; var o := g.origin
	var vel := (o - _lp) / maxf(dt, .001) if _lp != Vector3.ZERO and o.distance_to(_lp) < 2.0 else Vector3.ZERO; _lp = o; var ya := g.basis.get_euler().y
	vel = _lv.lerp(vel, 1.0 - exp(-dt * 14)); var acc := (vel - _lv) / maxf(dt, .001); _lv = vel; var la := g.basis.inverse() * acc; var turn := wrapf(ya - _ly, -PI, PI) / maxf(dt, .001); _ly = ya
	var sp := Vector2(vel.x, vel.z).length(); tilt = tilt.lerp(Vector2(clampf(turn * sp * .020, -.24, .24), clampf(-la.z * .016, -.22, .16)), 1.0 - exp(-dt * 7))
	knock_v += (-knock * 150.0 - knock_v * 15.0) * dt; knock += knock_v * dt; dip_v += (-dip * 190.0 - dip_v * 19.0) * dt; dip += dip_v * dt; whip_v += ((knock - whip) * 90.0 - whip_v * 11.0) * dt; whip += whip_v * dt
	var hy := dip * .10; var a0 := s.get_bone_global_pose(Human.FT_R); var a1 := s.get_bone_global_pose(Human.FT_L) # where the clip wants the feet
	# ---- trunk
	var pit := -tilt.y - knock.y * .55; var rol := tilt.x - knock.x * .55; var br := sin(_t * (3.2 + puff * 5.5)) * (.010 + puff * .035)
	_add(s, 0, Vector3(pit * .25, 0, rol * .35)); _add(s, 1, Vector3(pit * .45, 0, rol * .35)); _add(s, 2, Vector3(pit * .55 + br, knock.x * .25, rol * .35)); var lag := knock - whip; _add(s, 3, Vector3(lag.y * .22, 0, lag.x * .22)); _add(s, 4, Vector3(-pit * .55 - br * .5 + lag.y * .42, lag.x * .30, -rol * .55 + lag.x * .34))
	var sw := clampf(-knock.y, -.5, .8); var am := minf(1.0, knock.length()) # arms are heavy: they lag the trunk, elbows give
	if am > .02: _add(s, 5, Vector3(sw * .45, 0, maxf(0.0, -knock.x) * .30 + am * .06)); _add(s, 8, Vector3(sw * .45, 0, -maxf(0.0, knock.x) * .30 - am * .06)); _add(s, 6, Vector3(am * .40, 0, 0)); _add(s, 9, Vector3(am * .40, 0, 0))
	if load_.x > 0.0 and h.cur in LOADED: _lw.x = move_toward(_lw.x, 1.0, dt * 4.0)
	else: _lw.x = move_toward(_lw.x, 0.0, dt * 5.0)
	if load_.y > 0.0 and h.cur in LOADED: _lw.y = move_toward(_lw.y, 1.0, dt * 4.0)
	else: _lw.y = move_toward(_lw.y, 0.0, dt * 5.0)
	if _lw.x > 0.0: _to(s, 5, Vector3(.02 + sin(_t * 1.1) * .01, 0, -.02 + .20 * wide), .84 * _lw.x); _to(s, 6, Vector3(.13, 0, 0), .86 * _lw.x); _to(s, 7, Vector3.ZERO, .8 * _lw.x) # a full hand hangs: it does not swing
	if _lw.y > 0.0: _to(s, 8, Vector3(.02 + sin(_t * 1.1) * .01, 0, .02), .84 * _lw.y); _to(s, 9, Vector3(.13, 0, 0), .86 * _lw.y); _to(s, 10, Vector3.ZERO, .8 * _lw.y)
	# ---- gestures
	var i := 0
	while i < acts.size():
		var a: Array = acts[i]; var d: Array = ACTS[a[0]]; a[1] += dt; var t: float = a[1] / d[0]
		if t >= 1.0: acts.remove_at(i); continue
		var w: float = smoothstep(0.0, d[1], t) * (1.0 - smoothstep(d[2], 1.0, t)) * a[2]; var p := pose(a[0], t, _t); hy += p.get("y", 0.0) * w
		for b in p:
			if b is String: continue
			if b >= 5 and b <= 10: _to(s, b, p[b], w)
			else: _add(s, b, p[b] * w)
		i += 1
	# ---- head and eyes
	var want := Vector2.ZERO
	if aim and is_instance_valid(aim) and aim.is_visible_in_tree():
		var l := g.affine_inverse() * (aim.global_position + Vector3(0, 1.55 if aim is Human or aim is Ped or aim is Player else 1.0, 0)) - Vector3(0, 1.58, 0); var y := atan2(-l.x, -l.z)
		if absf(y) < 1.9: want = Vector2(clampf(y, -1.15, 1.15), clampf(atan2(l.y, Vector2(l.x, l.z).length()), -.45, .45))
	gaze = gaze.lerp(want, 1.0 - exp(-dt * 5.5))
	if gaze.length_squared() > .00002: _add(s, 2, Vector3(0, gaze.x * .14, 0)); _add(s, 3, Vector3(gaze.y * .25, gaze.x * .30, 0)); _add(s, 4, Vector3(gaze.y * .55, gaze.x * .46, 0))
	if h is Hero: (h as Hero).eyes.set_shader_parameter("gaze", Vector2(clampf(want.x - gaze.x * .9, -1, 1), clampf(want.y - gaze.y * .8, -1, 1)))
	# ---- stairs: every foot on a tread
	climb.w = move_toward(climb.w, 1.0 if not stair.is_empty() and st.is_empty() else 0.0, dt * 6.0)
	if climb.w > 0.0 and not climb.f.is_empty() or not stair.is_empty():
		if not stair.is_empty() and climb.f.get("at", Vector3.INF) != stair.at: climb.start(stair, (o - stair.at).dot(stair.up), 1.0 if vel.dot(stair.up) >= 0.0 else -1.0, (o - stair.at).dot(Vector3(-stair.up.z, 0, stair.up.x)))
		_stairs(s, g, dt, vel, a0, a1); return
	# ---- feet on kerbs and slopes
	var base := o.y; var dl := [0.0, 0.0]; var on := feet and h.cur != "jump" and h.cur != "fall" and h.cur != "sit" and h.cur != "drive"
	if on:
		for k in 2:
			var fp: Vector3 = g * (a0 if k == 0 else a1) * Vector3(0, 0, -.06); var gy: float = Town.height(fp.x, fp.z) if is_nan(floor_y) else floor_y; dl[k] = clampf(gy - base, -.34, .34) if absf(gy - base) < .5 else 0.0
	for k in 2: _f[k] = lerpf(_f[k], dl[k], 1.0 - exp(-dt * 20))
	_drop = lerpf(_drop, minf(0.0, minf(_f[0], _f[1])), 1.0 - exp(-dt * 14)); hy += _drop
	var s0 := _step(0); var s1 := _step(1)
	if not st.is_empty(): hy -= .035 * sin(PI * clampf(st.t / st.dur, 0, 1)) * minf(1.0, st.d / .4)
	if not st.is_empty() or absf(hy) > .002 or absf(_f[0]) > .003 or absf(_f[1]) > .003 or absf(pit) + absf(rol) > .01 or not acts.is_empty():
		s.set_bone_pose_position(0, s.get_bone_pose_position(0) + Vector3(0, hy, 0))
		_leg(s, Human.TH_R, Human.SH_R, Human.FT_R, a0, a0.origin + Vector3(0, _f[0], 0) + s0); _leg(s, Human.TH_L, Human.SH_L, Human.FT_L, a1, a1.origin + Vector3(0, _f[1], 0) + s1)
	if bars != Transform3D.IDENTITY: for b in [5, 8]: _arm(s, b, bars)

func _stairs(s: Skeleton3D, g: Transform3D, dt: float, vel: Vector3, a0: Transform3D, a1: Transform3D) -> void:
	var F := climb.f; var U: Vector3 = F.up; var W := Vector3(-U.z, 0, U.x); var o := g.origin; var d: float = (o - F.at).dot(U); var v := vel.dot(U); var rt := g.basis.x.normalized(); var rw := rt.dot(W); climb.off = [.088 * rw, -.088 * rw]; climb.tick(dt, d, v, (o - F.at).dot(W), vel.dot(W))
	if climb.landed: Au.play("step", randf_range(.8, .95), -13.0)
	var fw := -g.basis.z.normalized(); var inv := g.affine_inverse(); var hips := (s.get_bone_global_pose(Human.TH_R).origin + s.get_bone_global_pose(Human.TH_L).origin) * .5; var out := []; var low := 0.0
	for i in 2:
		var an := climb.ankle(i, 1.0); var mid_: float = climb.was[i].x; var q: Vector3 = F.at + U * (mid_ + (.075 if i == 0 else -.075) * rt.dot(U)) + W * float(climb.lat[i]) + fw * (an.x - mid_); q.y = F.at.y + an.y # the shoe points where he does, wherever that is, and stays where it was put
		var c := inv * q; out.append(c); var fl := Vector2(c.x - hips.x - (.086 if i == 0 else -.086), c.z - hips.z).length(); var top := c.y + sqrt(maxf(.05, Climb.LEG * Climb.LEG - fl * fl)); low = minf(low, top - hips.y)
	climb.hip = lerpf(climb.hip, clampf(low, -.34, 0.0), 1.0 - exp(-dt * 30.0)); s.set_bone_pose_position(0, s.get_bone_pose_position(0) + Vector3(0, climb.hip * climb.w, 0))
	for i in 2:
		var A: Transform3D = a0 if i == 0 else a1; var rest := s.get_bone_global_rest(Human.FT_R if i == 0 else Human.FT_L); var B := Basis(Vector3.RIGHT, -float(climb.tip[i])) * rest.basis
		var want := Transform3D(Basis(A.basis.get_rotation_quaternion().slerp(B.get_rotation_quaternion(), climb.w)).scaled(A.basis.get_scale()), Vector3.ZERO); var to: Vector3 = A.origin.lerp(out[i], climb.w)
		if i == 0: _leg(s, Human.TH_R, Human.SH_R, Human.FT_R, want, to)
		else: _leg(s, Human.TH_L, Human.SH_L, Human.FT_L, want, to)
		climb.miss = maxf(climb.miss * float(i), s.get_bone_global_pose(Human.FT_R if i == 0 else Human.FT_L).origin.distance_to(to))
	if climb.w <= 0.0: climb.f = {}
	_f = [0.0, 0.0]; _drop = 0.0
	if bars != Transform3D.IDENTITY: for b in [5, 8]: _arm(s, b, bars)

## The hand goes where the grip went and stays wrapped round it; the elbow keeps to its own side.
static func _arm(s: Skeleton3D, up: int, x: Transform3D) -> void:
	var U := s.get_bone_global_pose(up); var E := s.get_bone_global_pose(up + 1).origin; var W0 := s.get_bone_global_pose(up + 2); var to := x * W0.origin; var a := U.origin.distance_to(E); var b := E.distance_to(W0.origin)
	var full := to - U.origin; var d := clampf(full.length(), .08, (a + b) * .998); var dir := full.normalized(); var pole := E - U.origin; pole = (pole - dir * pole.dot(dir)).normalized(); var ca := clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)
	var E2 := U.origin + dir * a * ca + pole * a * sqrt(1.0 - ca * ca); U.basis = Basis(Quaternion((E - U.origin).normalized(), (E2 - U.origin).normalized())) * U.basis; s.set_bone_global_pose(up, U)
	var F := s.get_bone_global_pose(up + 1); var w := s.get_bone_global_pose(up + 2).origin; F.basis = Basis(Quaternion((w - F.origin).normalized(), (U.origin + dir * d - F.origin).normalized())) * F.basis; s.set_bone_global_pose(up + 1, F)
	var H := s.get_bone_global_pose(up + 2); H.basis = x.basis * W0.basis; s.set_bone_global_pose(up + 2, H)
func _add(s: Skeleton3D, b: int, e: Vector3) -> void: s.set_bone_pose_rotation(b, s.get_bone_pose_rotation(b) * Quaternion.from_euler(e))
func _to(s: Skeleton3D, b: int, e: Vector3, w: float) -> void: s.set_bone_pose_rotation(b, s.get_bone_pose_rotation(b).slerp(Quaternion.from_euler(e + (Vector3(0, 0, .17) if b == 5 else (Vector3(0, 0, -.17) if b == 8 else Vector3.ZERO))), clampf(w, 0, 1)))

static func _leg(s: Skeleton3D, th: int, sh: int, ft: int, foot: Transform3D, to: Vector3) -> void: # bend hip and knee so the ankle lands on a point
	var T := s.get_bone_global_pose(th); var S := s.get_bone_global_pose(sh); var H := T.origin; var K := S.origin; var A := s.get_bone_global_pose(ft).origin; var a := H.distance_to(K); var b := K.distance_to(A)
	var d := clampf(H.distance_to(to), .10, (a + b) * .999); var dir := (to - H).normalized(); var pole := (Vector3(0, 0, -1) - dir * -dir.z).normalized(); var ca := clampf((a * a + d * d - b * b) / (2 * a * d), -1, 1)
	var K2 := H + dir * a * ca + pole * a * sqrt(1.0 - ca * ca); var q := Quaternion((K - H).normalized(), (K2 - H).normalized()); T.basis = Basis(q) * T.basis; s.set_bone_global_pose(th, T)
	S = s.get_bone_global_pose(sh); A = s.get_bone_global_pose(ft).origin; q = Quaternion((A - S.origin).normalized(), (H + dir * d - S.origin).normalized()); S.basis = Basis(q) * S.basis; s.set_bone_global_pose(sh, S)
	var F := s.get_bone_global_pose(ft); F.basis = foot.basis; s.set_bone_global_pose(ft, F)

static func v(x := 0.0, y := 0.0, z := 0.0) -> Vector3: return Vector3(x, y, z)
## Arms (5-10) are absolute, everything else is added to the clip underneath.
static func pose(n: String, t: float, T: float) -> Dictionary:
	var s := sin(t * TAU)
	match n:
		# one hand meets the wall at chest height, the shoulder turns in, the face turns away
		"fend_r": return {"y": -.03, 0: v(0, .18, 0), 1: v(.03, .16, 0), 2: v(.02, .20, -.03), 3: v(0, -.10, 0), 4: v(-.04, -.38, .05), 5: v(.62, .10, .02), 6: v(1.42, 0, -.06), 7: v(.85), 17: v(0, 0, .05)}
		"fend_l": return {"y": -.03, 0: v(0, -.18, 0), 1: v(.03, -.16, 0), 2: v(.02, -.20, .03), 3: v(0, .10, 0), 4: v(-.04, .38, -.05), 8: v(.62, -.10, -.02), 9: v(1.42, 0, .06), 10: v(.85), 18: v(0, 0, -.05)}
		# the shoulder that was hit goes back, that arm tucks against the ribs, the eyes go to what did it
		"barge_r": return {0: v(0, -.10, 0), 1: v(0, -.14, .03), 2: v(.02, -.24, .06), 3: v(0, .10, 0), 4: v(-.05, -.30, -.04), 5: v(-.18, .10, .03), 6: v(1.00), 17: v(0, 0, .10)}
		"barge_l": return {0: v(0, .10, 0), 1: v(0, .14, -.03), 2: v(.02, .24, -.06), 3: v(0, -.10, 0), 4: v(-.05, .30, .04), 8: v(-.18, -.10, -.03), 9: v(1.00), 18: v(0, 0, -.10)}
		"graze_r": return {1: v(0, -.05, .05), 2: v(0, -.10, .06), 4: v(0, 0, -.05), 17: v(0, 0, .08)}
		"graze_l": return {1: v(0, .05, -.05), 2: v(0, .10, -.06), 4: v(0, 0, .05), 18: v(0, 0, -.08)}
		"stumble": return {"y": -.05, 0: v(-.07), 1: v(-.12, 0, .04 * s), 2: v(-.10), 4: v(.18), 5: v(.28 + .12 * s, 0, .20), 6: v(.80), 8: v(.24 - .12 * s, 0, -.22), 9: v(.78)}
		"flinch": return {"y": -.04, 0: v(.04), 1: v(.05, .08, 0), 2: v(.02, .14, 0), 3: v(-.05), 4: v(-.10, .22, .07), 5: v(.55, 0, .02), 6: v(1.62, 0, -.18), 7: v(.35), 8: v(.12, 0, -.04), 9: v(.72)}
		"clutch": return {1: v(-.05, 0, .02), 2: v(-.06, .05, .02), 4: v(-.20, -.10, 0), 5: v(.30, .25, -.10), 6: v(1.75, 0, -.55), 7: v(.1), 8: v(.02, 0, -.06), 9: v(.42)}
		"back_look": return {1: v(0, .18, 0), 2: v(0, .34, 0), 3: v(0, .35, 0), 4: v(0, .55, 0)}
		"land": return {1: v(-.14), 2: v(-.12), 4: v(.15), 5: v(.12, 0, .20), 6: v(.72), 8: v(.12, 0, -.20), 9: v(.72)}
		"sorry": return {2: v(-.08), 4: v(-.20 * absf(sin(t * PI * 2.0))), 5: v(.80, 0, -.10), 6: v(1.85, 0, -.10), 7: v(-.35)}
		"shrug": return {2: v(.03), 4: v(-.02, .15, .14), 5: v(.12, 0, .12), 6: v(1.18, 0, .40), 7: v(0, 1.1, 0), 8: v(.12, 0, -.12), 9: v(1.18, 0, -.40), 10: v(0, -1.1, 0), 17: v(0, 0, .16), 18: v(0, 0, -.16)}
		"watch": return {2: v(-.06, .10, 0), 3: v(-.10), 4: v(-.32, .22, 0), 8: v(.62, 0, .18), 9: v(1.42, 0, .85), 10: v(0, -.5, 0), 5: v(.52, 0, -.05), 6: v(1.35, 0, -.72)} if t < .9 else {}
		"scratch": return {2: v(0, -.06, .04), 4: v(-.10, -.16, -.16), 5: v(1.15, 0, .62), 6: v(2.30 + .09 * sin(T * 22.0), 0, -.30), 7: v(-.3)}
		"stretch": return {"y": .012, 0: v(.05), 1: v(.13), 2: v(.17), 4: v(.24, 0, .10 * s), 5: v(2.75, 0, .22 + .05 * s), 6: v(.55), 8: v(2.75, 0, -.22 + .05 * s), 9: v(.55), 17: v(0, 0, .2), 18: v(0, 0, -.2)}
		"yawn": return {1: v(.06), 2: v(.10), 4: v(.22), 5: v(1.35, 0, -.12), 6: v(2.18, 0, -.42), 7: v(-.25), 8: v(.15, 0, -.35), 9: v(.35)}
		"shiver": return {1: v(-.08), 2: v(-.14, .02 * sin(T * 40.0), 0), 3: v(-.08), 4: v(-.08, .03 * sin(T * 37.0), 0), 5: v(.72, 0, -.32), 6: v(1.95 + .12 * sin(T * 11.0), 0, -.75), 8: v(.66, 0, .32), 9: v(1.95 - .12 * sin(T * 11.0), 0, .75), 17: v(0, 0, .14), 18: v(0, 0, -.14)}
		"sigh": return {1: v(.05 - .16 * t), 2: v(.10 - .26 * t), 3: v(-.10 * t), 4: v(.06 - .34 * t), 17: v(0, 0, .14 - .2 * t), 18: v(0, 0, -.14 + .2 * t)}
		"roll": return {2: v(.04, .10 * s, 0), 3: v(0, 0, .22 * s), 4: v(-.05, .10 * s, .30 * s), 5: v(-.10, 0, .16), 6: v(.45), 17: v(.15 * cos(t * 12.0), 0, .15 * sin(t * 12.0)), 18: v(.15 * cos(t * 12.0), 0, -.15 * sin(t * 12.0))}
		"pant": return {"y": -.07, 0: v(-.42), 1: v(-.36), 2: v(-.20 + .07 * sin(T * 8.5)), 4: v(.42), 5: v(.88, 0, .02), 6: v(.22), 8: v(.88, 0, -.02), 9: v(.22)}
		"dust": return {1: v(-.06), 2: v(-.10, .08 * s, 0), 4: v(-.40, .10 * s, 0), 5: v(.62 + .16 * sin(T * 17.0), 0, -.22), 6: v(1.25, 0, -.55), 8: v(.52 - .16 * sin(T * 17.0), 0, .22), 9: v(1.30, 0, .55)}
		"wave": return {2: v(0, -.05, .04), 4: v(.04, 0, -.08), 5: v(2.05, 0, .55), 6: v(1.05, 0, .35 * sin(T * 13.0)), 7: v(0, 0, .30 * sin(T * 13.0))}
		"point": return {0: v(0, .12, 0), 2: v(0, .16, 0), 4: v(0, -.18, 0), 5: v(1.50, 0, .02), 6: v(.08), 8: v(.05, 0, -.1), 9: v(.35)}
		"rant": return {1: v(-.06), 2: v(-.04, .12 * s, 0), 4: v(.05, .16 * s, .06 * s), 5: v(.42 + .16 * sin(T * 8.0), 0, .10), 6: v(1.25 + .22 * sin(T * 8.0 + .6), 0, .18), 7: v(0, .7, 0), 8: v(.10, 0, -.08), 9: v(.55 + .10 * sin(T * 8.0), 0, 0)}
		"nod": return {4: v(-.24 * absf(sin(t * PI * 2.0)))}
		"shake": return {4: v(-.06, .34 * sin(t * TAU * 2.0), 0)}
		"around": return {2: v(0, .20 * s, 0), 3: v(0, .32 * s, 0), 4: v(.03, .55 * s, 0)}
		"peek": return {2: v(-.05), 3: v(-.14), 4: v(-.34, -.06, 0), 5: v(.66, 0, -.16), 6: v(1.52 + .03 * sin(T * 14.0)), 7: v(.1)}
		"cover": return {"y": -.05, 1: v(-.12), 2: v(-.14), 4: v(-.22), 5: v(2.35, 0, .28), 6: v(1.55, 0, -.55), 8: v(2.25, 0, -.28), 9: v(1.65, 0, .55)}
		"tap": return {4: v(-.05, .12, 0), 5: v(.30, 0, .22), 6: v(1.45, 0, -.95), 13: v(.16 * maxf(0.0, sin(T * 15.0))), 27: v(.10 * maxf(0.0, sin(T * 15.0)))}
	return {}
