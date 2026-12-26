class_name Flex
extends SkeletonModifier3D
## Everything the body does on top of its current clip: feet find the ground, eyes follow people, knocks ripple through, small gestures play.

const ACTS := { # seconds, fade in, fade out
	brace = [.62, .16, .45], barge_r = [.55, .20, .45], barge_l = [.55, .20, .45], stumble = [.85, .15, .55], flinch = [.60, .18, .45], land = [.42, .25, .40], sorry = [1.3, .2, .7], shrug = [1.2, .25, .7],
	watch = [2.4, .18, .78], scratch = [2.0, .18, .78], stretch = [3.0, .22, .75], yawn = [2.8, .22, .78], shiver = [2.6, .2, .8], sigh = [2.0, .3, .6], roll = [2.0, .2, .8], pant = [2.8, .15, .8],
	dust = [1.7, .18, .78], wave = [1.7, .2, .75], point = [1.5, .22, .7], rant = [1.6, .2, .75], nod = [.9, .2, .7], shake = [1.1, .2, .75], around = [3.0, .2, .8], peek = [2.6, .18, .8], cover = [1.0, .2, .65], tap = [1.6, .2, .75]}

var h: Human
var acts := [] # [name, time, strength]
var knock := Vector2.ZERO # x sideways, y forwards
var knock_v := Vector2.ZERO
var tilt := Vector2.ZERO # lean from speeding up, slowing down and turning
var dip := 0.0
var dip_v := 0.0
var wall := 0.0 # hands resting on a wall
var wall_to := 0.0
var aim: Node3D # who or what the head turns towards
var gaze := Vector2.ZERO
var feet := true
var floor_y := NAN # flat floor when indoors
var cold := 0.0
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
func land(v: float) -> void: dip_v -= clampf(v * .22, .3, 2.2); act("land", clampf(v / 9.0, .3, 1.0))

func _process_modification() -> void:
	var s := get_skeleton(); if s == null or h == null: return
	var dt := clampf(get_process_delta_time(), 0.0, .05); _t += dt; var g := h.global_transform; var o := g.origin
	var vel := (o - _lp) / maxf(dt, .001) if _lp != Vector3.ZERO and o.distance_to(_lp) < 2.0 else Vector3.ZERO; _lp = o; var ya := g.basis.get_euler().y
	vel = _lv.lerp(vel, 1.0 - exp(-dt * 14)); var acc := (vel - _lv) / maxf(dt, .001); _lv = vel; var la := g.basis.inverse() * acc; var turn := wrapf(ya - _ly, -PI, PI) / maxf(dt, .001); _ly = ya
	var sp := Vector2(vel.x, vel.z).length(); tilt = tilt.lerp(Vector2(clampf(turn * sp * .020, -.24, .24), clampf(-la.z * .016, -.22, .16)), 1.0 - exp(-dt * 7))
	knock_v += (-knock * 150.0 - knock_v * 15.0) * dt; knock += knock_v * dt; dip_v += (-dip * 190.0 - dip_v * 19.0) * dt; dip += dip_v * dt; wall = lerpf(wall, wall_to, 1.0 - exp(-dt * 10))
	var hy := dip * .10; var a0 := s.get_bone_global_pose(Human.FT_R); var a1 := s.get_bone_global_pose(Human.FT_L) # where the clip wants the feet
	# ---- trunk
	var pit := -tilt.y - knock.y * .55; var rol := tilt.x - knock.x * .55; var br := sin(_t * (3.2 + puff * 5.5)) * (.010 + puff * .035)
	_add(s, 0, Vector3(pit * .25, 0, rol * .35)); _add(s, 1, Vector3(pit * .45, 0, rol * .35)); _add(s, 2, Vector3(pit * .55 + br, knock.x * .25, rol * .35)); _add(s, 4, Vector3(-pit * .55 - br * .5, 0, -rol * .55))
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
	if wall > .01:
		for q in [[5, Vector3(1.30, 0, .16)], [6, Vector3(.95, 0, -.10)], [7, Vector3(1.10, 0, 0)], [8, Vector3(1.22, 0, -.16)], [9, Vector3(1.05, 0, .10)], [10, Vector3(1.10, 0, 0)]]: _to(s, q[0], q[1], wall)
		_add(s, 1, Vector3(-.10, 0, 0) * wall); _add(s, 4, Vector3(-.08, 0, 0) * wall)
	# ---- head and eyes
	var want := Vector2.ZERO
	if aim and is_instance_valid(aim) and aim.is_visible_in_tree():
		var l := g.affine_inverse() * (aim.global_position + Vector3(0, 1.55 if aim is Human or aim is Ped or aim is Player else 1.0, 0)) - Vector3(0, 1.58, 0); var y := atan2(-l.x, -l.z)
		if absf(y) < 1.9: want = Vector2(clampf(y, -1.15, 1.15), clampf(atan2(l.y, Vector2(l.x, l.z).length()), -.45, .45))
	gaze = gaze.lerp(want, 1.0 - exp(-dt * 5.5))
	if gaze.length_squared() > .00002: _add(s, 2, Vector3(0, gaze.x * .14, 0)); _add(s, 3, Vector3(gaze.y * .25, gaze.x * .30, 0)); _add(s, 4, Vector3(gaze.y * .55, gaze.x * .46, 0))
	if h is Hero: (h as Hero).eyes.set_shader_parameter("gaze", Vector2(clampf(want.x - gaze.x * .9, -1, 1), clampf(want.y - gaze.y * .8, -1, 1)))
	# ---- feet on kerbs and slopes
	var base := o.y; var dl := [0.0, 0.0]; var on := feet and h.cur != "jump" and h.cur != "fall" and h.cur != "sit" and h.cur != "drive"
	if on:
		for k in 2:
			var fp: Vector3 = g * (a0 if k == 0 else a1) * Vector3(0, 0, -.06); var gy: float = Town.height(fp.x, fp.z) if is_nan(floor_y) else floor_y; dl[k] = clampf(gy - base, -.34, .34) if absf(gy - base) < .5 else 0.0
	for k in 2: _f[k] = lerpf(_f[k], dl[k], 1.0 - exp(-dt * 20))
	_drop = lerpf(_drop, minf(0.0, minf(_f[0], _f[1])), 1.0 - exp(-dt * 14)); hy += _drop
	if absf(hy) > .002 or absf(_f[0]) > .003 or absf(_f[1]) > .003 or absf(pit) + absf(rol) > .01 or not acts.is_empty():
		s.set_bone_pose_position(0, s.get_bone_pose_position(0) + Vector3(0, hy, 0))
		_leg(s, Human.TH_R, Human.SH_R, Human.FT_R, a0, a0.origin + Vector3(0, _f[0], 0)); _leg(s, Human.TH_L, Human.SH_L, Human.FT_L, a1, a1.origin + Vector3(0, _f[1], 0))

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
		"brace": return {"y": -.05, 0: v(.10), 1: v(.16), 2: v(.12), 4: v(-.10, .35, 0), 5: v(1.45, 0, .10), 6: v(1.05, 0, -.15), 7: v(1.1), 8: v(1.35, 0, -.10), 9: v(1.2, 0, .15), 10: v(1.1)}
		"barge_r": return {0: v(0, .22, 0), 1: v(0, .20, -.06), 2: v(.04, .30, -.12), 4: v(-.05, -.55, .06), 5: v(-.35, .2, .06), 6: v(.65), 8: v(.40, 0, -.32), 9: v(.70)}
		"barge_l": return {0: v(0, -.22, 0), 1: v(0, -.20, .06), 2: v(.04, -.30, .12), 4: v(-.05, .55, -.06), 8: v(-.35, -.2, -.06), 9: v(.65), 5: v(.40, 0, .32), 6: v(.70)}
		"stumble": return {"y": -.11, 0: v(-.16, .1, 0), 1: v(-.26, 0, .08 * s), 2: v(-.18), 4: v(.34), 5: v(.85 + .3 * s, 0, .75), 6: v(.55), 8: v(.70 - .3 * s, 0, -.85), 9: v(.6)}
		"flinch": return {"y": -.06, 1: v(-.06), 2: v(-.12, .15, 0), 3: v(-.12), 4: v(-.10, .35, .10), 5: v(1.05, 0, .10), 6: v(2.05, 0, -.35), 8: v(.85, 0, -.10), 9: v(2.0, 0, .35)}
		"land": return {1: v(-.16), 2: v(-.14), 4: v(.16), 5: v(.35, 0, .48), 6: v(.65), 8: v(.35, 0, -.48), 9: v(.65)}
		"sorry": return {2: v(-.08), 4: v(-.20 * absf(sin(t * PI * 2.0))), 5: v(.80, 0, -.10), 6: v(1.85, 0, -.10), 7: v(-.35)}
		"shrug": return {2: v(.03), 4: v(-.02, .15, .18), 5: v(.42, 0, .30), 6: v(1.15, 0, .55), 7: v(0, 1.1, 0), 8: v(.42, 0, -.30), 9: v(1.15, 0, -.55), 10: v(0, -1.1, 0), 17: v(0, 0, .16), 18: v(0, 0, -.16)}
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
		"rant": return {1: v(-.06), 2: v(-.04, .12 * s, 0), 4: v(.05, .16 * s, .06 * s), 5: v(1.05 + .45 * sin(T * 9.0), 0, .50), 6: v(1.15, 0, .30), 8: v(1.05 - .45 * sin(T * 9.0 + 1.0), 0, -.50), 9: v(1.15, 0, -.30)}
		"nod": return {4: v(-.24 * absf(sin(t * PI * 2.0)))}
		"shake": return {4: v(-.06, .34 * sin(t * TAU * 2.0), 0)}
		"around": return {2: v(0, .20 * s, 0), 3: v(0, .32 * s, 0), 4: v(.03, .55 * s, 0)}
		"peek": return {2: v(-.05), 3: v(-.14), 4: v(-.34, -.06, 0), 5: v(.66, 0, -.16), 6: v(1.52 + .03 * sin(T * 14.0)), 7: v(.1)}
		"cover": return {"y": -.05, 1: v(-.12), 2: v(-.14), 4: v(-.22), 5: v(2.35, 0, .28), 6: v(1.55, 0, -.55), 8: v(2.25, 0, -.28), 9: v(1.65, 0, .55)}
		"tap": return {4: v(-.05, .12, 0), 5: v(.30, 0, .22), 6: v(1.45, 0, -.95), 13: v(.16 * maxf(0.0, sin(T * 15.0))), 27: v(.10 * maxf(0.0, sin(T * 15.0)))}
	return {}
