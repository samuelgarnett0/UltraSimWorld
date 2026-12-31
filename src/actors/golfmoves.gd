class_name GolfMoves
extends RefCounted
## Golf, set out like the cricket (CricMoves). He stands side on: the ball's in front of him, the flag's away to his left. The club runs from his left hand through his right.
const LEN := {g_set = 1.8, g_up = .85, g_swing = 1.15, g_chip = .85, g_putt = 1.8, g_pback = .7, g_ptap = .95, g_lean = 2.4, g_fist = 1.3, g_sag = 1.8, g_look = 2.2}
const LOOP := ["g_set", "g_putt", "g_lean", "g_look"]
const HIT := {g_swing = .24, g_chip = .30, g_ptap = .26} ## how far through the club meets the ball
const REACH := {drive = .80, iron = .70, wedge = .62, putt = .43} ## how far in front of his feet the ball sits
static func v(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
static func b(o: Dictionary, grip: Vector3, d: Vector3) -> Dictionary:
	d = d.normalized(); o.HL = grip; o.HR = grip + d * .105; o.PL = o.get("PL", v(-.8, -.5, .3)); o.PR = o.get("PR", v(.7, -.6, .4)); return o
static func K(n: String) -> Array:
	var S := {p = v(.0, -.09, .05), r0 = v(-.34, 0, 0), r1 = v(-.16, 0, .02), r2 = v(-.10, 0, 0), look = v(-.34, 0, 0), FL = v(-.21, 0, -.02), tL = v(0, .28, 0), FR = v(.21, 0, -.02), tR = v(0, -.12, 0), KL = v(-.15, 0, -1), KR = v(.15, 0, -1)}
	var at_ := b(S.duplicate(), v(-.02, .80, -.33), v(.0, -.80, -.42))
	var top := b({p = v(.05, -.10, .05), r0 = v(-.26, -.62, .04), r1 = v(-.18, -.36, 0), r2 = v(-.10, -.40, 0), look = v(-.36, 1.15, 0), FL = v(-.21, .01, -.02), tL = v(-.18, .10, 0), FR = v(.21, 0, -.02), tR = v(0, -.15, 0), KL = v(.15, 0, -1), KR = v(.20, 0, -1), PL = v(-.6, -.5, -.6), PR = v(.5, -1, .3)}, v(.30, 1.42, -.02), v(-.55, .34, .50))
	var hit := b({p = v(-.08, -.10, .04), r0 = v(-.32, .42, -.03), r1 = v(-.16, .06, 0), r2 = v(-.10, .0, 0), look = v(-.36, -.35, 0), FL = v(-.21, 0, -.02), tL = v(0, .35, 0), FR = v(.20, .02, -.03), tR = v(-.30, .25, 0), KL = v(-.15, 0, -1), KR = v(-.15, 0, -1)}, v(-.08, .81, -.34), v(.05, -.80, -.42))
	var thru := b({p = v(-.13, -.05, .0), r0 = v(-.18, .95, -.02), r1 = v(-.08, .24, 0), r2 = v(-.04, .24, 0), look = v(-.22, -.30, 0), FL = v(-.21, 0, -.02), tL = v(0, .8, 0), FR = v(.17, .06, -.04), tR = v(-.75, .7, 0), KL = v(-.6, 0, -1), KR = v(-.7, 0, -.8), PL = v(-.2, -.8, .5), PR = v(.6, -.6, .1)}, v(-.46, 1.16, -.24), v(-.80, .12, -.36))
	var fin := b({p = v(-.17, -.02, -.02), r0 = v(-.04, 1.45, .0), r1 = v(.03, .30, 0), r2 = v(.05, .28, 0), look = v(.10, .05, 0), FL = v(-.21, 0, -.02), tL = v(0, 1.0, 0), FR = v(.12, .07, -.04), tR = v(-1.05, 1.2, 0), KL = v(-1, 0, -.4), KR = v(-1, 0, -.2), PL = v(-.5, -.6, .7), PR = v(-.4, -.7, -.6)}, v(-.22, 1.50, .16), v(.50, -.30, .52))
	var P := {p = v(.0, -.10, .06), r0 = v(-.46, 0, 0), r1 = v(-.22, 0, 0), r2 = v(-.14, 0, 0), look = v(-.40, 0, 0), FL = v(-.15, 0, -.02), tL = v(0, .10, 0), FR = v(.15, 0, -.02), tR = v(0, -.05, 0), KL = v(-.05, 0, -1), KR = v(.05, 0, -1), PL = v(-1, -.2, .2), PR = v(1, -.2, .2)}
	var pt := b(P.duplicate(), v(-.01, .84, -.32), v(0, -.90, -.10))
	match n:
		"g_set": return [[0, "s", at_], [.30, "s", b(S.duplicate(), v(-.01, .81, -.33), v(.13, -.78, -.42))], [.55, "s", at_], [.78, "s", b(S.merged({look = v(-.10, 1.05, 0)}, true), v(-.02, .80, -.33), v(.0, -.80, -.42))], [1, "s", at_]] # a waggle, and a look up the hole
		"g_up": return [[0, "s", at_], [.36, "s", b({p = v(.03, -.10, .05), r0 = v(-.30, -.22, .02), r1 = v(-.18, -.18, 0), r2 = v(-.10, -.20, 0), look = v(-.36, .55, 0), FL = v(-.21, 0, -.02), FR = v(.21, 0, -.02), KL = v(0, 0, -1), KR = v(.18, 0, -1)}, v(.22, .92, -.33), v(.84, -.10, -.34))], [.68, "s", b({p = v(.05, -.10, .05), r0 = v(-.27, -.48, .04), r1 = v(-.18, -.30, 0), r2 = v(-.10, -.34, 0), look = v(-.36, .95, 0), FL = v(-.21, .01, -.02), FR = v(.21, 0, -.02), KL = v(.1, 0, -1), KR = v(.20, 0, -1), PL = v(-.6, -.5, -.6), PR = v(.5, -1, .3)}, v(.36, 1.24, -.16), v(.30, .88, .10))], [1, "s", top]]
		"g_swing": return [[0, "s", top], [.12, "i", b({p = v(-.02, -.14, .05), r0 = v(-.32, -.10, .0), r1 = v(-.18, -.22, 0), r2 = v(-.10, -.28, 0), look = v(-.40, .55, 0), FL = v(-.21, 0, -.02), tL = v(0, .3, 0), FR = v(.21, 0, -.02), KL = v(-.15, 0, -1), KR = v(.05, 0, -1), PR = v(.5, -1, .2)}, v(.22, 1.04, -.26), v(.72, .50, .05))], [.24, "i", hit], [.38, "o", thru], [.60, "s", fin], [1, "s", fin]]
		"g_chip": return [[0, "s", at_], [.18, "s", b({p = v(.0, -.10, .05), r0 = v(-.32, -.14, .02), r1 = v(-.17, -.10, 0), r2 = v(-.10, -.10, 0), look = v(-.36, .22, 0), FL = v(-.19, 0, -.02), FR = v(.19, 0, -.02)}, v(.15, .85, -.33), v(.70, -.42, -.36))], [.30, "i", hit], [.55, "o", b({p = v(-.07, -.07, .03), r0 = v(-.24, .60, 0), r1 = v(-.12, .12, 0), r2 = v(-.06, .12, 0), look = v(-.24, .10, 0), FL = v(-.21, 0, -.02), tL = v(0, .5, 0), FR = v(.19, .03, -.03), tR = v(-.45, .4, 0), KL = v(-.4, 0, -1), KR = v(-.4, 0, -1)}, v(-.36, .92, -.32), v(-.74, -.36, -.38))], [1, "s", b({p = v(-.07, -.06, .03), r0 = v(-.20, .70, 0), r1 = v(-.10, .14, 0), r2 = v(-.04, .14, 0), look = v(-.10, .25, 0), FL = v(-.21, 0, -.02), tL = v(0, .5, 0), FR = v(.19, .03, -.03), tR = v(-.45, .4, 0), KL = v(-.4, 0, -1), KR = v(-.4, 0, -1)}, v(-.34, .95, -.32), v(-.64, -.40, -.36))]]
		"g_putt": return [[0, "s", pt], [.5, "s", b(P.merged({look = v(-.34, .75, 0)}, true), v(-.01, .84, -.32), v(.0, -.90, -.10))], [1, "s", pt]]
		"g_pback": return [[0, "s", pt], [1, "s", b(P.merged({r1 = v(-.22, -.06, .04)}, true), v(.09, .85, -.32), v(.20, -.88, -.10))]]
		"g_ptap": return [[0, "s", b(P.merged({r1 = v(-.22, -.06, .04)}, true), v(.09, .85, -.32), v(.20, -.88, -.10))], [.26, "i", b(P.duplicate(), v(-.02, .84, -.32), v(.0, -.90, -.10))], [.55, "o", b(P.merged({r1 = v(-.22, .07, -.04)}, true), v(-.13, .85, -.32), v(-.24, -.87, -.10))], [1, "s", b(P.merged({r1 = v(-.20, .07, -.04), look = v(-.26, .9, 0)}, true), v(-.12, .86, -.32), v(-.20, -.88, -.10))]]
		"g_lean", "g_look": # propped on it, watching
			var c := v(.30, .93, -.12); var q := {p = v(.03, -.025, 0), r0 = v(-.02, 0, .04), r1 = v(-.02, 0, .02), look = v(-.05, .20, 0), FL = v(-.11, 0, -.04), tL = v(0, .2, 0), FR = v(.13, 0, .03), tR = v(0, -.2, 0), HR = c, HL = v(-.25, .90, .02), PL = v(-.8, -.3, 1), PR = v(1, -.5, .3)}; var q2 := q.merged({p = v(.035, -.03, 0), look = v(-.05, -.25, 0)}, true)
			if n == "g_look": q = q.merged({HL = v(-.10, 1.60, -.22), PL = v(-1, -.1, -.2), look = v(.02, .1, 0)}, true); q2 = q.merged({look = v(.04, .35, 0)}, true)
			return [[0, "s", q], [.5, "s", q2], [1, "s", q]]
		"g_fist": return [[0, "s", {HR = v(.26, .95, -.20)}], [.22, "o", {p = v(0, -.12, 0), r0 = v(-.18, .20, 0), r1 = v(-.12, .10, 0), look = v(-.20, 0, 0), HL = v(-.22, 1.42, -.34), PL = v(-.6, -1, .2), HR = v(.32, .90, -.12)}], [.38, "i", {p = v(0, -.16, 0), r0 = v(-.26, .10, 0), r1 = v(-.16, 0, 0), look = v(-.26, 0, 0), HL = v(-.26, 1.08, -.28), PL = v(-.7, -.4, .8), HR = v(.32, .88, -.12)}], [.7, "s", {p = v(0, -.03, 0), look = v(.08, 0, 0), HL = v(-.24, 1.30, -.30), PL = v(-.6, -.8, .4), HR = v(.30, .92, -.14)}], [1, "s", {HR = v(.26, .95, -.20)}]]
		"g_sag": return [[0, "s", {HR = v(.24, .92, -.16)}], [.4, "s", {p = v(0, -.06, .05), r0 = v(.02, 0, 0), r1 = v(-.24, 0, 0), r2 = v(-.18, 0, 0), look = v(-.65, 0, 0), HL = v(-.26, .86, -.06), HR = v(.24, .88, -.18)}], [.75, "s", {p = v(0, -.06, .05), r1 = v(-.22, 0, 0), r2 = v(-.18, 0, 0), look = v(-.50, .3, 0), HL = v(-.26, .86, -.06), HR = v(.24, .88, -.18)}], [1, "s", {look = v(-.3, 0, 0), HR = v(.24, .92, -.16)}]]
	return [[0, "s", at_], [1, "s", at_]]
static func club(k: String) -> Node3D: ## grip at the top, shaft down -Y, face to +Z
	var m := MK.new(); var l: float = {drive = 1.13, iron = .99, wedge = .94, putt = .90}[k]; m.cyl(Vector3(0, .06, 0), Vector3(0, -.24, 0), .0155, .013, 8, Color("22262e")); m.cyl(Vector3(0, -.24, 0), Vector3(0, -l, 0), .0075, .0055, 6, Color("d7dde4") if k != "drive" else Color("39424f"))
	match k:
		"drive": m.box(Vector3(.055, -l - .012, -.03), Vector3(.115, .058, .095), Color("23486f")); m.box(Vector3(.055, -l - .012, .02), Vector3(.10, .046, .008), Color("c9d3dc"))
		"putt": m.box(Vector3(.035, -l - .004, -.012), Vector3(.115, .026, .04), Color("b9c3cd")); m.box(Vector3(.035, -l + .010, -.012), Vector3(.012, .004, .038), Color("c8323a"))
		_: m.box(Vector3(.040, -l - .010, .004), Vector3(.085, .046 if k == "iron" else .056, .014), Color("cbd4dc")); m.box(Vector3(.012, -l + .012, 0), Vector3(.020, .03, .016), Color("aab4be"))
	var n := MeshInstance3D.new(); n.mesh = m.commit(Mats.toon(0.0)); return n
static func put(n: Node3D, h: Human, a := "", u := 0.0) -> void: ## gripped where his hands are, pointing where the swing says rather than where his palms happen to be
	var S := h.skel; var X := S.global_transform; var L := X * (S.get_bone_global_pose(10) * Vector3(0, -.075, -.015)); var r := X * (S.get_bone_global_pose(7) * Vector3(0, -.075, -.015)); var g := (L + r) * .5; var d := Vector3(.04, -.93, -.10)
	if a == "" and h.ap.is_playing(): a = h.ap.current_animation; u = clampf(h.ap.current_animation_position / maxf(.01, h.ap.current_animation_length), 0.0, 1.0)
	if a.begins_with("g_") and a not in ["g_lean", "g_look", "g_fist", "g_sag"]:
		var c := PitchMoves.ctrl(a, u); d = (c.HR as Vector3) - (c.HL as Vector3)
	else: g = r + Vector3(0, .05, 0)
	d = (h.global_basis * d).normalized(); n.set_meta("d", d); var f := -h.global_basis.x; f -= d * f.dot(d)
	if f.length() < .15: f = -h.global_basis.z - d * (-h.global_basis.z).dot(d)
	f = f.normalized(); var y := -d; n.global_transform = Transform3D(Basis(y.cross(f), y, f), g - d * .06)
