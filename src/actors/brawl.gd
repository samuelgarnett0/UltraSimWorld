class_name Brawl extends RefCounted
## Fighting, built from where the feet stand and where the fists go, not from joint angles.
## Forward is -Z, the left foot leads. A key is [when, how it gets there, what changes from the guard]:
##   s smooth, o fast then settling (a strike), i slow then fast (falling into it)
## p hips; r0 r1 r2 hips, waist, chest; look the head, in the world; FL FR feet; tL tR foot pitch, turn, how loose the ankle is; HL HR wrists; PL PR elbows; KL KR knees
const G0 := {"p": Vector3(.0, -.070, .0), "r0": Vector3(-.06, -.48, 0), "r1": Vector3(-.10, .05, 0), "r2": Vector3(-.13, .06, 0), "look": Vector3(-.10, 0, 0),
	"FL": Vector3(-.11, 0, -.27), "tL": Vector3(0, -.22, 0), "FR": Vector3(.14, 0, .27), "tR": Vector3(-.42, -.70, 0),
	"HL": Vector3(-.13, 1.345, -.36), "HR": Vector3(.085, 1.335, -.20), "PL": Vector3(-.40, -1, .15), "PR": Vector3(.45, -1, .15), "KL": Vector3(0, 0, -1), "KR": Vector3(.35, 0, -1), "AIM": Vector3.ZERO}
const LEN := {guard = 1.3, guardw = 1.6, jab = .44, cross = .50, hook = .56, kick = .72, swing = .66, stab = .50, hit = .52, hit2 = .52, block = 1.4, dodge = .50}
static func K(n: String) -> Array:
	match n:
		"jab": return [[0, "s", {}],
			[.13, "s", {p = Vector3(0, -.10, .035), r0 = Vector3(-.05, -.36, 0), r2 = Vector3(-.10, .12, 0), HL = Vector3(-.13, 1.33, -.31)}],
			[.36, "o", {p = Vector3(0, -.115, -.12), r0 = Vector3(-.12, -.78, 0), r1 = Vector3(-.12, -.10, 0), r2 = Vector3(-.12, -.26, 0), look = Vector3(-.16, 0, .06), FL = Vector3(-.11, 0, -.40), HL = Vector3(-.02, 1.42, -.92), HR = Vector3(.075, 1.36, -.24), PL = Vector3(-.5, -1, 0), tR = Vector3(-.75, -.60, 0)}],
			[.46, "s", {p = Vector3(0, -.115, -.125), r0 = Vector3(-.12, -.80, 0), r1 = Vector3(-.12, -.10, 0), r2 = Vector3(-.12, -.28, 0), look = Vector3(-.16, 0, .06), FL = Vector3(-.11, 0, -.40), HL = Vector3(-.02, 1.41, -.90), HR = Vector3(.075, 1.36, -.24), tR = Vector3(-.78, -.60, 0)}],
			[.76, "s", {p = Vector3(0, -.095, -.03), r0 = Vector3(-.07, -.46, 0), FL = Vector3(-.11, 0, -.31), HL = Vector3(-.14, 1.32, -.33)}], [1, "s", {}]]
		"cross": return [[0, "s", {}],
			[.14, "s", {p = Vector3(.02, -.125, .05), r0 = Vector3(-.04, -.72, 0), r2 = Vector3(-.10, -.08, 0), HR = Vector3(.14, 1.32, -.10), tR = Vector3(-.30, -.80, 0)}],
			[.34, "o", {p = Vector3(-.03, -.135, -.16), r0 = Vector3(-.16, .42, 0), r1 = Vector3(-.14, .20, 0), r2 = Vector3(-.12, .34, 0), look = Vector3(-.18, 0, -.08), HR = Vector3(.0, 1.43, -1.0), HL = Vector3(-.12, 1.37, -.22), PR = Vector3(.6, -1, 0), tR = Vector3(-1.0, -.10, 0), FR = Vector3(.12, 0, .22), KR = Vector3(0, 0, -1)}],
			[.46, "s", {p = Vector3(-.03, -.14, -.17), r0 = Vector3(-.17, .50, 0), r1 = Vector3(-.15, .22, 0), r2 = Vector3(-.13, .38, 0), look = Vector3(-.18, 0, -.08), HR = Vector3(-.03, 1.40, -.97), HL = Vector3(-.12, 1.37, -.22), tR = Vector3(-1.05, -.06, 0), FR = Vector3(.12, 0, .22), KR = Vector3(0, 0, -1)}],
			[.78, "s", {p = Vector3(0, -.10, -.04), r0 = Vector3(-.07, -.38, 0), HR = Vector3(.11, 1.30, -.24), tR = Vector3(-.55, -.60, 0)}], [1, "s", {}]]
		"hook": return [[0, "s", {}],
			[.15, "s", {p = Vector3(-.045, -.15, .0), r0 = Vector3(-.10, -.02, .05), r1 = Vector3(-.10, .14, 0), r2 = Vector3(-.10, .20, 0), HL = Vector3(-.36, 1.24, -.16), PL = Vector3(-1, -.5, .4)}],
			[.24, "i", {p = Vector3(-.02, -.13, -.05), r0 = Vector3(-.10, -.50, .02), HL = Vector3(-.40, 1.38, -.42), PL = Vector3(-1, .05, .3), tL = Vector3(-.3, -.5, 0)}],
			[.36, "o", {p = Vector3(.03, -.115, -.08), r0 = Vector3(-.10, -1.18, -.04), r1 = Vector3(-.10, -.20, 0), r2 = Vector3(-.10, -.32, 0), look = Vector3(-.14, -.08, -.08), HL = Vector3(.03, 1.44, -.52), PL = Vector3(-1, .15, -.1), tL = Vector3(-.62, -1.1, 0)}],
			[.50, "s", {p = Vector3(.04, -.12, -.07), r0 = Vector3(-.10, -1.32, -.05), r1 = Vector3(-.10, -.24, 0), r2 = Vector3(-.10, -.38, 0), look = Vector3(-.12, -.16, -.06), HL = Vector3(.20, 1.42, -.38), PL = Vector3(-1, .1, -.3), tL = Vector3(-.60, -1.2, 0)}],
			[.80, "s", {p = Vector3(.0, -.10, -.01), r0 = Vector3(-.06, -.60, 0), HL = Vector3(-.10, 1.31, -.34), tL = Vector3(-.1, -.4, 0)}], [1, "s", {}]]
		"kick": return [[0, "s", {}],
			[.13, "s", {p = Vector3(-.05, -.13, -.05), r0 = Vector3(-.10, -.55, 0), tL = Vector3(0, .35, 0), HR = Vector3(.16, 1.32, -.24)}],
			[.25, "i", {p = Vector3(-.085, -.075, -.06), r0 = Vector3(.02, .40, .22), r1 = Vector3(-.05, .0, -.05), r2 = Vector3(-.06, -.06, -.05), look = Vector3(-.06, 0, .10), tL = Vector3(-.12, .95, 0), FR = Vector3(.25, .56, -.16), tR = Vector3(-.5, .1, 1), KR = Vector3(.5, .5, -1), HR = Vector3(.32, 1.18, -.10)}],
			[.37, "o", {p = Vector3(-.09, -.045, -.05), r0 = Vector3(.12, 1.12, .52), r1 = Vector3(-.10, -.20, -.10), r2 = Vector3(-.10, -.28, -.10), look = Vector3(-.04, 0, .20), tL = Vector3(-.18, 1.5, 0), FR = Vector3(-.10, 1.12, -.86), tR = Vector3(-.6, .1, 1), KR = Vector3(.8, .7, 0), HR = Vector3(.40, .98, .22), PR = Vector3(.6, -.2, 1), HL = Vector3(-.16, 1.36, -.16)}],
			[.47, "s", {p = Vector3(-.09, -.05, -.05), r0 = Vector3(.12, 1.28, .50), r1 = Vector3(-.10, -.22, -.10), r2 = Vector3(-.10, -.30, -.10), look = Vector3(-.04, 0, .18), tL = Vector3(-.18, 1.55, 0), FR = Vector3(-.24, 1.08, -.80), tR = Vector3(-.6, .1, 1), KR = Vector3(.8, .7, 0), HR = Vector3(.42, .96, .24), PR = Vector3(.6, -.2, 1), HL = Vector3(-.16, 1.36, -.16)}],
			[.64, "s", {p = Vector3(-.07, -.07, -.03), r0 = Vector3(.0, .45, .18), look = Vector3(-.08, 0, .06), tL = Vector3(-.06, .8, 0), FR = Vector3(.16, .46, -.14), tR = Vector3(-.4, -.1, .8), KR = Vector3(.4, .4, -1), HR = Vector3(.26, 1.20, -.06)}],
			[.84, "s", {p = Vector3(.0, -.13, .01), r0 = Vector3(-.09, -.36, 0), tL = Vector3(0, .0, 0)}], [1, "s", {}]]
		"swing": return [[0, "s", {HR = Vector3(.24, 1.30, -.17), HL = Vector3(.10, 1.20, -.22), PR = Vector3(1, -.7, .2), PL = Vector3(-.5, -1, -.1), AIM = Vector3(.10, 1, .30)}], # bat or bar, over the shoulder and through
			[.26, "s", {AIM = Vector3(-.25, .55, .80), p = Vector3(.05, -.11, .07), r0 = Vector3(.02, -.88, 0), r1 = Vector3(-.02, -.22, 0), r2 = Vector3(.02, -.38, 0), look = Vector3(-.10, 0, .05), HR = Vector3(.40, 1.50, .16), HL = Vector3(.27, 1.40, .06), PR = Vector3(1, -.2, .3), PL = Vector3(-.2, -1, -.6), tR = Vector3(-.12, -.95, 0), FL = Vector3(-.11, .05, -.24)}],
			[.36, "i", {AIM = Vector3(.85, .45, -.10), p = Vector3(.0, -.12, -.05), r0 = Vector3(-.08, -.30, 0), r1 = Vector3(-.08, .0, 0), r2 = Vector3(-.06, -.10, 0), HR = Vector3(.36, 1.42, -.26), HL = Vector3(.16, 1.36, -.28), PR = Vector3(1, -.4, .2), PL = Vector3(-.4, -1, -.2), FL = Vector3(-.11, 0, -.42), tR = Vector3(-.55, -.55, 0)}],
			[.47, "o", {AIM = Vector3(.10, -.12, -1), p = Vector3(-.03, -.155, -.14), r0 = Vector3(-.16, .48, 0), r1 = Vector3(-.14, .16, 0), r2 = Vector3(-.12, .28, 0), HR = Vector3(.02, 1.24, -.66), HL = Vector3(-.09, 1.20, -.58), FL = Vector3(-.11, 0, -.42), tR = Vector3(-.95, -.15, 0)}],
			[.60, "s", {AIM = Vector3(-1, -.15, -.05), p = Vector3(-.05, -.17, -.13), r0 = Vector3(-.18, .92, 0), r1 = Vector3(-.16, .26, 0), r2 = Vector3(-.14, .40, 0), look = Vector3(-.14, .10, 0), HR = Vector3(-.40, 1.10, -.34), HL = Vector3(-.42, 1.06, -.20), PL = Vector3(-.6, -.6, 1), FL = Vector3(-.11, 0, -.42), tR = Vector3(-1.0, .05, 0)}],
			[.84, "s", {AIM = Vector3(-.10, .95, -.40), p = Vector3(.0, -.11, -.02), r0 = Vector3(-.07, -.28, 0), HR = Vector3(.10, 1.26, -.30), FL = Vector3(-.11, 0, -.31)}], [1, "s", {HR = Vector3(.24, 1.30, -.17), HL = Vector3(.10, 1.20, -.22), PR = Vector3(1, -.7, .2), PL = Vector3(-.5, -1, -.1), AIM = Vector3(.10, 1, .30)}]]
		"stab": return [[0, "s", {}],
			[.18, "s", {p = Vector3(.03, -.15, .06), r0 = Vector3(-.10, -.80, 0), HR = Vector3(.28, 1.02, .10), PR = Vector3(.6, -.2, 1), tR = Vector3(-.25, -.85, 0)}],
			[.36, "o", {p = Vector3(-.02, -.18, -.18), r0 = Vector3(-.18, .34, 0), r1 = Vector3(-.12, .16, 0), r2 = Vector3(-.10, .24, 0), HR = Vector3(.03, 1.16, -.94), PR = Vector3(.6, -1, .2), HL = Vector3(-.20, 1.30, -.20), FL = Vector3(-.11, 0, -.44), tR = Vector3(-1.0, -.15, 0)}],
			[.50, "s", {p = Vector3(-.02, -.18, -.17), r0 = Vector3(-.18, .36, 0), r1 = Vector3(-.12, .16, 0), r2 = Vector3(-.10, .24, 0), HR = Vector3(.03, 1.19, -.88), PR = Vector3(.6, -1, .2), HL = Vector3(-.20, 1.30, -.20), FL = Vector3(-.11, 0, -.44), tR = Vector3(-1.0, -.15, 0)}],
			[.80, "s", {p = Vector3(0, -.10, 0), HR = Vector3(.14, 1.20, -.20), FL = Vector3(-.11, 0, -.31)}], [1, "s", {}]]
		"hit": return [[0, "s", {look = Vector3(.10, .15, .05)}], # one on the jaw: the head goes first, the shoulders follow, a foot catches him
			[.12, "o", {p = Vector3(.02, -.06, .07), r0 = Vector3(.06, -.34, -.04), r1 = Vector3(.10, .16, -.05), r2 = Vector3(.16, .26, -.08), look = Vector3(.36, .72, -.26), HL = Vector3(-.30, 1.20, -.26), HR = Vector3(.26, 1.16, -.16), PL = Vector3(-1, -.7, .2), PR = Vector3(1, -.7, .2)}],
			[.34, "o", {p = Vector3(.03, -.13, .15), r0 = Vector3(.08, -.26, -.05), r1 = Vector3(.12, .16, -.05), r2 = Vector3(.10, .30, -.10), look = Vector3(.16, .55, -.20), HL = Vector3(-.36, 1.08, -.20), HR = Vector3(.34, 1.04, -.02), PL = Vector3(-1, -.5, .3), PR = Vector3(1, -.5, .4), FR = Vector3(.18, 0, .43), tR = Vector3(-.30, -.60, 0), tL = Vector3(.10, -.22, 0)}],
			[.66, "s", {p = Vector3(.01, -.15, .08), r0 = Vector3(-.10, -.42, 0), r1 = Vector3(-.16, .05, 0), look = Vector3(-.12, .10, -.05), HL = Vector3(-.20, 1.22, -.28), HR = Vector3(.16, 1.24, -.14), FR = Vector3(.16, 0, .34)}], [1, "s", {}]]
		"hit2": return [[0, "s", {}], # one in the ribs: folds over it
			[.16, "o", {p = Vector3(-.02, -.12, .09), r0 = Vector3(-.16, -.30, .06), r1 = Vector3(-.36, .05, .08), r2 = Vector3(-.34, .10, .08), look = Vector3(-.42, .10, .12), HL = Vector3(-.10, 1.06, -.30), HR = Vector3(.08, 1.00, -.26), PL = Vector3(-1, -.5, .2), PR = Vector3(1, -.5, .2)}],
			[.40, "s", {p = Vector3(-.02, -.18, .13), r0 = Vector3(-.20, -.32, .06), r1 = Vector3(-.40, .05, .08), r2 = Vector3(-.36, .10, .08), look = Vector3(-.30, .05, .08), HL = Vector3(-.06, 1.00, -.30), HR = Vector3(.05, .96, -.28), PL = Vector3(-1, -.5, .2), PR = Vector3(1, -.5, .2), FR = Vector3(.18, 0, .38)}],
			[.72, "s", {p = Vector3(0, -.14, .05), r1 = Vector3(-.18, .05, 0), HL = Vector3(-.14, 1.24, -.32), HR = Vector3(.10, 1.20, -.22), FR = Vector3(.15, 0, .31)}], [1, "s", {}]]
		"dodge": return [[0, "s", {}], # slips under it and comes up the other side
			[.24, "o", {p = Vector3(.12, -.24, .02), r0 = Vector3(-.20, -.60, -.10), r1 = Vector3(-.22, .0, -.16), r2 = Vector3(-.18, .0, -.14), look = Vector3(-.12, 0, -.16), HL = Vector3(.0, 1.17, -.38), HR = Vector3(.20, 1.16, -.22)}],
			[.52, "s", {p = Vector3(-.04, -.31, -.03), r0 = Vector3(-.24, -.30, .04), r1 = Vector3(-.24, .05, .06), r2 = Vector3(-.18, .05, .06), look = Vector3(-.08, 0, .06), HL = Vector3(-.16, 1.10, -.38), HR = Vector3(.04, 1.10, -.24)}],
			[.78, "s", {p = Vector3(-.08, -.14, -.02), r0 = Vector3(-.10, -.30, .06), HL = Vector3(-.20, 1.30, -.36), HR = Vector3(.0, 1.29, -.22)}], [1, "s", {}]]
		"guardw": return [[0, "s", {HR = Vector3(.24, 1.30, -.17), HL = Vector3(.10, 1.20, -.22), PR = Vector3(1, -.7, .2), PL = Vector3(-.5, -1, -.1), AIM = Vector3(.10, 1, .30)}]] # bat or bar up by the shoulder
		"block": return [[0, "s", {p = Vector3(0, -.13, .03), r1 = Vector3(-.20, .05, 0), r2 = Vector3(-.20, .10, 0), look = Vector3(-.24, 0, 0), HL = Vector3(-.075, 1.42, -.27), HR = Vector3(.075, 1.41, -.23), PL = Vector3(-.12, -1, -.25), PR = Vector3(.12, -1, -.25)}]]
	return [[0, "s", {}]]
static func ctrl(n: String, t: float) -> Dictionary:
	var k := K(n); var o := G0.duplicate(); var i := 0
	while i < k.size() - 2 and t > float(k[i + 1][0]): i += 1
	var a: Dictionary = k[i][2]; var b: Dictionary = k[mini(i + 1, k.size() - 1)][2]; var u := 0.0
	if k.size() > 1: u = clampf((t - float(k[i][0])) / (float(k[i + 1][0]) - float(k[i][0])), 0, 1); u = {s = smoothstep(0.0, 1.0, u), o = 1.0 - pow(1.0 - u, 2.6), i = u * u * (1.6 - .6 * u)}[k[i + 1][1]]
	for q: String in G0: o[q] = (a.get(q, G0[q]) as Vector3).lerp(b.get(q, G0[q]), u)
	if n in ["guard", "guardw", "block"]: # light on his feet, hands never quite still
		var s := sin(t * TAU); var c := cos(t * TAU); var m := 1.0 if n == "guard" else .5
		o.p += Vector3(.016 * s, .014 * cos(t * TAU * 2.0), .010 * c) * m; o.r2 += Vector3(.02 * c, .05 * s, .012 * s) * m; o.r0.y += .03 * c * m
		o.HL += Vector3(.010 * c, .018 * s, .016 * c) * m; o.HR += Vector3(-.008 * s, .014 * c, .010 * s) * m; o.tR.x -= .10 * maxf(0.0, c) * m
	for q in ["HL", "HR"]: o[q].y -= .085 + .10 * smoothstep(.45, .85, -(o[q] as Vector3).z)
	return o
static func pose(n: String, t: float) -> Dictionary: return solve(ctrl(n, t))
static func solve(c: Dictionary) -> Dictionary:
	var o := {"p": c.p, 0: c.r0, 1: c.r1, 2: c.r2, 3: Vector3.ZERO}
	var H := Basis.from_euler(c.r0); var hp: Vector3 = Vector3(0, .95, 0) + c.p; var Q1 := H * Basis.from_euler(c.r1); var Q2 := Q1 * Basis.from_euler(c.r2); var cp := hp + H * Vector3(0, .13, 0) + Q1 * Vector3(0, .17, 0)
	var hd := (Q2.transposed() * Basis.from_euler(c.look)).orthonormalized().get_rotation_quaternion(); o[3] = Quaternion.IDENTITY.slerp(hd, .35).get_euler(); o[4] = Quaternion.IDENTITY.slerp(hd, .65).get_euler()
	for i in 2:
		var sx := 1.0 if i == 0 else -1.0; var F: Vector3 = c.FR if i == 0 else c.FL; var T: Vector3 = c.tR if i == 0 else c.tL; var kn: Vector3 = c.KR if i == 0 else c.KL
		var turn := Basis(Vector3.UP, T.y); var ball := Vector3(0, 0, -.125); var on := 1.0 - T.z; var ft := F + Vector3(0, .088, 0)
		if on > 0.0: ft += turn * (ball - Basis(Vector3.RIGHT, T.x) * (ball + Vector3(0, -.06, 0)) + Vector3(0, -.06, 0)) * on # up on the ball of the foot
		var pole: Vector3 = (turn * Vector3(0, 0, -1)).lerp(kn, .5) if on > .5 else kn
		var q := Anims.limb(Vector3(sx * .083, -.03, 0), H.transposed() * (ft - hp), H.transposed() * pole, Anims.THIGH, Anims.SHIN, -1.0); var S: Basis = q[0] * Basis(Vector3.RIGHT, q[1]); o[11 + i * 3] = (q[0] as Basis).get_euler(); o[12 + i * 3] = Vector3(q[1], 0, 0)
		var flat := ((H * S).transposed() * turn * Basis(Vector3.RIGHT, T.x)).orthonormalized().get_rotation_quaternion(); o[13 + i * 3] = flat.slerp(Quaternion(Vector3.RIGHT, T.x), T.z).get_euler(); o[27 + i] = Vector3(clampf(-T.x * on, 0, .9), 0, 0)
		var W: Vector3 = c.HR if i == 0 else c.HL; var pl: Vector3 = c.PR if i == 0 else c.PL
		var cl := Basis.from_euler(Vector3(0, 0, -sx * .09)); var sh := cl * Vector3(sx * .130, -.027, .014) + Vector3(sx * .026, .185, -.010); var a := Anims.limb(sh, Q2.transposed() * (W - cp), Q2.transposed() * pl, .262, .250, 1.0)
		o[5 + i * 3] = (cl.transposed() * (a[0] as Basis)).orthonormalized().get_euler() - Vector3(0, 0, sx * .17); o[6 + i * 3] = Vector3(a[1], 0, 0); o[7 + i * 3] = Vector3(.06, 0, 0) + ((c.get("WR", Vector3.ZERO) if i == 0 else c.get("WL", Vector3.ZERO)) as Vector3)
		var aim: Vector3 = c.get("AIM", Vector3.ZERO)
		if i == 0 and aim.length() > .2: # what he is holding points this way: the wrist, and the forearm behind it, turn to suit
			var A := Q2 * (a[0] as Basis) * Basis(Vector3.RIGHT, a[1]); var z := -aim.normalized(); var y := (A.y - z * A.y.dot(z)).normalized(); var h := (A.transposed() * Basis(y.cross(z), y, z)).orthonormalized().get_rotation_quaternion(); var tw := wrapf(2.0 * atan2(h.y, h.w), -PI, PI) * .6
			o[6] = (Basis(Vector3.RIGHT, a[1]) * Basis(Vector3.UP, tw)).get_euler(); o[7] = (Basis(Vector3.UP, -tw) * Basis(h)).get_euler()
	return o
