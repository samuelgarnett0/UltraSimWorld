class_name Anims
extends RefCounted
## Procedural animation baker. Each pose function returns {bone: euler} plus optional "y"/"p" hip offset.

const LIST := {
	idle = [3.2, 1], sad = [4.0, 1], walk = [0.98, 1], run = [0.66, 1], sprint = [0.52, 1], sneak = [1.3, 1], sit = [3.0, 1], drive = [2.0, 1],
	talk = [2.4, 1], phone = [3.0, 1], scan = [1.1, 1], type = [0.8, 1], read = [3.6, 1], dance = [1.9, 1], cheer = [1.0, 1], smoke = [4.5, 1], lean = [3.5, 1],
	guard = [1.2, 1], jab = [0.34, 0], cross = [0.40, 0], hook = [0.46, 0], kick = [0.56, 0], swing = [0.52, 0], stab = [0.40, 0], hit = [0.36, 0], block = [0.6, 1], dodge = [0.42, 0],
	down = [0.8, 0], dead = [1.0, 1], getup = [0.9, 0], aim = [2.0, 1], fire = [0.25, 0], handsup = [1.6, 1], pick = [0.7, 0], use = [0.6, 0], jump = [0.7, 0], fall = [0.6, 1], sleep = [4.0, 1], swim = [1.4, 1], cuffed = [2.0, 1], lift = [2.4, 1], pray = [3.0, 1]}

static func library() -> AnimationLibrary:
	var lib := AnimationLibrary.new()
	for nm in LIST:
		var len: float = LIST[nm][0]
		var a := Animation.new()
		a.length = len
		a.loop_mode = Animation.LOOP_LINEAR if LIST[nm][1] else Animation.LOOP_NONE
		var tr := {}
		var fg := fingers(nm)
		for b in range(17, Human.BN.size()):
			var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, "S:" + Human.BN[b]); a.rotation_track_insert_key(t, 0, Quaternion.from_euler(fg.get(b, Vector3.ZERO)))
		for b in 17:
			var t := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(t, "S:" + Human.BN[b])
			tr[b] = t
		var pt := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(pt, "S:hips")
		var steps := maxi(8, int(len * 16))
		for i in steps + 1:
			var t := float(i) / steps
			var p := pose(nm, t)
			for b in 17:
				a.rotation_track_insert_key(tr[b], t * len, Quaternion.from_euler(p.get(b, Vector3.ZERO) + (v(0, 0, .17) if b == 5 else (v(0, 0, -.17) if b == 8 else Vector3.ZERO))))
			a.position_track_insert_key(pt, t * len, Vector3(0, .95, 0) + p.get("p", Vector3.ZERO))
		lib.add_animation(nm, a)
	return lib

const FIST := ["run", "sprint", "guard", "jab", "cross", "hook", "kick", "swing", "stab", "block", "dodge", "drive", "aim", "fire", "lift", "scan", "phone", "smoke", "cheer"]
static func fingers(nm: String) -> Dictionary:
	var c := 1.35 if nm in FIST else .14; var d := 1.5 if nm in FIST else .22; var t := .55 if nm in FIST else .08
	return {17: v(0, 0, -.09), 18: v(0, 0, .09), 19: v(0, 0, -c), 20: v(0, 0, -d), 21: v(t * .4, 0, -t), 22: v(0, 0, -t), 23: v(0, 0, c), 24: v(0, 0, d), 25: v(t * .4, 0, t), 26: v(0, 0, t)}

static func v(x := 0.0, y := 0.0, z := 0.0) -> Vector3: return Vector3(x, y, z)
static func bump(t: float, a: float, b: float, c: float) -> float: # 0 -> 1 -> 0
	if t < a or t > c: return 0.0
	return smoothstep(a, b, t) if t < b else 1.0 - smoothstep(b, c, t)

static func gait(t: float, st: float, kn: float, arm: float, elb: float, lean: float, bob: float) -> Dictionary:
	var w := t * TAU
	var s := sin(w); var c := cos(w)
	var knee := func(ph: float) -> float: return -(.12 + kn * maxf(0.0, sin(ph + .55)) + kn * .18 * maxf(0.0, -sin(ph)))
	return {"p": v(0, absf(c) * bob - bob * 1.1 - st * .03, 0),
		0: v(-lean * .4, s * .10, c * .035), 1: v(-lean * .4, -s * .12, -c * .03), 2: v(-lean * .3, -s * .14, 0), 3: v(lean * .3, 0, 0), 4: v(lean * .5, s * .10, 0),
		11: v(s * st + lean * .3, 0, .02), 12: v(knee.call(w + PI / 2)), 13: v(-s * .18 + .05),
		14: v(-s * st + lean * .3, 0, -.02), 15: v(knee.call(w - PI / 2)), 16: v(s * .18 + .05),
		5: v(-s * arm, 0, .10), 6: v(elb + maxf(0, -s) * elb * .5), 7: v(.1, 0, 0), 8: v(s * arm, 0, -.10), 9: v(elb + maxf(0, s) * elb * .5), 10: v(.1, 0, 0)}

static func guard() -> Dictionary:
	return {"p": v(0, -.075, 0), 0: v(-.05, -.45, 0), 1: v(-.10, .05, 0), 2: v(-.12, .05, 0), 4: v(.12, .35, 0),
		11: v(-.18, -.1, .14), 12: v(-.42), 13: v(.35), 14: v(.50, 0, -.10), 15: v(-.52), 16: v(.05),
		5: v(.75, 0, .22), 6: v(2.05, 0, -.25), 7: v(.1), 8: v(1.0, 0, -.18), 9: v(1.75, 0, .25), 10: v(.1)}

static func add(p: Dictionary, q: Dictionary, k: float) -> Dictionary:
	for b in q: p[b] = p.get(b, Vector3.ZERO) + q[b] * k
	return p

static func mixp(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var o := {}
	for x in a: o[x] = a[x].lerp(b.get(x, Vector3.ZERO), k)
	for x in b:
		if not o.has(x): o[x] = Vector3.ZERO.lerp(b[x], k)
	return o

static func pose(n: String, t: float) -> Dictionary:
	var w := t * TAU
	var s := sin(w); var c := cos(w)
	match n:
		"idle": return {"p": v(.012, -.006 + s * .003, 0), 0: v(0, .05, -.03), 1: v(-.02 + s * .012, 0, .02), 2: v(-.02 + s * .015, -.04, .02), 4: v(.03 - s * .01, 0, 0), 5: v(.04 + s * .015, 0, .10), 6: v(.22), 8: v(-.02 + s * .015, 0, -.10), 9: v(.20), 11: v(.02, -.12, .05), 12: v(-.06), 13: v(.04), 14: v(.04, .16, -.05), 15: v(-.10), 16: v(.06)}
		"sad": return {"p": v(0, -.012 + s * .004, 0), 1: v(-.12), 2: v(-.16 + s * .02), 3: v(-.14), 4: v(-.28, s * .05, 0), 5: v(.10, 0, .06), 6: v(.18), 8: v(.10, 0, -.06), 9: v(.18), 11: v(.03, 0, .02), 12: v(-.08), 13: v(.05), 14: v(.03, 0, -.02), 15: v(-.08), 16: v(.05)}
		"walk": return gait(t, .46, .85, .42, .28, .05, .020)
		"run": return gait(t, .78, 1.55, .85, 1.35, .22, .045)
		"sprint": return gait(t, 1.0, 1.95, 1.15, 1.55, .36, .055)
		"sneak":
			var p := gait(t, .40, .7, .12, 1.0, .5, .01)
			p.p += v(0, -.20, 0)
			for b in [11, 14]: p[b] += v(.65)
			for b in [12, 15]: p[b] += v(-.95)
			for b in [13, 16]: p[b] += v(.3)
			for b in [5, 8]: p[b] += v(.35)
			p[4] += v(.35); return p
		"sit", "drive", "type", "read":
			var p := {"p": v(0, -.44, 0), 1: v(-.05 + s * .01), 2: v(-.05), 4: v(.05), 11: v(1.5, 0, .10), 12: v(-1.45), 14: v(1.5, 0, -.10), 15: v(-1.45), 5: v(.45, 0, .08), 6: v(.75), 8: v(.45, 0, -.08), 9: v(.75)}
			if n == "drive": add(p, {5: v(.72 + s * .03, 0, -.08), 6: v(.18), 8: v(.72 - s * .03, 0, .08), 9: v(.18), 11: v(-.15), 14: v(-.10), 12: v(.45), 15: v(.4), 1: v(.18)}, 1)
			if n == "type": add(p, {5: v(.35 + s * .05), 6: v(.45 + c * .06), 8: v(.35 - s * .05), 9: v(.45 - c * .06), 4: v(-.15)}, 1)
			if n == "read": add(p, {5: v(.5, 0, -.12), 6: v(.7), 8: v(.5, 0, .12), 9: v(.7), 4: v(-.42, s * .08, 0), 1: v(-.10)}, 1)
			return p
		"talk": return add(pose("idle", t), {5: v(.45 + s * .22, 0, .05), 6: v(1.0 + c * .35, 0, -.2), 8: v(.15 + c * .1), 9: v(.35), 4: v(s * .06, c * .08, 0), 2: v(0, s * .06, 0)}, 1)
		"phone": return add(pose("idle", t), {5: v(.72, 0, -.16), 6: v(1.45), 4: v(-.38 + s * .02), 3: v(-.12)}, 1)
		"scan": return add(pose("idle", 0), {0: v(0, s * .10, 0), 2: v(-.10, s * .22, 0), 4: v(-.22, s * .1, 0), 5: v(.75 - c * .2, 0, .10 + s * .25), 6: v(.95 + c * .15), 8: v(.75 + c * .2, 0, -.10 + s * .25), 9: v(.95 - c * .15)}, 1)
		"dance":
			var b2 := absf(sin(w * 2))
			return {"p": v(s * .05, -.03 - b2 * .05, 0), 0: v(0, s * .25, s * .10), 1: v(0, -s * .1, -s * .1), 2: v(-.05, -s * .25, 0), 4: v(b2 * .12, 0, s * .1), 5: v(1.2 + s * .8, 0, .45), 6: v(1.5), 8: v(1.2 - s * .8, 0, -.45), 9: v(1.5), 11: v(.2 + b2 * .15, 0, .12), 12: v(-.35 - b2 * .3), 13: v(.15), 14: v(.2 + b2 * .15, 0, -.12), 15: v(-.35 - b2 * .3), 16: v(.15)}
		"cheer": return {"p": v(0, absf(s) * .06, 0), 2: v(.1), 4: v(.2), 5: v(2.7 + s * .2, 0, .3), 6: v(.5), 8: v(2.7 - s * .2, 0, -.3), 9: v(.5), 11: v(.1), 12: v(-.2), 14: v(.1), 15: v(-.2)}
		"smoke":
			var k := bump(t, .1, .3, .6)
			return add(pose("idle", t), {5: v(.35 + k * .55, 0, k * .1), 6: v(1.0 + k * 1.15, 0, -.25 * k), 4: v(k * .12), 8: v(.2), 9: v(.5)}, 1)
		"lean": return {"p": v(0, -.05, .06), 0: v(.12), 1: v(.05), 2: v(-.08 + s * .01), 4: v(-.05), 5: v(.45, 0, .25), 6: v(1.5, 0, -1.1), 8: v(.45, 0, -.25), 9: v(1.5, 0, 1.1), 11: v(.25), 12: v(-.15), 14: v(.75, 0, -.05), 15: v(-1.35), 16: v(.5)}
		"guard": return add(guard(), {"p": v(0, absf(s) * .018, 0), 5: v(s * .06), 8: v(-s * .06)}, 1)
		"jab":
			var k := bump(t, 0, .35, 1)
			return mixp(guard(), {"p": v(0, -.09, -.10), 0: v(-.1, -.75, 0), 1: v(-.15, -.1, 0), 2: v(-.15, -.35, 0), 4: v(.1, .9, 0), 5: v(.8, 0, .25), 6: v(2.1, 0, -.25), 8: v(1.68, 0, .15), 9: v(.08), 11: v(-.4, 0, .12), 12: v(-.25), 13: v(.5), 14: v(.65, 0, -.1), 15: v(-.6)}, k)
		"cross":
			var k := bump(t, 0, .4, 1)
			return mixp(guard(), {"p": v(0, -.10, -.14), 0: v(-.12, .55, 0), 1: v(-.18, .25, 0), 2: v(-.18, .4, 0), 4: v(.15, -.9, 0), 5: v(1.68, 0, -.15), 6: v(.05), 8: v(.9, 0, -.2), 9: v(2.1, 0, .25), 11: v(-.55, 0, .1), 12: v(-.35), 13: v(.7), 14: v(.6, 0, -.1), 15: v(-.65)}, k)
		"hook":
			var k := bump(t, 0, .45, 1)
			return mixp(guard(), {"p": v(0, -.12, -.12), 0: v(-.1, -1.0, .1), 1: v(-.1, -.3, 0), 2: v(-.1, -.5, 0), 4: v(.1, 1.2, 0), 5: v(.8, 0, .25), 6: v(2.1), 8: v(1.5, 0, -.75), 9: v(1.5, 0, .6), 11: v(-.4, 0, .1), 12: v(-.4), 14: v(.6), 15: v(-.7)}, k)
		"kick":
			var k := bump(t, 0, .45, 1)
			return mixp(guard(), {"p": v(0, -.03, -.05), 0: v(.35, .9, 0), 1: v(.1), 2: v(-.1, -.3, 0), 4: v(-.2, -.5, 0), 5: v(.2, 0, .7), 6: v(1.2), 8: v(.9, 0, -.4), 9: v(1.6), 11: v(1.55, 0, .25), 12: v(-.05), 13: v(-.4), 14: v(-.2), 15: v(-.12)}, k)
		"swing":
			var a := smoothstep(0, .32, t) * (1.0 - smoothstep(.32, .58, t)); var k := smoothstep(.32, .56, t) * (1.0 - smoothstep(.72, 1.0, t))
			var p := mixp(guard(), {"p": v(0, -.05, .04), 0: v(0, -.75, 0), 2: v(.05, -.6, 0), 4: v(0, 1.0, 0), 5: v(2.5, 0, .5), 6: v(1.4), 8: v(1.6, 0, .3), 9: v(1.3), 11: v(-.2), 12: v(-.3), 14: v(.4), 15: v(-.5)}, a)
			return mixp(p, {"p": v(0, -.13, -.16), 0: v(-.2, .6, 0), 1: v(-.2, .2, 0), 2: v(-.2, .5, 0), 4: v(.2, -.8, 0), 5: v(1.15, 0, -.5), 6: v(.25), 8: v(.6, 0, -.3), 9: v(1.5), 11: v(-.5), 12: v(-.4), 14: v(.7), 15: v(-.8)}, k)
		"stab": return pose("cross", t)
		"hit":
			var k := bump(t, 0, .25, 1)
			return mixp(guard(), {"p": v(0, -.08, .10), 0: v(.2, .2, 0), 1: v(.25), 2: v(.25, .3, 0), 4: v(.45, .5, .2), 5: v(.2, 0, .6), 6: v(.9), 8: v(.3, 0, -.6), 9: v(.9), 11: v(.35), 12: v(-.5), 14: v(-.2), 15: v(-.3)}, k)
		"block": return {"p": v(0, -.12, .02), 0: v(-.1, -.3, 0), 1: v(-.2), 2: v(-.25), 4: v(-.15, .25, 0), 5: v(1.35, 0, -.12), 6: v(2.0, 0, -.2), 8: v(1.35, 0, .12), 9: v(2.0, 0, .2), 11: v(.0, 0, .12), 12: v(-.55), 13: v(.4), 14: v(.55, 0, -.1), 15: v(-.7)}
		"dodge":
			var k := bump(t, 0, .4, 1)
			return mixp(guard(), {"p": v(0, -.26, .12), 0: v(-.3), 1: v(-.35), 2: v(-.3), 4: v(.5), 5: v(1.1, 0, .1), 6: v(2.1), 8: v(1.1, 0, -.1), 9: v(2.1), 11: v(.9), 12: v(-1.4), 13: v(.5), 14: v(1.0), 15: v(-1.3), 16: v(.3)}, k)
		"down":
			var k := smoothstep(0, .75, t)
			return mixp(pose("hit", .25), pose("dead", 0), k)
		"dead": return {"p": v(0, -.82, .2), 0: v(1.52, 0, .05), 1: v(-.02), 2: v(0, 0, .06), 4: v(.05, .5, 0), 5: v(.1, 0, 1.1), 6: v(.5), 8: v(-.05, 0, -.7), 9: v(.3), 11: v(.05, 0, .18), 12: v(-.1), 13: v(-.5), 14: v(.35, 0, -.14), 15: v(-.75), 16: v(-.4)}
		"sleep": return {"p": v(0, -.80, .0), 0: v(1.57), 2: v(-.02 + s * .02), 4: v(-.05, .2, 0), 5: v(.05, 0, .16), 6: v(.6, 0, -.6), 8: v(.05, 0, -.14), 9: v(.15), 11: v(.03, 0, .05), 14: v(.03, 0, -.05)}
		"getup":
			if t < .55: return mixp(pose("dead", 0), {"p": v(0, -.5, .1), 0: v(-.5), 1: v(-.4), 2: v(-.3), 4: v(.4), 5: v(.6, 0, .2), 6: v(.3), 8: v(.6, 0, -.2), 9: v(.3), 11: v(1.9), 12: v(-2.0), 14: v(.6), 15: v(-1.9), 16: v(.6)}, smoothstep(0, .55, t))
			return mixp({"p": v(0, -.5, .1), 0: v(-.5), 1: v(-.4), 2: v(-.3), 4: v(.4), 5: v(.6, 0, .2), 6: v(.3), 8: v(.6, 0, -.2), 9: v(.3), 11: v(1.9), 12: v(-2.0), 14: v(.6), 15: v(-1.9), 16: v(.6)}, guard(), smoothstep(.55, 1, t))
		"aim", "fire":
			var k := bump(t, 0, .2, 1) if n == "fire" else 0.0
			return {"p": v(0, -.04, 0), 0: v(0, -.35, 0), 1: v(-.02, .1, 0), 2: v(-.05 + k * .08, .15, 0), 4: v(.02, .1, 0), 5: v(1.52 + k * .22, 0, -.14), 6: v(.10 + k * .2), 8: v(1.42 + k * .2, 0, .42), 9: v(.35 + k * .1, 0, .1), 11: v(-.15, 0, .1), 12: v(-.15), 14: v(.3, 0, -.1), 15: v(-.3)}
		"handsup": return {"p": v(0, -.02, 0), 1: v(.03), 4: v(-.05, s * .15, 0), 5: v(2.6 + s * .05, 0, .45), 6: v(.75), 8: v(2.6 - s * .05, 0, -.45), 9: v(.75), 11: v(.05, 0, .06), 12: v(-.15), 14: v(.05, 0, -.06), 15: v(-.15)}
		"pick", "use":
			var k := bump(t, 0, .45, 1)
			return mixp(pose("idle", 0), {"p": v(0, -.05, 0), 1: v(-.25), 2: v(-.25, .2, 0), 4: v(.1), 5: v(1.15, 0, .05), 6: v(.45), 8: v(.3, 0, -.1), 9: v(.5), 11: v(.1), 12: v(-.3), 14: v(.3), 15: v(-.4)}, k)
		"jump", "fall": return {"p": v(0, -.02, 0), 1: v(-.1), 2: v(-.05), 4: v(.1), 5: v(.3, 0, .9), 6: v(.6), 8: v(.3, 0, -.9), 9: v(.6), 11: v(.75), 12: v(-1.0), 13: v(-.3), 14: v(-.15), 15: v(-.6), 16: v(-.4)}
		"swim": return {"p": v(0, -.25, 0), 0: v(-1.25), 2: v(.2), 4: v(.8), 5: v(1.6 + s * 1.2, 0, .5), 6: v(.6), 8: v(1.6 - s * 1.2, 0, -.5), 9: v(.6), 11: v(s * .3), 12: v(-.3), 14: v(-s * .3), 15: v(-.3)}
		"cuffed": return {"p": v(0, -.02, 0), 1: v(-.15), 2: v(-.15), 3: v(-.1), 4: v(-.3), 5: v(-.45, 0, -.12), 6: v(.45, 0, -.7), 8: v(-.45, 0, .12), 9: v(.45, 0, .7), 11: v(.03), 12: v(-.08), 14: v(.03), 15: v(-.08)}
		"lift":
			var k := .5 - .5 * c
			return {"p": v(0, -.05, 0), 2: v(.05), 4: v(.1), 5: v(1.0 + k * 1.7, 0, .5 - k * .1), 6: v(1.9 - k * 1.6), 8: v(1.0 + k * 1.7, 0, -.5 + k * .1), 9: v(1.9 - k * 1.6), 11: v(.12, 0, .14), 12: v(-.25), 14: v(.12, 0, -.14), 15: v(-.25)}
		"pray": return add(pose("sad", t), {5: v(.6, 0, -.25), 6: v(1.7, 0, -.2), 8: v(.6, 0, .25), 9: v(1.7, 0, .2)}, 1)
	return {}
