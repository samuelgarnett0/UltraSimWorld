class_name Pockets
extends SkeletonModifier3D
## Hands and pockets. The hand comes up to the opening fingers first, slides in along the way the fingers point, and the cloth hides exactly
## the part that has gone in (people.gdshaderinc, `in_pocket`). Coming out is the same thing backwards, before the arm does anything else.

const REACH := .19 # wrist to fingertips
const MOUTH := Vector3(.158, -.004, -.074) # the opening, from the hips, on the right
const DIR := Vector3(-.50, -1, -.34)
const CUT := Vector3(-.80, -.62, -.10) # square to the slanted opening
const PALM := Vector3(-1, .2, .45)
const WHOLE := {stand_b = [true, true], walk_cold = [true, true], stand_g = [false, true]}
var h: Human
var bow := 0.0 # bent forward over something, from the waist up
var p := Vector2.ZERO # how far along: 0 the arm is its own, .4 fingertips at the opening, 1 in up to the wrist
static var _times := {} # clip -> side -> [from, to] pairs worked out from its key moments

static func inside(clip: String, t: float) -> Array: ## is each hand meant to be in a pocket at this moment of the clip: right, left
	if WHOLE.has(clip): return WHOLE[clip]
	if not clip in Act.CLIPS: return [false, false]
	if not _times.has(clip):
		var sc := Act.score(clip); var r := [[], []]
		for i in 2:
			var c: String = ["ra", "la"][i]; var at: Vector3 = (Act.POCKET_R if i == 0 else Act.POCKET_L)[c]; var on := -1.0; var last := 0.0
			for k in sc.keys:
				if not (k[1] as Dictionary).has(c): continue
				if (k[1][c] as Vector3).is_equal_approx(at):
					if on < 0.0: on = 0.0 if k[0] <= 0.0 else maxf(0.0, float(k[0]) - .55)
					last = k[0]
				elif on >= 0.0: r[i].append([on, last]); on = -1.0
			if on >= 0.0: r[i].append([on, 1e9])
		_times[clip] = r
	return [0, 1].map(func(i): return _times[clip][i].any(func(q): return t >= q[0] and t <= q[1]))

static func of(who: Human) -> Pockets:
	var q := Pockets.new(); q.h = who; who.skel.add_child(q); return q

func _process_modification() -> void:
	var s := get_skeleton(); if s == null or h == null: return
	if bow != 0.0: for b in [1, 2, 4]: var B := s.get_bone_global_pose(b); B.basis = Basis(Vector3.RIGHT, -bow * (.45 if b < 4 else .30)) * B.basis; s.set_bone_global_pose(b, B)
	var g := s.global_transform; var hip := s.get_bone_global_pose(0); var A := []; var N := []
	for i in 2:
		if grab[i] and is_instance_valid(grab[i][0]) and hold[i] > 0.0: _grasp(s, i)
		if p[i] <= 0.0: A.append(Vector4.ZERO); N.append(Vector3.DOWN); continue
		var sx := 1.0 if i == 0 else -1.0; var up := 5 + i * 3; var f := Vector3(DIR.x * sx, DIR.y, DIR.z).normalized(); var m := Vector3(MOUTH.x * sx, MOUTH.y, MOUTH.z)
		var w := smoothstep(0.0, .40, p[i]); var out := 1.0 - smoothstep(.36, 1.0, p[i]); var W0 := s.get_bone_global_pose(up + 2); var U := s.get_bone_global_pose(up); var E0 := s.get_bone_global_pose(up + 1).origin
		var goal := hip * Transform3D(Act.hand(f, Vector3(PALM.x * sx, PALM.y, PALM.z), sx), m - f * (REACH * out - .024 * (1.0 - out)) + Vector3(sx * .016 * out, 0, 0))
		var to := W0.origin.lerp(goal.origin, w) + hip.basis * Vector3(sx * .05, 0, -.02) * sin(w * PI) * .6 # round the hem, not through it
		var pole := (E0 - U.origin).lerp(hip.basis * Vector3(sx * .55, 0, 1.0) * .26, w); var hb := Basis(W0.basis.get_rotation_quaternion().slerp(goal.basis.get_rotation_quaternion(), w)).scaled(W0.basis.get_scale())
		put(s, up, to, hb, pole)
		var at := g * (hip * (m - f * .010)); A.append(Vector4(at.x, at.y, at.z, smoothstep(.30, .42, p[i]))); N.append((g.basis * hip.basis * Vector3(CUT.x * sx, CUT.y, CUT.z)).normalized())
	if h.fing: h.fing.tuck = Vector2(smoothstep(0.0, .3, p.x), smoothstep(0.0, .3, p.y))
	for q: ShaderMaterial in h.skins(): q.set_shader_parameter("pocket_at", A); q.set_shader_parameter("pocket_in", N)

## Arm `up` brought to a point, elbow towards `pole`, hand turned to `hb`. Everything in body space.
static func put(s: Skeleton3D, up: int, to: Vector3, hb: Basis, pole: Vector3) -> void:
	var U := s.get_bone_global_pose(up); var E0 := s.get_bone_global_pose(up + 1).origin; var W := s.get_bone_global_pose(up + 2).origin; var a := U.origin.distance_to(E0); var b := E0.distance_to(W); var full := to - U.origin; var d := clampf(full.length(), .08, (a + b) * .998); var dir := full.normalized()
	pole = (pole - dir * pole.dot(dir)).normalized(); var ca := clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0); var E2 := U.origin + dir * a * ca + pole * a * sqrt(1.0 - ca * ca)
	U.basis = Basis(Quaternion((E0 - U.origin).normalized(), (E2 - U.origin).normalized())) * U.basis; s.set_bone_global_pose(up, U)
	var F := s.get_bone_global_pose(up + 1); var wr := s.get_bone_global_pose(up + 2).origin; F.basis = Basis(Quaternion((wr - F.origin).normalized(), (U.origin + dir * d - F.origin).normalized())) * F.basis; s.set_bone_global_pose(up + 1, F)
	var H := s.get_bone_global_pose(up + 2); H.basis = hb; s.set_bone_global_pose(up + 2, H)

# ---- a hand on something real: a window frame, a door handle. It stays on it however the thing moves.
var grab := [null, null] # [the thing, where on it, which way its surface faces]
var hold := Vector2.ZERO # how firmly: 0 the clip's own arm, 1 on it
func _grasp(s: Skeleton3D, i: int) -> void:
	var sx := 1.0 if i == 0 else -1.0; var up := 5 + i * 3; var n: Node3D = grab[i][0]; var inv := s.global_transform.affine_inverse(); var at: Vector3 = inv * (n.global_transform * (grab[i][1] as Vector3)); var nor: Vector3 = (inv.basis * n.global_basis * (grab[i][2] as Vector3)).normalized()
	var sh := s.get_bone_global_pose(up).origin; var f := ((at - sh).normalized() + Vector3(0, .35, 0)).normalized(); f = (f - nor * f.dot(nor) * .6).normalized(); var goal := Act.hand(f, -nor, sx); var W0 := s.get_bone_global_pose(up + 2); var w := smoothstep(0.0, 1.0, hold[i])
	var hb := Basis(W0.basis.get_rotation_quaternion().slerp(goal.get_rotation_quaternion(), w)).scaled(W0.basis.get_scale())
	put(s, up, W0.origin.lerp(at - f * .125 + nor * .022, w), hb, (s.get_bone_global_pose(up + 1).origin - sh).lerp(Vector3(sx * .5, -.8, .5) * .26, w))
