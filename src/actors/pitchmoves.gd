class_name PitchMoves
extends RefCounted
## What footballers do, set out the way the fights are: where the feet go, where the hands go (see Brawl for what the letters mean).
## Lent to the library the first time anybody plays, so nobody waits for them otherwise. Everyone's right footed here; "_l" is the same thing in a mirror.
const LEN := {f_ready = 1.2, f_pass = .46, f_shoot = .66, f_poke = .46, f_slide = 1.15, f_head = .62, f_dive = 1.15, f_dive_l = 1.15, f_low = .95, f_low_l = .95, f_grab = .60, f_throw = .80, f_in = .95, f_knees = 1.9, f_wing = .56, f_step = .52, f_step_l = .52, f_up = .75, f_wall = 1.6}
const LOOP := ["f_ready", "f_wing", "f_wall"]
const G0 := {"p": Vector3(0, -.045, .0), "r0": Vector3(-.08, 0, 0), "r1": Vector3(-.10, 0, 0), "r2": Vector3(-.08, 0, 0), "look": Vector3(-.12, 0, 0),
	"FL": Vector3(-.10, 0, -.10), "tL": Vector3.ZERO, "FR": Vector3(.10, 0, .12), "tR": Vector3(-.35, 0, 0),
	"HL": Vector3(-.27, 1.10, -.20), "HR": Vector3(.27, 1.10, .02), "PL": Vector3(-.6, -.4, 1), "PR": Vector3(.6, -.4, 1), "KL": Vector3(0, 0, -1), "KR": Vector3(0, 0, -1), "AIM": Vector3.ZERO}
static func v(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
static func K(n: String) -> Array:
	match n:
		"f_ready": return [[0, "s", {p = v(0, -.20, .0), r0 = v(-.30, 0, 0), r1 = v(-.16, 0, 0), r2 = v(-.05, 0, 0), look = v(-.02, 0, 0), FL = v(-.27, 0, -.02), FR = v(.27, 0, -.02), tL = v(-.15, .25, 0), tR = v(-.15, -.25, 0), HL = v(-.42, 1.06, -.36), HR = v(.42, 1.06, -.36), KL = v(-.35, 0, -1), KR = v(.35, 0, -1), PL = v(-.8, -.7, .3), PR = v(.8, -.7, .3)}],
			[.5, "s", {p = v(.03, -.24, .0), r0 = v(-.32, 0, 0), r1 = v(-.16, 0, 0), r2 = v(-.05, 0, 0), look = v(-.02, 0, 0), FL = v(-.27, 0, -.02), FR = v(.27, 0, -.02), tL = v(-.15, .25, 0), tR = v(-.15, -.25, 0), HL = v(-.42, 1.00, -.38), HR = v(.42, 1.02, -.38), KL = v(-.35, 0, -1), KR = v(.35, 0, -1), PL = v(-.8, -.7, .3), PR = v(.8, -.7, .3)}],
			[1, "s", {p = v(0, -.20, .0), r0 = v(-.30, 0, 0), r1 = v(-.16, 0, 0), r2 = v(-.05, 0, 0), look = v(-.02, 0, 0), FL = v(-.27, 0, -.02), FR = v(.27, 0, -.02), tL = v(-.15, .25, 0), tR = v(-.15, -.25, 0), HL = v(-.42, 1.06, -.36), HR = v(.42, 1.06, -.36), KL = v(-.35, 0, -1), KR = v(.35, 0, -1), PL = v(-.8, -.7, .3), PR = v(.8, -.7, .3)}]]
		"f_pass": return [[0, "s", {}], # side of the foot
			[.22, "s", {p = v(-.03, -.09, -.02), r0 = v(-.06, -.30, .03), look = v(-.40, .10, 0), FL = v(-.10, 0, -.14), FR = v(.16, .20, .34), tR = v(-.75, -.45, .5), HL = v(-.36, 1.20, -.30), HR = v(.36, 1.08, .16)}],
			[.42, "i", {p = v(-.04, -.085, -.06), r0 = v(-.02, .12, .03), look = v(-.42, 0, 0), FL = v(-.10, 0, -.14), FR = v(.05, .07, -.26), tR = v(0, -1.0, 0), HL = v(-.34, 1.14, -.02), HR = v(.34, 1.08, -.18)}],
			[.60, "o", {p = v(-.03, -.06, -.10), r0 = v(.02, .28, .02), look = v(-.10, 0, 0), FL = v(-.10, 0, -.14), tL = v(-.20, 0, 0), FR = v(.02, .20, -.52), tR = v(.05, -.70, 0), HL = v(-.34, 1.10, .10), HR = v(.30, 1.10, -.28)}], [1, "s", {}]]
		"f_shoot": return [[0, "s", {}], # laces
			[.26, "s", {p = v(-.06, -.12, .02), r0 = v(.06, -.55, .10), r1 = v(.04, -.10, 0), r2 = v(.06, -.12, 0), look = v(-.42, 0, 0), FL = v(-.14, 0, -.16), tL = v(0, .1, 0), FR = v(.16, .58, .50), tR = v(-1.1, 0, 1), KR = v(.15, -.6, -1), HL = v(-.46, 1.42, -.30), HR = v(.40, 1.12, .30), PL = v(-1, -.3, .3)}],
			[.42, "i", {p = v(-.08, -.11, -.05), r0 = v(.02, .10, .12), r1 = v(-.12, .06, 0), r2 = v(-.12, .10, 0), look = v(-.50, 0, 0), FL = v(-.14, 0, -.16), FR = v(.05, .09, -.24), tR = v(-1.0, 0, 1), HL = v(-.46, 1.30, .02), HR = v(.36, 1.12, .02)}],
			[.58, "o", {p = v(-.05, -.03, -.16), r0 = v(.26, .50, .06), r1 = v(-.10, .08, 0), r2 = v(-.18, .12, 0), look = v(-.12, 0, 0), FL = v(-.14, 0, -.16), tL = v(-.55, 0, 0), FR = v(-.05, .92, -.82), tR = v(-.8, 0, 1), HL = v(-.28, 1.06, .22), HR = v(.32, 1.24, -.34)}],
			[.80, "s", {p = v(-.02, -.07, -.16), r0 = v(.0, .20, 0), look = v(-.06, 0, 0), FL = v(-.12, 0, -.10), tL = v(-.4, 0, 0), FR = v(.06, .22, -.46), HL = v(-.30, 1.08, -.02), HR = v(.30, 1.10, -.16)}], [1, "s", {}]]
		"f_poke": return [[0, "s", {}], # standing tackle
			[.35, "o", {p = v(.0, -.24, -.18), r0 = v(-.12, .30, 0), r1 = v(-.12, .05, 0), look = v(-.42, 0, 0), FL = v(-.14, 0, .12), tL = v(-.6, .3, 0), FR = v(.06, .05, -.74), tR = v(.10, -.35, 0), HL = v(-.46, 1.14, -.30), HR = v(.42, 1.10, .16)}],
			[.60, "s", {p = v(.0, -.22, -.16), r0 = v(-.12, .34, 0), r1 = v(-.12, .05, 0), look = v(-.36, 0, 0), FL = v(-.14, 0, .12), tL = v(-.6, .3, 0), FR = v(-.02, .05, -.70), tR = v(.10, .1, 0), HL = v(-.44, 1.10, -.20), HR = v(.40, 1.10, .10)}], [1, "s", {}]]
		"f_slide": return [[0, "s", {}],
			[.14, "i", {p = v(.02, -.46, -.05), r0 = v(.42, .25, -.12), r1 = v(-.10, 0, 0), look = v(-.05, 0, 0), FL = v(-.10, .06, -.05), tL = v(-.9, 0, .6), FR = v(.12, .12, -.72), tR = v(-.2, 0, .8), HL = v(-.42, .95, -.10), HR = v(.40, .60, .34)}],
			[.26, "o", {p = v(.03, -.80, .0), r0 = v(.85, .35, -.22), r1 = v(-.22, 0, .05), r2 = v(-.18, 0, .05), look = v(-.02, -.1, 0), FL = v(-.12, .06, .02), tL = v(-1.2, .5, .9), KL = v(-1, .35, -.5), FR = v(.12, .09, -.88), tR = v(-.55, 0, 1), KR = v(0, 1, -.2), HL = v(-.44, .72, -.12), HR = v(.40, .16, .42), PR = v(1, .1, .3)}],
			[.60, "s", {p = v(.03, -.80, .0), r0 = v(.80, .40, -.22), r1 = v(-.26, 0, .05), r2 = v(-.22, 0, .05), look = v(-.04, -.1, 0), FL = v(-.12, .06, .04), tL = v(-1.2, .5, .9), KL = v(-1, .35, -.5), FR = v(.10, .08, -.86), tR = v(-.5, 0, 1), KR = v(0, 1, -.2), HL = v(-.44, .66, -.16), HR = v(.40, .16, .40), PR = v(1, .1, .3)}],
			[.80, "s", {p = v(.02, -.52, -.06), r0 = v(-.10, .30, -.05), r1 = v(-.30, 0, 0), look = v(-.10, 0, 0), FL = v(-.14, .07, .16), tL = v(-1.2, 0, .7), KL = v(-.3, 0, -1), FR = v(.12, 0, -.34), HL = v(-.34, .72, -.28), HR = v(.34, .46, .10)}], [1, "s", {}]]
		"f_head": return [[0, "s", {p = v(0, -.14, 0), r0 = v(-.16, 0, 0)}],
			[.34, "o", {p = v(0, .34, 0), r0 = v(.30, 0, 0), r1 = v(.16, 0, 0), r2 = v(.12, 0, 0), look = v(.22, 0, 0), FL = v(-.12, .42, .26), tL = v(-1, 0, 1), FR = v(.12, .36, .30), tR = v(-1, 0, 1), HL = v(-.52, 1.62, -.10), HR = v(.52, 1.62, -.10), PL = v(-1, -.3, .3), PR = v(1, -.3, .3)}],
			[.50, "i", {p = v(0, .33, -.02), r0 = v(-.26, 0, 0), r1 = v(-.28, 0, 0), r2 = v(-.24, 0, 0), look = v(-.40, 0, 0), FL = v(-.12, .34, -.18), tL = v(-.7, 0, 1), FR = v(.12, .32, -.12), tR = v(-.7, 0, 1), HL = v(-.44, 1.42, .16), HR = v(.44, 1.42, .16), PL = v(-1, -.2, .6), PR = v(1, -.2, .6)}],
			[.78, "s", {p = v(0, -.12, 0), r0 = v(-.18, 0, 0), look = v(-.10, 0, 0), tL = v(-.2, 0, 0), HL = v(-.40, 1.20, -.10), HR = v(.40, 1.20, -.10)}], [1, "s", {}]]
		"f_dive": return [[0, "s", {p = v(0, -.20, 0), r0 = v(-.28, 0, 0), FL = v(-.24, 0, 0), FR = v(.24, 0, 0), HL = v(-.40, 1.06, -.34), HR = v(.40, 1.06, -.34)}], # up and across to his right
			[.12, "s", {p = v(.18, -.28, 0), r0 = v(-.22, 0, -.40), FL = v(-.20, 0, 0), FR = v(.30, 0, 0), HL = v(-.10, 1.20, -.36), HR = v(.62, 1.10, -.30)}],
			[.32, "o", {p = v(.30, .02, 0), r0 = v(-.04, .10, -1.25), r1 = v(.05, 0, -.12), r2 = v(.05, 0, -.10), look = v(.05, 0, -.7), FL = v(-.50, .62, .06), tL = v(-.9, 0, 1), FR = v(-.42, .98, -.02), tR = v(-.9, 0, 1), HL = v(1.10, 1.50, -.16), HR = v(1.16, 1.32, -.10), PL = v(0, 1, .3), PR = v(0, -1, .3), KL = v(.2, -.6, -1), KR = v(.2, -.2, -1)}],
			[.50, "i", {p = v(.34, -.74, 0), r0 = v(-.04, .10, -1.50), r1 = v(-.05, 0, 0), r2 = v(-.05, 0, .06), look = v(.0, 0, -.8), FL = v(-.48, .34, .10), tL = v(-.9, 0, 1), FR = v(-.52, .10, -.02), tR = v(-.9, 0, 1), HL = v(1.02, .56, -.26), HR = v(1.12, .30, -.20), PL = v(0, 1, .3), PR = v(0, .6, .6), KL = v(.2, .4, -1), KR = v(.2, .1, -1)}],
			[.76, "s", {p = v(.34, -.76, 0), r0 = v(-.20, .10, -1.40), r1 = v(-.20, 0, .10), r2 = v(-.10, 0, .10), look = v(.0, 0, -.5), FL = v(-.30, .30, -.10), tL = v(-.9, 0, 1), FR = v(-.42, .10, -.02), tR = v(-.9, 0, 1), HL = v(.86, .50, -.30), HR = v(.98, .30, -.24), PL = v(0, 1, .3), PR = v(0, .6, .6), KL = v(.2, .4, -1), KR = v(.2, .1, -1)}],
			[1, "s", {p = v(.20, -.46, 0), r0 = v(-.40, .1, -.45), r1 = v(-.20, 0, .1), FL = v(-.12, .05, -.16), FR = v(.20, .07, .16), tR = v(-1.1, 0, .6), HL = v(-.10, .70, -.36), HR = v(.62, .22, -.30)}]]
		"f_low": return [[0, "s", {p = v(0, -.20, 0), r0 = v(-.28, 0, 0), FL = v(-.24, 0, 0), FR = v(.24, 0, 0), HL = v(-.40, 1.06, -.34), HR = v(.40, 1.06, -.34)}], # down quick, along the ground
			[.30, "o", {p = v(.30, -.72, 0), r0 = v(-.10, .10, -1.45), r1 = v(-.05, 0, 0), r2 = v(-.05, 0, .1), look = v(.0, 0, -.8), FL = v(-.40, .34, .06), tL = v(-.9, 0, 1), FR = v(-.46, .10, -.02), tR = v(-.9, 0, 1), HL = v(1.0, .40, -.28), HR = v(1.10, .24, -.22), PL = v(0, 1, .3), PR = v(0, .6, .6), KL = v(.2, .4, -1), KR = v(.2, .1, -1)}],
			[.62, "s", {p = v(.30, -.75, 0), r0 = v(-.20, .10, -1.42), r1 = v(-.22, 0, .1), r2 = v(-.10, 0, .1), look = v(.0, 0, -.5), FL = v(-.26, .30, -.12), tL = v(-.9, 0, 1), FR = v(-.40, .10, -.04), tR = v(-.9, 0, 1), HL = v(.84, .42, -.34), HR = v(.94, .24, -.28), PL = v(0, 1, .3), PR = v(0, .6, .6), KL = v(.2, .4, -1), KR = v(.2, .1, -1)}],
			[1, "s", {p = v(.16, -.42, 0), r0 = v(-.40, .1, -.40), r1 = v(-.20, 0, .1), FL = v(-.12, .05, -.16), FR = v(.20, .07, .16), tR = v(-1.1, 0, .6), HL = v(-.10, .72, -.36), HR = v(.58, .30, -.30)}]]
		"f_grab": return [[0, "s", {p = v(0, -.16, 0)}], [.40, "o", {p = v(0, -.20, -.02), r0 = v(-.24, 0, 0), r1 = v(-.16, 0, 0), look = v(-.30, 0, 0), HL = v(-.12, 1.18, -.52), HR = v(.12, 1.18, -.52), PL = v(-.8, -.6, 0), PR = v(.8, -.6, 0)}], [.72, "s", {p = v(0, -.14, 0), r0 = v(-.16, 0, 0), r1 = v(-.18, 0, 0), look = v(-.10, 0, 0), HL = v(-.10, 1.22, -.24), HR = v(.10, 1.16, -.26), PL = v(-1, -.6, .2), PR = v(1, -.6, .2)}], [1, "s", {HL = v(-.10, 1.24, -.24), HR = v(.10, 1.18, -.26), PL = v(-1, -.6, .2), PR = v(1, -.6, .2)}]]
		"f_throw": return [[0, "s", {HR = v(.10, 1.18, -.26)}], [.38, "s", {p = v(.03, -.08, .08), r0 = v(.02, -.65, 0), r1 = v(.05, -.15, 0), r2 = v(.05, -.2, 0), look = v(.02, 0, 0), HR = v(.48, 1.70, .30), PR = v(1, -.2, .3), HL = v(-.30, 1.55, -.42), FL = v(-.10, .10, -.34)}],
			[.60, "i", {p = v(-.03, -.12, -.14), r0 = v(-.16, .45, 0), r1 = v(-.16, .12, 0), r2 = v(-.14, .2, 0), look = v(-.04, 0, 0), HR = v(.14, 1.78, -.56), PR = v(1, .1, 0), HL = v(-.34, 1.10, -.04), FL = v(-.10, 0, -.46), tR = v(-.9, 0, 0)}], [.76, "o", {p = v(-.04, -.14, -.18), r0 = v(-.26, .65, 0), r1 = v(-.22, .1, 0), look = v(-.04, 0, 0), HR = v(-.18, 1.10, -.50), HL = v(-.36, 1.06, .16), FL = v(-.10, 0, -.46), tR = v(-1.0, 0, 0)}], [1, "s", {}]]
		"f_in": return [[0, "s", {HL = v(-.13, 1.74, -.06), HR = v(.13, 1.74, -.06), PL = v(-1, .2, -.3), PR = v(1, .2, -.3)}], [.42, "s", {p = v(0, -.08, .08), r0 = v(.12, 0, 0), r1 = v(.20, 0, 0), r2 = v(.12, 0, 0), look = v(.0, 0, 0), HL = v(-.13, 1.68, .26), HR = v(.13, 1.68, .26), PL = v(-1, .5, -.3), PR = v(1, .5, -.3)}],
			[.62, "i", {p = v(0, -.08, -.10), r0 = v(-.16, 0, 0), r1 = v(-.22, 0, 0), r2 = v(-.16, 0, 0), look = v(-.05, 0, 0), HL = v(-.16, 1.78, -.52), HR = v(.16, 1.78, -.52), PL = v(-1, 0, -.1), PR = v(1, 0, -.1), tR = v(-.8, 0, 0)}], [.80, "o", {p = v(0, -.10, -.12), r0 = v(-.22, 0, 0), r1 = v(-.22, 0, 0), HL = v(-.22, 1.20, -.52), HR = v(.22, 1.20, -.52), tR = v(-.9, 0, 0)}], [1, "s", {}]]
		"f_knees": return [[0, "s", {HL = v(-.5, 1.5, -.1), HR = v(.5, 1.5, -.1)}], # off on his knees at the corner flag
			[.16, "i", {p = v(0, -.50, 0), r0 = v(.10, 0, 0), look = v(.20, 0, 0), FL = v(-.16, .09, .40), tL = v(-1.4, 0, 1), FR = v(.16, .09, .40), tR = v(-1.4, 0, 1), HL = v(-.62, 1.24, -.10), HR = v(.62, 1.24, -.10), PL = v(-.4, -1, .2), PR = v(.4, -1, .2)}],
			[.36, "o", {p = v(0, -.49, -.04), r0 = v(.24, 0, 0), r1 = v(.14, 0, 0), r2 = v(.10, 0, 0), look = v(.42, 0, 0), FL = v(-.16, .09, .40), tL = v(-1.4, 0, 1), FR = v(.16, .09, .40), tR = v(-1.4, 0, 1), HL = v(-.66, 1.42, .0), HR = v(.66, 1.42, .0), PL = v(-.4, -1, .2), PR = v(.4, -1, .2)}],
			[.76, "s", {p = v(0, -.49, -.04), r0 = v(.20, 0, 0), r1 = v(.12, 0, 0), r2 = v(.10, 0, 0), look = v(.36, 0, 0), FL = v(-.16, .09, .40), tL = v(-1.4, 0, 1), FR = v(.16, .09, .40), tR = v(-1.4, 0, 1), HL = v(-.60, 1.56, .0), HR = v(.60, 1.56, .0), PL = v(-.4, -1, .2), PR = v(.4, -1, .2)}], [1, "s", {}]]
		"f_wing", "f_wall": return [[0, "s", {}]]
		"f_step": return [[0, "s", {}], [.34, "s", {p = v(.05, -.12, 0), r0 = v(-.12, .22, -.05), look = v(-.30, 0, 0), FR = v(-.06, .22, -.34), tR = v(-.3, 0, .5), HL = v(-.44, 1.10, -.10), HR = v(.44, 1.14, -.10)}], [.62, "s", {p = v(.12, -.15, 0), r0 = v(-.12, -.10, -.14), look = v(-.26, 0, 0), FR = v(.36, 0, -.16), tR = v(0, -.2, 0), FL = v(-.12, .02, .06), tL = v(-.5, 0, 0), HL = v(-.46, 1.18, -.20), HR = v(.42, 1.04, .06)}], [1, "s", {}]]
		"f_up": return [[0, "s", {p = v(.10, -.42, 0), r0 = v(-.40, .1, -.30), r1 = v(-.20, 0, .1), FL = v(-.12, .05, -.16), FR = v(.20, .07, .16), tR = v(-1.1, 0, .6), HL = v(-.10, .72, -.36), HR = v(.54, .34, -.30)}], [.5, "s", {p = v(0, -.26, 0), r0 = v(-.34, 0, 0), HL = v(-.28, .90, -.30), HR = v(.32, .84, -.24)}], [1, "s", {}]]
	if CricMoves.LEN.has(n): return CricMoves.K(n)
	if n.begins_with("r_"): return RugMoves.K(n)
	if n.begins_with("g_"): return GolfMoves.K(n)
	return [[0, "s", {}]]

static func ctrl(n: String, t: float) -> Dictionary:
	if n.ends_with("_l"): # the other way round
		var a := ctrl(n.trim_suffix("_l"), t); var o := {}; var X := Vector3(-1, 1, 1); var T := Vector3(1, -1, -1)
		for q in ["p", "AIM"]: o[q] = a[q] * X
		for q in ["r0", "r1", "r2", "look"]: o[q] = a[q] * T
		for q in [["FL", "FR"], ["HL", "HR"], ["PL", "PR"], ["KL", "KR"]]: o[q[0]] = a[q[1]] * X; o[q[1]] = a[q[0]] * X
		o.tL = Vector3(a.tR.x, -a.tR.y, a.tR.z); o.tR = Vector3(a.tL.x, -a.tL.y, a.tL.z); return o
	var k := K(n); var o := G0.duplicate(); var i := 0
	while i < k.size() - 2 and t > float(k[i + 1][0]): i += 1
	var a: Dictionary = k[i][2]; var b: Dictionary = k[mini(i + 1, k.size() - 1)][2]; var u := 0.0
	if k.size() > 1: u = clampf((t - float(k[i][0])) / (float(k[i + 1][0]) - float(k[i][0])), 0, 1); u = {s = smoothstep(0.0, 1.0, u), o = 1.0 - pow(1.0 - u, 2.2), i = u * u * (1.6 - .6 * u)}[k[i + 1][1]]
	for q: String in G0: o[q] = (a.get(q, G0[q]) as Vector3).lerp(b.get(q, G0[q]), u)
	if n == "f_wall": o.HL = v(-.06, .84, -.20); o.HR = v(.06, .86, -.21); o.PL = v(-1, 0, .3); o.PR = v(1, 0, .3); o.FL = v(-.10, 0, 0); o.FR = v(.10, 0, 0); o.tR = Vector3.ZERO; o.p.y = -.03 - .006 * sin(t * TAU)
	return o
static var done := {}
static func book(lib: AnimationLibrary) -> void: ## a blank page for every movement before anybody starts moving: a library that grows while people are using it takes the game down with it
	for L: Dictionary in [LEN, CricMoves.LEN, RugMoves.LEN, GolfMoves.LEN]: for nm: String in L: if not lib.has_animation(nm): lib.add_animation(nm, Animation.new())
static func lend(L := LEN) -> void: ## make sure everybody knows them
	var lib := Human._lib; if lib == null: lib = Anims.library(); Human._lib = lib
	if done.has(L.keys()[0]): return
	done[L.keys()[0]] = true; book(lib)
	for nm: String in L:
		var len_: float = L[nm]; var a := lib.get_animation(nm); a.length = len_; a.loop_mode = Animation.LOOP_LINEAR if nm in LOOP or nm in CricMoves.LOOP or nm in RugMoves.LOOP or nm in GolfMoves.LOOP else Animation.LOOP_NONE; var tr := {}; var fg := Anims.fingers(nm)
		for b in range(17, 27): var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, "S:" + Human.BN[b]); a.rotation_track_insert_key(t, 0, Quaternion.from_euler(fg.get(b, Vector3.ZERO)))
		for b in Anims.BODY: var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, "S:" + Human.BN[b]); tr[b] = t
		var pt := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(pt, "S:hips"); var n := maxi(8, int(len_ * 40))
		if nm == "f_wing" or RugMoves.LEGS.has(nm): # arms out like an aeroplane, legs from the run
			var r: Animation = lib.get_animation("run"); a.length = r.length; len_ = r.length
			for i in n + 1:
				var t := float(i) / n; var w := sin(t * TAU) * .16
				for b in Anims.BODY:
					var rt := r.find_track("S:" + Human.BN[b], Animation.TYPE_ROTATION_3D); var q := r.rotation_track_interpolate(rt, t * len_) if rt >= 0 else Quaternion.IDENTITY
					if nm != "f_wing": var o: Array = RugMoves.LEGS[nm].get(b, []); q = Quaternion.from_euler(o[0]).slerp(q, o[1]) if not o.is_empty() else q
					elif b == 5: q = Quaternion.from_euler(v(0, 0, 1.35 + w))
					elif b == 8: q = Quaternion.from_euler(v(0, 0, -1.35 + w))
					elif b in [6, 9]: q = Quaternion.from_euler(v(.12, 0, 0))
					a.rotation_track_insert_key(tr[b], t * len_, q)
				var ht := r.find_track("S:hips", Animation.TYPE_POSITION_3D); a.position_track_insert_key(pt, t * len_, r.position_track_interpolate(ht, t * len_))
		else:
			for i in n + 1:
				var t := float(i) / n; var p := Brawl.solve(ctrl(nm, t))
				for b in Anims.BODY: a.rotation_track_insert_key(tr[b], t * len_, Quaternion.from_euler(p.get(b, Vector3.ZERO) + (v(0, 0, .17) if b == 5 else (v(0, 0, -.17) if b == 8 else Vector3.ZERO))))
				a.position_track_insert_key(pt, t * len_, Vector3(0, .95, 0) + p.get("p", Vector3.ZERO))
