class_name RugMoves
extends RefCounted
## Rugby, set out like the football and the cricket. r_run and r_fend borrow the legs of the ordinary run and only say what the arms are up to.
const LEN := {r_run = .56, r_fend = .56, r_pass = .46, r_pass_l = .46, r_tackle = 1.0, r_fall = .55, r_fall_l = .55, r_lie = 1.6, r_lie_l = 1.6, r_up = .85, r_ruck = .9, r_jackal = .8, r_try = 1.3, r_catch = .55}
const LOOP := ["r_run", "r_fend", "r_lie", "r_lie_l", "r_ruck", "r_jackal"]
const LEGS := { # arms laid over the run: bone -> how it's held, and how much of the swing is left in it
	r_run = {5: [Vector3(-.42, 0, .30), .12], 6: [Vector3(2.05, 0, -.35), .05]},
	r_fend = {5: [Vector3(-.42, 0, .30), .12], 6: [Vector3(2.05, 0, -.35), .05], 8: [Vector3(1.42, 0, -.42), .05], 9: [Vector3(.12, 0, 0), .0]}}
static func v(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
static func K(n: String) -> Array:
	var prone := {p = v(0, -.77, -.12), r0 = v(-1.38, 0, 0), r1 = v(.02, 0, 0), r2 = v(.05, 0, 0), look = v(.45, 0, 0), FL = v(-.14, .10, .78), tL = v(-1.35, 0, 1), FR = v(.14, .10, .82), tR = v(-1.35, 0, 1), KL = v(-.3, -1, .1), KR = v(.3, -1, .1), HL = v(-.30, .10, -.86), HR = v(.30, .10, -.86), PL = v(-1, .2, .2), PR = v(1, .2, .2)}
	var side := {p = v(.10, -.78, 0), r0 = v(-.35, .10, -1.42), r1 = v(-.20, 0, .05), r2 = v(-.12, 0, .05), look = v(-.10, 0, -.10), FL = v(-.55, .30, -.10), tL = v(-.9, 0, 1), FR = v(-.72, .10, .10), tR = v(-.9, 0, 1), KL = v(.1, .4, -1), KR = v(.1, .1, -1), HL = v(.45, .22, -.42), HR = v(.62, .12, -.34), PL = v(0, 1, .1), PR = v(.2, .4, .6)}
	match n:
		"r_pass": return [[0, "s", {p = v(0, -.10, 0), r0 = v(-.16, .15, 0), FL = v(-.10, .05, -.32), FR = v(.10, .10, .34), tR = v(-.7, 0, .6), HL = v(-.10, 1.10, -.34), HR = v(.16, 1.08, -.32)}], # across the body, off the hip
			[.26, "s", {p = v(-.02, -.12, 0), r0 = v(-.18, .55, 0), r1 = v(-.08, .16, 0), look = v(-.05, -.95, 0), FL = v(-.10, 0, -.20), FR = v(.10, .16, .18), tR = v(-.8, 0, .4), HL = v(-.44, 1.02, -.10), HR = v(-.22, .98, -.22), PL = v(-1, -.1, .5), PR = v(.2, -.8, .2)}],
			[.55, "i", {p = v(.02, -.11, 0), r0 = v(-.16, -.45, 0), r1 = v(-.06, -.18, 0), look = v(-.05, -.60, 0), FL = v(-.10, .02, .06), FR = v(.12, .10, -.20), HL = v(.30, 1.16, -.52), HR = v(.62, 1.18, -.30), PL = v(-.2, -.9, .2), PR = v(.6, -.7, .2)}],
			[.74, "o", {p = v(.02, -.10, 0), r0 = v(-.14, -.60, 0), r1 = v(-.06, -.20, 0), look = v(-.02, -.45, 0), FL = v(-.10, .10, .24), tL = v(-.6, 0, .6), FR = v(.12, .02, -.30), HL = v(.38, 1.30, -.46), HR = v(.70, 1.34, -.20), PL = v(-.2, -.9, .2), PR = v(.6, -.7, .2)}], [1, "s", {FL = v(-.10, .10, .28), tL = v(-.7, 0, .6), FR = v(.12, 0, -.26)}]]
		"r_tackle": return [[0, "s", {p = v(0, -.20, -.04), r0 = v(-.45, 0, 0), FL = v(-.12, 0, .16), FR = v(.12, .06, -.26), HL = v(-.46, 1.0, -.34), HR = v(.46, 1.0, -.34)}], # low, shoulder first, arms round the knees
			[.20, "o", {p = v(0, -.36, -.30), r0 = v(-1.10, 0, 0), r1 = v(.05, 0, 0), look = v(.55, 0, 0), FL = v(-.12, .10, .50), tL = v(-1.1, 0, 1), FR = v(.12, .20, .56), tR = v(-1.1, 0, 1), KL = v(-.2, -.6, -1), KR = v(.2, -.6, -1), HL = v(-.44, .66, -.92), HR = v(.44, .66, -.92), PL = v(-1, .1, 0), PR = v(1, .1, 0)}],
			[.38, "s", prone.merged({p = v(0, -.62, -.30), HL = v(-.12, .46, -1.02), HR = v(.12, .46, -1.02)}, true)], [.58, "i", prone.merged({p = v(0, -.77, -.30), HL = v(-.14, .16, -1.02), HR = v(.14, .16, -1.02)}, true)], [1, "s", prone.merged({p = v(0, -.77, -.30)}, true)]]
		"r_try": return [[0, "s", {p = v(0, -.12, 0), r0 = v(-.40, 0, 0), FL = v(-.12, 0, -.30), FR = v(.12, .20, .36), tR = v(-.9, 0, 1), HL = v(-.10, 1.12, -.36), HR = v(.12, 1.12, -.36)}],
			[.20, "o", {p = v(0, -.12, -.20), r0 = v(-1.15, 0, 0), r1 = v(.10, 0, 0), look = v(.60, 0, 0), FL = v(-.14, .60, .66), tL = v(-1.2, 0, 1), FR = v(.14, .70, .70), tR = v(-1.2, 0, 1), KL = v(-.2, -1, -.2), KR = v(.2, -1, -.2), HL = v(-.12, 1.10, -1.02), HR = v(.12, 1.10, -1.02), PL = v(-1, .1, 0), PR = v(1, .1, 0)}],
			[.38, "i", prone.merged({p = v(0, -.72, -.20), HL = v(-.11, .14, -1.04), HR = v(.11, .14, -1.04)}, true)], [.75, "s", prone.merged({p = v(0, -.77, -.24), HL = v(-.11, .14, -1.04), HR = v(.11, .14, -1.04)}, true)], [1, "s", prone.merged({p = v(0, -.77, -.24), HL = v(-.11, .14, -1.04), HR = v(.11, .14, -1.04)}, true)]]
		"r_fall": return [[0, "s", {p = v(0, -.12, 0), r0 = v(-.30, 0, -.10), FL = v(-.12, .05, -.26), FR = v(.12, .10, .28), HL = v(-.02, 1.08, -.30), HR = v(.14, 1.04, -.26)}], [.55, "i", side.merged({p = v(.10, -.66, 0), HL = v(.20, .62, -.36), HR = v(.40, .50, -.30)}, true)], [.75, "o", side.merged({p = v(.10, -.72, 0)}, true)], [1, "s", side]]
		"r_lie": return [[0, "s", side], [.5, "s", side.merged({p = v(.10, -.775, 0), r1 = v(-.17, 0, .05), look = v(-.06, .10, -.10)}, true)], [1, "s", side]]
		"r_up": return [[0, "s", prone], [.34, "s", {p = v(0, -.52, .02), r0 = v(-.95, 0, 0), r1 = v(-.10, 0, 0), look = v(.40, 0, 0), FL = v(-.14, .02, -.12), tL = v(-.2, 0, .2), KL = v(-.4, 0, -1), FR = v(.14, .10, .50), tR = v(-1.2, 0, 1), KR = v(.2, -1, -.4), HL = v(-.24, .10, -.50), HR = v(.24, .10, -.50)}], [.68, "s", {p = v(0, -.24, 0), r0 = v(-.50, 0, 0), FL = v(-.12, 0, -.20), FR = v(.12, .04, .22), HL = v(-.34, .84, -.34), HR = v(.34, .84, -.30)}], [1, "s", {}]]
		"r_ruck":
			var R_ := func(y: float, z: float) -> Dictionary: return {p = v(0, -.34 + y, -.10 + z), r0 = v(-1.12, 0, 0), r1 = v(-.02, 0, 0), look = v(.42, 0, 0), FL = v(-.20, 0, -.10), tL = v(-.2, .2, 0), FR = v(.20, .02, .46), tR = v(-1.0, -.1, .2), KL = v(-.4, 0, -1), KR = v(.3, -.2, -1), HL = v(-.44, .78, -.80), HR = v(.44, .78, -.80), PL = v(-1, .2, .1), PR = v(1, .2, .1)}
			return [[0, "s", R_.call(0.0, 0.0)], [.5, "s", R_.call(-.05, -.06)], [1, "s", R_.call(0.0, 0.0)]]
		"r_jackal":
			var J_ := func(y: float) -> Dictionary: return {p = v(0, -.34, .10 + y), r0 = v(-1.35, 0, 0), r1 = v(-.14, 0, 0), look = v(.30, 0, 0), FL = v(-.32, 0, .02), tL = v(-.2, .3, 0), FR = v(.32, 0, .02), tR = v(-.2, -.3, 0), KL = v(-.5, 0, -1), KR = v(.5, 0, -1), HL = v(-.13, .22 + y, -.60 + y), HR = v(.13, .22 + y, -.60 + y), PL = v(-1, .3, .3), PR = v(1, .3, .3)}
			return [[0, "s", J_.call(0.0)], [.5, "s", J_.call(.08)], [1, "s", J_.call(0.0)]]
		"r_catch": return [[0, "s", {HL = v(-.20, 1.4, -.40), HR = v(.20, 1.4, -.40)}], [.35, "o", {p = v(0, -.08, 0), look = v(.22, 0, 0), HL = v(-.13, 1.52, -.40), HR = v(.13, 1.50, -.40), PL = v(-1, -.4, 0), PR = v(1, -.4, 0)}], [.70, "s", {p = v(0, -.14, 0), r0 = v(-.14, 0, 0), HL = v(-.10, 1.18, -.26), HR = v(.14, 1.10, -.24)}], [1, "s", {HL = v(-.02, 1.12, -.26), HR = v(.18, 1.04, -.20)}]]
	return [[0, "s", {}]]
static func ball() -> MeshInstance3D: ## pointed at both ends, white with a stripe
	var m := MK.new(); var rs := []; for i in 11: var t := float(i) / 10.0; rs.append(t)
	for i in 10: var a := (rs[i] as float); var b_ := (rs[i + 1] as float); m.cyl(Vector3(0, -.145 + a * .29, 0), Vector3(0, -.145 + b_ * .29, 0), maxf(.012, .098 * pow(sin(a * PI), .72)), maxf(.012, .098 * pow(sin(b_ * PI), .72)), 12, Color("f2efe4") if i in [1, 2, 4, 5, 7, 8] else Color("2f6fb0"), i in [0, 9])
	var n := MeshInstance3D.new(); n.mesh = m.commit(Mats.toon(.003)); return n
