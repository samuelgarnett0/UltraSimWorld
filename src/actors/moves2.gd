class_name Moves2 extends RefCounted
## Whole-body actions on the same rig as the fighting (Brawl.solve): feet stand where they are put, hands go where they are sent, the weight shifts between.
const OWN := ["paint", "preach", "listen", "foldarms", "push"] # these win over the older recordings of the same name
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
		"paint": # three strokes, back to the palette for more, then a step of the shoulders away to look at it
			var dip := smoothstep(.52, .60, t) * (1.0 - smoothstep(.68, .76, t)); var see := smoothstep(.76, .83, t) * (1.0 - smoothstep(.93, 1.0, t)); var go := smoothstep(0.0, .06, t) * (1.0 - smoothstep(.46, .52, t)); var st := t / .50 * TAU * 3.0
			o.p = Vector3(-.018 + .02 * see, -.02, -.02 + .05 * see); o.r0 = Vector3(-.02 + .04 * see, .08, -.03); o.r1 = Vector3(-.03 + .05 * see, .02, .02); o.r2 = Vector3(-.05 + .07 * see, .08 * go * sin(st * .5), .01); o.look = Vector3(-.04 - .24 * dip + .04 * see, .05 * go * sin(st) + .20 * dip, -.17 * see)
			o.FL = Vector3(-.12, 0, -.09); o.FR = Vector3(.12, 0, .06); o.tL = Vector3(0, .18, 0); o.tR = Vector3(0, -.42, 0)
			o.HR = Vector3(.10 + .085 * go * sin(st), 1.26 + .055 * go * cos(st * .5), -.43 + .018 * go * cos(st)).lerp(Vector3(-.085, 1.115, -.30), dip).lerp(Vector3(.20, 1.08, -.27), see); o.PR = Vector3(.8, -1, .2)
			o.HL = Vector3(-.17, 1.045 + .008 * s, -.27); o.PL = Vector3(-.75, -1, .3)
		"preach": # one arm to the sky, then both hands out to the crowd, then a finger brought down on the point
			var sky := smoothstep(.02, .14, t) * (1.0 - smoothstep(.32, .42, t)); var open := smoothstep(.36, .48, t) * (1.0 - smoothstep(.64, .72, t)); var pt := smoothstep(.68, .76, t) * (1.0 - smoothstep(.94, 1.0, t)); var jab := pow(maxf(0.0, sin(arc(t, .74, .95) * TAU * 1.5)), 2.0) * pt; var sk := sin(w * 6.0) * .018
			o.p = Vector3(.022 * s, -.02 - .02 * jab, -.03 * open - .02 * jab); o.r0 = Vector3(.02 * sky - .04 * jab, .10 * s, .02 * s); o.r1 = Vector3(.05 * sky - .05 * jab, .06 * s, -.02 * s); o.r2 = Vector3(.07 * sky - .02 * open - .08 * jab, .10 * sin(w + .5), -.02 * s); o.look = Vector3(.22 * sky - .05 * open - .06 * jab, .24 * sin(w * 2.0) * (1.0 - sky), .04 * c)
			o.FL = Vector3(-.13, 0, -.10); o.FR = Vector3(.13, 0, .07); o.tL = Vector3(0, .2, 0); o.tR = Vector3(-.20 * jab, -.4, 0)
			var rest_r := Vector3(.19, 1.08, -.26); var rest_l := Vector3(-.19, 1.06, -.25)
			o.HR = rest_r.lerp(Vector3(.27, 1.79 + sk, -.17), sky).lerp(Vector3(.43, 1.22 + sk, -.34), open).lerp(Vector3(.17, 1.42 - .17 * jab, -.40 - .05 * jab), pt); o.HL = rest_l.lerp(Vector3(-.17, 1.16, -.24), sky).lerp(Vector3(-.43, 1.21 - sk, -.34), open).lerp(Vector3(-.20, 1.02, -.24), pt)
			o.PR = Vector3(1, -.8, .1); o.PL = Vector3(-1, -.8, .1)
		"listen": # weight on one leg, head on one side, a slow nod now and then
			var nod := maxf(0.0, sin(arc(t, .30, .56) * TAU * 2.0)) ; var sw := smoothstep(.60, .74, t) * (1.0 - smoothstep(.90, 1.0, t))
			o.p = Vector3(.030 - .045 * sw, -.018, .008); o.r0 = Vector3(.01, .08, .05 - .08 * sw); o.r1 = Vector3(-.02, -.03, -.035 + .055 * sw); o.r2 = Vector3(-.03, -.04, -.02 + .03 * sw); o.look = Vector3(.02 - .11 * nod, .05 - .12 * sw, .10 - .12 * sw)
			o.FR = Vector3(.085, 0, .02); o.FL = Vector3(-.135, 0, -.08); o.tL = Vector3(0, .38, 0); o.HR = Vector3(.050, .925 + .003 * s, -.205); o.HL = Vector3(-.045, .945 + .003 * s, -.215); o.PR = Vector3(1, -.3, .45); o.PL = Vector3(-1, -.3, .45)
		"foldarms": # folded low across the ribs, a breath through the shoulders, the weight going from one leg to the other
			var sw := .5 - .5 * cos(w); var br := sin(w * 2.0) * .005
			o.p = Vector3(.030 - .055 * sw, -.018, .012); o.r0 = Vector3(.02, .05, .05 - .09 * sw); o.r1 = Vector3(.0, -.02, -.035 + .06 * sw); o.r2 = Vector3(.01, -.03, -.02 + .035 * sw); o.look = Vector3(-.02, .20 * sin(w + .6), .04 - .06 * sw)
			o.FR = Vector3(.10, 0, .02); o.FL = Vector3(-.13, 0, -.06); o.tL = Vector3(0, .36, 0)
			var bx: float = o.p.x * .9; o.HR = Vector3(-.045 + bx, 1.175 + br, -.215); o.HL = Vector3(.050 + bx, 1.120 + br, -.165); o.WR = Vector3(.42, 0, 0); o.WL = Vector3(.30, 0, 0); o.PR = Vector3(1, -.75, .10); o.PL = Vector3(-1, -.85, .10)
		"push": # shoulder behind it: gather, drive off the back foot, give a little, go again
			var dr := pow(.5 - .5 * cos(w), 1.5)
			o.p = Vector3(0, -.13 - .02 * dr, .02 - .11 * dr); o.r0 = Vector3(-.26 - .10 * dr, .10, 0); o.r1 = Vector3(-.12 - .05 * dr, -.04, 0); o.r2 = Vector3(-.10 - .04 * dr, -.06, 0); o.look = Vector3(-.10 - .12 * dr, 0, .05 * dr)
			o.FL = Vector3(-.12, 0, -.24); o.tL = Vector3(0, .1, 0); o.FR = Vector3(.12, 0, .38); o.tR = Vector3(-.50 - .20 * dr, -.25, 0)
			o.HR = Vector3(.17, 1.20, -.62); o.HL = Vector3(-.17, 1.17, -.62); o.WR = Vector3(1.05, 0, 0); o.WL = Vector3(1.05, 0, 0); o.PR = Vector3(.9, -.9, .2); o.PL = Vector3(-.9, -.9, .2)
		"talk2": # an open hand on the point, both hands shaping it, a shrug, and a rest in between
			var a := smoothstep(.03, .10, t) * (1.0 - smoothstep(.24, .32, t)); var b := smoothstep(.34, .42, t) * (1.0 - smoothstep(.58, .66, t)); var sh := smoothstep(.70, .76, t) * (1.0 - smoothstep(.84, .92, t)); var q := sin(w * 7.0); var sw := sin(w)
			o.p = Vector3(.022 * sw, -.016, -.012 * (a + b)); o.r0 = Vector3(.0, .05 * sw, .035 * sw); o.r1 = Vector3(-.02 - .02 * b, .05 * a - .02 * sw, -.03 * sw); o.r2 = Vector3(-.03 - .02 * b + .03 * sh, .10 * a - .05 * b, -.015 * sw - .03 * sh); o.look = Vector3(-.02 - .05 * absf(q) * (a + b), .08 * sin(w * 2.0 + .4), .05 * sin(w + .8) + .13 * sh)
			o.FL = Vector3(-.12, 0, -.05); o.FR = Vector3(.105, 0, .03); o.tL = Vector3(0, .34, 0)
			var rr := Vector3(.195, .93, -.07); var rl := Vector3(-.195, .93, -.07)
			o.HR = rr.lerp(Vector3(.215, 1.135 + .030 * q, -.315), a).lerp(Vector3(.150 + .035 * q, 1.125, -.300), b).lerp(Vector3(.330, 1.090, -.215), sh); o.HL = rl.lerp(Vector3(-.18, .985, -.12), a).lerp(Vector3(-.150 - .035 * q, 1.115, -.300), b).lerp(Vector3(-.330, 1.080, -.215), sh)
			o.PR = Vector3(.8, -.9, .45); o.PL = Vector3(-.8, -.9, .45); o.WR = Vector3(.18 * a + .25 * sh, 0, 0); o.WL = Vector3(.25 * sh, 0, 0)
		"neck": # everything hanging; a breath let go; a hand wiped down the face and dropped
			var up := smoothstep(.28, .42, t) * (1.0 - smoothstep(.70, .84, t)); var sigh := sin(PI * arc(t, .02, .26)); var wipe := smoothstep(.44, .66, t)
			o.p = Vector3(.022, -.030 + .010 * sigh, .012); o.r0 = Vector3(.05, .06, .045); o.r1 = Vector3(-.09 + .05 * sigh, -.03, -.03); o.r2 = Vector3(-.13 + .08 * sigh - .04 * up, -.05 * up, -.02); o.look = Vector3(-.36 + .10 * sigh - .02 * up, .08 - .06 * up, .04)
			o.FR = Vector3(.09, 0, .02); o.FL = Vector3(-.13, 0, -.07); o.tL = Vector3(0, .34, 0); o.KL = Vector3(-.2, 0, -1)
			o.HR = Vector3(.185, .895, -.115).lerp(Vector3(.055, 1.475 - .085 * wipe, -.275 + .010 * wipe), up); o.HL = Vector3(-.215, .900, -.055); o.PR = Vector3(.45, 0, 1).lerp(Vector3(.70, -1, .15), up); o.WR = Vector3(.35 * up, 0, 0)
		"chatsit": # sat back with hands in the lap; leans in to say it with one hand, sits back and listens
			var a := smoothstep(.06, .16, t) * (1.0 - smoothstep(.36, .46, t)); var b := smoothstep(.62, .70, t) * (1.0 - smoothstep(.82, .92, t)); var q := sin(w * 6.0); var nod := maxf(0.0, sin(arc(t, .46, .62) * TAU * 1.5))
			o.p = Vector3(0, -.44, .02); o.r0 = Vector3(.05 - .05 * a, .02 * s, 0); o.r1 = Vector3(-.05 - .07 * a, .03 * s, 0); o.r2 = Vector3(-.06 - .06 * a + .03 * b, .10 * a - .07 * b, .02 * s); o.look = Vector3(-.03 - .04 * absf(q) * a - .09 * nod, .07 * sin(w * 2.0), .06 * sin(w + .6) + .08 * b)
			o.FL = Vector3(-.10, 0, -.34); o.FR = Vector3(.13, 0, -.46); o.tR = Vector3(0, -.3, 0); o.KL = Vector3(-.12, .8, -1); o.KR = Vector3(.12, .8, -1)
			o.HR = Vector3(.115, .635, -.335).lerp(Vector3(.225 + .02 * q, .870 + .035 * q, -.290), a).lerp(Vector3(.265, .810, -.250), b); o.HL = Vector3(-.105, .640, -.320).lerp(Vector3(-.265, .805, -.250), b); o.PR = Vector3(.8, -.7, .5); o.PL = Vector3(-.8, -.7, .5); o.WR = Vector3(.20 * a + .25 * b, 0, 0); o.WL = Vector3(.25 * b, 0, 0)
		"lean": # back against the wall, one foot up on it, arms folded, watching the street go by
			var br := sin(w * 2.0) * .005; var see := smoothstep(.10, .24, t) * (1.0 - smoothstep(.40, .54, t)); var oth := smoothstep(.58, .70, t) * (1.0 - smoothstep(.84, .98, t))
			o.p = Vector3(.010 * s, -.055, .060); o.r0 = Vector3(.12, 0, 0); o.r1 = Vector3(.02, 0, 0); o.r2 = Vector3(-.05, .03 * (see - oth), 0); o.look = Vector3(-.08, .42 * see - .34 * oth, .04)
			o.FR = Vector3(.095, 0, -.19); o.FL = Vector3(-.085, .27, .165); o.tL = Vector3(-.75, .10, 0); o.KL = Vector3(-.15, .3, -1)
			o.HR = Vector3(-.045, 1.135 + br, -.125); o.HL = Vector3(.050, 1.080 + br, -.075); o.PR = Vector3(1, -.75, .10); o.PL = Vector3(-1, -.85, .10); o.WR = Vector3(.42, 0, 0); o.WL = Vector3(.30, 0, 0)
		"serve": # taps it into the till, wipes down the counter, then hands flat and a look up at whoever is next
			var tap := smoothstep(.02, .08, t) * (1.0 - smoothstep(.27, .33, t)); var wipe := smoothstep(.34, .41, t) * (1.0 - smoothstep(.62, .68, t)); var up := smoothstep(.66, .74, t) * (1.0 - smoothstep(.93, 1.0, t)); var pk := maxf(0.0, sin(arc(t, .08, .27) * TAU * 4.0)); var cr := arc(t, .38, .64) * TAU * 3.0
			o.p = Vector3(.016 * tap + .030 * wipe * sin(cr), -.022, -.020 * wipe); o.r0 = Vector3(-.05 - .05 * wipe, 0, .02 * wipe * sin(cr)); o.r1 = Vector3(-.05 - .06 * wipe + .05 * up, -.03 * tap, 0); o.r2 = Vector3(-.06 - .05 * wipe + .05 * up, -.10 * tap + .08 * wipe * sin(cr), 0); o.look = Vector3(-.24 * (1.0 - up) - .06 * wipe + .02 * up, -.10 * tap + .10 * wipe * sin(cr) + .10 * up * sin(w * 2.0), .09 * up)
			o.FL = Vector3(-.12, 0, -.03); o.FR = Vector3(.12, 0, .02)
			o.HR = Vector3(.170, 1.050, -.330).lerp(Vector3(.225 - .05 * pk, 1.095 - .030 * pk, -.400), tap).lerp(Vector3(.075 + .115 * cos(cr), 1.035, -.400 + .050 * sin(cr)), wipe); o.HL = Vector3(-.175, 1.040, -.330); o.PR = Vector3(.9, -.8, .35); o.PL = Vector3(-.9, -.8, .35)
			o.WR = Vector3(.25 * (1.0 - tap), 0, 0); o.WL = Vector3(.30, 0, 0)
	return o
static func pose(n: String, t: float) -> Dictionary: return Brawl.solve(ctrl(n, t))
