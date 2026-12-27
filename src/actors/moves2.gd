class_name Moves2 extends RefCounted
## Whole-body actions on the same rig as the fighting (Brawl.solve): feet stand where they are put, hands go where they are sent, the weight shifts between.
const REST := {"p": Vector3(0, -.012, 0), "r0": Vector3(.01, 0, 0), "r1": Vector3(-.02, 0, 0), "r2": Vector3(-.03, 0, 0), "look": Vector3(.0, 0, 0),
	"FL": Vector3(-.10, 0, .0), "tL": Vector3(0, .24, 0), "FR": Vector3(.10, 0, .0), "tR": Vector3(0, -.24, 0),
	"HL": Vector3(-.20, .91, -.04), "HR": Vector3(.20, .91, -.04), "PL": Vector3(-.45, 0, 1), "PR": Vector3(.45, 0, 1), "KL": Vector3(-.1, 0, -1), "KR": Vector3(.1, 0, -1)}
static func arc(t: float, a: float, b: float) -> float: return clampf((t - a) / (b - a), 0.0, 1.0)
static func ctrl(n: String, t: float) -> Dictionary:
	var o := REST.duplicate(); var w := t * TAU; var s := sin(w); var c := cos(w)
	match n:
		"dance": # two steps to the bar: hips first, shoulders against them, a clap of the heel on the off beat
			var beat := absf(sin(w * 2.0)); var side := s; var late := sin(w - .55); var hand := sin(w * 2.0 - .4)
			o.p = Vector3(side * .085, -.045 - .045 * beat, .012 * c); o.r0 = Vector3(-.04, side * .30, side * .12); o.r1 = Vector3(-.03, -late * .16, -side * .10); o.r2 = Vector3(-.05 + .05 * beat, -late * .34, -late * .12); o.look = Vector3(-.03 + .10 * beat, late * .16, late * .10)
			o.FL = Vector3(-.15, 0, -.03); o.FR = Vector3(.15, 0, .02); o.tL = Vector3(-.62 * maxf(0.0, side), .30 + .20 * side, 0); o.tR = Vector3(-.62 * maxf(0.0, -side), -.30 + .20 * side, 0)
			o.HR = Vector3(.27 + .04 * late, 1.24 + .13 * late + .03 * hand, -.24 - .05 * hand); o.HL = Vector3(-.27 + .04 * late, 1.24 - .13 * late + .03 * hand, -.24 + .05 * hand); o.PL = Vector3(-1, -.8, .3); o.PR = Vector3(1, -.8, .3)
		"cheer": # a jump of the shoulders and a pumping fist, up on the toes and back down
			var up := pow(maxf(0.0, s), .7); var dn := maxf(0.0, -s); var k := sin(w * 2.0 - .5)
			o.p = Vector3(.02 * c, .055 * up - .075 * dn, 0); o.r0 = Vector3(.03 * up - .05 * dn, .10 * c, .03 * c); o.r1 = Vector3(.05 * up - .07 * dn, -.05 * c, -.03 * c); o.r2 = Vector3(.10 * up - .10 * dn, -.10 * c, -.04 * c); o.look = Vector3(.24 * up + .04, .08 * c, .04 * c)
			o.FL = Vector3(-.13, 0, -.02); o.FR = Vector3(.13, 0, .02); o.tL = Vector3(-.55 * up, .3, 0); o.tR = Vector3(-.60 * up, -.3, 0)
			o.HR = Vector3(.24 + .02 * k, 1.70 + .16 * up - .22 * dn, -.14); o.HL = Vector3(-.28 - .02 * k, 1.62 + .17 * up - .26 * dn, -.12); o.PR = Vector3(1, -.6, -.2); o.PL = Vector3(-1, -.6, -.2)
		"lift": # overhead press: dip, drive, hold it, down under control
			var k := smoothstep(.12, .42, t) * (1.0 - smoothstep(.62, .96, t)); var dip := sin(PI * arc(t, .02, .22)) + .5 * sin(PI * arc(t, .86, 1.0)); var push := sin(PI * arc(t, .16, .42))
			o.p = Vector3(0, -.03 - .085 * dip + .015 * k, -.01 * k); o.r0 = Vector3(.02 + .05 * push, 0, 0); o.r1 = Vector3(.02 + .06 * push, 0, 0); o.r2 = Vector3(.05 + .05 * push, 0, 0); o.look = Vector3(.06 + .16 * k, 0, 0)
			o.FL = Vector3(-.17, 0, -.02); o.FR = Vector3(.17, 0, -.02); o.tL = Vector3(0, .35, 0); o.tR = Vector3(0, -.35, 0); o.KL = Vector3(-.4, 0, -1); o.KR = Vector3(.4, 0, -1)
			var wob := sin(w * 5.0) * .006 * k
			for q in [["HR", 1.0], ["HL", -1.0]]: o[q[0]] = Vector3(q[1] * (.25 - .03 * k), 1.38 + .50 * k - .05 * dip + wob * q[1], -.17 + .13 * k)
			o.PR = Vector3(.7, -1, -.1); o.PL = Vector3(-.7, -1, -.1)
		"knock": # leans in, raps three times off the wrist, stands back and waits
			var k := smoothstep(0, .24, t) * (1.0 - smoothstep(.74, 1.0, t)); var rap := maxf(0.0, sin(arc(t, .24, .72) * TAU * 3.0)); var ear := smoothstep(.62, .78, t) * (1.0 - smoothstep(.84, 1.0, t))
			o.p = Vector3(-.012 * k, -.012 - .016 * k, -.045 * k); o.r0 = Vector3(-.03 * k, .14 * k, -.02 * k); o.r1 = Vector3(-.02 - .03 * k, .05 * k, 0); o.r2 = Vector3(-.03 - .03 * k, .16 * k - .02 * rap, 0); o.look = Vector3(-.03 * k, -.12 * k, .16 * ear)
			o.FL = Vector3(-.10, 0, -.10 * k); o.tR = Vector3(-.32 * k, -.24, 0); o.HR = REST.HR.lerp(Vector3(.10, 1.36 + .012 * rap, -.36 - .085 * rap), k); o.PR = REST.PR.lerp(Vector3(.8, -1, .1), k)
			o.HL = Vector3(-.20, .91, -.04 + .03 * k)
		"tea": # a mug at the chest, a blow on it, a proper sip, and back
			var up := smoothstep(.30, .42, t) * (1.0 - smoothstep(.56, .68, t)); var tip := smoothstep(.40, .46, t) * (1.0 - smoothstep(.52, .58, t)); var drift := sin(w + .4)
			o.p = Vector3(.026 + .008 * drift, -.016, .008); o.r0 = Vector3(.015, .10 + .02 * drift, .05); o.r1 = Vector3(-.02, -.03, -.035); o.r2 = Vector3(-.03 + .03 * up, -.05 - .02 * drift, -.025); o.look = Vector3(-.10 * (1.0 - up) * smoothstep(.0, .2, t) * (1.0 - smoothstep(.80, .95, t)) + .13 * tip - .05 * up, .10 * drift, .03)
			o.FR = Vector3(.085, 0, .02); o.FL = Vector3(-.125, 0, -.07); o.tL = Vector3(0, .36, 0)
			o.HR = Vector3(.135 - .080 * up, 1.115 + .295 * up + .006 * drift, -.275 + .055 * up); o.PR = Vector3(.75, -1, .25); o.HL = Vector3(-.185, .965, -.045); o.PL = Vector3(-.8, 0, .9)
		"handsup": # palms out by the ears, weight back, not taking his eyes off it
			var sh := sin(w * 7.0) * .004; var g := sin(w * 2.0 + .7)
			o.p = Vector3(.012 * s, -.035, .035); o.r0 = Vector3(.05, .06 * s, .02 * s); o.r1 = Vector3(-.03, -.03 * s, -.02 * s); o.r2 = Vector3(.02, -.04 * s, 0); o.look = Vector3(-.05, .14 * g, .03 * s)
			o.FL = Vector3(-.12, 0, -.07); o.FR = Vector3(.13, 0, .09); o.HR = Vector3(.35 + sh, 1.50 + .012 * g, -.12); o.HL = Vector3(-.35 + sh, 1.485 - .012 * g, -.13); o.PR = Vector3(1, -.9, .15); o.PL = Vector3(-1, -.9, .15)
		"type": # forearms on the desk, both hands going, a pause to read it back
			var busy := 1.0 - smoothstep(.62, .68, t) * (1.0 - smoothstep(.90, .97, t)); var a := sin(w * 14.0) * busy; var b := sin(w * 11.0 + 1.0) * busy; var rd := 1.0 - busy
			o.p = Vector3(0, -.44, .0 + .02 * rd); o.r0 = Vector3(-.02, 0, 0); o.r1 = Vector3(-.09 + .05 * rd, .02 * s, 0); o.r2 = Vector3(-.13 + .06 * rd, .02 * c, 0); o.look = Vector3(-.16 + .10 * rd, .06 * sin(w * 2.0) * busy - .10 * rd, .05 * rd)
			o.FL = Vector3(-.11, 0, -.40); o.FR = Vector3(.12, 0, -.36); o.KL = Vector3(-.12, .8, -1); o.KR = Vector3(.12, .8, -1)
			o.HR = Vector3(.115 + .012 * b, .775 + .008 * a, -.35 - .008 * b).lerp(Vector3(.055, .985, -.175), rd); o.HL = Vector3(-.115 + .012 * a, .775 + .008 * b, -.35 + .008 * a); o.PR = Vector3(.6, -1, .4); o.PL = Vector3(-.6, -1, .4)
		"read": # a book in both hands, the eyes going down one page and up to the next, a page turned
			var ln := fmod(t * 14.0, 1.0); var half := 0.0 if t < .42 else 1.0; var turn := smoothstep(.76, .82, t) * (1.0 - smoothstep(.93, .99, t)); var over := smoothstep(.81, .92, t)
			o.p = Vector3(0, -.44, .02); o.r0 = Vector3(.06, 0, 0); o.r1 = Vector3(-.12 + .008 * sin(w * 3.0), 0, 0); o.r2 = Vector3(-.13 + .012 * sin(w * 3.0), 0, 0); o.look = Vector3(-.36 - .05 * fmod(t * 2.4, 1.0), lerpf(.05, -.05, half) + lerpf(.025, -.025, ln), .03)
			o.FL = Vector3(-.10, 0, -.44); o.FR = Vector3(.12, 0, -.36); o.KL = Vector3(-.12, .8, -1); o.KR = Vector3(.12, .8, -1)
			o.HR = Vector3(.130, .805, -.27).lerp(Vector3(lerpf(.09, -.03, over), .865 + .03 * sin(PI * over), -.27), turn); o.HL = Vector3(-.130, .805, -.27); o.PR = Vector3(.8, -1, .3); o.PL = Vector3(-.8, -1, .3)
		"dine": # fork down to the plate, up, a chew and a look at whoever is opposite
			var u := fmod(t * 2.0, 1.0); var up := smoothstep(.22, .42, u) * (1.0 - smoothstep(.54, .72, u)); var cut := sin(u * TAU * 5.0) * (1.0 - smoothstep(.14, .20, u)); var chat := smoothstep(.62, .72, t) * (1.0 - smoothstep(.90, 1.0, t))
			o.p = Vector3(0, -.44, 0); o.r1 = Vector3(-.07 - .05 * up, 0, 0); o.r2 = Vector3(-.10 - .06 * up, .04 * s, 0); o.look = Vector3(-.26 + .16 * up + .20 * chat, .05 * s, .02 * c)
			o.FL = Vector3(-.11, 0, -.36); o.FR = Vector3(.12, 0, -.42); o.KL = Vector3(-.12, .8, -1); o.KR = Vector3(.12, .8, -1)
			o.HR = Vector3(.12, .815, -.33 + .012 * cut).lerp(Vector3(.075, .985, -.20), up); o.HL = Vector3(-.14, .80, -.31); o.PR = Vector3(.9, -.8, .3); o.PL = Vector3(-.8, -1, .4)
	return o
static func pose(n: String, t: float) -> Dictionary: return Brawl.solve(ctrl(n, t))
