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
	return o
static func pose(n: String, t: float) -> Dictionary: return Brawl.solve(ctrl(n, t))
