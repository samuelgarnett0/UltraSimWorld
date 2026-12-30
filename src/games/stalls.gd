class_name Stalls
extends RefCounted
## The things in the amusements you do with your hands: grab, hit, throw, roll, punch, and beat somebody at a table with air coming out of it.
const SEA := Color("2f7fb8"); const TRIM := Color("e8b84a")
static func plush(k: String, c: Color, m: MK, at := Vector3.ZERO, s := 1.0) -> void: ## a cuddly somebody, about a hand high
	var B := func(p: Vector3, r: Vector3, q: Color) -> void: m.ball(at + p * s, r * s, q, 14, 9)
	var W := Color("fbf8f2"); var K := Color("1a1620"); var eyes := func(y: float, z: float, d: float, r := .010) -> void:
		for e: float in [-1.0, 1.0]: B.call(Vector3(e * d, y, z), Vector3(r, r * 1.25, r * .6), K); B.call(Vector3(e * d + r * .3, y + r * .5, z + r * .5), Vector3(r, r, r) * .34, W)
	match k:
		"gull":
			B.call(Vector3(0, .055, 0), Vector3(.060, .056, .070), W); B.call(Vector3(0, .125, .030), Vector3(.044, .042, .042), W); m.cyl(at + Vector3(0, .118, .066) * s, at + Vector3(0, .110, .108) * s, .015 * s, .003 * s, 10, Color("f5a623")); eyes.call(.134, .066, .020)
			for e: float in [-1.0, 1.0]: B.call(Vector3(e * .058, .062, -.012), Vector3(.016, .036, .058), Color("9fb2c4")); B.call(Vector3(e * .026, .004, .045), Vector3(.022, .008, .026), Color("f5a623"))
		"crab":
			B.call(Vector3(0, .050, 0), Vector3(.078, .046, .058), c); eyes.call(.098, .036, .024, .013); for e: float in [-1.0, 1.0]:
				B.call(Vector3(e * .024, .088, .024), Vector3(.018, .020, .016), c.lightened(.2)); B.call(Vector3(e * .100, .072, .034), Vector3(.030, .034, .022), c.lightened(.12)); B.call(Vector3(e * .118, .100, .040), Vector3(.013, .024, .012), c.lightened(.12)); for i in 3: B.call(Vector3(e * (.070 + i * .006), .018, -.034 + i * .032), Vector3(.030, .010, .010), c.darkened(.12))
			B.call(Vector3(0, .044, .056), Vector3(.018, .006, .004), K)
		"bear":
			B.call(Vector3(0, .058, 0), Vector3(.058, .060, .050), c); B.call(Vector3(0, .062, .032), Vector3(.036, .040, .024), c.lightened(.32)); B.call(Vector3(0, .148, .006), Vector3(.052, .048, .046), c); B.call(Vector3(0, .134, .048), Vector3(.022, .017, .014), c.lightened(.38)); B.call(Vector3(0, .143, .062), Vector3(.008, .006, .005), K); eyes.call(.156, .048, .019, .008)
			for e: float in [-1.0, 1.0]: B.call(Vector3(e * .040, .188, 0), Vector3(.018, .018, .011), c); B.call(Vector3(e * .060, .078, .018), Vector3(.019, .032, .020), c); B.call(Vector3(e * .034, .014, .042), Vector3(.022, .018, .032), c)
		"octo":
			B.call(Vector3(0, .098, 0), Vector3(.062, .062, .058), c); eyes.call(.096, .054, .024, .013); B.call(Vector3(0, .074, .055), Vector3(.012, .005, .004), K); for i in 8: var a := i * TAU / 8.0; B.call(Vector3(cos(a) * .052, .028, sin(a) * .052), Vector3(.017, .032, .017), c.darkened(.06)); B.call(Vector3(cos(a) * .070, .010, sin(a) * .070), Vector3(.018, .011, .018), c.lightened(.22))
		"whale":
			B.call(Vector3(0, .056, 0), Vector3(.066, .055, .088), c); B.call(Vector3(0, .036, .012), Vector3(.056, .036, .074), W); eyes.call(.062, .068, .042, .009); B.call(Vector3(0, .072, -.092), Vector3(.018, .016, .034), c); for e: float in [-1.0, 1.0]: B.call(Vector3(e * .030, .092, -.118), Vector3(.030, .009, .018), c); B.call(Vector3(e * .070, .030, .010), Vector3(.024, .008, .018), c.darkened(.1))
			m.cyl(at + Vector3(0, .108, .012) * s, at + Vector3(0, .134, .012) * s, .004 * s, .008 * s, 8, Color("a8e4ff"))
		"star":
			for i in 5: var a := i * TAU / 5.0 + PI * .5; m.cyl(at + Vector3(0, .078, 0) * s, at + Vector3(cos(a) * .082, .078 + sin(a) * .082, 0) * s, .040 * s, .015 * s, 12, c)
			B.call(Vector3(0, .078, .004), Vector3(.044, .044, .034), c.lightened(.08)); eyes.call(.086, .034, .016); B.call(Vector3(0, .068, .036), Vector3(.010, .005, .004), K)
const NAMES := {gull = ["GERALD", "a gull with no regrets"], crab = ["SIDNEY", "a crab who walks out of arguments"], bear = ["BIG KEITH", "a bear, retired"], octo = ["PAMELA", "an octopus, very organised"], whale = ["DEREK", "a whale who hums"], star = ["TWINK", "a starfish with one good side"]}
static func person(b: Booth, id: String, at: Vector3, act := "idle") -> Human: var h := Human.make(CastLooks.of(id) if Booth.mate.is_empty() or id != Booth.mate.id else Booth.mate.look); b.vp.add_child(h); h.position = at; h.rotation.y = PI; h.play(act); h.studio(Vector3(-.5, .7, .52)); return h

## -------------------------------------------------------------- the claw
class Claw extends Booth:
	var toys := []; var pos := Vector3(-.30, 0, .24); var y := .78; var ph := 0; var head: Node3D; var arms := []; var rail: MeshInstance3D; var rope: MeshInstance3D; var grip := -1; var slip := 0.0; var open_ := 1.0; var clock_ := 0.0; var way := Vector2.ZERO; var sway := Vector2.ZERO; var sv := Vector2.ZERO; var wait_ := 0.0; var last := []; var shadow: MeshInstance3D
	const X := .50; const Z := .38; const TOP := .84
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.50 / a)), 34.0, 50.0); cam.look_at_from_position(Vector3(.0, .92, 1.75), Vector3(0, .34, 0))
	func build() -> void:
		var m := MK.new(); var hue := Color("c8326a"); m.box(Vector3(0, -.30, 0), Vector3(X * 2 + .16, .52, Z * 2 + .16), hue); m.box(Vector3(0, -.035, 0), Vector3(X * 2 + .06, .03, Z * 2 + .06), Color("5a2a6a")); m.box(Vector3(0, .50, -Z - .05), Vector3(X * 2 + .12, 1.04, .05), Color("2f3f7a")); m.box(Vector3(0, 1.06, 0), Vector3(X * 2 + .16, .16, Z * 2 + .16), hue)
		for sx: float in [-1.0, 1.0]: for sz: float in [-1.0, 1.0]: m.box(Vector3(sx * (X + .055), .50, sz * (Z + .055)), Vector3(.035, 1.0, .035), TRIM)
		m.box(Vector3(-.30, .055, Z - .235), Vector3(.40, .17, .02), Color("ffd98a")); m.box(Vector3(-.105, .055, Z - .115), Vector3(.02, .17, .24), Color("ffd98a")); m.box(Vector3(-.30, -.018, Z - .115), Vector3(.38, .01, .22), Color("14101c")); put(m); words("GRAB A GULL", Vector3(0, 1.06, Z + .085), .105, Color("ffe48a"))
		for i in 7: var q := MK.new(); q.ball(Vector3.ZERO, Vector3(.05, .05, .004), Color("ffffff", 1)); var s := put(q, Vector3(-.42 + i * .14, .40 + .28 * sin(i * 1.7), -Z - .02), .0); s.scale = Vector3.ONE * (.35 + .25 * (i % 3))
		var f := MK.new(); for i in 7: f.box(Vector3(0, 0, 0), Vector3(.02, .02, .02), Color.WHITE) if false else null
		bulbs(Vector3(-X - .06, .985, Z + .085), Vector3(X + .06, .985, Z + .085), 13)
		var cols := [Color("e8453c"), Color("3fa0d8"), Color("f2b02c"), Color("7ac05a"), Color("b06ad8"), Color("ff8ab0")]; var ks := ["gull", "crab", "bear", "octo", "whale", "star"]
		for i in 20: var k: String = ks[i % 6]; var n := MK.new(); Stalls.plush(k, cols[(i * 5 + i / 6) % 6], n); var o := put(n, Vector3(R.randf_range(-.44, .44), 0, R.randf_range(-.32, .30)), .003); o.rotation = Vector3(R.randf_range(-.4, .2), R.randf_range(-.7, .7), R.randf_range(-.5, .5)); o.scale = Vector3.ONE * 1.12; toys.append({n = o, k = k, v = 0.0})
		for i in 90: _spread()
		for q in toys: _rest(q); q.n.position.y = q.y
		var r := MK.new(); r.box(Vector3.ZERO, Vector3(.045, .03, Z * 2 + .06), Color("c4ccd6")); rail = put(r, Vector3(0, .93, 0)); var c := MK.new(); c.cyl(Vector3.ZERO, Vector3(0, 1, 0), .0045, .0045, 6, Color("20242e")); rope = put(c, Vector3.ZERO, .0); head = Node3D.new(); vp.add_child(head); var h := MK.new(); h.cyl(Vector3(0, .0, 0), Vector3(0, .055, 0), .040, .030, 20, Color("d8dfe8")); h.cyl(Vector3(0, .055, 0), Vector3(0, .085, 0), .018, .012, 14, Color("e8453c")); put(h, Vector3.ZERO, .003, head)
		for i in 3: var p := Node3D.new(); p.rotation.y = i * TAU / 3.0; head.add_child(p); var a := Node3D.new(); a.position = Vector3(0, .008, .030); p.add_child(a); var g := MK.new(); g.cyl(Vector3.ZERO, Vector3(0, -.055, .052), .0075, .0075, 8, Color("c4ccd6")); g.cyl(Vector3(0, -.055, .052), Vector3(0, -.130, .012), .0075, .0055, 8, Color("c4ccd6")); g.ball(Vector3(0, -.055, .052), Vector3(.011, .011, .011), Color("9aa6b4"), 8, 6); g.ball(Vector3(0, -.132, .010), Vector3(.012, .007, .010), Color("e8453c"), 8, 6); put(g, Vector3.ZERO, .0025, a); arms.append(a)
		var sh := MK.new(); sh.cyl(Vector3.ZERO, Vector3(0, .001, 0), .055, .055, 20, Color("0b0814")); shadow = put(sh, Vector3.ZERO, .0)
	func _spread() -> void:
		for i in toys.size(): for j in range(i + 1, toys.size()):
			var a: Vector3 = toys[i].n.position; var c: Vector3 = toys[j].n.position; var d := Vector2(c.x - a.x, c.z - a.z); var l := d.length(); if l < .128 and l > .0001: var o := d / l * (.128 - l) * .3; toys[i].n.position -= Vector3(o.x, 0, o.y); toys[j].n.position += Vector3(o.x, 0, o.y)
		for q in toys: var p: Vector3 = q.n.position; p.x = clampf(p.x, -.42, .42); p.z = clampf(p.z, -.31, .30); if p.x < -.02 and p.z > .06: p.z = .06 if p.x < -.14 else p.z; p.x = maxf(p.x, -.02) if p.z > .06 else p.x
		for q in toys: q.n.position.x = clampf(q.n.position.x, -.42, .42); q.n.position.z = clampf(q.n.position.z, -.31, .30); if q.n.position.x < -.02 and q.n.position.z > .07: q.n.position += Vector3(.01, 0, -.02)
	func _rest(q: Dictionary) -> void: ## on the floor, or on whoever got there first
		var h := 0.0; for o in toys: if o != q and o.has("y") and Vector2(o.n.position.x - q.n.position.x, o.n.position.z - q.n.position.z).length() < .085: h = maxf(h, float(o.y) + .075)
		q.y = h
	func start() -> void: ph = 1; clock_ = 25.0; pos = Vector3(-.28, 0, .24); y = .78; grip = -1; last = []
	func extra() -> void: if on and ph == 1: b("drop", "DROP", 0, drop, UI.CORAL, 230.0)
	func drop() -> void: if ph == 1: ph = 2; way = Vector2.ZERO; Au.play("ok"); buttons()
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: if ph == 1 and not last.is_empty(): way = ((p - last[0]) / 110.0).limit_length(1.0)
	func tap(p: Vector2, _i: int) -> void: last = [p]
	func lift(_p: Vector2, _i: int) -> void: way = Vector2.ZERO; last = []
	func tick(d: float) -> void:
		var was := pos
		match ph:
			1:
				clock_ -= d; pos += Vector3(way.x, 0, way.y) * d * .52; pos.x = clampf(pos.x, -.42, .42); pos.z = clampf(pos.z, -.30, .30); if clock_ <= 0.0: drop()
				if way.length() > .1 and fmod(t, .22) < d: Au.play("tick", .7, -20)
			2: # down until it meets something
				y -= d * .55; var hit := .13; for q in toys: var e := Vector2(q.n.position.x - pos.x, q.n.position.z - pos.z).length(); if e < .10: hit = maxf(hit, q.y + .155 - e * .5)
				if y <= hit: y = hit; ph = 3; wait_ = .55; Au.play("knock", 1.4, -8); for q in toys: var e := Vector2(q.n.position.x - pos.x, q.n.position.z - pos.z).length(); if e < .16: q.n.rotation.z += R.randf_range(-.25, .25); q.n.rotation.x += R.randf_range(-.15, .15)
			3: # shut. How well depends on where he put it, and a bit on the machine's mood
				wait_ -= d; open_ = maxf(0.0, open_ - d * 3.0); if wait_ <= 0.0:
					ph = 4; var bd := .075; for i in toys.size(): var e := Vector2(toys[i].n.position.x - pos.x, toys[i].n.position.z - pos.z).length(); if e < bd and toys[i].y + .20 > y: bd = e; grip = i
					slip = 99.0; if grip >= 0 and R.randf() > (.80 - bd * 7.0): slip = R.randf_range(.25, 1.7)
					Au.play("beep" if grip >= 0 else "back", .8)
			4, 5: # up, and home to the hole
				if ph == 4: y = minf(.78, y + d * .42); if y >= .78: ph = 5
				if ph == 5: var to := Vector3(-.30, 0, Z - .115); pos = pos.move_toward(to, d * .34); if pos.distance_to(to) < .004: ph = 6; wait_ = .8
				if grip >= 0: slip -= d; if slip <= 0.0: _let(); Au.play("no")
			6:
				open_ = minf(1.0, open_ + d * 4.0); wait_ -= d; if grip >= 0 and open_ > .4: _let(true)
				if wait_ <= 0.0: ph = 0; if on: _over(false)
			0: open_ = minf(1.0, open_ + d * 2.0)
		var acc := (Vector2(was.x - pos.x, was.z - pos.z) / maxf(d, .001)) * 5.0; sv += (acc - sway * 46.0 - sv * 2.2) * d; sway = (sway + sv * d).limit_length(.28); var L := .93 - y
		var hp := Vector3(pos.x + sin(sway.x) * L, y, pos.z + sin(sway.y) * L); head.position = hp; head.rotation = Vector3(-sway.y, 0, sway.x); rail.position.x = pos.x; var up_ := Vector3(pos.x, .93, pos.z); var v := up_ - hp - Vector3(0, .08, 0); rope.position = hp + Vector3(0, .08, 0); rope.basis = Basis(Quaternion(Vector3.UP, v.normalized())) * Basis.from_scale(Vector3(1, v.length(), 1)); shadow.position = Vector3(pos.x, .004, pos.z)
		for a in arms: a.rotation.x = lerpf(.30, -.42, open_) + sin(t * 40.0) * .02 * float(ph == 3)
		for i in toys.size():
			var q: Dictionary = toys[i]; if i == grip: q.n.position = hp + Vector3(0, -.235, 0); q.n.rotation = Vector3(sway.y, q.n.rotation.y, -sway.x) * 1.4; q.y = q.n.position.y; continue
			if q.get("fall", false): q.v -= 5.0 * d; q.n.position.y += q.v * d; if q.get("out", false): 
				if q.n.position.y < -.35: q.fall = false; _over(true, q); return
			elif q.n.position.y <= q.y: q.n.position.y = q.y; q.fall = false; Au.play("knock", 1.6, -12)
	func _let(home := false) -> void:
		var q: Dictionary = toys[grip]; grip = -1; q.v = 0.0; q.fall = true; q.out = home or (q.n.position.x < -.13 and q.n.position.z > Z - .23); if not q.out: _rest(q); msg = "SO CLOSE"
	func _over(won_: bool, q := {}) -> void:
		if won_ and not mate.is_empty(): mate.toys += 1; if pal: pal.play("cheer"); pal.emote(1.0)
		if won_: toys.erase(q); q.n.queue_free(); var g: Dictionary = G.s.get("gifts", {}); g[q.k + "_toy"] = int(g.get(q.k + "_toy", 0)) + 1; G.s.gifts = g; prize.append("%s, %s. Somebody would like that." % NAMES[q.k]); msg = NAMES[q.k][0] + " IS YOURS"; Au.play("level"); G.add_xp("gambling", 12)
		elif msg != "SO CLOSE": msg = "NOTHING. IT WAS RIGHT THERE"
		var m := msg; score = 1 if won_ else 0; on = false; ph = 0; banner = [m, t, won_]; G.advance(3); G.s.needs.fun = clampf(G.s.needs.fun + (12 if won_ else 3), 0, 100); buttons()
	func draw_(_c: Control) -> void: if ph == 1: tx("%d" % ceili(clock_), Vector2(size.x * .5, 78), 64, COR if clock_ < 6.0 else CREAM, true)
	const COR := Color("ff5a4c")
	func demo(i: int) -> void:
		if ph == 1: var g: Dictionary = toys[7]; var to: Vector3 = g.n.position; way = (Vector2(to.x - pos.x, to.z - pos.z) * 8.0).limit_length(1.0); if i > 20 and Vector2(to.x - pos.x, to.z - pos.z).length() < .012: drop()

## -------------------------------------------------------------- the crabs
class Whack extends Booth:
	var up_ := []; var next := .5; var clock_ := 25.0; var mal: MeshInstance3D; var mt := 1.0; var mp := Vector3(.3, .2, .3); var combo := 0; var stars := []; var pool := []; const N := 12
	func hole(i: int) -> Vector3: return Vector3(-.45 + (i % 4) * .30, .0, -.26 + (i / 4) * .27)
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.60 / a)), 38.0, 56.0); cam.look_at_from_position(Vector3(0, 1.12, 1.36), Vector3(0, .10, -.02))
	func build() -> void:
		var m := MK.new(); m.box(Vector3(0, -.16, .02), Vector3(1.36, .30, .98), Color("2f6f9c")); m.box(Vector3(0, -.012, .02), Vector3(1.28, .022, .90), Color("e2c088")); m.box(Vector3(0, .30, -.50), Vector3(1.36, .72, .06), Color("2f6f9c")); for s: float in [-1.0, 1.0]: m.box(Vector3(s * .67, .02, .02), Vector3(.05, .07, .98), TRIM)
		m.box(Vector3(0, .02, .50), Vector3(1.36, .07, .05), TRIM); for i in N: var p := hole(i); m.cyl(p, p + Vector3(0, .006, 0), .092, .088, 26, Color("b98a52")); m.cyl(p + Vector3(0, .006, 0), p + Vector3(0, .008, 0), .076, .076, 26, Color("2a1c14"))
		for i in 26: var a := R.randf_range(-.6, .6); var z := R.randf_range(-.4, .44); m.ball(Vector3(a, .001, z), Vector3(.010, .004, .008), [Color("f7efe0"), Color("ff9ab0"), Color("c8a870")][i % 3], 8, 5)
		put(m); words("WHACK-A-CRAB", Vector3(0, .24, -.465), .17, Color("ffe48a")); bulbs(Vector3(-.62, .62, -.46), Vector3(.62, .62, -.46), 14); var h := MK.new(); h.cyl(Vector3(0, 0, .02), Vector3(0, .05, .42), .013, .016, 12, Color("b07a4a")); h.cyl(Vector3(0, -.07, 0), Vector3(0, .07, 0), .058, .058, 22, Color("e8453c")); h.cyl(Vector3(0, -.078, 0), Vector3(0, -.07, 0), .052, .058, 22, Color("fff0c0")); h.cyl(Vector3(0, .07, 0), Vector3(0, .078, 0), .058, .052, 22, Color("fff0c0")); mal = put(h, mp)
		for i in N: # one of each to a hole, waiting underneath
			var p := {}; for bad in [false, true]:
				var n := Node3D.new(); n.position = hole(i) - Vector3(0, .3, 0); vp.add_child(n); var q := MK.new(); if not bad: Stalls.plush("crab", Color("f0523c"), q, Vector3.ZERO, 1.05)
				else:
					var c := Color("2f5fb8"); q.ball(Vector3(0, .06, 0), Vector3(.048, .068, .05), c, 14, 9); q.ball(Vector3(0, .125, .01), Vector3(.040, .040, .040), c.lightened(.1), 14, 9); for e: float in [-1.0, 1.0]: q.ball(Vector3(e * .075, .10, .03), Vector3(.026, .042, .020), c.lightened(.2), 12, 8); q.ball(Vector3(e * .017, .148, .036), Vector3(.012, .014, .008), Color("fbf8f2"), 8, 6); q.ball(Vector3(e * .017, .148, .043), Vector3(.006, .008, .004), Color("14101c"), 8, 6); q.cyl(Vector3(e * .012, .16, .02), Vector3(e * .05, .25, .0), .004, .002, 6, c.lightened(.3))
					q.box(Vector3(0, .075, .052), Vector3(.018, .05, .006), Color("e8e0d0")); q.box(Vector3(0, .100, .054), Vector3(.05, .014, .006), Color("1a1620")) # he has come straight from the office
				put(q, Vector3.ZERO, .003, n); p[bad] = n
			pool.append(p)
	func start() -> void: up_ = []; next = .6; clock_ = 25.0; combo = 0
	func tick(d: float) -> void:
		mt = minf(1.0, mt + d * 6.5); var sw := sin(mt * PI); mal.position = mp + Vector3(.02, .15 - .13 * sw if mt < 1.0 else .22, .04); mal.rotation = Vector3(-.35 + sw * .35, .25, 0)
		if on:
			clock_ -= d; next -= d; if next <= 0.0:
				next = lerpf(.30, .74, clock_ / 25.0); var fr := range(N).filter(func(i): return not up_.any(func(q): return q.i == i)); if not fr.is_empty(): up_.append({i = fr[R.randi() % fr.size()], t = 0.0, hit = -1.0, bad = R.randf() < .17, life = lerpf(.72, 1.25, clock_ / 25.0)})
			if clock_ <= 0.0: for q in up_: q.t = maxf(q.t, q.life - .12)
		for q in up_:
			q.t += d; if q.hit >= 0.0: q.hit += d
			var k := smoothstep(0.0, .13, q.t) * (1.0 - smoothstep(q.life - .13, q.life, q.t)); var n: Node3D = pool[q.i][q.bad]; n.position = hole(q.i) + Vector3(0, -.17 + .175 * k, 0); n.rotation.z = sin(t * 9.0 + q.i) * .08; n.scale = Vector3.ONE
			if q.hit >= 0.0: var s := clampf(1.0 - q.hit * 9.0, .30, 1.0); n.scale = Vector3(1.0 + (1.0 - s) * .45, s, 1.0 + (1.0 - s) * .45); n.position.y = -.17 + .175 * (1.0 - smoothstep(.16, .30, q.hit)); if q.hit > .30: q.t = 99.0
			if q.t >= q.life: n.position.y = -.4; if q.hit < 0.0 and not q.bad and on: combo = 0
		up_ = up_.filter(func(q): return q.t < q.life); if on and clock_ <= 0.0 and up_.is_empty(): done()
	func tap(p: Vector2, _i: int) -> void:
		if not on or clock_ <= 0.0: return
		var best_ := {}; var bd := size.y * .105; for q in up_: if q.hit < 0.0: var s := at(hole(q.i) + Vector3(0, .05, 0)); if s.distance_to(p) < bd: bd = s.distance_to(p); best_ = q
		mp = ray(p, .05) if best_.is_empty() else hole(best_.i) + Vector3(0, .06, 0); mt = 0.0; if best_.is_empty(): Au.play("knock", 1.2, -8); combo = 0; return
		best_.hit = 0.0; best_.t = minf(best_.t, best_.life - .4); if best_.bad: score = maxi(0, score - 100); combo = 0; Au.play("no"); pop("HE'LL SUE  -100", p, Color("ff5a4c"), 40)
		else: combo += 1; var v := 20 + int(20.0 * (1.0 - best_.t / best_.life)) + mini(combo, 10) * 2; score += v; Au.play("hit", 1.2 + combo * .04, -3); pop("%d%s" % [v, "  x%d" % combo if combo > 2 else ""], p, GOLD, 40)
	func draw_(_c: Control) -> void: if on: tx("%d" % maxi(0, ceili(clock_)), Vector2(size.x * .5, 138), 40, CREAM, true)
	func demo(i: int) -> void: if i % 9 == 0: for q in up_: if q.hit < 0.0 and not q.bad and q.t > .16: tap(at(hole(q.i) + Vector3(0, .05, 0)), 0); return

## -------------------------------------------------------------- the hoop
class Hoops extends Booth:
	var balls := []; var clock_ := 30.0; var hx := 0.0; var ring: Node3D; var net: MeshInstance3D; var ns := 0.0; var streak := 0; var ready_ := 0.0; var from := {}
	const RIM := .155; const BR := .078; const HY := 1.10; const HZ := -1.12
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.86 / a)), 46.0, 64.0); cam.look_at_from_position(Vector3(0, 1.05, 1.10), Vector3(0, .72, -.60))
	func build() -> void:
		var m := MK.new(); for s: float in [-1.0, 1.0]: m.box(Vector3(s * .72, .55, -.30), Vector3(.05, 1.9, 2.0), Color("d9562c")); for i in 3: m.box(Vector3(s * .693, .30 + i * .10, -.30), Vector3(.006, .05, 1.98), [Color("ffd06a"), Color("fff0d8"), Color("b8323c")][i])
		m.box(Vector3(0, .02, -.36), Vector3(1.42, .05, 1.9), Color("e8e2d4")); m.box(Vector3(0, .9, -1.36), Vector3(1.46, 1.9, .05), Color("2a3f6a")); m.box(Vector3(0, 1.78, -.8), Vector3(1.5, .30, .5), Color("b8323c")); put(m); words("THREE FROM THE PIER", Vector3(0, .50, -1.33), .12, Color("ffe48a")); ring = Node3D.new(); ring.position = Vector3(0, 0, 0); vp.add_child(ring); var q := MK.new(); q.box(Vector3(0, HY + .20, HZ - .19), Vector3(.80, .58, .03), Color("f6f4ee")); q.box(Vector3(0, HY + .17, HZ - .172), Vector3(.28, .22, .006), Color("e0404a")); q.box(Vector3(0, HY + .17, HZ - .168), Vector3(.24, .18, .006), Color("f6f4ee")); q.box(Vector3(0, HY, HZ - .165), Vector3(.09, .03, .05), Color("e0502c"))
		for i in 20: var a := i * TAU / 20.0; var c := (i + 1) * TAU / 20.0; q.cyl(Vector3(cos(a) * RIM, HY, HZ + sin(a) * RIM), Vector3(cos(c) * RIM, HY, HZ + sin(c) * RIM), .010, .010, 8, Color("e8562c"))
		put(q, Vector3.ZERO, .004, ring); var n := MK.new(); for i in 12: for s: float in [-1.0, 1.0]: var a := i * TAU / 12.0; for l in 3: var r0: float = [RIM, RIM * .80, RIM * .66][l]; var r1: float = [RIM * .80, RIM * .66, RIM * .60][l]; var a0 := a + s * l * .13; var a1 := a + s * (l + 1) * .13; n.cyl(Vector3(cos(a0) * r0, -.075 * l, sin(a0) * r0), Vector3(cos(a1) * r1, -.075 * (l + 1), sin(a1) * r1), .0032, .0032, 4, Color("f8f5ec"))
		net = put(n, Vector3(0, HY, HZ), .0, ring); for i in 4: balls.append(_ball(Vector3(-.36 + i * .24, .125, .42)))
	func _ball(p: Vector3) -> Dictionary:
		var m := MK.new(); m.ball(Vector3.ZERO, Vector3(BR, BR, BR), Color("e07a2c"), 20, 14); var f := func(ax: int, u: float) -> Vector3: return (Vector3(cos(u), sin(u), 0) if ax == 0 else Vector3(0, sin(u), cos(u))) * BR * 1.003
		for ax in 2: for i in 20: m.cyl(f.call(ax, i * TAU / 20.0), f.call(ax, (i + 1) * TAU / 20.0), .0028, .0028, 4, Color("3a1c0c"))
		return {n = put(m, p, .004), p = p, v = Vector3.ZERO, w = Vector3.ZERO, home = p, live = false, s = false, rest = 0.0}
	func start() -> void: clock_ = 30.0; streak = 0; hx = 0.0; for q in balls: q.live = false; q.p = q.home
	func tap(p: Vector2, i: int) -> void: from[i] = [p, t]
	func lift(p: Vector2, i: int) -> void:
		if not from.has(i): return
		var f: Array = from[i]; from.erase(i); if on and clock_ > 0.0: throw_((p - f[0]) / size.y, maxf(.05, t - f[1]))
	func throw_(v: Vector2, tm: float) -> void: ## a flick up the screen, in screen heights
		if v.y > -.06: return
		var fr := balls.filter(func(q): return not q.live); if fr.is_empty(): return
		var q: Dictionary = fr[0]; var pw := clampf(-v.y / tm * .22 + -v.y * .9, .45, 1.55); q.live = true; q.s = false; q.rest = 0.0; q.p = Vector3(clampf(v.x * .3, -.2, .2), .52, .52); q.v = Vector3(v.x / maxf(.1, -v.y) * 1.35 * pw, 2.55 + pw * 1.15, -1.10 - pw * 1.0); q.w = Vector3(9, 0, 0); Au.play("whoosh", 1.2, -10)
	func tick(d: float) -> void:
		if on:
			clock_ -= d; if clock_ < 12.0: hx = sin((12.0 - clock_) * 1.5) * .26
			if clock_ <= 0.0 and balls.all(func(q): return not q.live or q.v.y < 0.0 and q.p.y < HY): done()
		ring.position.x = hx; ns = lerpf(ns, 0.0, d * 7.0); net.scale = Vector3(1.0 - .16 * ns, 1.0 + .35 * ns, 1.0 - .16 * ns)
		for q in balls:
			if not q.live: q.p = q.p.lerp(q.home, minf(1.0, d * 9.0)); q.n.position = q.p; continue
			for st in 3:
				var h := d / 3.0; var py: float = q.p.y; q.v.y -= 6.2 * h; q.p += q.v * h; var o := Vector3(hx, HY, HZ); var rel: Vector3 = q.p - o; var fl := Vector2(rel.x, rel.z); var e := fl.length()
				if e > .001: # the rim is a circle: the nearest bit of it is what he hits
					var near := o + Vector3(fl.x, 0, fl.y) / e * RIM; var g: Vector3 = q.p - near; if g.length() < BR + .010: var nn := g.normalized(); q.p = near + nn * (BR + .010); var vn: float = q.v.dot(nn); if vn < 0.0: q.v -= nn * vn * 1.55; q.v *= .94; Au.play("knock", 1.5, -8 + minf(5.0, -vn * 2.0))
				if q.p.z < HZ - .175 + BR and absf(q.p.x - hx) < .42 and q.p.y > HY - .12 and q.p.y < HY + .52 and q.v.z < 0.0: q.p.z = HZ - .175 + BR; q.v.z *= -.52; q.v.x *= .85; Au.play("knock", .9, -5)
				if not q.s and py > HY and q.p.y <= HY and e < RIM - BR * .35 and q.v.y < 0.0: _in(q)
				if q.s and q.p.y > HY - .24: q.v.x *= .90; q.v.z *= .90
				if q.p.z < -1.33 + BR: q.p.z = -1.33 + BR; q.v.z = absf(q.v.z) * .4
				if absf(q.p.x) > .69 - BR: q.p.x = signf(q.p.x) * (.69 - BR); q.v.x *= -.5
				var fy := .045 + BR; if q.p.y < fy: q.p.y = fy; q.v.y = absf(q.v.y) * .55; q.v.z += 1.5 * h * 6.0; q.v.x *= .97; if absf(q.v.y) > .5: Au.play("knock", .8, -10)
			q.n.position = q.p; q.n.rotate_x(-q.v.z * d * 6.0 * -1.0); q.n.rotate_z(-q.v.x * d * 6.0); q.rest += d; if q.p.z > .30 and q.p.y < .3 or q.rest > 4.0: if not q.s: streak = 0
			if q.p.z > .30 and q.p.y < .3 or q.rest > 4.0: q.live = false
	func _in(q: Dictionary) -> void: q.s = true; ns = 1.0; streak += 1; var v := (3 if clock_ < 12.0 else 2) + (1 if streak >= 3 else 0); score += v; Au.play("good", 1.0 + minf(streak, 8) * .05); pop("+%d%s" % [v, "  ON FIRE" if streak >= 3 else ""], at(Vector3(hx, HY + .1, HZ)), GOLD, 54); G.add_xp("fitness", 2)
	func draw_(_c: Control) -> void: if on: tx("%d" % maxi(0, ceili(clock_)), Vector2(size.x * .5, 138), 40, CREAM, true)
	func demo(i: int) -> void: if i % 32 == 6: throw_(Vector2((hx) * .16, -.30 + R.randf_range(-.02, .02)), .17)

## -------------------------------------------------------------- the lane
class Skee extends Booth:
	var ball: MeshInstance3D; var p := Vector3(0, .06, .85); var v := Vector3.ZERO; var ph := 0; var left_ := 9; var from := []; var goal := []; var gt := 0.0; var gp := Vector3.ZERO; const BR := .045; var tally := []
	const RINGS := [[0.0, .14, .062, 50], [0.0, .02, .062, 40], [-.255, .245, .050, 100], [.255, .245, .050, 100], [0.0, -.115, .070, 30]]
	func bd(u: float, w_: float) -> Vector3: var a := .60; return Vector3(u, .36 + w_ * sin(a), -1.02 - w_ * cos(a)) ## somewhere on the sloping board
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.66 / a)), 40.0, 58.0); cam.look_at_from_position(Vector3(0, .98, .98), Vector3(0, .24, -.72))
	func build() -> void:
		var m := MK.new(); m.box(Vector3(0, -.01, .10), Vector3(.84, .05, 1.75), Color("c98a4e")); for i in 7: m.box(Vector3(-.36 + i * .12, .0165, .10), Vector3(.004, .002, 1.74), Color("8a5a2c"))
		m.box(Vector3(0, .02, -.80), Vector3(.84, .06, .16), Color("b8763c")); for s: float in [-1.0, 1.0]: m.box(Vector3(s * .455, .14, -.25), Vector3(.07, .40, 2.6), Color("7a3f8a")); m.box(Vector3(s * .455, .35, -.25), Vector3(.085, .03, 2.6), TRIM); m.cyl(Vector3(s * .455, .35, -1.45), Vector3(s * .455, 1.35, -1.45), .025, .025, 10, TRIM)
		m.box(Vector3(0, 1.10, -1.52), Vector3(1.0, .52, .06), Color("5a2f6a")); put(m); var q := MK.new(); var A := Basis(Vector3.RIGHT, .60); var c := Color("7a4a9c"); q.box(Vector3(0, -.02, -.05), Vector3(.84, .04, .86), c); var rg := func(x: float, y: float, r: float, col: Color, hh := .045, n := 40) -> void:
			for i in n: var a := i * TAU / n; var e := (i + 1) * TAU / n; q.cyl(Vector3(x + cos(a) * r, hh * .5, -y + sin(a) * r), Vector3(x + cos(e) * r, hh * .5, -y + sin(e) * r), hh * .42, hh * .42, 6, col)
		rg.call(0.0, .02, .36, Color("fff3e0"), .045, 56); rg.call(0.0, .06, .225, Color("ffd06a"), .042, 48)
		for z: Array in RINGS: rg.call(z[0], z[1], z[2] + .012, Color("e8453c") if z[3] == 100 else Color("fff3e0"), .038, 32); q.cyl(Vector3(z[0], .001, -z[1]), Vector3(z[0], .004, -z[1]), z[2], z[2], 22, Color("140c18"))
		q.cyl(Vector3(0, .001, .30), Vector3(0, .004, .30), .06, .06, 22, Color("140c18")); var bn := put(q); bn.transform = Transform3D(A, bd(0, 0)); for z: Array in RINGS: var l := words(str(z[3]), Vector3(z[0], .012, -z[1] + z[2] + .034), .074, Color("5a2f6a") if false else CREAM, Vector3(-PI * .5, 0, 0), bn); l.outline_size = 22
		words("LANE ROLLER", Vector3(0, 1.20, -1.48), .13, Color("ffe48a")); bulbs(Vector3(-.46, 1.33, -1.47), Vector3(.46, 1.33, -1.47), 12); var k := MK.new(); k.ball(Vector3.ZERO, Vector3(BR, BR, BR), Color("f4e6c4"), 20, 14); k.ball(Vector3(0, .004, 0), Vector3(BR * .5, BR * 1.0, BR * .5), Color("e0c890"), 12, 8); ball = put(k, p)
	func start() -> void: left_ = 9; ph = 1; p = Vector3(0, .06, .80); v = Vector3.ZERO; tally = []
	func tap(q: Vector2, _i: int) -> void: from = [q, t]
	func drag(q: Vector2, _r: Vector2, _i: int) -> void: if on and ph == 1 and not from.is_empty() and q.y > from[0].y - 20.0: p.x = clampf(ray(q, .06).x, -.32, .32); from = [q, t]
	func lift(q: Vector2, _i: int) -> void: if on and ph == 1 and not from.is_empty(): roll((q - from[0]) / size.y, maxf(.05, t - from[1]))
	func roll(f: Vector2, tm: float) -> void: if f.y < -.05: ph = 2; var s := clampf(1.45 + (-f.y / tm) * .34, 1.7, 3.6); v = Vector3(clampf(f.x / -f.y, -.5, .5) * s * .55, 0, -s); left_ -= 1; Au.play("slide", .8)
	func tick(d: float) -> void:
		match ph:
			1: ball.position = p
			2: # along the wood
				v.z *= 1.0 - d * .12; p += v * d; if absf(p.x) > .42 - BR: p.x = signf(p.x) * (.42 - BR); v.x *= -.6; Au.play("knock", 1.3, -10)
				if p.z < -.80: ph = 3; v.y = -v.z * .74; v.z *= .80
			3: # off the kicker, through the air, on to the slope
				v.y -= 5.2 * d; p += v * d; if absf(p.x) > .42 - BR: p.x = signf(p.x) * (.42 - BR); v.x *= -.5
				var w_ := (-1.02 - p.z) / cos(.60); var h := .36 + w_ * sin(.60); if p.y <= h + BR and p.z < -.72: _land(p.x, clampf(w_, -.40, .40))
				elif p.z < -1.46: v.z = absf(v.z) * .3; p.z = -1.46; Au.play("knock", .9, -6)
			4: gt += d * 2.0; ball.position = gp.lerp(goal[0], minf(gt, 1.0)) + Vector3(0, .05 * sin(minf(gt, 1.0) * PI), 0) - Vector3(0, .10 * maxf(0.0, gt - 1.0), 0); if gt >= 1.6: _next()
		if ph in [2, 3]: ball.position = p; ball.rotate_x(v.z * d / BR); ball.rotate_z(-v.x * d / BR)
	func _land(u: float, w_: float) -> void:
		ph = 4; gt = 0.0; gp = p; var got_ := []; var e := Vector2(u, w_)
		for z in RINGS: if e.distance_to(Vector2(z[0], z[1])) < z[2] + .012: got_ = [z[3], z[0], z[1]]
		if got_.is_empty(): got_ = [20, 0.0, -.115] if e.distance_to(Vector2(0, .06)) < .225 else ([10, 0.0, -.30] if e.distance_to(Vector2(0, .02)) < .36 else [0, 0.0, -.30]); if got_[0] == 20: got_ = [30, 0.0, -.115] if u * u < .012 else [20, 0.0, -.30]
		goal = [bd(got_[1], got_[2]) + Vector3(0, .01, 0)]; score += got_[0]; tally.append(got_[0]); Au.play("level" if got_[0] >= 100 else ("good" if got_[0] >= 40 else "knock"), 1.0); pop(str(got_[0]) if got_[0] > 0 else "GUTTER", at(goal[0]), GOLD if got_[0] >= 40 else CREAM, 40 + got_[0] / 3)
	func _next() -> void:
		p = Vector3(0, .06, .80); v = Vector3.ZERO; ph = 1; from = []; if left_ <= 0: ph = 0; done()
	func draw_(_c: Control) -> void: if on: tx("BALLS %d" % left_, Vector2(size.x * .5, 138), 34, CREAM, true)
	func demo(_i: int) -> void: if ph == 1: roll(Vector2(R.randf_range(-.004, .004), -.3), R.randf_range(.24, .30))

## -------------------------------------------------------------- the bag
class Punch extends Booth:
	var bag: Node3D; var ang := 0.0; var av := 0.0; var bar_ := 0.0; var from := []; var tries := 3; var show_ := 0.0; var res := 0; var ph := 0; var led: Label3D; var fist: MeshInstance3D; var ft := 1.0; var lamps := []; var wait_ := 0.0; var tops := []
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.62 / a)), 38.0, 56.0); cam.look_at_from_position(Vector3(.30, 1.46, 1.50), Vector3(0, 1.34, -.10))
	func build() -> void:
		var m := MK.new(); var hue := Color("a8242c"); m.box(Vector3(0, .5, 0), Vector3(.86, 1.0, .70), hue); m.box(Vector3(0, 1.55, -.28), Vector3(.86, 1.3, .14), hue.darkened(.1)); m.box(Vector3(0, 2.05, .02), Vector3(.92, .16, .62), hue); for s: float in [-1.0, 1.0]: m.box(Vector3(s * .42, 1.52, -.20), Vector3(.05, 1.12, .06), TRIM)
		m.box(Vector3(0, 1.30, -.20), Vector3(.50, .24, .02), Color("0c0a14")); m.box(Vector3(0, 1.015, .0), Vector3(.90, .04, .74), TRIM); put(m); words("HARD AS NAILS", Vector3(0, 1.86, -.20), .10, Color("ffe48a")); led = words("000", Vector3(0, 1.30, -.185), .19, Color("ff5a4c")); led.outline_size = 0; bag = Node3D.new(); bag.position = Vector3(0, 1.98, .10); vp.add_child(bag); var g := MK.new(); g.cyl(Vector3.ZERO, Vector3(0, -.16, 0), .016, .016, 10, Color("c4ccd6")); g.ball(Vector3(0, -.36, 0), Vector3(.135, .185, .135), Color("24242e"), 22, 16); g.cyl(Vector3(0, -.44, 0), Vector3(0, -.40, 0), .136, .1375, 24, TRIM); g.cyl(Vector3(0, -.185, 0), Vector3(0, -.16, 0), .06, .03, 16, Color("8a929c")); put(g, Vector3.ZERO, .005, bag)
		for i in 10: lamps.append(glow(Vector3(.042, .09, .02), Vector3(-.225 + i * .05, 1.115, -.195), Color("3a2030")))
		var f := MK.new()
		f.ball(Vector3.ZERO, Vector3(.075, .070, .085), Color("e8b48c"), 16, 12); for i in 4: f.ball(Vector3(-.048 + i * .032, .012, -.068), Vector3(.019, .024, .024), Color("efbd96"), 10, 8)
		f.ball(Vector3(.062, -.018, -.040), Vector3(.022, .024, .046), Color("efbd96"), 10, 8); f.cyl(Vector3(0, -.01, .05), Vector3(.05, -.10, .52), .050, .066, 14, Color("e8b48c")); f.cyl(Vector3(.03, -.055, .27), Vector3(.05, -.10, .55), .078, .086, 14, Color("26304e")); fist = put(f, Vector3(.35, .9, 1.4))
	func start() -> void: tries = 3; ph = 1; tops = []; msg = info()[3]
	func tap(p: Vector2, _i: int) -> void: from = [p, t]
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: if on and ph == 1 and not from.is_empty() and p.distance_to(from[0]) > size.y * .16: hit_(p.distance_to(from[0]) / size.y / maxf(.03, t - from[1])); from = []
	func hit_(sp: float) -> void:
		ph = 2; ft = 0.0; var str_ := G.lvl("strength") * .8 + G.lvl("brawling") * .5; res = clampi(int(clampf(sp / 3.4, .25, 1.0) * (300.0 + 480.0 * bar_) + minf(str_, 120.0) * 1.7 + R.randf_range(-12, 12)), 60, 999); Au.play("whoosh", .9)
	func tick(d: float) -> void:
		if ph == 1: bar_ = pow(.5 + .5 * sin(t * 4.6), 1.6)
		ft = minf(1.0, ft + d * 4.2); var k := sin(ft * PI); fist.position = Vector3(.36, 1.36, 1.02).lerp(Vector3(.02, 1.62, .27), k); fist.rotation = Vector3(.12 * k, .25 - .25 * k, -.4 * k)
		if ph == 2 and ft > .48: ph = 3; av = -6.0 - res * .012; show_ = 0.0; Au.play("slam" if res > 600 else "hit", 1.0); wait_ = 0.0; if res > 750: Au.play("crash", 1.4, -10)
		av += (-ang * 60.0 - av * 2.4) * d; ang += av * d; if ang < -1.45: ang = -1.45; av = absf(av) * .35
		bag.rotation.x = -ang * -1.0; var on_n := int(round(bar_ * 10.0)); if ph == 3: show_ = minf(1.0, show_ + d * .9); on_n = int(show_ * res / 100.0); led.text = "%03d" % int(res * (1.0 - pow(1.0 - show_, 2.0))); if fmod(t, .06) < d and show_ < 1.0: Au.play("tick", .8 + show_, -8)
		for i in 10: (lamps[i].material_override as StandardMaterial3D).albedo_color = ([Color("5ad06a"), Color("ffd23c"), Color("ff5a4c")][mini(2, i / 4)] as Color) if i < on_n else Color("33202c")
		if ph == 3 and show_ >= 1.0: wait_ += d; if wait_ > 1.0: wait_ = 0.0; tops.append(res); score = maxi(score, res); tries -= 1; G.add_xp("strength", 4); ph = 1 if tries > 0 else 0; from = []; msg = "%d. %s" % [res, ["MY NAN HITS HARDER", "NOT BAD", "PROPER", "SOMEBODY'S CALLED SOMEBODY"][clampi(int(res / 250.0), 0, 3)]]; if tries <= 0: done()
	func draw_(_c: Control) -> void: if on: tx("GOES LEFT %d" % tries, Vector2(size.x * .5, 138), 34, CREAM, true)
	func demo(_i: int) -> void: if ph == 1 and bar_ > .93: hit_(3.2)

## -------------------------------------------------------------- air hockey
class AirH extends Booth:
	var p := Vector2.ZERO; var v := Vector2.ZERO; var me := Vector2(.0, .62); var mv := Vector2.ZERO; var it := Vector2(0, -.62); var iv := Vector2.ZERO; var goals := [0, 0]; var n := {}; var foe: Human; var wait_ := 0.0; var skill := .6; var want := Vector2(0, .62); var serve := 1; var jam := 0.0; var spot := Vector2.ZERO; var free_ := 0.0; const W := .46; const L := .86; const PR := .042; const MR := .062; const GW := .16
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.80 / a)), 48.0, 64.0); cam.look_at_from_position(Vector3(0, .98, 1.66), Vector3(0, .14, -.02))
	func build() -> void:
		var m := MK.new(); m.box(Vector3(0, -.17, 0), Vector3(W * 2 + .20, .30, L * 2 + .20), Color("2a3f8a")); m.box(Vector3(0, -.008, 0), Vector3(W * 2, .016, L * 2), Color("eef6fc")); for s: float in [-1.0, 1.0]:
			m.box(Vector3(s * (W + .035), .018, 0), Vector3(.07, .075, L * 2 + .14), Color("3a56b8")); for e: float in [-1.0, 1.0]: m.box(Vector3(e * (GW + (W - GW) * .5), .018, s * (L + .035)), Vector3(W - GW, .075, .07), Color("3a56b8")); m.box(Vector3(0, -.03, s * (L + .035)), Vector3(GW * 2, .02, .07), Color("0c0a14"))
			m.box(Vector3(0, .0005, s * .43), Vector3(W * 2, .002, .008), Color("6aa0e8"))
		m.box(Vector3(0, .0005, 0), Vector3(W * 2, .002, .012), Color("e0404a")); for i in 28: var a := i * TAU / 28.0; var c := (i + 1) * TAU / 28.0; m.cyl(Vector3(cos(a) * .16, 0, sin(a) * .16), Vector3(cos(c) * .16, 0, sin(c) * .16), .004, .004, 4, Color("e0404a"))
		for x in 9: for z in 17: m.cyl(Vector3(-.40 + x * .10, .0, -.80 + z * .10), Vector3(-.40 + x * .10, .0008, -.80 + z * .10), .004, .004, 6, Color("b4c6d8"))
		put(m); for k in ["me", "it"]: var q := MK.new(); var c := Color("e0404a") if k == "me" else Color("2f9c78"); q.cyl(Vector3.ZERO, Vector3(0, .018, 0), MR, MR, 28, c); q.cyl(Vector3(0, .018, 0), Vector3(0, .024, 0), MR, MR * .80, 28, c.lightened(.15)); q.cyl(Vector3(0, .02, 0), Vector3(0, .06, 0), .022, .018, 16, c); q.ball(Vector3(0, .064, 0), Vector3(.024, .018, .024), c.lightened(.2), 14, 10); n[k] = put(q)
		var u := MK.new(); u.cyl(Vector3.ZERO, Vector3(0, .012, 0), PR, PR, 28, Color("ffd23c")); u.cyl(Vector3(0, .012, 0), Vector3(0, .013, 0), PR * .7, PR * .7, 24, Color("fff0a0")); n.p = put(u); var ids: Array = Cast.P.keys().filter(func(i): return Cast.P[i][2] < 60 and Cast.P[i][2] >= 21); var id: String = ids[R.randi() % ids.size()] if mate.is_empty() else str(mate.id); foe = Stalls.person(self, id, Vector3(0, -1.02, -L - .42)); n.name = Cast.first(id).to_upper() if mate.is_empty() else str(mate.name).to_upper(); skill = R.randf_range(.45, .95); msg = "%s WANTS A GAME" % n.name; _serve()
	func start() -> void: goals = [0, 0]; serve = 1; _serve(); msg = "FIRST TO SEVEN"
	func _serve() -> void: p = Vector2(0, .30 * serve); v = Vector2.ZERO; wait_ = .5
	func tap(q: Vector2, i: int) -> void: drag(q, Vector2.ZERO, i)
	func drag(q: Vector2, _r: Vector2, _i: int) -> void: var o := ray(q - Vector2(0, size.y * .04), .03); want = Vector2(clampf(o.x, -W + MR, W - MR), clampf(o.z, MR + .01, L - MR))
	func tick(d: float) -> void:
		var was := me; me = me.move_toward(want, d * 5.0); mv = mv.lerp((me - was) / maxf(d, .001), .5)
		if on:
			var to := Vector2(clampf(p.x * .8, -.3, .3), -L + .18); var sp := .55 + skill * .75 # sits back, then comes out for it
			if p.y < .05 and v.y > -1.4 and p.y > it.y - .02: to = p + Vector2(p.x * -.06, -.05); sp = 1.0 + skill * 1.5
			elif p.y < it.y: to = Vector2(p.x + (.16 if p.x < 0 else -.16), -L + MR); sp = 1.6
			if free_ > 0.0 and p.y < 0.0: to = Vector2(0, -L * .5); sp = 2.4
			to.x += sin(t * 2.3) * .05 * (1.0 - skill); to = Vector2(clampf(to.x, -W + MR, W - MR), clampf(to.y, -L + MR, -MR - .01)); var w0 := it; it = it.move_toward(to, d * sp); iv = iv.lerp((it - w0) / maxf(d, .001), .5); wait_ -= d
			for s in 4:
				p += v * d / 4.0; v *= 1.0 - d * .045; if absf(p.x) > W - PR: p.x = signf(p.x) * (W - PR); v.x *= -.88; if absf(v.x) > .1: Au.play("knock", 1.8, -12)
				if absf(p.y) > L - PR:
					if absf(p.x) < GW - PR * .4:
						if absf(p.y) > L + .03: _goal(0 if p.y < 0.0 else 1); break
					else: p.y = signf(p.y) * (L - PR); v.y *= -.88; if absf(v.y) > .1: Au.play("knock", 1.7, -12)
				for z in 2: var c := me if z == 0 else it; var cv := mv if z == 0 else iv; var g := p - c; var l := g.length(); if l < PR + MR and l > .0001 and (free_ <= 0.0 or z == 0 and p.y < 0.0 or z == 1 and p.y > 0.0): var nn := g / l; p = c + nn * (PR + MR + .001); var rv := (v - cv).dot(nn); if rv < 0.0: v -= nn * rv * 1.75; v = v.limit_length(3.4); Au.play("tick", 1.3, -3)
			p.x = clampf(p.x, -W + PR, W - PR); if v.length() < .02 and absf(p.y) < .05 and wait_ < -3.0: v.y = .2
		if on: # wedged in a corner: whoever has it there lets go, and it slides out
			jam = jam + d if p.distance_to(spot) < .09 else 0.0
			if jam == 0.0: spot = p
			if jam > 1.1 and absf(p.y) > .12: jam = 0.0; free_ = .7; v = Vector2(-signf(p.x) * .7, -signf(p.y) * 1.1)
			free_ -= d
		n.me.position = Vector3(me.x, 0, me.y); n.it.position = Vector3(it.x, 0, it.y); n.p.position = Vector3(p.x, .001, p.y)
	func _goal(who: int) -> void:
		goals[who] += 1; score = goals[0]; serve = -1 if who == 0 else 1; Au.play("goal" if who == 0 else "no"); pop("GOAL" if who == 0 else n.name + " SCORES", size * .5, GOLD if who == 0 else Color("ff5a4c"), 80); foe.emote(-.6 if who == 0 else .8); _serve(); it = Vector2(0, -.62)
		if goals.max() >= 7: G.advance(4); var w_: bool = goals[0] >= 7; mated(w_); done(12 + int(skill * 14) if w_ else goals[0]); banner = ["YOU WIN" if w_ else n.name + " WINS", t, w_]; foe.play("cheer" if not w_ else "idle")
	func draw_(_c: Control) -> void: if on: tx("YOU  %d" % goals[0], Vector2(UI.margin(), 62), 44, GOLD); tx("%s  %d" % [n.name, goals[1]], Vector2(UI.margin(), 110), 44, CREAM)
	func demo(_i: int) -> void: want = Vector2(clampf(p.x, -.38, .38), clampf(p.y + .05 if p.y > 0.0 and v.y > -.5 else .66, .1, .78))
