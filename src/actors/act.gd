class_name Act
extends RefCounted
## Acting by hand positions. Each clip says where the hands, feet, hips and eyes are at certain moments; the limbs are solved to fit and
## everything flows through those moments instead of stopping at each one. Lengths in metres, times in seconds, person facing -Z, right hand at +X.
##
## Channels (any may be left out of a key; each runs on its own timeline):
##  hp hips offset, hr hips turn, sp lower back, ch chest, hd where the head points (pitch up, yaw left, roll) in the room, not relative to the body
##  ra/la wrist, rp/lp which way the elbow goes, rf/lf where the fingers point, rn/ln where the palm faces, rc/lc finger curl (knuckles, tips, thumb)
##  rt/lt ankle, rk/lk which way the knee goes, ro/lo foot turn (pitch, yaw, roll)
## Hands are given relative to the chest unless the clip says world = true (hands on a counter or the top of a fence).
const LOOSE := Vector3(.36, .46, -.16); const OPEN := Vector3(.16, .22, -.04); const GRIP := Vector3(1.20, 1.35, .75); const FLAT := Vector3(.02, .05, -.10)
const REST := {
	hp = Vector3(.018, -.012, .006), hr = Vector3(.015, .06, .030), sp = Vector3(-.02, -.02, -.022), ch = Vector3(-.035, -.03, -.016), hd = Vector3(.0, .0, .0),
	ra = Vector3(.202, .915, -.034), rp = Vector3(.45, 0, 1), rf = Vector3(-.10, -1, -.16), rn = Vector3(-1, .08, .45), rc = LOOSE,
	la = Vector3(-.198, .912, -.022), lp = Vector3(-.45, 0, 1), lf = Vector3(.10, -1, -.16), ln = Vector3(1, .08, .45), lc = LOOSE,
	rt = Vector3(.080, .088, .012), rk = Vector3(.12, 0, -1), ro = Vector3(0, -.12, 0), lt = Vector3(-.115, .088, -.070), lk = Vector3(-.34, 0, -1), lo = Vector3(0, .34, 0)}
const W1 := 1.08 # how high the guitar strap's bone is
const POCKET_L := {la = Vector3(-.176, .952, -.052), lp = Vector3(-.85, 0, .9), lf = Vector3(.26, -1, -.24), ln = Vector3(1, .2, .45), lc = Vector3(.3, .3, -.06)}
const POCKET_R := {ra = Vector3(.176, .952, -.052), rp = Vector3(.85, 0, .9), rf = Vector3(-.26, -1, -.24), rn = Vector3(-1, .2, .45), rc = Vector3(.3, .3, -.06)}

static func v(x := 0.0, y := 0.0, z := 0.0) -> Vector3: return Vector3(x, y, z)
static func also(a: Dictionary, b: Dictionary) -> Dictionary: var o := a.duplicate(); o.merge(b, true); return o

## len, loops, keys [[seconds, {channel: value}], ...], br: how deep the breathing is, world: hands are in room space
static func score(n: String) -> Dictionary:
	match n:
		"leap": # a running jump: off the left foot, right knee driving up, arms against legs, then the front foot reaches for the ground
			return {len = .70, loop = false, br = 0.0, keys = [
				[.0, {hp = v(0, .015, -.05), hr = v(-.10, .10, 0), sp = v(-.12, -.10, 0), ch = v(-.10, -.14, 0), hd = v(.05, .0, 0), rt = v(.09, .46, -.24), ro = v(-.25, 0, 0), rk = v(.10, 0, -1), lt = v(-.08, .115, .47), lo = v(-1.0, 0, 0), lk = v(-.08, 0, -1),
					la = v(-.20, 1.20, -.33), lp = v(-.7, -.5, .6), lf = v(.15, .75, -.65), ln = v(1, .1, .2), lc = LOOSE, ra = v(.29, 1.02, .30), rp = v(.6, .2, 1), rf = v(-.05, -.9, .1), rn = v(-1, 0, .1), rc = LOOSE}],
				[.12, {hp = v(0, .02, -.05), hr = v(-.12, .14, 0), sp = v(-.10, -.12, 0), ch = v(-.08, -.16, 0), hd = v(.02, .0, 0), rt = v(.09, .56, -.44), ro = v(-.10, 0, 0), lt = v(-.08, .30, .56), lo = v(-1.15, 0, 0), la = v(-.22, 1.36, -.36), lf = v(.1, .9, -.4), ra = v(.36, 1.07, .37), rf = v(.1, -.7, .5)}],
				[.30, {hp = v(0, .0, -.02), hr = v(-.10, .10, 0), sp = v(-.08, -.06, 0), ch = v(-.06, -.08, 0), hd = v(-.06, .0, 0), rt = v(.09, .40, -.62), ro = v(.10, 0, 0), lt = v(-.09, .44, .46), lo = v(-1.0, 0, 0), la = v(-.40, 1.24, -.24), lp = v(-.8, -.3, .6), lf = v(-.4, .1, -.9), ln = v(.4, -.9, 0), lc = OPEN, ra = v(.45, 1.16, .16), rp = v(.8, -.1, .7), rf = v(.8, -.2, .2), rn = v(-.2, -1, 0), rc = OPEN}],
				[.48, {hp = v(0, -.02, .0), hr = v(-.06, -.04, 0), sp = v(-.10, .02, 0), ch = v(-.08, .02, 0), hd = v(-.14, .0, 0), rt = v(.09, .16, -.46), ro = v(.30, 0, 0), lt = v(-.09, .42, .22), lo = v(-.7, 0, 0), la = v(-.36, 1.06, .04), lf = v(-.3, -.8, -.2), ra = v(.38, 1.12, -.12), rf = v(.3, -.3, -.8)}],
				[.70, {hp = v(0, -.03, .0), hr = v(-.05, -.08, 0), sp = v(-.12, .04, 0), ch = v(-.08, .06, 0), hd = v(-.10, .0, 0), rt = v(.09, .10, -.26), ro = v(.12, 0, 0), lt = v(-.09, .32, .18), lo = v(-.6, 0, 0), la = v(-.26, .98, .14), lp = v(-.6, .1, 1), lf = v(.05, -1, .1), ln = v(1, 0, .2), lc = LOOSE, ra = v(.25, 1.08, -.24), rp = v(.6, -.4, .8), rf = v(-.1, .2, -.9), rn = v(-1, 0, .1), rc = LOOSE}]]}
		"cycle", "cycle2", "cycle3": # riding: feet on the pedals all the way round, hands on the grips. 2 = racing bars, 3 = out of the saddle
			var race := n == "cycle2"; var up := n == "cycle3"; var keys := []; var N := 12
			for i in N + 1:
				var w := TAU * i / N; var k := {hp = v(0, .062, .225) if not up else v(.022 * cos(w), .135 + .018 * cos(w * 2.0), .035), hr = v(-.42 if race else (-.34 if up else -.20), 0, .030 * cos(w)), sp = v(-.20 if race else -.10, 0, -.02 * cos(w)), ch = v(-.20 if race else -.10, .035 * sin(w), -.02 * cos(w)), hd = v(.06, .02 * sin(w), 0)}
				if race: k.merge({ra = v(.206, 1.002, -.368), rp = v(.45, -.8, .5), rf = v(-.16, -.42, -.90), rn = v(-.94, -.30, .10), rc = GRIP, la = v(-.206, 1.002, -.368), lp = v(-.45, -.8, .5), lf = v(.16, -.42, -.90), ln = v(.94, -.30, .10), lc = GRIP})
				else: k.merge({ra = v(.312, 1.078, -.248), rp = v(.62, -.62, .5), rf = v(-.30, -.10, -.95), rn = v(-.10, -.98, .12), rc = GRIP, la = v(-.312, 1.078, -.248), lp = v(-.62, -.62, .5), lf = v(.30, -.10, -.95), ln = v(.10, -.98, .12), lc = GRIP})
				if up: k.ra.x += .078 * cos(w); k.la.x += .078 * cos(w)
				for sd in 2:
					var a := w + (PI if sd == 0 else 0.0); var f := v((.108 if sd == 0 else -.108) + (.022 * cos(w) if up else 0.0), .29 + cos(a) * .165 + .105, .06 - sin(a) * .165 + .085); var pit := -.16 - .22 * maxf(0.0, -sin(a)) - .10 * maxf(0.0, -cos(a)) + .10 * maxf(0.0, sin(a))
					if sd == 0: k.rt = f; k.ro = v(pit, -.05, 0); k.rk = v(.10, .1, -1)
					else: k.lt = f; k.lo = v(pit, .05, 0); k.lk = v(-.10, .1, -1)
				keys.append([float(i) / N, k])
			return {len = 1.0, loop = true, world = true, br = 0.0, keys = keys}
		"getin", "getout": # beside an open car door on his left: duck, left leg over the sill, down on to the seat, right leg in after it. Out again is the same thing backwards
			var K := [
				[.0, also(REST, {})],
				[.20, {hp = v(-.02, -.05, .02), hr = v(-.12, .05, .04), sp = v(-.16, .05, .06), ch = v(-.14, .08, .04), hd = v(-.16, .12, 0), lt = v(-.24, .34, -.20), lk = v(-.25, .1, -1), lo = v(.05, .1, 0), la = v(-.26, 1.12, -.36), lp = v(-.8, -.4, .4), lf = v(-.1, -.1, -1), ln = v(.1, -1, .1), lc = GRIP, ra = v(.34, 1.16, -.10), rp = v(.8, -.4, .5), rf = v(.3, .3, -.9), rn = v(0, -1, 0), rc = GRIP}],
				[.44, {hp = v(-.03, -.24, .06), hr = v(-.06, .02, .02), sp = v(-.26, .03, .06), ch = v(-.20, .05, .03), hd = v(-.20, .05, 0), lt = v(-.18, .24, -.46), lo = v(.12, .05, 0), rt = v(.22, .12, -.06), rk = v(.30, .1, -1), la = v(-.18, 1.02, -.46), ra = v(.36, 1.00, -.12)}],
				[.66, {hp = v(0, -.40, .04), hr = v(.02, 0, 0), sp = v(-.12, 0, 0), ch = v(-.10, 0, 0), hd = v(-.06, 0, 0), lt = v(-.12, .22, -.62), lo = v(.25, 0, 0), rt = v(.20, .36, -.42), rk = v(.25, .3, -1), ro = v(.1, -.1, 0), ra = v(.26, .98, -.34), rf = v(-.1, 0, -1)}],
				[.92, {hp = v(0, -.44, .0), hr = v(.02, 0, 0), sp = v(-.04, 0, 0), ch = v(-.05, 0, 0), hd = v(.0, 0, 0), lt = v(-.11, .26, -.66), rt = v(.11, .26, -.66), rk = v(.12, .2, -1), lk = v(-.12, .2, -1), ro = v(.3, 0, 0), lo = v(.3, 0, 0), la = v(-.17, 1.00, -.44), lp = v(-.7, -.7, .4), lf = v(.1, .3, -1), ln = v(.9, -.3, 0), ra = v(.17, 1.00, -.44), rp = v(.7, -.7, .4), rf = v(-.1, .3, -1), rn = v(-.9, -.3, 0), rc = GRIP, lc = GRIP}]]
			if n == "getin": return {len = .92, loop = false, br = 0.0, keys = K}
			var full := {}; var Q := [] # every moment written out whole, so it can be read from the other end
			for k in K: full = also(full, k[1]); Q.push_front([snappedf(.92 - float(k[0]), .001), full])
			return {len = .92, loop = false, br = 0.0, keys = Q}
		"guitar": # stood with it on a strap: the right hand strums over the hole, the left changes chord up and down the neck
			var X := Transform3D(Props.GUITAR.basis, Props.GUITAR.origin + v(0, W1, 0)); var K := []; var chord := [-.47, -.47, -.40, -.52]
			for i in 17:
				var t := i * .15; var dn := i % 2 == 0; var ac := .058 if i % 8 in [0, 1, 4, 5] else .036; var c: float = chord[(i / 4) % 4]; var sw := sin(i / 16.0 * TAU)
				K.append([t, {hp = v(.02 * sw, -.012, 0), hr = v(.01, .04 + .03 * sw, .02 * sw), sp = v(-.02, 0, -.02 * sw), ch = v(-.05, .02 * sw, 0), hd = v(-.24 + .05 * sin(i / 8.0 * TAU), .22, .05 * sw),
					ra = X * v(.085, .030 + (ac if dn else -ac * .5), -.098), rp = v(.9, -.1, .5), rf = X.basis * v(-.80, -.60 + (.12 if dn else -.12), .06), rn = X.basis * v(.05, .05, 1), rc = v(.35, .55, .10),
					la = X * v(c, -.092, .012), lp = v(-.5, -1, .1), lf = X.basis * v(.20, .52, -.83), ln = X.basis * v(.05, .84, .52), lc = v(.95, 1.15, .10)}])
			K[16][1] = K[0][1]; return {len = 2.4, loop = true, br = 0.0, world = true, keys = [[0.0, also(REST, K[0][1])]] + K.slice(1)}
		"window": # sat on the bus, head turned to the glass, hands in his lap
			var S := {hp = v(0, -.355, .06), hr = v(.10, .04, 0), sp = v(.03, .05, .02), ch = v(-.05, .14, .03), hd = v(-.04, .62, .05), ra = v(.085, .660, -.215), rp = v(.9, -.4, .7), rf = v(-.62, -.30, -.72), rn = v(-.30, -.94, .10), rc = v(.35, .45, .30), la = v(-.080, .650, -.180), lp = v(-.9, -.4, .7), lf = v(.55, -.32, -.77), ln = v(.30, -.94, .10), lc = v(.35, .45, .30), rt = v(.120, .088, -.360), rk = v(.16, .25, -1), ro = v(0, -.16, 0), lt = v(-.110, .088, -.430), lk = v(-.12, .25, -1), lo = v(0, .12, 0)}
			return {len = 12.0, loop = true, br = 1.0, keys = [[.0, also(REST, S)], [2.4, {hd = v(-.02, .70, .06)}], [4.2, {hd = v(-.03, .66, .07), ch = v(-.055, .15, .035)}], [5.4, {hd = v(-.20, .16, .01), ch = v(-.07, .08, .01)}], [6.6, {hd = v(-.22, .12, .0), ra = v(.080, .668, -.222)}], [7.8, {hd = v(-.02, .50, .03), ch = v(-.045, .12, .03), ra = v(.085, .660, -.215)}], [9.6, {hd = v(-.03, .64, .06), ch = v(-.05, .14, .03)}]]}
		"nails": # stood flat on both feet, hands held up to have a look at them: backs outward, fingers just apart
			var N := {hp = v(0, -.004, .004), hr = v(.01, 0, 0), sp = v(-.02), ch = v(-.03), hd = v(-.16, .02, .03), rt = v(.088, .088, .0), ro = v(0, -.16, 0), lt = v(-.088, .088, -.012), lo = v(0, .18, 0),
				ra = v(.085, 1.245, -.300), rp = v(.75, -1, .25), rf = v(-.16, 1, -.10), rn = v(.10, .10, 1), rc = v(.10, .16, -.10), la = v(-.080, 1.215, -.310), lp = v(-.75, -1, .25), lf = v(.20, 1, -.10), ln = v(-.10, .10, 1), lc = v(.12, .18, -.10)}
			return {len = 6.0, loop = true, world = true, br = .5, keys = [[.0, also(REST, N)], [1.6, {hd = v(-.20, .10, .06), rf = v(-.10, 1, -.12), rc = v(.06, .10, -.12)}], [3.2, {hd = v(-.18, -.08, -.04), rf = v(-.18, 1, -.08), lf = v(.12, 1, -.12), lc = v(.06, .10, -.12)}], [4.6, {hd = v(-.14, .02, .02), lf = v(.22, 1, -.08)}]]}
		"fp": # the phone held up square in front of his own eyes
			var P := v(.0, 1.42, -.42)
			return {len = 1.0, loop = true, world = true, br = 0.0, keys = [[.0, also(REST, {hp = v(0, -.01, .02), hr = v(0, 0, 0), sp = v(-.02), ch = v(-.03, .10, 0), hd = v(-.1), ra = P + v(.101, -.011, -.020), rp = v(.9, -1, .3), rf = v(-.979, -.128, -.161), rn = v(.028, .246, .969), rc = v(.16, .66, .55)})]]}
		"mount": # from standing on the left of it: hands to the bars, right leg swung over the back wheel, down onto the saddle and the pedals
			return {len = .92, loop = false, world = true, br = 0.0, keys = [
				[.0, {hp = v(-.42, -.012, .12), hr = v(.015, .06, .03), sp = v(-.02), ch = v(-.035), hd = v(-.1), ra = v(-.215, .915, .086), rp = v(.45, 0, 1), rf = v(-.10, -1, -.16), rn = v(-1, .08, .45), rc = LOOSE, la = v(-.618, .912, .10), lp = v(-.45, 0, 1), lf = v(.10, -1, -.16), ln = v(1, .08, .45), lc = LOOSE,
					rt = v(-.34, .088, .13), rk = v(.12, 0, -1), ro = v(0, -.12, 0), lt = v(-.535, .088, .05), lk = v(-.3, 0, -1), lo = v(0, .30, 0)}],
				[.22, {hp = v(-.36, -.03, .10), hr = v(-.16, -.10, 0), sp = v(-.12), ch = v(-.12), hd = v(-.30, -.2, 0), la = v(-.312, 1.078, -.248), lp = v(-.62, -.62, .5), lf = v(.30, -.10, -.95), ln = v(.10, -.98, .12), lc = GRIP, ra = v(-.02, 1.08, -.27), rp = v(.62, -.62, .5), rf = v(.1, -.2, -.95), rn = v(0, -1, 0), rc = OPEN, rt = v(-.30, .095, .22)}],
				[.38, {hp = v(-.30, .0, .10), hr = v(-.42, -.20, .10), sp = v(-.12), ch = v(-.05), hd = v(-.16, -.1, 0), rt = v(-.20, .52, .66), rk = v(.7, 0, -1), ro = v(-.7, -.4, 0), lt = v(-.42, .088, .06)}],
				[.52, {hp = v(-.19, .045, .12), hr = v(-.46, -.16, .22), rt = v(.08, .86, .60), rk = v(1, .2, -.6), ro = v(-.8, -.5, 0), ra = v(.20, 1.09, -.25), rf = v(-.30, -.10, -.95), rn = v(-.10, -.98, .12), rc = GRIP}],
				[.68, {hp = v(-.05, .075, .20), hr = v(-.30, -.04, .08), sp = v(-.10), ch = v(-.10), hd = v(.04), rt = v(.20, .46, .30), rk = v(.35, .1, -1), ro = v(-.3, -.1, 0), ra = v(.312, 1.078, -.248), lt = v(-.24, .16, .10), lo = v(-.35, .1, 0)}],
				[.92, {hp = v(0, .062, .225), hr = v(-.20, 0, .030), sp = v(-.10, 0, -.02), ch = v(-.10, 0, -.02), hd = v(.06), rt = v(.108, .23, .145), rk = v(.10, .1, -1), ro = v(-.26, -.05, 0), lt = v(-.108, .56, .145), lk = v(-.10, .1, -1), lo = v(-.16, .05, 0)}]]}
		"alight", "aboard": # off the bus: one foot to the sill, the other down over the kerb, and the first brought to it. And up the step, the same way about
			var F := .24; var Q := func(t: float, h: Vector3, lean: float, R: Vector3, Ro: float, L: Vector3, Lo: float, sw: float) -> Array: return [t, also(REST, {hp = h, hr = v(lean, sw * .10, 0), sp = v(-.03 + lean * .4, -sw * .08, 0), ch = v(-.03, -sw * .10, 0), hd = v(-.16 if t > .2 and t < 1.2 else -.02), rt = R, ro = v(Ro, -.12, 0), rk = v(.12, 0, -1), lt = L, lo = v(Lo, .14, 0), lk = v(-.12, 0, -1),
				ra = REST.ra + h + v(.02, .0, sw * .16), la = REST.la + h + v(-.02, .0, -sw * .16)})]
			if n == "alight": return {len = 1.66, loop = false, br = 0.0, world = true, keys = [
				Q.call(.0, v(0, F, 1.20), 0.0, v(.09, F + .088, 1.20), 0.0, v(-.09, F + .088, 1.20), 0.0, 0.0), Q.call(.18, v(-.03, F - .01, 1.08), -.04, v(.09, F + .17, .98), -.30, v(-.09, F + .088, 1.20), -.06, .5),
				Q.call(.38, v(.03, F - .03, .84), -.05, v(.09, F + .088, .68), .10, v(-.09, F + .10, 1.16), -.42, 0.0), Q.call(.60, v(.045, F - .05, .62), -.08, v(.09, F + .088, .68), .0, v(-.10, F + .19, .58), -.20, -.6),
				Q.call(.82, v(.02, F - .15, .36), -.10, v(.09, F + .096, .67), -.30, v(-.10, .25, .08), -.26, -1.0), Q.call(.94, v(-.01, -.035, .17), -.06, v(.09, F + .13, .64), -.62, v(-.10, .088, -.02), .0, -1.0),
				Q.call(1.14, v(-.045, -.05, .04), -.03, v(.09, .30, .36), -.60, v(-.10, .088, -.02), .0, -.2), Q.call(1.36, v(-.02, -.02, -.02), -.02, v(.09, .13, .0), .06, v(-.10, .088, -.02), .0, .4), Q.call(1.66, v(0, -.005, 0), 0.0, v(.09, .088, -.03), .0, v(-.10, .088, -.02), .0, 0.0)]}
			return {len = 1.50, loop = false, br = 0.0, world = true, keys = [
				Q.call(.0, v(0, 0, 0), 0.0, v(.09, .088, 0), 0.0, v(-.09, .088, 0), 0.0, 0.0), Q.call(.24, v(-.04, -.03, -.06), -.08, v(.09, .36, -.30), .18, v(-.09, .088, 0), .0, .6), Q.call(.44, v(-.02, -.03, -.20), -.14, v(.09, F + .088, -.62), .0, v(-.09, .096, .0), -.18, .9),
				Q.call(.70, v(.04, .12, -.46), -.16, v(.09, F + .088, -.62), .0, v(-.09, .16, .06), -.55, .2), Q.call(.92, v(.04, F - .02, -.64), -.07, v(.09, F + .088, -.62), .0, v(-.09, F + .18, -.52), -.22, -.5), Q.call(1.14, v(.0, F - .02, -.86), -.04, v(.09, F + .094, -.62), -.24, v(-.09, F + .088, -1.04), .0, -.5),
				Q.call(1.32, v(-.03, F - .01, -1.0), -.02, v(.09, F + .15, -.84), -.24, v(-.09, F + .088, -1.04), .0, 0.0), Q.call(1.50, v(0, F, -1.04), 0.0, v(.09, F + .088, -1.04), 0.0, v(-.09, F + .088, -1.04), 0.0, 0.0)]}
		"hop": # straight up from standing: arms throw, toes leave last, knees come up a little, feet find the floor
			return {len = .66, loop = false, br = 0.0, keys = [
				[.0, {hp = v(0, .02, -.01), hr = v(-.02), sp = v(.02), ch = v(.04), hd = v(.10, 0, 0), rt = v(.09, .115, .06), ro = v(-.85, -.05, 0), rk = v(.12, 0, -1), lt = v(-.10, .115, .08), lo = v(-.85, .05, 0), lk = v(-.12, 0, -1),
					ra = v(.24, 1.26, -.34), rp = v(.7, -.6, .4), rf = v(-.05, .7, -.7), rn = v(-1, 0, 0), rc = LOOSE, la = v(-.25, 1.22, -.34), lp = v(-.7, -.6, .4), lf = v(.05, .7, -.7), ln = v(1, 0, 0), lc = LOOSE}],
				[.13, {hp = v(0, .02, -.01), hr = v(-.04), sp = v(.0), ch = v(.05), hd = v(.12), rt = v(.10, .20, .16), ro = v(-1.05, -.05, 0), lt = v(-.11, .23, .19), lo = v(-1.05, .05, 0), ra = v(.29, 1.46, -.26), rf = v(.05, .9, -.3), la = v(-.30, 1.42, -.28), lf = v(-.05, .9, -.3)}],
				[.30, {hp = v(0, .0, .0), hr = v(-.10), sp = v(-.10), ch = v(-.04), hd = v(-.02), rt = v(.12, .33, -.02), ro = v(-.45, -.08, 0), lt = v(-.13, .36, .03), lo = v(-.5, .08, 0), ra = v(.42, 1.24, -.18), rp = v(.8, -.2, .6), rf = v(.6, 0, -.7), rn = v(-.3, -1, 0), rc = OPEN, la = v(-.42, 1.20, -.16), lp = v(-.8, -.2, .6), lf = v(-.6, 0, -.7), ln = v(.3, -1, 0), lc = OPEN}],
				[.48, {hp = v(0, -.01, .0), hr = v(-.08), sp = v(-.12), ch = v(-.08), hd = v(-.14), rt = v(.12, .15, -.08), ro = v(.05, -.10, 0), lt = v(-.13, .14, -.03), lo = v(.02, .10, 0), ra = v(.38, 1.04, -.18), rf = v(.3, -.5, -.8), la = v(-.38, 1.02, -.15), lf = v(-.3, -.5, -.8)}],
				[.66, {hp = v(0, -.03, .01), hr = v(-.08), sp = v(-.12), ch = v(-.08), hd = v(-.08), rt = v(.12, .10, -.06), ro = v(.0, -.10, 0), lt = v(-.13, .10, -.02), lo = v(.0, .10, 0), ra = v(.28, .96, -.12), rp = v(.5, 0, 1), rf = v(0, -.9, -.4), rn = v(-1, 0, .2), rc = LOOSE, la = v(-.28, .95, -.10), lp = v(-.5, 0, 1), lf = v(0, -.9, -.4), ln = v(1, 0, .2), lc = LOOSE}]]}
		"talk": # small and loose: a hand turns over to make the point, drops; later the other one joins in; weight shifts in between
			var HR := {ra = v(.202, .915, -.034), rp = v(.45, 0, 1), rf = v(-.10, -1, -.16), rn = v(-1, .08, .45), rc = LOOSE}; var HL := {la = v(-.198, .912, -.022), lp = v(-.45, 0, 1), lf = v(.10, -1, -.16), ln = v(1, .08, .45), lc = LOOSE}
			return {len = 8.4, loop = true, keys = [
				[.0, also(REST, {hd = v(.02, .03, .02)})], [.25, {ra = v(.203, .925, -.045), rf = v(-.10, -1, -.20)}],
				[.80, {ra = v(.178, 1.085, -.215), rp = v(.30, -.9, .55), rf = v(-.42, .10, -.90), rn = v(-.86, .36, .36), rc = v(.40, .50, -.12), ch = v(-.03, .02, -.02), hd = v(.04, .05, .05)}],
				[1.15, {ra = v(.200, 1.062, -.225), rf = v(-.26, -.02, -.96), rn = v(-.62, .76, .15), rc = v(.30, .38, -.06), hd = v(-.05, .02, .03)}],
				[1.55, {ra = v(.190, 1.092, -.218), rf = v(-.34, .10, -.93), rn = v(-.74, .60, .25), rc = v(.36, .45, -.10), hd = v(.03, -.02, .0)}],
				[1.95, {ra = v(.212, 1.058, -.226), rf = v(-.18, -.04, -.98), rn = v(-.52, .85, .10), rc = v(.28, .36, -.06), ch = v(-.05, -.05, -.02), hd = v(-.06, -.06, -.04)}],
				[2.60, {ra = v(.208, 1.050, -.220), rf = v(-.20, -.08, -.97), rn = v(-.56, .82, .10), hd = v(.02, -.08, -.03), hp = v(.018, -.012, .006), hr = v(.015, .06, .030)}],
				[3.60, also(HR, {hd = v(.0, .10, .0), hp = v(.0, -.010, .006), hr = v(.015, .0, .0), sp = v(-.02, 0, 0), ch = v(-.03, .03, 0)})],
				[4.40, also(HL, {hp = v(-.016, -.012, .004), hr = v(.015, -.05, -.026), hd = v(.03, .02, -.03)})],
				[5.05, {la = v(-.180, 1.070, -.212), lp = v(-.30, -.9, .55), lf = v(.40, .06, -.92), ln = v(.84, .40, .36), lc = v(.40, .50, -.12), hd = v(.04, -.03, -.05)}],
				[5.45, {la = v(-.204, 1.045, -.220), lf = v(.22, -.06, -.97), ln = v(.58, .80, .12), lc = v(.30, .38, -.06), ch = v(-.05, .0, .02), hd = v(-.05, -.02, -.02)}], [6.10, {la = v(-.200, 1.050, -.216), lf = v(.24, -.04, -.97), hd = v(.03, .04, .03)}],
				[7.20, also(HL, {hd = v(-.02, .04, .0), hp = v(-.010, -.012, .005)})]]}
		"phone": # thumbing a message, a glance up now and then, the other hand in a pocket
			var H := {ra = v(.112, 1.185, -.248), rp = v(.22, -1, .30), rf = v(-.55, .36, -.75), rn = v(-.04, .74, .67), rc = v(.16, .66, .55)}
			return {len = 8.0, loop = true, tap = [.2, 4.4], keys = [
				[.0, also(also(REST, H), also(POCKET_L, {hd = v(-.33, -.04, .02), ch = v(-.075, -.03, -.016), sp = v(-.03, -.02, -.022)}))],
				[2.2, {hd = v(-.36, -.05, -.02), ra = v(.110, 1.190, -.246)}], [4.4, {hd = v(-.34, -.04, .02), hp = v(.018, -.012, .006), hr = v(.015, .06, .03)}],
				[5.0, {hd = v(.0, .30, .02), ra = v(.128, 1.110, -.245), ch = v(-.05, .04, -.016)}], [6.1, {hd = v(.02, .22, .03), ra = v(.130, 1.106, -.243)}],
				[6.9, {hd = v(-.32, -.04, .02), ra = v(.112, 1.185, -.248), ch = v(-.075, -.03, -.016), hp = v(-.004, -.012, .006), hr = v(.015, .02, .004)}]]}
		"call": # phone at the ear, the free hand joining in
			var C := {ra = v(.150, 1.492, -.070), rp = v(.20, -1, -.42), rf = v(-.10, .94, .10), rn = v(-1, -.14, .12), rc = v(.16, .60, .30)}
			return {len = 8.4, loop = true, keys = [
				[.0, also(also(REST, C), {hd = v(-.03, .06, -.10)})], [1.3, {hd = v(.02, .14, -.12), ra = v(.150, 1.494, -.070)}],
				[2.0, {la = v(-.202, .925, -.05), lp = v(-.45, 0, 1), lf = v(.10, -1, -.2), ln = v(1, .1, .45), lc = LOOSE, hp = v(.018, -.012, .006), hr = v(.015, .06, .03)}],
				[2.6, {la = v(-.240, 1.075, -.245), lp = v(-.75, -.4, .75), lf = v(.02, .06, -1), ln = v(.40, .85, .0), lc = OPEN, hd = v(-.06, .05, -.10)}], [3.0, {la = v(-.262, 1.050, -.255), lf = v(-.10, -.04, -1), hd = v(.03, .0, -.08)}],
				[3.7, {la = v(-.250, 1.070, -.245), lf = v(-.04, .02, -1), ln = v(.40, .85, .0)}], [4.7, also(POCKET_L, {hd = v(.0, -.20, -.10), hp = v(-.014, -.012, .004), hr = v(.015, -.04, -.022)})], [6.4, also(POCKET_L, {hd = v(-.10, -.26, -.08)})],
				[7.6, {la = v(-.198, .912, -.022), lp = v(-.45, 0, 1), lf = v(.10, -1, -.16), ln = v(1, .08, .45), lc = LOOSE, hd = v(-.03, .0, -.10)}]]}
		"sad": # hands in pockets, eyes on the floor, one long breath out
			return {len = 8.0, loop = true, br = .6, keys = [
				[.0, also(also(also(REST, POCKET_L), POCKET_R), {hd = v(-.36, .05, .02), ch = v(-.10, -.03, -.016), sp = v(-.06, -.02, -.022), cl = v(-.03, 0, 0)})],
				[1.6, {hd = v(-.38, .10, .04), ch = v(-.10, -.02, -.016), cl = v(-.03, 0, 0)}], [2.9, {hd = v(-.20, .16, .03), ch = v(-.015, .0, -.016), cl = v(.10, 0, 0), sp = v(-.03, -.02, -.022)}],
				[4.3, {hd = v(-.44, .06, .0), ch = v(-.135, -.02, -.016), cl = v(-.07, 0, 0), sp = v(-.08, -.02, -.022), hp = v(.018, -.018, .010)}], [6.2, {hd = v(-.34, -.14, -.03), ch = v(-.11, -.05, -.016), cl = v(-.04, 0, 0), hp = v(.012, -.013, .007)}]]}
		"idle2": # a look down the street, a hand up to settle the bag strap, weight over to the other leg
			var S := {ra = v(.176, 1.222, -.150), rp = v(.42, -1, .38), rf = v(-.86, .46, .02), rn = v(-.12, .05, 1), rc = v(1.0, 1.05, .45)}; var HR := {ra = v(.202, .915, -.034), rp = v(.45, 0, 1), rf = v(-.10, -1, -.16), rn = v(-1, .08, .45), rc = LOOSE}
			return {len = 9.6, loop = true, keys = [
				[.0, also(REST, {hd = v(.0, .06, .0)})], [1.2, also(HR, {hd = v(.03, .34, .02), ch = v(-.03, .06, -.016)})],
				[1.75, {ra = v(.205, 1.050, -.170), rp = v(.45, -.6, .8), rf = v(-.55, -.05, -.65), rn = v(-.80, .0, .60), rc = v(.45, .5, .04), hd = v(.0, .24, .02)}],
				[2.35, also(S, {hd = v(-.05, .08, .03), cl = v(.0)})], [2.75, {ra = v(.174, 1.240, -.146), cl = v(.05, 0, 0), ch = v(-.02, .0, -.03)}], [3.2, {ra = v(.176, 1.220, -.150), cl = v(.0), ch = v(-.035, -.02, -.016)}],
				[5.2, also(S, {hd = v(.02, -.18, .0), hp = v(.018, -.012, .006), hr = v(.015, .06, .03), cl = v(.0)})], [5.9, {ra = v(.206, 1.030, -.165), rp = v(.45, -.6, .8), rf = v(-.40, -.40, -.75), rn = v(-.85, .0, .55), rc = LOOSE}],
				[6.7, also(HR, {hd = v(.02, -.28, -.02), hp = v(-.012, -.013, .004), hr = v(.015, -.03, -.020), sp = v(-.02, .01, .015), ch = v(-.035, -.05, .010)})], [8.4, {hd = v(.0, -.02, .0), hp = v(-.010, -.012, .005), ch = v(-.035, -.03, .0)}]]}
		"smoke": # up, a drag, away, a breath out, tap the ash
			var W := {ra = v(.205, .955, -.090), rp = v(.6, -.1, 1), rf = v(-.10, -.80, -.60), rn = v(-1, .05, .20), rc = v(.45, .30, .18)}; var M := {ra = v(.080, 1.432, -.176), rp = v(1, -.75, .10), rf = v(-.62, .78, .0), rn = v(.0, .05, 1), rc = v(.32, .24, .15)}
			return {len = 7.0, loop = true, keys = [
				[.0, also(also(REST, W), also(POCKET_L, {hd = v(.0, .05, .0)}))], [.9, also(M, {hd = v(-.05, .02, .02)})], [1.9, also(M, {hd = v(-.03, .02, .02), ch = v(-.015, -.03, -.016)})],
				[2.8, also(W, {hd = v(.12, .10, .0), ch = v(-.035, -.03, -.016)})], [3.8, also(W, {hd = v(.05, .22, .0), ra = v(.225, .975, -.130), rf = v(.0, -.65, -.75)})], [4.0, {ra = v(.225, .960, -.130), rf = v(.0, -.80, -.60)}], [4.2, {ra = v(.225, .975, -.130), rf = v(.0, -.65, -.75)}], [5.4, also(W, {hd = v(.0, -.16, .0), hp = v(-.004, -.012, .006), hr = v(.015, .02, .004)})]]}
		"sip": # something with a drink in it: held at the ribs, up, tipped back, down again
			var L := {ra = v(.150, 1.150, -.260), rp = v(.75, -.8, .3), rf = v(-.40, .06, -.91), rn = v(-.90, 0, .40), rc = v(.80, .80, .45)}; var U := {ra = v(.080, 1.482, -.168), rp = v(1, -.55, .15), rf = v(-.46, .28, -.84), rn = v(-.86, .02, .50), rc = v(.80, .80, .45)}
			return {len = 5.6, loop = true, keys = [[.0, also(also(REST, L), {hd = v(-.06, .05, .0)})], [.85, also(U, {hd = v(.04, .0, .0)})], [1.25, also(U, {hd = v(.20, .0, .0), ch = v(.02, -.03, -.016), ra = v(.078, 1.512, -.160)})], [2.05, also(U, {hd = v(.22, .0, .0), ch = v(.02, -.03, -.016), ra = v(.078, 1.516, -.160)})],
				[2.75, also(L, {hd = v(-.04, .06, .0), ch = v(-.045, -.03, -.016)})], [4.0, also(L, {hd = v(-.01, .22, .02), ra = v(.158, 1.140, -.250)})], [5.0, also(L, {hd = v(-.05, .10, .0)})]]}
		"bite": # a pasty, a burger, an ice cream: up to the mouth, a bite, chew, look about
			var L := {ra = v(.120, 1.215, -.245), rp = v(.75, -.8, .3), rf = v(-.52, .24, -.82), rn = v(-.80, .10, .55), rc = v(.62, .62, .35)}; var U := {ra = v(.078, 1.492, -.205), rp = v(1, -.55, .15), rf = v(-.55, .30, -.78), rn = v(-.80, .05, .58), rc = v(.62, .62, .35)}
			return {len = 5.2, loop = true, keys = [[.0, also(also(REST, L), {hd = v(-.10, .03, .0)})], [.70, also(U, {hd = v(-.05, .0, .0)})], [.95, also(U, {hd = v(-.13, .0, .0), ch = v(-.055, -.03, -.016)})], [1.20, also(U, {hd = v(.03, .03, .03), ch = v(-.035, -.03, -.016)})], [1.75, also(L, {hd = v(.02, .10, .02)})],
				[2.05, {hd = v(-.03, .11, .02)}], [2.35, {hd = v(.02, .12, .02)}], [2.65, {hd = v(-.03, .10, .02)}], [2.95, {hd = v(.02, .06, .01)}], [3.25, {hd = v(-.03, -.02, .0)}], [3.6, {hd = v(.01, -.10, .0)}], [4.4, {hd = v(-.06, -.04, .0)}]]}
		"fork": # a plate or a tray in the left hand, the right goes to it and back up
			var P := {la = v(-.075, 1.090, -.255), lp = v(-.8, -.5, .4), lf = v(.30, -.05, -.95), ln = v(.05, 1, -.05), lc = v(.20, .25, -.10)}; var D := {ra = v(.130, 1.225, -.330), rp = v(.9, -.4, .3), rf = v(-.62, -.42, -.66), rn = v(-.55, -.55, .62), rc = v(.85, .80, .50)}; var U := {ra = v(.100, 1.462, -.215), rp = v(1, -.5, .15), rf = v(-.70, .45, -.55), rn = v(-.60, .15, .78), rc = v(.85, .80, .50)}
			return {len = 4.8, loop = true, keys = [[.0, also(also(also(REST, P), D), {hd = v(-.30, .02, .0), ch = v(-.07, -.03, -.016)})], [.35, {ra = v(.112, 1.205, -.335)}], [.95, also(U, {hd = v(-.06, .0, .0)})], [1.20, also(U, {hd = v(-.10, .0, .0)})], [1.75, also(D, {hd = v(-.06, .08, .0)})], [2.10, {hd = v(-.10, .10, .01)}], [2.45, {hd = v(-.05, .10, .01)}], [2.80, {hd = v(-.12, .04, .0)}], [3.4, {hd = v(-.28, .02, .0)}], [4.2, also(D, {hd = v(-.31, .02, .0)})]]}
		"scan": # a checkout: left hand brings it off the belt and over the glass, right hand takes it and drops it in the bag
			var K := []; var LR := {la = v(-.310, .950, -.235), lp = v(-.8, -.1, .8), lf = v(.12, -.16, -1), ln = v(.25, -1, .05), lc = v(.26, .34, -.10)}; var RR := {ra = v(.270, .965, -.225), rp = v(.8, -.1, .8), rf = v(-.10, -.25, -1), rn = v(-.35, -1, .05), rc = v(.34, .44, -.06)}
			for j in 2:
				var t0 := 2.8 * j; var q := .02 * j
				K.append_array([[t0, also(also(LR, RR), {hp = v(-.012, -.016, .010), hr = v(-.03, .05, .012), sp = v(-.09, .03, 0), ch = v(-.13, .05, 0), hd = v(-.40, .26, .03)})],
					[t0 + .30, {la = v(-.462, 1.030, -.285), lp = v(-.9, -.35, .6), lf = v(.18, -.30, -1), ln = v(.90, -.35, .10), lc = v(.30, .36, -.30), hd = v(-.46, .40, .05), ch = v(-.14, .10, .02)}],
					[t0 + .50, {la = v(-.428, .985 + q, -.335), lf = v(.26, -.28, -1), ln = v(1, -.12, .22), lc = v(.52, .60, .10), sp = v(-.12, .05, 0), ch = v(-.16, .10, .02), hd = v(-.50, .38, .05), rc = v(.34, .44, -.06), ra = v(.270, .965, -.225), rf = v(-.10, -.25, -1), rn = v(-.35, -1, .05)}],
					[t0 + .70, {la = v(-.365, 1.010 + q, -.342), ra = v(.200, 1.020, -.250)}], [t0 + .92, {ra = v(.060, 1.040 + q, -.300), rp = v(.9, -.35, .6), rf = v(-.25, -.28, -1), rn = v(-.90, -.35, .15), rc = v(.26, .34, -.30)}],
					[t0 + 1.02, {la = v(-.205, .996 + q, -.342), hd = v(-.52, .14, .02), ch = v(-.16, .0, 0)}], [t0 + 1.14, {la = v(-.170, 1.000 + q, -.340), lc = v(.52, .60, .10), ra = v(-.032, .995 + q, -.338), rf = v(-.28, -.28, -1), rn = v(-1, -.12, .22), rc = v(.52, .60, .10)}],
					[t0 + 1.32, {la = v(-.235, 1.040, -.290), lc = v(.26, .34, -.20), ln = v(.70, -.70, .10), ra = v(.060, 1.075 + q, -.350)}], [t0 + 1.50, {ra = v(.200, 1.150 + q, -.385), rf = v(-.18, -.42, -1), hd = v(-.44, -.16, -.02), ch = v(-.14, -.09, -.01)}],
					[t0 + 1.80, also(LR, {ra = v(.300, 1.115 + q, -.405), rf = v(-.15, -.62, -1), rn = v(-1, -.10, .15), rc = v(.50, .58, .08), sp = v(-.12, -.03, 0), ch = v(-.16, -.10, -.01), hd = v(-.50, -.24, -.03), hp = v(.014, -.016, .010), hr = v(-.03, -.03, -.014)})],
					[t0 + 1.96, {ra = v(.318, 1.140, -.385), rc = v(.22, .28, -.30)}], [t0 + 2.36, also(also(LR, RR), {hd = v(-.36, .02, .0) if j == 0 else v(-.10, -.52, -.03), sp = v(-.08, 0, 0), ch = v(-.12, -.02, 0)})]])
			return {len = 5.6, loop = true, br = .7, world = true, keys = K}
		"till_lean": # both hands on the counter, head down, everything goes out of him in one breath
			var C := also(REST, {ra = v(.305, .938, -.232), rp = v(.9, .15, .9), rf = v(.16, -.10, -1), rn = v(-.05, -1, .05), rc = v(.16, .22, -.10), la = v(-.300, .938, -.240), lp = v(-.9, .15, .9), lf = v(-.18, -.10, -1), ln = v(.05, -1, .05), lc = v(.18, .24, -.10)})
			return {len = 8.0, loop = true, br = .5, world = true, keys = [
				[.0, also(C, {hp = v(.010, -.022, .070), hr = v(-.12, .03, .015), sp = v(-.16, 0, 0), ch = v(-.16, 0, 0), hd = v(-.52, .05, .02), cl = v(.02)})], [1.5, {ch = v(-.06, .02, 0), sp = v(-.10, 0, 0), cl = v(.11), hd = v(-.40, .07, .03), hp = v(.010, -.016, .066)}],
				[2.7, {ch = v(-.25, .0, .0), sp = v(-.20, 0, 0), cl = v(-.05), hd = v(-.74, .02, .0), hp = v(.012, -.030, .078)}], [4.4, {hd = v(-.72, -.10, -.05), cl = v(-.05), ch = v(-.24, -.02, .0)}], [5.8, {hd = v(-.48, .10, .06), ch = v(-.18, .02, .01), hp = v(-.010, -.024, .072), hr = v(-.12, -.02, -.012)}], [7.0, {hd = v(-.50, .08, .04), cl = v(.0)}]]}
		"till_phone": # a sly look at the bank balance, phone kept below the counter
			var H := {ra = v(.105, 1.075, -.215), rp = v(.5, -1, .4), rf = v(-.50, .28, -.82), rn = v(-.02, .84, .55), rc = v(.16, .66, .55)}
			return {len = 8.0, loop = true, tap = [.4, 2.6], world = true, br = .6, keys = [
				[.0, also(also(REST, H), {la = v(-.290, .938, -.236), lp = v(-.9, .1, .9), lf = v(-.10, -.10, -1), ln = v(.05, -1, .05), lc = v(.20, .28, -.10), hp = v(-.016, -.014, .020), hr = v(-.02, -.05, -.026), sp = v(-.07, .0, .02), ch = v(-.13, -.04, .02), hd = v(-.60, -.10, .03)})],
				[2.8, {hd = v(-.62, -.10, .05), ra = v(.105, 1.075, -.215)}], [3.6, {hd = v(-.56, -.08, -.04), ch = v(-.09, -.04, .02), cl = v(.05), ra = v(.107, 1.070, -.213)}], [4.8, {hd = v(-.66, -.10, .0), ch = v(-.15, -.04, .02), cl = v(-.04)}], [6.6, {hd = v(-.60, -.12, .02), cl = v(.0)}]]}
		"till_glance": # weight on one hip, looking out past everybody at the street
			return {len = 9.0, loop = true, world = true, br = .8, keys = [
				[.0, also(REST, {ra = v(.285, .938, -.232), rp = v(.9, .1, .9), rf = v(-.18, -.10, -1), rn = v(-.05, -1, .05), rc = v(.18, .26, -.10), la = v(-.205, .915, -.030), hp = v(.034, -.018, .012), hr = v(-.02, .05, .045), sp = v(-.05, .02, -.03), ch = v(-.06, .03, -.03), hd = v(-.24, .06, .02), cl = v(-.01)})],
				[1.5, {hd = v(-.10, .22, .03)}], [2.6, {hd = v(.03, .30, .04), ch = v(-.04, .08, -.03)}], [5.2, {hd = v(.02, .26, .05), rc = v(.18, .26, -.10)}], [5.4, {rc = v(.34, .30, -.10)}], [5.6, {rc = v(.18, .26, -.10)}], [5.8, {rc = v(.34, .30, -.10)}], [6.0, {rc = v(.18, .26, -.10)}], [7.2, {hd = v(-.20, .10, .0), ch = v(-.08, .02, -.03)}]]}
		"till_cash": # the open drawer, the dead camera, the drawer
			return {len = 8.0, loop = true, world = true, br = .7, keys = [
				[.0, also(REST, {la = v(-.240, .938, -.235), lp = v(-.9, .1, .9), lf = v(.05, -.10, -1), ln = v(.05, -1, .05), lc = v(.20, .28, -.10), ra = v(.435, 1.040, .010), rp = v(.5, -.1, 1), rf = v(1, -.34, -.42), rn = v(-.30, -1, .10), rc = v(.30, .44, -.06), hp = v(.020, -.016, .010), hr = v(-.02, -.10, .02), sp = v(-.08, -.08, -.02), ch = v(-.12, -.12, -.03), hd = v(-.46, -.72, -.05)})],
				[2.3, {hd = v(-.44, -.70, -.04), rc = v(.30, .44, -.06)}], [2.5, {rc = v(.18, .40, -.06)}], [2.7, {rc = v(.30, .44, -.06)}], [3.3, {hd = v(.10, -.95, .02), ch = v(-.07, -.14, -.03)}], [4.9, {hd = v(.12, -.98, .03)}], [5.8, {hd = v(-.40, -.68, -.05), ch = v(-.13, -.12, -.03)}]]}
		"till_up": # done thinking: the head comes up
			return {len = 7.0, loop = false, world = true, br = .6, keys = [
				[.0, also(REST, {ra = v(.300, .938, -.232), rp = v(.9, .15, .9), rf = v(.10, -.10, -1), rn = v(-.05, -1, .05), rc = v(.18, .24, -.10), la = v(-.300, .938, -.240), lp = v(-.9, .15, .9), lf = v(-.12, -.10, -1), ln = v(.05, -1, .05), lc = v(.20, .26, -.10), hp = v(.010, -.022, .050), hr = v(-.09, .03, .012), sp = v(-.12, 0, 0), ch = v(-.17, 0, 0), hd = v(-.58, .05, .02), cl = v(-.03)})],
				[1.0, {hd = v(-.58, .04, .02)}], [2.4, {hd = v(-.26, .02, .01), ch = v(-.09, 0, 0), cl = v(.05)}], [3.6, {hd = v(.03, .0, .0), ch = v(-.06, 0, 0), sp = v(-.08, 0, 0), hp = v(.008, -.014, .036), cl = v(.0)}], [5.0, {hd = v(.05, -.02, -.02), hp = v(.004, -.012, .030)}], [7.0, {hd = v(.04, -.02, -.02)}]]}
	return {}

# ------------------------------------------------------------------ the solver
## One channel's value at time t: a curve through its keys that never overshoots a hold.
static func at_time(K: Array, t: float, period: float) -> Vector3:
	var n := K.size(); if n == 1: return K[0][1]
	var i := -1; while i < n - 1 and t >= K[i + 1][0]: i += 1
	var g := func(j: int) -> Array: # neighbours, round the loop if there is one
		if j >= 0 and j < n: return K[j]
		if period <= 0.0: return K[clampi(j, 0, n - 1)]
		return [K[posmod(j, n)][0] + (period if j >= n else -period), K[posmod(j, n)][1]]
	var a: Array = g.call(i); var b: Array = g.call(i + 1); var z: Array = g.call(i - 1); var c: Array = g.call(i + 2); var h: float = b[0] - a[0]; if h < .0001: return b[1]
	var u := clampf((t - a[0]) / h, 0, 1); var o := Vector3.ZERO; var h0: float = a[0] - z[0]; var h2: float = c[0] - b[0]
	for q in 3:
		var d1: float = (b[1][q] - a[1][q]) / h; var d0: float = (a[1][q] - z[1][q]) / h0 if h0 > .0001 else 0.0; var d2: float = (c[1][q] - b[1][q]) / h2 if h2 > .0001 else 0.0
		var m0 := 0.0 if d0 * d1 <= 0.0 else 3.0 * (h0 + h) / ((2.0 * h + h0) / d0 + (h + 2.0 * h0) / d1); var m1 := 0.0 if d1 * d2 <= 0.0 else 3.0 * (h + h2) / ((2.0 * h2 + h) / d1 + (h2 + 2.0 * h) / d2)
		o[q] = (2 * u * u * u - 3 * u * u + 1) * a[1][q] + (u * u * u - 2 * u * u + u) * m0 * h + (3 * u * u - 2 * u * u * u) * b[1][q] + (u * u * u - u * u) * m1 * h
	return o

static func tracks(keys: Array) -> Dictionary:
	var T := {}
	for k: Array in keys: for c: String in k[1]: (T.get_or_add(c, []) as Array).append([float(k[0]), k[1][c]])
	return T

static func hand(F: Vector3, N: Vector3, sx: float) -> Basis: # bone space: fingers down -Y, thumb -Z, palm towards the body
	var y := -F.normalized(); var x := (N - y * N.dot(y)).normalized() * -sx; return Basis(x, y, x.cross(y))

## Every bone's rotation, plus the hips' place, for one moment. `far` collects how far wrists are bent, for checking.
static func solve(P: Dictionary, world := false, far: Array = []) -> Dictionary:
	var o := {}; var H := Basis.from_euler(P.hr); var hp: Vector3 = Vector3(0, .95, 0) + P.hp; var q1 := Basis.from_euler(P.sp); var q2 := Basis.from_euler(P.ch); var Q1 := H * q1; var Q2 := Q1 * q2; var cp := hp + H * Vector3(0, .13, 0) + Q1 * Vector3(0, .17, 0)
	o.p = P.hp; o[0] = H; o[1] = q1; o[2] = q2; var hd := (Q2.transposed() * Basis.from_euler(P.hd)).get_rotation_quaternion(); var nk := Quaternion.IDENTITY.slerp(hd, .38); o[3] = Basis(nk); o[4] = Basis(nk.inverse() * hd); var lift: Vector3 = P.get("cl", Vector3.ZERO)
	for i in 2:
		var sx := 1.0 if i == 0 else -1.0; var s := "r" if i == 0 else "l"; var A3: Vector3 = P[s + "a"]; var W := A3 if world else cp + Q2 * (A3 - Vector3(0, 1.25, 0)); var R := Basis.IDENTITY if world else Q2
		var up := clampf((Q2.transposed() * (W - cp)).y - .10, 0.0, .55); var cl := Basis.from_euler(v(0, 0, sx * (-.09 + up * .62 + lift.x))); var sh := cl * Vector3(sx * .130, -.027, .014) + Vector3(sx * .026, .185, -.010)
		var q := Anims.limb(sh, Q2.transposed() * (W - cp), Q2.transposed() * (R * (P[s + "p"] as Vector3)), .262, .250, 1.0); var A: Basis = Q2 * (q[0] as Basis) * Basis(Vector3.RIGHT, q[1]); var h := (A.transposed() * R * hand(P[s + "f"], P[s + "n"], sx)).orthonormalized()
		var bend := (h * Vector3.DOWN).angle_to(Vector3.DOWN); if bend > 1.05: h = Basis(Quaternion((h * Vector3.DOWN).normalized(), Vector3.DOWN.rotated(Vector3.DOWN.cross(h * Vector3.DOWN).normalized(), 1.05))) * h # no wrist goes further than this
		var hq := h.get_rotation_quaternion(); var tw := wrapf(2.0 * atan2(hq.y, hq.w), -PI, PI); far.append(Vector3(rad_to_deg(bend), rad_to_deg(tw), rad_to_deg(q[1]))); tw *= .55
		o[17 + i] = cl; o[5 + i * 3] = (cl.transposed() * (q[0] as Basis)).orthonormalized(); o[6 + i * 3] = Basis(Vector3.RIGHT, q[1]) * Basis(Vector3.UP, tw); o[7 + i * 3] = Basis(Vector3.UP, -tw) * h
		var c: Vector3 = P[s + "c"]; o[19 + i * 4] = Basis.from_euler(v(0, 0, -sx * c.x)); o[20 + i * 4] = Basis.from_euler(v(0, 0, -sx * c.y)); o[21 + i * 4] = Basis.from_euler(v(c.z * .4, 0, -sx * c.z)); o[22 + i * 4] = Basis.from_euler(v(0, 0, -sx * c.z))
		var ft: Vector3 = P[s + "t"]; var L := Anims.limb(Vector3(sx * .083, -.03, 0), H.transposed() * (ft - hp), H.transposed() * (P[s + "k"] as Vector3), Anims.THIGH, Anims.SHIN, -1.0); var S: Basis = H * (L[0] as Basis) * Basis(Vector3.RIGHT, L[1]); var fo: Vector3 = P[s + "o"]
		o[11 + i * 3] = L[0]; o[12 + i * 3] = Basis(Vector3.RIGHT, L[1]); o[13 + i * 3] = (S.transposed() * Basis.from_euler(fo)).orthonormalized(); o[27 + i] = Basis.from_euler(v(clampf(-fo.x - .12, 0.0, .8) if ft.y < .26 and fo.x < -.12 else 0.0))
	return o

static func build(sc: Dictionary, fps := 24.0) -> Animation:
	var a := Animation.new(); var len: float = sc.len; var loop: bool = sc.get("loop", false); a.length = len; a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE; var T := tracks(sc.keys); for c in REST: if not T.has(c): T[c] = [[0.0, REST[c]]]
	var tr := []; for b in 29: var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, "S:" + Human.BN[b]); tr.append(t)
	var pt := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(pt, "S:hips"); var n := maxi(8, int(len * fps)); var br: float = sc.get("br", 1.0); var cyc := maxf(1.0, roundf(len / 3.6)); var last := []
	for i in n + 1:
		var t := len * i / n; var P := {}; for c in T: P[c] = at_time(T[c], fposmod(t, len) if loop else t, len if loop else 0.0)
		var w := t / len * TAU * cyc; var b := sin(w) * br; P.ch += v(.011 * b); P.cl = P.get("cl", Vector3.ZERO) + v(.018 * b); P.hd += v(.006 * sin(w - .6), .010 * sin(t / len * TAU * 2.0 + 1.0), .006 * sin(t / len * TAU + 2.0)); P.hp += v(0, .002 * b, 0)
		if sc.has("tap") and t > sc.tap[0] and t < sc.tap[1]: P.rc += v(0, 0, .16 * maxf(0.0, sin(t * 15.0)) * maxf(0.0, sin(t * 3.1 + .4)))
		var o := solve(P, sc.get("world", false)); a.position_track_insert_key(pt, t, Vector3(0, .95, 0) + o.p)
		for q in 29:
			var r := (o[q] as Basis).get_rotation_quaternion(); if last.size() == 29 and last[q].dot(r) < 0.0: r = -r
			a.rotation_track_insert_key(tr[q], t, r)
			if last.size() < 29: last.append(r)
			else: last[q] = r
	return a

# ------------------------------------------------------------------ over a wall
## Up and over a wall `T` high, coming down `D` beyond its face onto ground `E` higher or lower. Everything below is measured from the foot of the
## wall (x right, y up, -z over it), so the hands stay on the real top and the feet on the real brick. Returns {anim, len, root: [Vector3 per 1/30 s], land}
static var _hops := {}; static var _busy := {}
static func hop_key(T: float, E: float, D: float) -> String: return "%.2f %.2f %.2f" % [T, E, D]
static func prepare(T: float, E: float, D: float) -> void: # worked out on another thread as soon as the prompt shows, so pressing it costs nothing
	var k := hop_key(T, E, D); if _hops.has(k) or _busy.has(k): return
	if _hops.size() > 30: _hops.clear()
	_busy[k] = WorkerThreadPool.add_task(func() -> void: var r := _hop(T, E, D); _keep.call_deferred(k, r))
static func _keep(k: String, r: Dictionary) -> void: _hops[k] = r; if _busy.has(k): WorkerThreadPool.wait_for_task_completion(_busy[k]); _busy.erase(k)
static func hop(T: float, E: float, D: float) -> Dictionary:
	var k := hop_key(T, E, D); if not _hops.has(k): _hops[k] = _hop(T, E, D)
	return _hops[k]

## How far a leg is inside a wall whose top is at T, its near face at z 0
static func _into(hj: Vector3, ft: Vector3, pole: Vector3, T: float) -> float:
	var to := ft - hj; var d := clampf(to.length(), .1, (Anims.THIGH + Anims.SHIN) * .999); var dir := to.normalized(); var pl := (pole - dir * pole.dot(dir)).normalized(); var ca := clampf((Anims.THIGH * Anims.THIGH + d * d - Anims.SHIN * Anims.SHIN) / (2.0 * Anims.THIGH * d), -1, 1)
	var k := hj + dir * Anims.THIGH * ca + pl * Anims.THIGH * sqrt(1.0 - ca * ca); var w := 0.0
	for c in 7: w = maxf(w, maxf(_deep(hj.lerp(k, c / 6.0), .078, T), _deep(k.lerp(ft, c / 6.0), .056, T)))
	return maxf(w, maxf(_deep(ft + Vector3(0, -.07, -.10), .035, T), maxf(_deep(ft + Vector3(0, -.06, .05), .035, T), _deep(ft + Vector3(0, -.14, -.02), .035, T))))
static func _deep(p: Vector3, r: float, T: float) -> float:
	var z := clampf(p.z, -.14, 0.0); var y := minf(p.y, T); return r + minf(T - p.y, minf(-p.z, p.z + .14)) if z == p.z and y == p.y else r - Vector2(p.z - z, p.y - y).length()
static func _lifted(P: Dictionary, s: String, sx: float, l: float, up: float) -> Array: ## hip joint, ankle and which way the knee points, once that leg has been picked up by l
	var hj: Vector3 = P.hp + Vector3(0, up, 0) + Basis.from_euler(P.hr) * Vector3(sx * .083, -.03, 0); return [hj, P[s + "t"] + Vector3(0, l, 0), (P[s + "k"] as Vector3).normalized().lerp(Vector3(sx, .75, .25).normalized(), minf(1.0, l / .12))]
## Pick each leg up just as much as it takes to get it over, and spread that over the moments before and after so it never jerks
static func _clear(F: Array, T: float) -> void:
	var L := [[], []]; var n := F.size()
	for P: Dictionary in F:
		for i in 2:
			var s := "r" if i == 0 else "l"; var best := 0.0; var bc := 1e9
			for q in 24:
				var l := q * .02; var x := _lifted(P, s, 1.0 if i == 0 else -1.0, l, l * .4); var into := _into(x[0], x[1], x[2], T); var c := maxf(0.0, into - .006) * 12.0 + l
				if c < bc: bc = c; best = l
				if into <= .006: break
			L[i].append(best)
	for i in 2:
		var w := []; var o := []
		for j in n:
			var m := 0.0
			for q in range(-2, 3): m = maxf(m, L[i][clampi(j + q, 0, n - 1)])
			w.append(m)
		for j in n:
			var m := 0.0; var a := 0.0
			for q in range(-3, 4): var g := exp(-q * q * .22); m += g * float(w[clampi(j + q, 0, n - 1)]); a += g
			o.append(m / a)
		L[i] = o
	for j in n:
		var P: Dictionary = F[j]; var up: float = maxf(L[0][j], L[1][j]) * .4
		for i in 2: var s := "r" if i == 0 else "l"; var x := _lifted(P, s, 1.0 if i == 0 else -1.0, L[i][j], up); P[s + "t"] = x[1]; P[s + "k"] = x[2]
		P.hp += Vector3(0, up, 0)
static func _hop(T: float, E: float, D: float) -> Dictionary:
	var K := []; var land: float; var g := 9.8; var top := v(0, T, 0); var gripr := {ra = v(.21, T + .030, -.030), rf = v(-.10, -.22, -1), rn = v(0, -1, .22), rc = v(.45, .75, .25)}; var gripl := {la = v(-.21, T + .030, -.030), lf = v(.10, -.22, -1), ln = v(0, -1, .22), lc = v(.45, .75, .25)}
	var fall := func(t0: float, y0: float, vy: float, yl: float) -> float: return (vy + sqrt(maxf(.01, vy * vy + 2.0 * g * maxf(.02, y0 - yl)))) / g
	if T > 1.15:
		var hk := maxf(1.0, T - .82); var hm := maxf(1.06, T - .40); var foot := clampf(T - 1.02, .34, 1.1); var tr: float = .34; var tu := tr + .20 + .12 * clampf(T - 1.2, 0, 1); var ts := tu + .20; var tv := ts + .20; var tq := tv + .18; var y0 := T + .16
		var tf: float = fall.call(tq, y0, .5, E + .90); land = tq + tf
		K = [[.0, {hp = v(0, .95, .44), hr = v(), sp = v(-.02), ch = v(-.03), hd = v(.12), rt = v(.10, .088, .40), lt = v(-.10, .088, .50), ro = v(0, -.10, 0), lo = v(0, .10, 0), rk = v(.12, 0, -1), lk = v(-.12, 0, -1), ra = v(.215, .92, .40), rp = v(.4, 0, 1), rf = v(-.10, -1, -.2), rn = v(-1, 0, .3), rc = LOOSE, la = v(-.215, .92, .40), lp = v(-.4, 0, 1), lf = v(.10, -1, -.2), ln = v(1, 0, .3), lc = LOOSE}],
			[.14, {hp = v(0, .78, .42), hr = v(-.10), sp = v(-.26), ch = v(-.16), hd = v(.42), ra = v(.27, .98, .34), rf = v(-.1, -.4, -1), la = v(-.27, .98, .34), lf = v(.1, -.4, -1), rt = v(.10, .088, .40), lt = v(-.10, .088, .50), ro = v(0, -.10, 0), lo = v(0, .10, 0)}],
			[.26, {hp = v(0, lerpf(.95, hk, .8), .34), hr = v(.04), sp = v(.02), ch = v(.05), hd = v(.55), ra = v(.21, T - .06, .13), rp = v(.6, -.6, .6), rf = v(-.05, 1, -.5), rn = v(0, -.4, -1), rc = OPEN, la = v(-.21, T - .10, .14), lp = v(-.6, -.6, .6), lf = v(.05, 1, -.5), ln = v(0, -.4, -1), lc = OPEN, rt = v(.10, .30, .22), ro = v(.45, -.08, 0), lt = v(-.10, .16, .47), lo = v(-.85, .08, 0)}],
			[tr, also(also({hp = v(0, hk, .30), hr = v(.02), sp = v(.0), ch = v(.02), hd = v(.42), rp = v(.8, -.5, .7), lp = v(-.8, -.5, .7), rt = v(.10, foot, .115), ro = v(1.05, -.25, 0), rk = v(1, .4, -.45), lt = v(-.10, .30, .42), lo = v(-1.0, .05, 0)}, gripr), gripl)],
			[(tr + tu) * .5, {hp = v(0, (hk + hm) * .5 + .03, .32), sp = v(-.12), ch = v(-.10), hd = v(.30), rp = v(1, .1, .8), lp = v(-1, .1, .8), rt = v(.12, foot, .115), ro = v(.95, -.35, 0), rk = v(1, .3, -.25), lt = v(-.13, foot + .10, .24), lo = v(.3, .25, 0), lk = v(-1, .3, -.35)}],
			[tu, {hp = v(.0, hm, .27), hr = v(-.10), sp = v(-.26), ch = v(-.20), hd = v(.18), rp = v(.9, .7, .8), lp = v(-.9, .7, .8), rt = v(.13, foot + .06, .130), ro = v(.45, -.35, 0), rk = v(1, .3, -.1), lt = v(-.15, foot + .30, .125), lo = v(1.0, .45, 0), lk = v(-1, .3, -.1)}],
			[ts, {hp = v(.03, T + .06, .17), hr = v(-.22, 0, .08), sp = v(-.32, 0, .04), ch = v(-.20), hd = v(-.10, -.05, 0), rp = v(.7, .2, 1), lp = v(-.7, .2, 1), rt = v(.26, T - .30, .30), ro = v(-.6, -.2, 0), rk = v(.7, .2, -1), lt = v(-.15, foot + .36, .130), lo = v(.55, .45, 0), lk = v(-1, .3, .0), ra = v(.21, T + .030, -.030)}],
			[tv, also({hp = v(.13, T + .27, -.06), hr = v(-.28, .10, .34), sp = v(-.26, 0, -.06), ch = v(-.14, 0, -.08), hd = v(-.42, -.12, .08), lp = v(-.6, .1, 1), ra = v(.46, T + .30, -.12), rp = v(.8, .2, .8), rf = v(.6, -.2, -.8), rn = v(-.1, -1, .1), rc = OPEN, rt = v(.50, T + .10, -.26), ro = v(-.35, -.2, .1), rk = v(.5, .6, -1), lt = v(.26, T + .10, .06), lo = v(-.5, -.1, .1), lk = v(.2, .5, -1)}, gripl)],
			[tq, also({hp = v(.07, y0, -.34), hr = v(-.10, .06, .14), sp = v(-.16, 0, -.02), ch = v(-.12), hd = v(-.60, -.04, .02), ra = v(.50, T + .36, -.46), rf = v(.7, .0, -.6), rt = v(.20, T - .42, -.52), ro = v(-.45, -.12, 0), rk = v(.2, .3, -1), lt = v(-.02, T - .30, -.42), lo = v(-.55, .05, 0), lk = v(-.1, .4, -1)}, {la = v(-.23, T + .03, -.09), lp = v(-.6, .2, 1), lf = v(.10, -.5, -1), ln = v(0, -1, .4)})]]
		for j in 2: # the drop is a real fall
			var u: float = tf * [.45, .85][j]; var y: float = y0 + .5 * u - .5 * g * u * u; var z := lerpf(-.34, -D + .06, u / tf); K.append([tq + u, {hp = v(.03 * (1 - j), y, z), hr = v(-.04, .02, .03 * (1 - j)), sp = v(-.12), ch = v(-.10), hd = v(-.55 + .1 * j), ra = v(.52, y + .30 + .06 * j, z - .22), rp = v(.8, -.4, .6), rf = v(.55, .35, -.7), rn = v(-.2, -1, 0), rc = OPEN, la = v(-.50, y + .28 + .05 * j, z - .18), lp = v(-.8, -.4, .6), lf = v(-.55, .35, -.7), ln = v(.2, -1, 0), lc = OPEN, rt = v(.13, y - .80, z - .10), ro = v(-.30 + .15 * j, -.10, 0), lt = v(-.11, y - .76, z + .02), lo = v(-.35 + .15 * j, .10, 0), rk = v(.15, 0, -1), lk = v(-.15, 0, -1)}])
	else:
		var hv := maxf(T + .12, .90); var t1 := .30; var t2 := .46; var tf: float = fall.call(t2, hv, .2, E + .88); land = t2 + tf
		K = [[.0, {hp = v(0, .95, .50), hr = v(), sp = v(-.04), ch = v(-.05), hd = v(.0), rt = v(.10, .10, .62), ro = v(-.5, -.08, 0), lt = v(-.10, .088, .36), lo = v(0, .1, 0), rk = v(.12, 0, -1), lk = v(-.12, 0, -1), ra = v(.24, 1.0, .32), rp = v(.5, -.2, 1), rf = v(-.1, -.7, -.8), rn = v(-1, 0, .3), rc = LOOSE, la = v(-.23, .95, .60), lp = v(-.4, 0, 1), lf = v(.10, -1, -.2), ln = v(1, 0, .3), lc = LOOSE}],
			[.13, {hp = v(.02, .90, .30), hr = v(-.14, 0, .06), sp = v(-.18), ch = v(-.12), hd = v(-.10), rt = v(.20, .40, .46), ro = v(-.9, -.1, 0), rk = v(.4, .2, -1), lt = v(-.10, .10, .36), lo = v(-.4, .1, 0), la = v(-.21, T + .10, .06), lp = v(-.7, .1, 1), lf = v(.05, -.1, -1), ln = v(0, -1, .1), lc = OPEN, ra = v(.34, 1.12, .10), rf = v(.1, -.1, -1)}],
			[.21, also({hp = v(.08, lerpf(.92, hv, .75), .14), hr = v(-.30, .06, .24), sp = v(-.24), ch = v(-.12), hd = v(-.18), rt = v(.42, T + .02, .24), ro = v(-.6, -.2, .2), rk = v(.7, .5, -.8), lt = v(-.04, .30, .34), lo = v(-1.0, .1, 0)}, gripl)],
			[t1, {hp = v(.14, hv, -.04), hr = v(-.40, .12, .38), sp = v(-.20, 0, -.06), ch = v(-.08, 0, -.06), hd = v(-.24, -.05, .08), la = v(-.21, T + .030, -.030), lf = v(.10, -.22, -1), ln = v(0, -1, .22), rt = v(.54, T + .14, -.14), ro = v(-.2, -.2, .2), rk = v(.5, .7, -.7), lt = v(.38, T + .12, .16), lo = v(-.5, -.1, .2), lk = v(.4, .6, -.8), ra = v(.52, hv + .36, -.16), rp = v(.8, -.1, .8), rf = v(.5, .1, -.8), rn = v(-.1, -1, 0), rc = OPEN}],
			[t2, {hp = v(.07, hv + .01, -.36), hr = v(-.18, .06, .16), sp = v(-.14), ch = v(-.08), hd = v(-.30), la = v(-.24, T + .04, -.10), lf = v(.10, -.5, -1), ln = v(0, -1, .4), rt = v(.26, T - .24, -.62), ro = v(-.05, -.1, 0), rk = v(.2, .4, -1), lt = v(.20, T - .02, -.18), lo = v(-.7, 0, .1), lk = v(0, .5, -1), ra = v(.46, hv + .30, -.50), rf = v(.4, .2, -.9)}]]
	# down: heels in, knees soak it up, hands swing through, then stand
	var z1 := -D; var soak: float = clampf((T - E) * .20, .10, .36) + .10; K.append([land, {hp = v(0, E + .89, z1 + .06), hr = v(-.05), sp = v(-.12), ch = v(-.10), hd = v(-.40), rt = v(.12, E + .088, z1 - .06), ro = v(0, -.12, 0), lt = v(-.12, E + .088, z1 + .10), lo = v(0, .12, 0), rk = v(.25, 0, -1), lk = v(-.25, 0, -1), ra = v(.44, E + 1.10, z1 - .20), rp = v(.7, -.2, .8), rf = v(.3, -.1, -.9), rn = v(-.4, -1, 0), rc = OPEN, la = v(-.42, E + 1.08, z1 - .14), lp = v(-.7, -.2, .8), lf = v(-.3, -.1, -.9), ln = v(.4, -1, 0), lc = OPEN}])
	K.append([land + .13, {hp = v(0, E + .92 - soak, z1 + .05), hr = v(-.22), sp = v(-.30 - soak * .3), ch = v(-.20), hd = v(-.12), ra = v(.28, E + .86 - soak * .8, z1 - .26), rf = v(-.1, -.7, -.7), rn = v(-1, 0, .2), rc = LOOSE, la = v(-.28, E + .84 - soak * .8, z1 - .22), lf = v(.1, -.7, -.7), ln = v(1, 0, .2), lc = LOOSE}])
	K.append([land + .34, {hp = v(.0, E + .88, z1 + .01), hr = v(-.08), sp = v(-.14), ch = v(-.10), hd = v(.03), ra = v(.23, E + .90, z1 - .10), la = v(-.23, E + .88, z1 - .08), rt = v(.12, E + .088, z1 - .06), ro = v(0, -.12, 0), lt = v(-.12, E + .088, z1 + .10), lo = v(0, .12, 0)}]); K.append([land + .52, {hp = v(.008, E + .938, z1), hr = v(.0), sp = v(-.02), ch = v(-.035), hd = v(.0), ra = v(.205, E + .915, z1 - .034), rp = v(.45, 0, 1), rf = v(-.1, -1, -.16), rn = v(-1, .08, .45), rc = LOOSE, la = v(-.205, E + .912, z1 - .022), lp = v(-.45, 0, 1), lf = v(.1, -1, -.16), ln = v(1, .08, .45), lc = LOOSE}])
	return _bake(K, T, E, land, land + .52)

## In through a window. T is the sill, E the floor inside, everything measured from the foot of the wall: hands on the sill, up on straight arms with
## the head already through, a foot on the sill, a crouch under the frame, then one foot down on the other side and the other after it.
static func window_in(T: float, E: float) -> Dictionary:
	var k := "in %.2f %.2f" % [T, E]; if _hops.has(k): return _hops[k]
	var GR := {ra = v(.20, T + .030, .000), rf = v(-.12, -.25, -1), rn = v(0, -1, .22), rc = v(.45, .75, .25)}; var GL := {la = v(-.20, T + .030, .000), lf = v(.12, -.25, -1), ln = v(0, -1, .22), lc = v(.45, .75, .25)}
	var K := [
		[.0, {hp = v(0, .95, .50), hr = v(), sp = v(-.02), ch = v(-.03), hd = v(.0), rt = v(.10, .088, .46), lt = v(-.10, .088, .56), ro = v(0, -.10, 0), lo = v(0, .10, 0), rk = v(.12, 0, -1), lk = v(-.12, 0, -1), ra = v(.215, .92, .44), rp = v(.4, 0, 1), rf = v(-.10, -1, -.2), rn = v(-1, 0, .3), rc = LOOSE, la = v(-.215, .92, .44), lp = v(-.4, 0, 1), lf = v(.10, -1, -.2), ln = v(1, 0, .3), lc = LOOSE}],
		[.24, also(also({hp = v(0, .83, .46), hr = v(-.10), sp = v(-.20), ch = v(-.14), hd = v(.05), rp = v(.7, -.1, .8), lp = v(-.7, -.1, .8), rt = v(.10, .088, .46), ro = v(0, -.10, 0), lt = v(-.10, .10, .57), lo = v(-.12, .10, 0)}, GR), GL)],
		[.50, {hp = v(0, T + .20, .37), hr = v(-.34), sp = v(-.28), ch = v(-.24), hd = v(-.12), rp = v(.5, .2, 1), lp = v(-.5, .2, 1), rt = v(.12, T - .46, .24), ro = v(.35, -.10, 0), rk = v(.25, .1, -1), lt = v(-.11, T - .60, .46), lo = v(-.8, .10, 0)}],
		[.76, {hp = v(-.03, T + .29, .27), hr = v(-.50, .06, .05), sp = v(-.38), ch = v(-.36), hd = v(-.45), rp = v(.8, .3, .8), lp = v(-.8, .3, .8), rt = v(.17, T + .110, .02), ro = v(-.05, -.25, 0), rk = v(.62, .55, -1), lt = v(-.10, T - .42, .42), lo = v(-.95, .06, 0), lk = v(-.12, -.1, -1), ra = v(.20, T + .030, .000)}],
		[1.00, {hp = v(-.02, T + .30, .02), hr = v(-.50, .04, .03), sp = v(-.40), ch = v(-.42), hd = v(-.55), ra = v(.27, T + .10, -.50), rp = v(.8, .1, .8), rf = v(.1, -.55, -.85), rn = v(-.2, -1, .2), rc = OPEN, la = v(-.24, T + .030, -.05), rt = v(.17, T + .110, -.02), ro = v(-.12, -.25, 0), rk = v(.62, .60, -1), lt = v(-.13, T + .17, .24), lo = v(-.75, .10, 0), lk = v(-.45, .6, -1)}],
		[1.24, {hp = v(.02, T + .22, -.30), hr = v(-.42, 0, .0), sp = v(-.36), ch = v(-.34), hd = v(-.45), ra = v(.36, T - .02, -.66), rf = v(.2, -.6, -.8), la = v(-.25, T + .035, -.10), lp = v(-.6, .3, 1), lf = v(.10, -.4, -1), rt = v(.17, T + .112, -.06), ro = v(-.40, -.20, 0), lt = v(-.13, T - .26, -.60), lo = v(-.25, .06, 0), lk = v(-.2, .4, -1)}],
		[1.46, {hp = v(-.05, E + .81, -.54), hr = v(-.28, -.05, -.05), sp = v(-.20), ch = v(-.16), hd = v(-.14), ra = v(.36, E + .96, -.86), rf = v(.1, -.5, -.9), rn = v(-.8, -.5, .1), rc = LOOSE, la = v(-.34, E + 1.00, -.62), lp = v(-.7, 0, .8), lf = v(.0, -.7, -.7), ln = v(1, 0, .2), lc = LOOSE, lt = v(-.11, E + .088, -.70), lo = v(0, .12, 0), lk = v(-.2, 0, -1), rt = v(.16, T + .15, -.20), ro = v(-.95, -.15, 0), rk = v(.7, .5, -.8)}],
		[1.66, {hp = v(-.05, E + .78, -.64), hr = v(-.24, 0, -.03), sp = v(-.20), ch = v(-.16), rt = v(.15, E + .44, -.60), ro = v(-.45, -.12, 0), rk = v(.3, .2, -1), hd = v(-.02, .22, 0)}],
		[1.88, {hp = v(.0, E + .74, -.76), hr = v(-.22), sp = v(-.24), ch = v(-.18), hd = v(.02, .30, 0), ra = v(.28, E + .86, -1.02), la = v(-.28, E + .84, -.98), rt = v(.12, E + .088, -.90), ro = v(0, -.12, 0), lt = v(-.11, E + .088, -.70)}],
		[2.20, {hp = v(.0, E + .82, -.80), hr = v(-.16), sp = v(-.16), ch = v(-.12), hd = v(.02, -.20, 0), ra = v(.25, E + .92, -.96), la = v(-.25, E + .90, -.92)}]]
	_hops[k] = _bake(K, T, E, 1.88, 2.20, true); return _hops[k]
static func _bake(K: Array, T: float, E: float, land: float, len: float, window := false) -> Dictionary:
	# bake: the body's own node follows the hips, everything else is measured back from it
	var N := tracks(K); var n := int(ceil(len * 30.0)); var root := []; var a := Animation.new(); a.length = len; var tr2 := []; var last := []
	for b in 29: var q := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(q, "S:" + Human.BN[b]); tr2.append(q)
	var pt := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(pt, "S:hips")
	var F := []
	for i in n + 1:
		var P := {}
		for c in N: P[c] = at_time(N[c], minf(len, i / 30.0), 0.0)
		F.append(P)
	for again in 3: _clear(F, T)
	for i in n + 1:
		var t := minf(len, i / 30.0); var P: Dictionary = F[i]
		var h: Vector3 = P.hp; var r := v(0, maxf(h.y - .95, 0.0 if t < land else E), h.z); if t < land and E < 0.0 and h.z < 0.0: r.y = maxf(h.y - .95, E)
		if window: r = v(0, lerpf(0.0, E, smoothstep(.2, -.5, h.z)), h.z)
		root.append(r); P.hp = h - r - v(0, .95, 0); for c in ["ra", "la", "rt", "lt"]: P[c] -= r
		var o := solve(P, true); a.position_track_insert_key(pt, t, v(0, .95, 0) + o.p)
		for b in 29:
			var q := (o[b] as Basis).get_rotation_quaternion(); if last.size() == 29 and last[b].dot(q) < 0.0: q = -q
			a.rotation_track_insert_key(tr2[b], t, q)
			if last.size() < 29: last.append(q)
			else: last[b] = q
	return {anim = a, len = len, root = root, land = land}

## One arm on its own, relative to the chest: for laying over a walk. Returns turns for upper arm, forearm and hand as pose() wants them.
static func arm(K: Dictionary, i := 0) -> Dictionary:
	var P := also(REST, K); P.hp = Vector3.ZERO; for c in ["hr", "sp", "ch", "hd"]: P[c] = Vector3.ZERO
	var o := solve(P); var sx := 1.0 if i == 0 else -1.0; var r := {}; for b in [5, 6, 7]: r[b + i * 3] = (o[b + i * 3] as Basis).get_euler()
	r[5 + i * 3] -= v(0, 0, sx * .17); return r

const CLIPS := ["talk", "phone", "call", "sad", "idle2", "smoke", "scan", "sip", "bite", "fork", "till_lean", "till_phone", "till_glance", "till_cash", "till_up", "leap", "hop", "alight", "aboard", "cycle", "cycle2", "cycle3", "mount", "fp", "nails", "window", "getin", "getout", "guitar"]
static func into(lib: AnimationLibrary) -> void:
	for n in CLIPS:
		if lib.has_animation(n): lib.remove_animation(n)
		lib.add_animation(n, build(score(n)))
