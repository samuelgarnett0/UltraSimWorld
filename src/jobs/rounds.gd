class_name Rounds
extends RefCounted
## Work with people in it: corridors, waiting rooms, theatre, classes, thirty children and a street full of strangers.

## ------------------------------------------------------------ a bed with wheels that disagree
class Bed extends Job:
	var x := 0.0; var vx := 0.0; var want := 0.0; var far := 0.0; var stuff := []; var ride: Node3D; var len_ := 88.0; var hits := 0; var safe := 0.0; var pace_ := 4.0; var legs: Human; var passed := 0; var wide := 1.45
	func view() -> void: look(Vector3(0, 3.5, 4.1), Vector3(0, .45, -1.7), 5.2, 3.9)
	func build() -> void:
		var tiles := []
		for i in 12:
			var n := Node3D.new()
			n.position.z = -i * 6.0
			vp.add_child(n)
			var m := MK.new()
			m.box(Vector3(0, -.03, 0), Vector3(4.0, .06, 6.0), Color("c9d8da") if i % 2 else Color("bccdd0"))
			for e: float in [-1.0, 1.0]:
				m.box(Vector3(e * 2.02, 2.4, 0), Vector3(.06, 4.9, 6.0), Color("dfeaea"))
				m.box(Vector3(e * 1.98, .55, 0), Vector3(.05, 1.1, 6.0), Color("7fb8b0"))
				m.box(Vector3(e * 1.94, 1.05, 0), Vector3(.05, .10, 6.0), Color("3f8f86"))
				m.box(Vector3(e * 1.985, 1.05, 1.2), Vector3(.05, 2.1, 1.1), Color("d8a860"))
				m.box(Vector3(e * 1.955, 1.5, 1.2), Vector3(.03, .5, .3), Color("a8d8e8"))
			m.box(Vector3(.0, .002, 0), Vector3(.12, .004, 6.0), [Color("e8503c"), Color("3f6fd8"), Color("e8b83c")][i % 3]); put(m, Vector3.ZERO, .006, n); words(["X-RAY", "WARD 4", "THEATRE", "TEA BAR", "MORTUARY", "WAY OUT", "MATERNITY"][i % 7], Vector3(-1.93, 1.9, -1.2), .28, Color("1f5f78"), Vector3(0, PI * .5, 0), n); tiles.append(n)
		set_meta("tiles", tiles)
		ride = Node3D.new()
		vp.add_child(ride)
		var b_ := bit("bed_s", Vector3(0, .18, 0), PI, .86, ride)
		b_.rotation.y = 0.0
		var m2 := MK.new()
		for e: float in [-1.0, 1.0]:
			m2.cyl(Vector3(e * .44, .62, -.8), Vector3(e * .44, .62, .5), .014, .014, 8, Color("dfe6ec"))
			for z: float in [-.75, .75]:
				m2.cyl(Vector3(e * .40 - .02, .08, z), Vector3(e * .40 + .02, .08, z), .08, .08, 14, Color("23262c"))
		m2.cyl(Vector3(-.5, .1, -.7), Vector3(-.5, 1.7, -.7), .010, .010, 8, Color("dfe6ec")); m2.box(Vector3(-.5, 1.6, -.7), Vector3(.10, .17, .04), Color("d8f0f4")); put(m2, Vector3.ZERO, .006, ride)
		legs = who(G.s.look if G.s.has("look") else null, Vector3(0, 0, 1.45), "walk_carry", 0.0); legs.reparent(ride)
	func start() -> void:
		total = 1.0
		pace_ = 4.0 + level * .35
		var z := -11.0
		while z > -len_ + 6.0:
			_put(z)
			z -= R.randf_range(5.0, 7.2) - level * .25
		if legs:
			legs.play("push")
	func _put(z: float) -> void:
		var side := R.randf_range(-1.0, 1.0); var k := R.randi() % 6; var n := Node3D.new(); n.position = Vector3(side * 1.25, 0, z); vp.add_child(n); var r := .42; var v := 0.0
		match k:
			0:
				bit("wheelc", Vector3.ZERO, R.randf() * 6.0, 1.0, n)
			1:
				bit("wetsign", Vector3.ZERO, .3, 1.0, n)
				r = .30
			2:
				bit("btrolley", Vector3.ZERO, R.randf() * .8, .9, n)
				r = .5
			3, 4:
				var h := Human.make(Look.fresh(R).duplicate(true))
				n.add_child(h)
				h.play("walk" if k == 3 else "phone")
				h.studio(Vector3(-.5, .7, .52))
				v = (-1.0 if side > 0 else 1.0) * R.randf_range(.5, .8) if k == 3 else 0.0
				h.rotation.y = -signf(v) * PI * .5 if v != 0.0 else R.randf() * 6.0
				r = .32
			5:
				bit("drip", Vector3.ZERO, 0.0, 1.0, n)
				r = .28
		stuff.append({n = n, z = z, r = r, v = v, hit = false})
	func tick(d: float) -> void:
		if ready_ and not ended:
			far += pace_ * d * (1.0 if safe <= 0.0 else .45)
			safe = maxf(0.0, safe - d)
			vx = lerpf(vx, clampf((want - x) * 5.0, -2.6, 2.6), 1.0 - exp(-d * 4.5))
			x = clampf(x + vx * d, -wide, wide)
			if fmod(far, 1.5) < pace_ * d:
				Au.play("stepin", 1.0, -5)
			if fmod(far, 2.3) < pace_ * d:
				Au.play("wood", 2.4, -24)
			for q in stuff:
				q.n.position.z = q.z + far; q.n.position.x = clampf(q.n.position.x + q.v * d * (1.0 if q.n.position.z > -14.0 else 0.0), -1.7, 1.7)
				if not q.hit and absf(q.n.position.z) < .95 + q.r * .5 and absf(q.n.position.x - x) < .36 + q.r:
					q.hit = true
					hits += 1
					safe = .8
					no_(["MIND OUT", "SORRY. SORRY", "HE FELT THAT", "THAT'S THE HIP GONE"][hits % 4], at(Vector3(x, 1.2, 0)))
					Au.play("clang", 1.1, -3)
					create_tween().tween_property(q.n, "position:x", q.n.position.x + signf(q.n.position.x - x + .01) * 1.1, .25)
					cam.v_offset = .08
				elif q.n.position.z > 4.0:
					q.n.visible = false
			if far >= len_:
				finish(clampf(1.0 - hits * .14, 0.0, 1.0))
		cam.v_offset = lerpf(cam.v_offset, 0.0, d * 8.0)
		ride.position = Vector3(x, 0, 0)
		ride.rotation.y = -vx * .11
		ride.rotation.z = sin(t * 13.0) * .004
		var tl: Array = get_meta("tiles")
		for i in tl.size():
			tl[i].position.z = fposmod(-i * 6.0 + far + 64.0, 72.0) - 64.0
	func tap(p: Vector2, _i: int) -> void: want = clampf((p.x / size.x - .5) * 4.4, -wide, wide)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: tap(p, 0)
	func timeup() -> void: finish(clampf(far / len_ - hits * .14, 0.0, 1.0))
	func note_() -> String: return "%d METRES TO GO   %d BUMP%s" % [maxi(0, int(len_ - far)), hits, "" if hits == 1 else "S"]
	func bot(_d: float) -> void:
		ready_ = true
		var nx := {}
		for q in stuff:
			if q.n.position.z > -6.5 and q.n.position.z < 1.2:
				nx = q
				break
		if nx.is_empty():
			want = 0.0
			return
		var px: float = nx.n.position.x + nx.v * .6; want = px - 1.15 if px > 0.0 else px + 1.15

## ------------------------------------------------------------ eleven miles, four dogs
class Courier extends Job:
	var x := 0.0; var vx := 0.0; var want := 0.0; var far := 0.0; var stuff := []; var doors_ := []; var ride: Node3D; var len_ := 150.0; var hits := 0; var safe := 0.0; var air := []; var need := 0; var got_ := 0
	func view() -> void: look(Vector3(0, 2.3, 3.6), Vector3(0, .7, -3.4), 7.4, 3.6)
	func build() -> void:
		var tiles := []
		for i in 12:
			var n := Node3D.new()
			vp.add_child(n)
			var m := MK.new()
			m.box(Vector3(0, -.03, 0), Vector3(4.6, .06, 7.0), Color("62666e"))
			for e: float in [-1.0, 1.0]:
				m.box(Vector3(e * 2.9, .03, 0), Vector3(1.3, .12, 7.0), Color("b8b0a4"))
			m.box(Vector3(0, .003, 0), Vector3(.10, .004, 2.6), Color("f4f6f8"))
			for e: float in [-1.0, 1.0]:
				var c := Color(["c87a5a", "e4d4b0", "a8c4c8", "d8a8a0", "c8b0d0"][(i * 2 + (1 if e > 0 else 0)) % 5])
				m.box(Vector3(e * 5.0, 2.4, 0), Vector3(2.9, 4.9, 6.9), c)
				for z: float in [-2.0, 2.0]:
					m.box(Vector3(e * 3.54, 3.3, z), Vector3(.05, 1.3, 1.1), Color("e9eef2"))
					m.box(Vector3(e * 3.52, 3.3, z), Vector3(.04, 1.1, .9), Color("7fa8c4"))
				m.box(Vector3(e * 3.54, 1.35, 2.0), Vector3(.05, 1.3, 1.3), Color("e9eef2"))
				m.box(Vector3(e * 3.52, 1.35, 2.0), Vector3(.04, 1.1, 1.1), Color("7fa8c4"))
				m.box(Vector3(e * 3.56, .2, -1.4), Vector3(.5, .18, 1.1), Color("9a948a"))
			put(m, Vector3.ZERO, .010, n); tiles.append(n)
		set_meta("tiles", tiles); ride = Node3D.new(); vp.add_child(ride); var h := who(G.s.look if G.s.has("look") else null, Vector3.ZERO, "idle", 0.0); h.reparent(ride); var bk := Turn.build("bike:scoot" if false else "bike:road"); ride.add_child(bk); bk.rotation.y = 0.0; h.play("ride" if h.ap.has_animation("ride") else "sit"); h.position = Vector3(0, .32 if not h.ap.has_animation("ride") else 0.0, .1)
	func start() -> void:
		var z := -14.0
		while z > -len_:
			_door(z, 1 if R.randf() < .5 else -1)
			z -= R.randf_range(8.0, 12.0)
		z = -18.0
		while z > -len_:
			_dog(z)
			z -= R.randf_range(9.0, 14.0) - level
		total = need
	func _door(z: float, s: int) -> void: var n := Node3D.new(); n.position = Vector3(s * 3.45, 0, z); vp.add_child(n); var m := MK.new(); m.box(Vector3(0, 1.3, 0), Vector3(.10, 2.1, 1.0), Color("2f6fd8")); m.box(Vector3(-s * .06, 1.2, 0), Vector3(.03, .08, .32), Color("e8c84a")); put(m, Vector3.ZERO, .008, n); var l := words("%d" % R.randi_range(2, 98), Vector3(-s * .12, 2.0, 0), .36, CREAM, Vector3(0, -s * PI * .5, 0), n); l.outline_size = 12; doors_.append({n = n, z = z, s = s, done = false}); need += 1
	func _dog(z: float) -> void:
		var n := Node3D.new(); n.position = Vector3(R.randf_range(-1.7, 1.7), 0, z); vp.add_child(n); var k := R.randi() % 3; var r := .35
		match k:
			0:
				var c := Turn.build("car:%s" % ["hatch", "city", "estate"].pick_random())
				n.add_child(c)
				n.position.x = (1.75 if R.randf() < .5 else -1.75)
				r = .85
			1:
				bit("cone", Vector3.ZERO, 0, 1.0, n)
				bit("cone", Vector3(.5, 0, .2), 0, 1.0, n)
				r = .5
			2:
				var m := MK.new()
				var col := Color(["8a5a34", "2a2420", "e0d0b0"].pick_random())
				m.ball(Vector3(0, .36, 0), Vector3(.13, .15, .27), col)
				m.ball(Vector3(0, .54, .25), Vector3(.11, .11, .13), col)
				m.ball(Vector3(0, .50, .37), Vector3(.05, .05, .07), Color("1a1620"))
				for e: float in [-1.0, 1.0]:
					m.ball(Vector3(e * .09, .64, .22), Vector3(.035, .08, .03), col.darkened(.2))
					for zz: float in [-.16, .16]:
						m.cyl(Vector3(e * .07, .3, zz), Vector3(e * .07, 0, zz), .034, .028, 8, col)
				m.cyl(Vector3(0, .42, -.25), Vector3(0, .62, -.38), .025, .012, 6, col); put(m, Vector3.ZERO, .006, n); r = .30
		stuff.append({n = n, z = z, r = r, dog = k == 2, hit = false, s = R.randf() * 6.0, x0 = n.position.x})
	func tick(d: float) -> void:
		if ready_ and not ended:
			var sp := (4.6 + level * .3) * (1.0 if safe <= 0.0 else .4)
			far += sp * d
			safe = maxf(0.0, safe - d)
			vx = lerpf(vx, clampf((want - x) * 4.0, -3.4, 3.4), 1.0 - exp(-d * 5.0))
			x = clampf(x + vx * d, -2.0, 2.0)
			if fmod(t, .42) < d:
				Au.play("ratchet", 2.2, -22)
			for q in stuff:
				q.n.position.z = q.z + far
				if q.dog and q.n.position.z > -12.0:
					q.n.position.x = lerpf(q.n.position.x, x, d * .8)
					q.n.rotation.y = sin(t * 9.0) * .15
					if fmod(t + q.s, .8) < d:
						Au.play("bark", 1.3, -8)
				if not q.hit and absf(q.n.position.z) < .75 + q.r and absf(q.n.position.x - x) < .25 + q.r:
					q.hit = true
					hits += 1
					safe = .9
					no_("TEETH" if q.dog else "WALLOP", at(Vector3(x, 1.5, 0)), .7)
					Au.play("crash" if not q.dog else "bark", 1.1, -4)
					cam.v_offset = .1
				elif q.n.position.z > 5.0:
					q.n.visible = false
			for q in doors_:
				q.n.position.z = q.z + far
				if not q.done and q.n.position.z > 3.0:
					q.done = true
					pop("MISSED ONE", at(Vector3(q.s * 2.4, 1.5, 0)), Color("ff6a5a"), 30)
			for a in air.duplicate():
				a.t += d * 2.6
				a.n.position = a.a.lerp(Vector3(a.q.n.position.x - a.q.s * .2, 1.1, a.q.n.position.z), minf(1.0, a.t)) + Vector3(0, sin(minf(a.t, 1.0) * PI) * .9, 0)
				a.n.rotation += Vector3(5, 7, 0) * d
				if a.t >= 1.0:
					air.erase(a)
					a.n.queue_free()
					got_ += 1
					yes_("DELIVERED", at(a.q.n.position + Vector3(0, 1.8, 0)))
					Au.play("thud", 1.3, -6)
			if far >= len_ + 3.0:
				finish()
		cam.v_offset = lerpf(cam.v_offset, 0.0, d * 8.0)
		ride.position = Vector3(x, 0, 0)
		ride.rotation.y = -vx * .07
		ride.rotation.z = -vx * .05
		var tl: Array = get_meta("tiles")
		for i in tl.size():
			tl[i].position.z = fposmod(-i * 7.0 + far + 74.0, 84.0) - 74.0
	func tap(p: Vector2, _i: int) -> void:
		for q in doors_:
			if q.done or q.n.position.z < -10.0 or q.n.position.z > 2.5:
				continue
			if at(q.n.position + Vector3(0, 1.2, 0)).distance_to(p) < 120.0:
				q.done = true
				var n := Node3D.new()
				vp.add_child(n)
				var m := MK.new()
				m.box(Vector3.ZERO, Vector3(.24, .16, .20), Color("c89a62"))
				m.box(Vector3(0, .081, 0), Vector3(.05, .002, .20), Color("e8dcc0"))
				put(m, Vector3.ZERO, .004, n)
				air.append({n = n, a = Vector3(x, 1.2, 0), t = 0.0, q = q})
				Au.play("whoosh", 1.4, -8)
				return
		_steer(p)
	func _steer(p: Vector2) -> void: want = clampf((p.x / size.x - .5) * 5.4, -2.0, 2.0)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: _steer(p)
	func timeup() -> void: finish()
	func note_() -> String: return "%d OF %d PARCELS" % [got_, need]
	func bot(_d: float) -> void:
		ready_ = true
		for q in doors_:
			if not q.done and q.n.position.z > -6.0 and q.n.position.z < 1.0:
				tap(at(q.n.position + Vector3(0, 1.2, 0)), 0)
		var nx := {}
		for q in stuff:
			if q.n.position.z > -8.0 and q.n.position.z < 1.0:
				nx = q
				break
		if not nx.is_empty():
			var px: float = nx.n.position.x
			want = -1.4 if px > 0.0 else 1.4

## ------------------------------------------------------------ red, amber, green
class Triage extends Job:
	const P := [["Crushing chest pain. Grey, sweating", 0, "sad"], ["A splinter. \"It's agony\"", 2, "sad"], ["Broken wrist. Talking, cross about it", 1, "sad"], ["Can't get her breath. Lips blue", 0, "sad"], ["Runny nose for two days", 2, "rest"], ["Deep cut, pressed hard, bleeding's slowing", 1, "sad"], ["Face has dropped on one side. Words slurred", 0, "sad"], ["Lost a fight with a seagull", 2, "sad"], ["High fever, stiff neck, can't bear the light", 0, "sad"], ["Twisted ankle, size of a melon", 1, "sad"], ["Wants a note for work", 2, "smile"], ["Swallowed a 5p. Seems pleased", 2, "smile"], ["Burned hand, blistering, run under the tap", 1, "sad"], ["Stung by a wasp. Throat swelling", 0, "sad"], ["Fell off a ladder. Can't feel his feet", 0, "sad"], ["Bad stomach since lunch, keeping water down", 1, "sad"], ["A cough since March", 2, "rest"], ["Very bad toothache", 1, "sad"], ["Child won't wake properly", 0, "sad"], ["Bead up nose. Blue one", 1, "rest"], ["\"Googled it. It's either nothing or plague\"", 2, "sad"], ["Kidney stone, pacing, can't sit down", 1, "sad"]]
	const C := [Color("e8443c"), Color("f0a82c"), Color("4ab85a")]
	var l := []; var cur := []; var h: Human; var bands := []; var n_ := 0; var need := 9; var busy_ := 0.0; var chart: Node3D; var txt: Label3D
	func view() -> void: look(Vector3(0, 1.30, 2.9), Vector3(0, .96, 0), 3.3, 2.0)
	func build() -> void:
		ground(Color("b8ccd0"), 0.0, Vector2(9, 7))
		wall(Color("e4efec"), -1.6, 4.2, Color("7fb8b0"))
		for i in 3:
			bit("chair_w", Vector3(-1.5 + i * .62 + (1.1 if i > 0 else 0), 0, -1.15), 0.0)
		bit("w_h_wait", Vector3(-1.1, 1.55, -1.53)); bit("drip", Vector3(1.55, 0, -.9)); bit("vending", Vector3(2.35, 0, -1.2))
		for i in 3:
			var n := Node3D.new()
			n.position = Vector3(-.62 + i * .62, .52, 1.02)
			vp.add_child(n)
			var m := MK.new()
			m.box(Vector3.ZERO, Vector3(.50, .17, .03), C[i])
			m.box(Vector3(0, 0, .017), Vector3(.46, .13, .004), C[i].lightened(.15))
			put(m, Vector3.ZERO, .006, n)
			var w_ := words(["RED\nNOW", "AMBER\nSOON", "GREEN\nWAIT"][i], Vector3(0, 0, .025), .062, CREAM, Vector3.ZERO, n)
			bands.append(n)
			w_.outline_size = 14
	func start() -> void: l = P.duplicate(); l.shuffle(); need = 9 + level; total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need or l.is_empty():
			finish()
			return
		cur = l.pop_front()
		if h:
			var o_ := h
			o_.play("walk")
			o_.rotation.y = PI * .5
			create_tween().tween_property(o_, "position:x", 3.4, .8).finished.connect(o_.queue_free)
		h = who(Look.fresh(R).duplicate(true), Vector3(-2.6, 0, .05), "walk", -PI * .5); var k := h; var tw := create_tween(); tw.tween_property(h, "position:x", 0.0, .55); tw.tween_callback(func(): if is_instance_valid(k): k.rotation.y = PI; k.play("sad" if cur[2] == "sad" else "idle"); k.express(cur[2])); busy_ = .55
	func _pick(i: int) -> void:
		if busy_ > 0.0 or cur.is_empty():
			return
		busy_ = 1.0; var b_: Node3D = bands[i]; var at0 := b_.position; var tw := create_tween(); tw.tween_property(b_, "position", Vector3(0, .95, .3), .16); tw.tween_property(b_, "position", at0, .25); Au.play("velcro")
		if cur[1] == i:
			yes_("RIGHT")
			h.express("smile")
		else:
			no_(["HE NEEDED SOMEBODY NOW", "THAT COULDN'T WAIT LONG", "THAT COULD WAIT"][cur[1]], Vector2.INF)
		await get_tree().create_timer(.75 if UI.auto.is_empty() else .01).timeout
		if not ended and not gone:
			_next()
	func tap(p: Vector2, _i: int) -> void:
		for i in 3:
			if at(bands[i].position).distance_to(p) < 100.0:
				_pick(i)
	func tick(d: float) -> void:
		busy_ = maxf(0.0, busy_ - d)
		for i in 3:
			bands[i].rotation.z = sin(t * 2.0 + i) * .02
	func draw_(_c: Control) -> void:
		if not cur.is_empty():
			say_bar(cur[0], at(Vector3(0, .72, .9)).y)
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0 and not cur.is_empty():
			poke(bands[cur[1]].position)

## ------------------------------------------------------------ theatre
class Theatre extends Job:
	var ph := 0; var blood := []; var shard := []; var sti := []; var cut := []; var pulse := .35; var beat_ := 0.0; var n_ := 0; var tool_: Node3D; var held_i := -1; var last := Vector3.ZERO; var ecg := []; var slip := 0.0; var jolt := 0.0; var was := Vector2.ZERO; var tools := []; var done_i := 0
	func view() -> void: look(Vector3(0, 1.10, .74), Vector3(0, .02, .05), 1.30, .78)
	func build() -> void:
		var m := MK.new()
		m.box(Vector3(0, -.06, 0), Vector3(3.6, .08, 2.2), Color("3f9f94"))
		for i in 9:
			m.box(Vector3(-1.5 + i * .38, -.018, R.randf_range(-.3, .3)), Vector3(.02, .006, 1.9), Color("358a80"))
		put(m, Vector3.ZERO, .004)
		var s := MK.new()
		s.cyl(Vector3(-.62, .0, 0), Vector3(.62, .0, 0), .25, .22, 30, Color("e8b898"))
		put(s, Vector3(0, -.11, 0), .005)
		var e := MK.new()
		for z: float in [-1.0, 1.0]:
			e.box(Vector3(0, .07, z * .32), Vector3(3.6, .10, .34), Color("47aca0"))
			e.box(Vector3(z * .80, .09, 0), Vector3(.52, .10, .9), Color("47aca0"))
		put(e, Vector3.ZERO, .005)
		var tr := MK.new()
		tr.box(Vector3(0, .0, 0), Vector3(.34, .012, .24), Color("c4ced6"))
		for z: float in [-1.0, 1.0]:
			tr.box(Vector3(0, .012, z * .12), Vector3(.35, .022, .010), Color("dfe6ec"))
			tr.box(Vector3(z * .17, .012, 0), Vector3(.010, .022, .24), Color("dfe6ec"))
		for i in 5:
			tr.cyl(Vector3(-.12 + i * .055, .014, .08), Vector3(-.12 + i * .055, .014, -.02), .006, .006, 6, Color("8f9ba6"))
			tr.cyl(Vector3(-.12 + i * .055, .014, -.02), Vector3(-.12 + i * .055 + .006, .014, -.085), .003, .002, 6, Color("eef2f6"))
		put(tr, Vector3(.52, .155, .24), .003)
		for i in 3:
			var n := Node3D.new()
			vp.add_child(n)
			var q := MK.new()
			match i:
				0:
					q.ball(Vector3(0, .02, 0), Vector3(.050, .022, .040), Color("fbfdff"))
					q.ball(Vector3(.02, .028, .01), Vector3(.035, .018, .03), Color("eef4f8"))
				1:
					for z: float in [-1.0, 1.0]:
						q.cyl(Vector3(0, .005, z * .003), Vector3(.10, .10, z * .016), .0028, .006, 6, Color("dfe6ec"))
						q.cyl(Vector3(.10, .10, z * .016), Vector3(.16, .17, 0), .006, .006, 6, Color("dfe6ec"))
				2:
					q.cyl(Vector3(0, .004, 0), Vector3(.045, .035, 0), .0015, .003, 6, Color("eef2f6"))
					q.cyl(Vector3(.045, .035, 0), Vector3(.15, .13, .02), .007, .008, 8, Color("c7cfd8"))
			put(q, Vector3.ZERO, .003, n); tools.append(n); n.visible = false
	func _top(x: float, z: float) -> float: return -.11 + sqrt(maxf(0.0, .0564 - z * z)) + .002 + x * 0.0
	func start() -> void:
		total = 3.0
		for i in 13:
			var u := i / 12.0
			var x := lerpf(-.28, .28, u)
			var z := .035 * sin(u * 5.0) + R.randf_range(-.006, .006)
			cut.append(Vector3(x, _top(x, z), z))
		var m := MK.new()
		for lay in 2: # the skin's edge, then the deep of it
			for i in 48:
				var a0 := i / 4.0
				var a1 := (i + 1) / 4.0
				var p0: Vector3 = (cut[int(a0)] as Vector3).lerp(cut[mini(12, int(a0) + 1)], fmod(a0, 1.0))
				var p1: Vector3 = (cut[mini(12, int(a1))] as Vector3).lerp(cut[mini(12, int(a1) + 1)], fmod(a1, 1.0))
				var w0 := .026 - lay * .010
				var up := Vector3(0, lay * .0125, 0)
				m.cyl(p0 + up, p1 + up, w0 * (.10 + .9 * sin(a0 / 12.0 * PI)), w0 * (.10 + .9 * sin(a1 / 12.0 * PI)), 10, [Color("d87a70"), Color("9c2028")][lay])
		put(m, Vector3(0, -.016, 0), .0)
		_blood(24)
		for i in 3 + mini(level, 2):
			var c: Vector3 = cut[2 + i * 2 + (1 if level > 1 else 0)]
			var n := Node3D.new()
			n.position = c + Vector3(0, .004, 0)
			vp.add_child(n)
			var q := MK.new()
			q.cyl(Vector3(0, -.02, 0), Vector3(.012, .055, .006), .009, .003, 4, [Color("a8d8e8"), Color("8a6a44")][i % 2])
			put(q, Vector3.ZERO, .003, n)
			shard.append({n = n, h = n.position, out = false})
	func _blood(n: int) -> void:
		for i in n:
			var c: Vector3 = cut[R.randi() % 13]
			var p := c + Vector3(R.randf_range(-.06, .06), 0, R.randf_range(-.07, .07))
			p.y = _top(p.x, p.z) + .002
			var q := MK.new()
			var z := R.randf_range(.018, .040)
			q.ball(Vector3.ZERO, Vector3(z, .005, z * .8), Color("c02a30").darkened(R.randf() * .2))
			var d := put(q, p, .0015)
			blood.append([d, 1.0])
	func _hurt(v: float) -> void: pulse = minf(1.0, pulse + v); jolt = 1.0; Au.play("no", 1.4, -8)
	func tap(p: Vector2, _i: int) -> void:
		was = p
		match ph:
			1:
				held_i = -1
				var bd := 60.0
				for i in shard.size():
					if not shard[i].out:
						var d := at(shard[i].n.position + Vector3(.01, .05, 0)).distance_to(p)
						if d < bd:
							bd = d
							held_i = i
				if held_i >= 0:
					last = ray(p, .14)
					Au.play("clink", 1.5, -10)
			2:
				_stitch(p)
	func _stitch(p: Vector2) -> void:
		if done_i >= sti.size():
			return
		var q: Vector3 = sti[done_i]
		var d := at(q).distance_to(p)
		if d > 60.0:
			return
		var m := 1.0 if d < 22.0 else .7
		good += m / sti.size()
		Au.play("cloth", 1.9, -9)
		if done_i % 2 == 1:
			var s := MK.new()
			s.cyl(sti[done_i - 1] + Vector3(0, .006, 0), q + Vector3(0, .006, 0), .0035, .0035, 6, Color("1a2a4a"))
			put(s, Vector3.ZERO, .001)
		done_i += 1
		if done_i >= sti.size():
			pop("CLOSED", size * Vector2(.5, .35), Color("6af0d8"), 60)
			Au.play("good")
			await get_tree().create_timer(.6 if UI.auto.is_empty() else .01).timeout
			good -= maxf(0.0, pulse - .6) * .6
			finish()
	func drag(p: Vector2, r: Vector2, _i: int) -> void:
		if r == Vector2.ZERO:
			r = p - was
		was = p
		match ph:
			0:
				for b_ in blood:
					if b_[1] > 0.0 and at(b_[0].position).distance_to(p) < size.y * .085:
						b_[1] -= r.length() / size.y * 5.0
						b_[0].scale = Vector3.ONE * maxf(.01, .4 + b_[1] * .6)
						if b_[1] <= 0.0:
							b_[0].visible = false
				if r.length() > 3.0 and fmod(t, .3) < .03:
					Au.play("cloth", 1.2, -12)
				if blood.filter(func(b_): return b_[1] > 0.0).size() < 2:
					good += 1.0
					ph = 1
					for b_ in blood:
						b_[0].visible = false
					pop("CLEAN. NOW WHAT'S IN THERE", size * Vector2(.5, .28), Color("6af0d8"))
			1:
				if held_i < 0:
					return
				var g := ray(p, .14); var q: Dictionary = shard[held_i]; var up := clampf((last.z - g.z) * .9, 0.0, .2); var side := absf(g.x - last.x); var sp := r.length() / size.y
				if sp > .045:
					_hurt(.14)
					pop("SLOWLY", p, Color("ff6a5a"), 32)
					held_i = -1
					q.n.position = q.h
					return
				if up < .07 and side > .045:
					_hurt(.12)
					pop("HE FELT THAT", p, Color("ff6a5a"), 32)
					held_i = -1
					q.n.position = q.h
					return
				q.n.position = q.h + Vector3(g.x - last.x, up, 0)
				if up > .10:
					q.out = true
					held_i = -1
					good += 1.0 / shard.size()
					pop("OUT", p, Color("6af0d8"))
					Au.play("clink", .9, -2)
					var tw := create_tween()
					tw.tween_property(q.n, "position", Vector3(.72, .17, -.2 + shard.find(q) * .07), .25)
					if shard.all(func(z): return z.out):
						ph = 2
						_dots()
	func _dots() -> void:
		for i in 12:
			var c: Vector3 = cut[i + (1 if i % 2 else 0) if false else 1 + int(i * .92)]
			var z := c.z + (.038 if i % 2 else -.038)
			sti.append(Vector3(c.x, _top(c.x, z) + .003, z))
		pop("CLOSE HIM UP. FOLLOW THE DOTS", size * Vector2(.5, .28), Color("6af0d8"))
	func lift(_p: Vector2, _i: int) -> void:
		if held_i >= 0:
			var q: Dictionary = shard[held_i]
			create_tween().tween_property(q.n, "position", q.h, .12)
			held_i = -1
	func tick(d: float) -> void:
		jolt = maxf(0.0, jolt - d * 3.0)
		cam.h_offset = sin(t * 60.0) * .006 * jolt
		pulse = maxf(.30 + level * .03, pulse - d * .035)
		beat_ += d * (.8 + pulse * 1.5)
		if beat_ >= 1.0:
			beat_ = 0.0
			if ready_ and not ended:
				Au.play("beep", 1.5, -20)
		ecg.append(beat_)
		if ecg.size() > 90:
			ecg.pop_front()
		for i in 3:
			tools[i].visible = i == ph and ready_
		if ph < 3 and was != Vector2.ZERO:
			var g := ray(was, .13)
			if held_i >= 0:
				g = shard[held_i].n.position + Vector3(.012, .055, .006)
			tools[ph].position = tools[ph].position.lerp(g, 1.0 - exp(-d * 24.0))
		if pulse >= 1.0 and not ended:
			no_("HE'S CRASHING", size * Vector2(.5, .4))
			finish(.25 * good / 3.0)
	func draw_(_c: Control) -> void:
		var r := Rect2(size.x - UI.margin() - 250, 66, 250, 84)
		UI.bar(hud, r, Color("06140f"), 1, Color("3fe08a"), .1)
		var pts := PackedVector2Array()
		for i in ecg.size():
			var b_: float = ecg[i]
			pts.append(r.position + Vector2(14 + i * 2.5, 52 - (36.0 if b_ < .05 else (-14.0 if b_ < .10 else (6.0 if b_ > .25 and b_ < .33 else 0.0)))))
		if pts.size() > 1:
			hud.draw_polyline(pts, Color("3fe08a") if pulse < .7 else UI.CORAL, 3.0)
		hud.draw_string(UI.F_TITLE, r.position + Vector2(176, 30), str(int(50 + pulse * 110)), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("3fe08a") if pulse < .7 else UI.CORAL)
		if ph == 1:
			for q in shard:
				if not q.out:
					hud.draw_arc(at(q.n.position + Vector3(.01, .04, 0)), 30.0 + sin(t * 5.0) * 4.0, 0, TAU, 26, GOLD, 4.0)
		if ph == 2:
			for i in range(done_i, sti.size()):
				hud.draw_circle(at(sti[i]), 9.0 if i > done_i else 14.0 + sin(t * 8.0) * 3.0, Color(CREAM, .55) if i > done_i else GOLD)
	func note_() -> String: return ["WIPE IT CLEAN", "DRAW EACH ONE OUT, UP AND SLOW", "STITCH, DOT TO DOT"][ph]
	func bot(_d: float) -> void:
		ready_ = true
		match ph:
			0:
				for b_ in blood:
					if b_[1] > 0.0:
						var p := at(b_[0].position)
						was = p
						for i in 8:
							drag(p, Vector2(30, 0), 0)
					if b_[1] > 0.0:
						return
			1:
				for i in shard.size():
					if not shard[i].out:
						var p := at(shard[i].n.position + Vector3(.01, .05, 0))
						tap(p, 0)
						var k := 0
						while held_i == i and k < 60:
							k += 1
							var q := p - Vector2(0, k * 8.0)
							drag(q, Vector2(0, -8), 0)
					if not shard[i].out:
						return
			2:
				if done_i < sti.size():
					_stitch(at(sti[done_i]))

## ------------------------------------------------------------ forty minutes, no stopping
class Beat_ extends Job:
	const W := ["LEFT", "RIGHT", "UP", "DOWN"]; const V := [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]; const AN := ["jab_lib", "cross_lib", "cheer", "crouch"]
	var notes := []; var bpm := 104.0; var clock_ := -3.0; var combo := 0; var me: Human; var cls := []; var n_ := 0; var need := 34; var from := Vector2.ZERO; var swiped := false; var bt := 0; var flash := 0.0
	func view() -> void: look(Vector3(0, 1.62, 3.9), Vector3(0, 1.05, -.2), 4.2, 2.3)
	func build() -> void:
		ground(Color("c89a62"), 0.0, Vector2(12, 9))
		wall(Color("2a2f4a"), -2.3, 5.0, Color("e4503c"))
		var m := MK.new()
		m.box(Vector3(0, .10, -.9), Vector3(2.2, .2, 1.3), Color("2a303c"))
		for i in 24:
			m.box(Vector3(-5.5 + i * .48, .003, 1.0), Vector3(.01, .004, 7.0), Color("a87a48"))
		put(m)
		words("NO EXCUSES, KEITH", Vector3(0, 2.75, -2.2), .34, Color("ffd23c"))
		me = who(G.s.look if G.s.has("look") else null, Vector3(0, .2, -.9), "idle", PI)
		for i in 4:
			var h := who(Look.fresh(R).duplicate(true), Vector3(-1.95 + i * 1.3 + (.0 if i < 2 else .0), 0, .85), "idle", 0.0)
			cls.append(h)
	func start() -> void:
		bpm = 100.0 + level * 8.0
		need = 34 + level * 4
		total = need
		var b_ := 2.0
		var last := -1
		for i in need:
			var k := R.randi() % (2 if i < 6 else 4)
			if k == last and R.randf() < .6:
				k = (k + 1) % 4
			last = k; notes.append({b = b_, k = k, done = false}); b_ += 2.0 if i < 8 else (1.0 if R.randf() < .55 + level * .08 else 2.0)
		limit = (b_ + 4.0) * 60.0 / bpm + 1.0; left_ = limit; clock_ = -1.0
	func _pos() -> float: return clock_ * bpm / 60.0
	func tick(d: float) -> void:
		if ready_ and not ended:
			clock_ += d
			var ps := _pos()
			if int(floorf(ps)) != bt:
				bt = int(floorf(ps))
				Au.play("thud" if bt % 2 == 0 else "clap" if false else "hit", .7 if bt % 2 == 0 else 1.9, -9 if bt % 2 == 0 else -17)
				flash = 1.0
			for q in notes:
				if not q.done and ps - q.b > .36:
					q.done = true
					n_ += 1
					combo = 0
					pop("LATE", size * Vector2(.5, .62), Color("ff6a5a"), 36)
			if notes.all(func(q): return q.done):
				finish()
		flash = maxf(0.0, flash - d * 4.0)
		me.position.y = .2 + .03 * flash
		for h in cls:
			h.position.y = .03 * flash
	func _hit(k: int) -> void:
		var ps := _pos()
		for q in notes:
			if q.done:
				continue
			if absf(q.b - ps) > .42:
				break
			q.done = true
			n_ += 1
			var e := absf(q.b - ps)
			if q.k != k:
				combo = 0
				no_("OTHER WAY", size * Vector2(.5, .62))
				return
			combo += 1
			good += 1.0 if e < .18 else .75
			pop("YES" if e < .18 else "OK", size * Vector2(.5, .62), Color("6af0d8") if e < .18 else GOLD, 40)
			Au.play("ok", 1.0 + minf(combo, 12) * .03, -8)
			me.play(AN[k] if me.ap.has_animation(AN[k]) else "use", 1.5, true)
			for h in cls:
				h.play(AN[k] if h.ap.has_animation(AN[k]) else "use", 1.3 + R.randf() * .3, true)
			return
	func tap(p: Vector2, _i: int) -> void: from = p; swiped = false
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if not swiped and p.distance_to(from) > 46.0:
			swiped = true
			var v := p - from
			_hit((1 if v.x > 0 else 0) if absf(v.x) > absf(v.y) else (3 if v.y > 0 else 2))
	func draw_(_c: Control) -> void:
		var y := size.y * .80; var x0 := size.x * .24; UI.bar(hud, Rect2(Vector2(0, y - 52), Vector2(size.x, 104)), Color(0, 0, 0, .66), 1, Color(GOLD, .0), .0); hud.draw_arc(Vector2(x0, y), 46.0 + flash * 6.0, 0, TAU, 36, UI.TEAL, 7.0)
		for q in notes:
			if not q.done:
				var x: float = x0 + (q.b - _pos()) * size.x * .15
				if x > -50 and x < size.x + 60:
					var c: Color = [Color("ff6a5a"), Color("5ab4ff"), Color("ffd23c"), Color("7ae07a")][q.k]
					var v: Vector2 = V[q.k]
					var n := Vector2(-v.y, v.x)
					var p := Vector2(x, y)
					hud.draw_circle(p, 38, UI.INK)
					hud.draw_circle(p, 34, c)
					hud.draw_colored_polygon(PackedVector2Array([p + v * 24, p - v * 4 + n * 20, p - v * 4 + n * 8, p - v * 22 + n * 8, p - v * 22 - n * 8, p - v * 4 - n * 8, p - v * 4 - n * 20]), UI.INK)
		if combo > 3:
			tx("%d IN A ROW" % combo, Vector2(size.x * .5, 110), 44, GOLD, true)
	func note_() -> String: return "%d TO GO" % (need - n_)
	func timeup() -> void: finish()
	func bot(_d: float) -> void:
		ready_ = true
		for q in notes:
			if not q.done:
				_beat(q)
				return
	func _beat(q: Dictionary) -> void:
		if absf(q.b - _pos()) < .10:
			_hit(q.k)

## ------------------------------------------------------------ one to one
class Spotter extends Job:
	var ang := 0.0; var av := 0.0; var y := 0.0; var way := 1; var reps := 0; var need := 12; var cli: Human; var bar: Node3D; var stuck_ := 0.0; var wob := 0.0; var armed := false; var wait_ := 0.0
	func view() -> void: look(Vector3(0, 1.55, 2.8), Vector3(0, 1.26, 0), 3.3, 2.3)
	func build() -> void:
		ground(Color("3a3f4a"), 0.0, Vector2(10, 8))
		wall(Color("e4b03c"), -1.9, 4.6)
		bit("dumbr", Vector3(-1.9, 0, -1.4))
		bit("mirror_3", Vector3(1.5, 0, -1.8))
		bit("weights", Vector3(2.1, 0, -1.0))
		var lk := Look.fresh(R).duplicate(true)
		lk.merge({top = 5 if lk.sex == 0 else 0, legs = 1, hat = 0, bag = ""}, true)
		cli = who(lk, Vector3(0, 0, 0), "idle", PI)
		bar = Node3D.new()
		vp.add_child(bar)
		var m := MK.new()
		m.cyl(Vector3(-.95, 0, 0), Vector3(.95, 0, 0), .014, .014, 10, Color("dfe6ec"))
		for e: float in [-1.0, 1.0]:
			m.cyl(Vector3(e * .70, 0, 0), Vector3(e * .76, 0, 0), .21, .21, 30, Color("c8443c"))
			m.cyl(Vector3(e * .76, 0, 0), Vector3(e * .81, 0, 0), .17, .17, 30, Color("2f6fa8"))
			m.cyl(Vector3(e * .81, 0, 0), Vector3(e * .84, 0, 0), .025, .025, 12, Color("dfe6ec"))
		put(m, Vector3.ZERO, .006, bar)
	func extra() -> void: b("go", "COME ON!", 0, _shout, UI.ACID, 240.0)
	func start() -> void: need = 12 + level * 2; total = need; cli.play("punch_ready")
	func _shout() -> void:
		ready_ = true
		if stuck_ > 0.0:
			stuck_ = 0.0
			good += .25
			pop(["ONE MORE", "IT'S ALL YOU", "LIGHT WEIGHT", "DRIVE"].pick_random(), at(Vector3(0, 2.0, 0)), Color("6af0d8"), 52)
			Au.play("cheer", 1.4, -12)
		else:
			pop("HE'S FINE", at(Vector3(0, 2.0, 0)), Color("ff6a5a"), 30)
	func tick(d: float) -> void:
		if ready_ and not ended:
			wob -= d
			if wob <= 0.0:
				wob = R.randf_range(.35, .9)
				av += R.randf_range(.5, 1.1) * (1 if R.randf() < .5 else -1) * (1.0 + reps * .05 + level * .12)
			av += ang * 1.9 * d; av *= exp(-d * .9); ang = clampf(ang + av * d, -.6, .6)
			if stuck_ > 0.0:
				stuck_ -= d
				cli.express("sad")
				if stuck_ <= 0.0:
					no_("HE'S DROPPED IT", at(Vector3(0, 2.0, 0)))
					Au.play("clang", .7, -2)
					way = -1
					reps += 1
					total = maxf(total, reps)
			else:
				y = clampf(y + way * d * (1.15 if way < 0 else .95 - reps * .02), 0.0, 1.0)
				if way > 0 and y > .45 and y < .52 and armed and R.randf() < .5:
					stuck_ = 1.5
					armed = false
				if y > .45:
					armed = false
				if y <= 0.0:
					way = 1
					armed = reps > 1 and R.randf() < .5 + level * .1
				if y >= 1.0 and way > 0:
					way = -1; reps += 1; var ok_ := absf(ang) < .16; good += (.95 if ok_ else .45); pop("%d" % reps if ok_ else "%d, WONKY" % reps, at(Vector3(0, 2.2, 0)), Color("6af0d8") if ok_ else GOLD, 56); Au.play("clank", 1.1, -4); cli.express("rest")
			if absf(ang) > .55:
				no_("IT'S ALL GONE SIDEWAYS", at(Vector3(0, 1.0, 0)), .5)
				ang = 0.0
				av = 0.0
				Au.play("clang", .8, -2)
			if reps >= need:
				finish()
		bar.position = Vector3(0, lerpf(1.30, 1.84, smoothstep(0.0, 1.0, y)) * (cli.scale.y if cli.scale.y > .5 else 1.0), .20 - y * .10) + (Vector3(sin(t * 40.0) * .006, 0, 0) if stuck_ > 0.0 else Vector3.ZERO); bar.rotation.z = -ang
	func late(_d: float) -> void:
		if not is_instance_valid(cli):
			return
		for i in 2:
			Job.reach(cli, i == 0, bar.global_transform * Vector3((-1.0 if i == 0 else 1.0) * (-.32 if cli.global_basis.x.x > 0 else .32), 0, 0))
	func tap(p: Vector2, _i: int) -> void: var e := 1.0 if p.x < size.x * .5 else -1.0; av += e * .62 * (-1.0 if false else 1.0) * 1.0; Au.play("tick", 1.0, -8)
	func draw_(_c: Control) -> void:
		var c := Vector2(size.x * .5, size.y * .90)
		UI.slab(hud, Rect2(c.x - 170, c.y - 9, 340, 18), Color(0, 0, 0, .7), 6)
		UI.slab(hud, Rect2(c.x - 55, c.y - 9, 110, 18), Color(UI.TEAL, .6), 4)
		hud.draw_circle(c + Vector2(clampf(ang / .5, -1, 1) * 165, 0), 15, CREAM if absf(ang) < .16 else UI.CORAL)
		if stuck_ > 0.0:
			tx("HE'S STUCK!", at(Vector3(0, 2.35, 0)), 60 + int(sin(t * 14.0) * 6.0), UI.CORAL, true)
	func note_() -> String: return "REP %d OF %d" % [reps, need]
	func bot(_d: float) -> void:
		ready_ = true
		if stuck_ > 0.0:
			_shout()
			return
		if absf(ang * 1.3 + av) > .45:
			tap(Vector2(size.x * (.2 if ang * 1.3 + av < 0.0 else .8), 300), 0)

## ------------------------------------------------------------ flyers on the seafront
class Flick extends Job:
	var ppl := []; var air := []; var nxt := 0.0; var given := 0; var need := 14; var from := Vector2.ZERO; var t0 := 0.0; var left__ := 30; var hand: Node3D; var gust := 0.0; var wind := 0.0; var flags := []
	func view() -> void: look(Vector3(0, 1.62, 2.7), Vector3(0, 1.05, -1.6), 4.6, 2.6)
	func build() -> void:
		var m := MK.new()
		m.box(Vector3(0, -.05, -1), Vector3(18, .1, 6.5), Color("c8b8a0"))
		for i in 22:
			m.box(Vector3(-8.8 + i * .82, .002, -1), Vector3(.015, .004, 6.5), Color("b0a088"))
		m.box(Vector3(0, .0, -4.9), Vector3(24, .1, 1.6), Color("e8d4a0"))
		m.box(Vector3(0, -.05, -12), Vector3(40, .1, 13), Color("3f9fc0"))
		m.box(Vector3(0, 5, -19), Vector3(50, 11, .2), Color("a8daf0"))
		m.box(Vector3(0, .9, -4.1), Vector3(18, .05, .05), Color("3f8f9a"))
		m.box(Vector3(0, .5, -4.1), Vector3(18, .04, .04), Color("3f8f9a"))
		for i in 12:
			m.box(Vector3(-8.2 + i * 1.5, .45, -4.1), Vector3(.06, .95, .06), Color("3f8f9a"))
		put(m, Vector3.ZERO, .008)
		hand = Node3D.new()
		hand.position = Vector3(.0, 1.19, 1.35)
		vp.add_child(hand)
		for i in 7:
			_fly(Vector3(.004 * i, .004 * i, 0), hand).rotation.y = .03 * i
	func _fly(p: Vector3, to: Node) -> Node3D: var n := Node3D.new(); n.position = p; to.add_child(n); var m := MK.new(); m.box(Vector3.ZERO, Vector3(.15, .004, .21), Color("ffe14a")); m.box(Vector3(0, .0025, -.04), Vector3(.12, .002, .07), Color("e8443c")); m.box(Vector3(0, .0025, .045), Vector3(.10, .002, .02), Color("2a303c")); put(m, Vector3.ZERO, .003, n); return n
	func start() -> void: need = 14 + level; total = need
	func tick(d: float) -> void:
		gust -= d
		if gust <= 0.0:
			gust = R.randf_range(2.0, 4.0)
			wind = R.randf_range(-.6, .6) * (.6 + level * .2)
		if ready_ and not ended:
			nxt -= d
			if nxt <= 0.0 and ppl.size() < 5:
				nxt = R.randf_range(1.1, 2.0) - level * .1
				var s := 1.0 if R.randf() < .5 else -1.0
				var h := who(Look.fresh(R).duplicate(true), Vector3(-s * 4.6, 0, R.randf_range(-3.0, -.9)), "walk", 0.0)
				var v := R.randf_range(.9, 1.7)
				h.rotation.y = -s * PI * .5
				h.play("walk" if v < 1.35 else "jog", v / 1.25 if v < 1.35 else .8)
				ppl.append({h = h, v = s * v, got = false, busy = R.randf() < .22})
				if ppl[-1].busy:
					h.play("phone_walk" if h.ap.has_animation("phone_walk") else "walk", v / 1.25)
					pass
			for q in ppl.duplicate():
				q.h.position.x += q.v * d
				if absf(q.h.position.x) > 5.0:
					ppl.erase(q)
					q.h.queue_free()
			for a in air.duplicate():
				a.v += Vector3(wind * .8, -3.4, 0) * d; a.v *= exp(-d * .25); a.n.position += a.v * d; a.n.rotation += Vector3(1, 9, 0) * d; var hit_ := false
				for q in ppl:
					var c: Vector3 = q.h.position + Vector3(0, 1.1, 0)
					if q.got or absf(a.n.position.z - c.z) > .28 or absf(a.n.position.x - c.x) > .36 or absf(a.n.position.y - c.y) > .75:
						continue
					q.got = true; hit_ = true; given += 1; yes_(["CHEERS", "TA", "OH. RIGHT", "GO ON THEN", "IS IT FREE?"].pick_random(), at(c + Vector3(0, .8, 0))); Au.play("paper", 1.2, -2); q.h.express("smile"); break
				if hit_ or a.n.position.y < .01 or a.n.position.z < -8.0:
					air.erase(a)
					if hit_:
						a.n.queue_free()
					else:
						a.n.position.y = .01
						a.n.rotation = Vector3(0, a.n.rotation.y, 0)
						create_tween().tween_property(a.n, "position:x", a.n.position.x + wind * 2.0, 2.0).finished.connect(a.n.queue_free)
			if given >= need:
				finish()
		hand.rotation.x = .9; hand.rotation.z = sin(t * 2.0) * .05
	func tap(p: Vector2, _i: int) -> void: from = p; t0 = t
	func lift(p: Vector2, _i: int) -> void:
		var v := p - from
		if v.y > -30.0 or left__ <= 0:
			return
		var sp := clampf(v.length() / size.y / maxf(.06, t - t0), .8, 3.6)
		left__ -= 1
		var n := _fly(hand.position, vp)
		var dr := ray_z(Vector2(from.x + v.x * 2.2, size.y * .5), -2.0) - hand.position
		dr.y = 0
		dr = dr.normalized()
		air.append({n = n, v = dr * (3.0 + sp * 1.5) + Vector3(0, 1.5, 0)})
		Au.play("whoosh", 1.6, -12)
		if left__ <= 0:
			left__ = 0
			get_tree().create_timer(2.2).timeout.connect(func(): if not ended and not gone: finish())
	func note_() -> String: return "%d TAKEN   %d LEFT IN YOUR HAND" % [given, left__]
	func bot(_d: float) -> void:
		ready_ = true
		if air.size() > 0:
			return
		for q in ppl:
			if q.got or absf(q.h.position.x) > 2.6:
				continue
			var z: float = q.h.position.z; var T_ := (1.45 - z) / 5.9; var x: float = q.h.position.x + q.v * T_; var dr := Vector3(x, 0, z) - Vector3(0, 0, 1.45); dr = dr.normalized(); var n := _fly(hand.position, vp); left__ = maxi(1, left__ - 1); air.append({n = n, v = dr * 6.2 + Vector3(-wind * .3 * T_, 1.5, 0)}); return

## ------------------------------------------------------------ thirty of them
class Klass extends Job:
	var kids := []; var noise := .15; var nxt := 1.5; var exam := false; var caught := 0; var need := 18; var wrong := 0; const DO := ["talk", "paper plane", "phone", "asleep"]; var planes := []
	func view() -> void: look(Vector3(0, 2.25, 2.5), Vector3(0, .72, -1.15), 4.7, 2.7)
	func build() -> void:
		exam = o.get("who", "") == "exam"
		ground(Color("b89468"), 0.0, Vector2(12, 11), -1.5)
		wall(Color("e8e4d0"), -4.4, 5.0, Color("7fa8b8"))
		var l := 0
		for r in 3:
			for c in 4:
				var p := Vector3(-1.95 + c * 1.3, 0, .25 - r * 1.25)
				bit("pupil", p + Vector3(0, 0, .12), 0.0, 1.0)
				var lk := Look.fresh(R).duplicate(true)
				lk.hat = 0
				lk.bag = ""
				var h := who(lk, p + Vector3(0, .0, -.42), "sit", PI)
				kids.append({h = h, p = p, st = 0, t = 0.0, mark = _mark(p + Vector3(0, 1.62, -.35))})
				l += 1
		var m := MK.new(); m.box(Vector3(0, 1.72, -4.3), Vector3(3.6, 1.0, .06), Color("2a4a3a")); m.box(Vector3(0, 1.20, -4.26), Vector3(3.7, .05, .12), Color("c89a62")); put(m); words("SILENCE\nTWO HOURS" if exam else "EVENING CLASS\nWHAT IS WIND?", Vector3(0, 1.74, -4.25), .30, Color("eef4ee"))
	func _mark(p: Vector3) -> Label3D: var l := words("", p, .17, GOLD); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; return l
	func start() -> void: need = 18 + level * 3; total = need
	func _act(k: Dictionary) -> void:
		k.st = 1 + R.randi() % 3; k.t = 0.0; var h: Human = k.h
		match k.st:
			1:
				h.play("sit_talk", 1.3, true)
				h.talk(6.0)
				h.rotation.y = PI + (.9 if R.randf() < .5 else -.9)
				k.mark.text = "BLAH"
			2:
				h.express("joy")
				k.mark.text = "HEE"
				h.rotation.y = PI + R.randf_range(-.5, .5)
				if exam:
					k.mark.text = "PSST"
					h.rotation.y = PI + (.8 if R.randf() < .5 else -.8)
			3:
				h.express("sad")
				k.mark.text = "zzz" if not exam else "..?"
				h.rotation.x = -.30
		if R.randf() < .25:
			k.st = 9
			k.mark.text = "?"
			h.rotation = Vector3(0, PI, 0)
			h.play("sit")
			h.express("rest") # only has a question
	func _calm(k: Dictionary) -> void: k.st = 0; k.mark.text = ""; k.h.rotation = Vector3(0, PI, 0); k.h.play("sit"); k.h.express("rest")
	func tick(d: float) -> void:
		if not ready_ or ended:
			return
		nxt -= d
		if nxt <= 0.0:
			nxt = maxf(.55, 1.55 - level * .1 - (limit - left_) * .018)
			var l := kids.filter(func(q): return q.st == 0)
			if not l.is_empty():
				_act(l.pick_random())
		var up := 0
		for k in kids:
			if k.st in [1, 2, 3]:
				up += 1
				k.t += d
				k.mark.scale = Vector3.ONE * (1.0 + .15 * sin(t * 9.0))
				k.mark.modulate = UI.CORAL if k.t > 2.0 else GOLD
			elif k.st == 9:
				k.t += d
				k.mark.modulate = Color("7ae0ff")
				if k.t > 3.0:
					_calm(k)
		noise = clampf(noise + (up * .045 - .07) * d, 0.0, 1.0)
		if fmod(t, 2.1) < d and up > 2:
			Au.play("titter", 1.5, -14 + up * 2)
		if noise >= 1.0:
			no_("RIOT", size * Vector2(.5, .4))
			finish(good / maxf(total, 1) * .6)
	func tap(p: Vector2, _i: int) -> void:
		var bst := {}
		var bd := 88.0
		for k in kids:
			var d := at(k.h.position + Vector3(0, 1.05, 0)).distance_to(p)
			if d < bd:
				bd = d
				bst = k
		if bst.is_empty():
			return
		if bst.st in [1, 2, 3]:
			caught += 1
			yes_(["OI", "EYES FRONT", "I SAW THAT", "GIVE IT HERE", "MORNING"].pick_random() if not exam else ["OWN PAPER", "FACE FRONT", "I SAW THAT"].pick_random(), at(bst.h.position + Vector3(0, 1.5, 0)))
			noise = maxf(0.0, noise - .05)
			_calm(bst)
		elif bst.st == 9:
			no_("THAT WAS A QUESTION", at(bst.h.position + Vector3(0, 1.5, 0)), 1.0)
			noise += .05
			_calm(bst)
		else:
			noise += .03
			no_("WHAT? I WASN'T!", at(bst.h.position + Vector3(0, 1.5, 0)), .5)
	func timeup() -> void: total = maxf(need * .75, caught + kids.filter(func(k): return k.st in [1, 2, 3]).size() + 2.0); finish(clampf(good / total - noise * .15 + .05, 0.0, 1.0))
	func draw_(_c: Control) -> void: var r := Rect2(size.x - UI.margin() - 250, 66, 250, 22); UI.slab(hud, r, UI.INK, 7); UI.slab(hud, Rect2(r.position + Vector2(3, 3), Vector2(244 * noise, 16)), Color("7ae07a").lerp(UI.CORAL, noise), 5); tx("NOISE", r.position + Vector2(-84, 20), 24)
	func note_() -> String: return "%d CAUGHT" % caught
	func bot(_d: float) -> void:
		ready_ = true
		for k in kids:
			if k.st in [1, 2, 3] and k.t > .3:
				tap(at(k.h.position + Vector3(0, 1.05, 0)), 0)
				return
