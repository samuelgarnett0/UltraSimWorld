class_name Yard
extends RefCounted
## Heavy things, oily things and things with nuts on: the quay, the harbour, the garage and the repair bench. And the needle and the scissors, which are only small tools.

## ------------------------------------------------------------ let go, and keep the pile straight
class Stack extends Job:
	var pile := []; var cur: Node3D; var cx := 0.0; var cw := .62; var n_ := 0; var need := 12; var dir := 1.0; var fall := false; var topy := .10; var hook: Node3D; var bits_ := []; var camy := 0.0; var phase_ := 0.0; var row := 0; const H := .22
	func view() -> void: look(Vector3(0, .95 + camy, 3.0), Vector3(0, .62 + camy, 0), 2.7, 1.9)
	func build() -> void:
		var inside: bool = o.get("who", "") == "stock"; wall(Color("c8d0d4") if inside else Color("8fc4de"), -3.0 if inside else -7.0, 9.0 if not inside else 5.0); ground(Color("8a929a") if not inside else Color("a4aab2"), -.155, Vector2(16, 12))
		if inside:
			for x: float in [-1.9, 1.9]:
				bit("shelf_t", Vector3(x, -.155, -1.4), 0.0, 1.0)
				bit("boxstack", Vector3(x * .72, 0, -1.9), 0.0, 1.0)
		else:
			var m := MK.new()
			m.box(Vector3(0, .35, -6.0), Vector3(20, .7, 1.0), Color("2f6a8a"))
			for i in 6:
				m.box(Vector3(-4.2 + i * 1.7, 1.0 + (i % 3) * .2, -4.6), Vector3(1.55, 1.3 + (i % 3) * .4, 1.2), Color(["c8503c", "2f6fa8", "d8a03c", "3f8f6a"][i % 4]))
			m.box(Vector3(0, .05, 1.4), Vector3(16, .12, .2), Color("e8b83c"))
			put(m, Vector3.ZERO, .008)
		var pl := MK.new()
		for i in 3:
			pl.box(Vector3((i - 1) * .50, -.085, 0), Vector3(.10, .09, .62), Color("8a6440"))
		for i in 5:
			pl.box(Vector3(0, -.022, -.26 + i * .13), Vector3(1.16, .024, .10), Color("b88a58").darkened((i % 2) * .08))
			pl.box(Vector3(0, -.142, -.26 + i * .13), Vector3(1.16, .020, .08), Color("a07a4c"))
		put(pl, Vector3.ZERO, .005); hook = Node3D.new(); vp.add_child(hook); var h := MK.new(); h.cyl(Vector3(0, .0, 0), Vector3(0, 4.0, 0), .012, .012, 6, Color("2a303a")); h.box(Vector3(0, .04, 0), Vector3(.30, .05, .05), Color("e8b83c")); put(h, Vector3.ZERO, .005, hook)
	func start() -> void: need = 10 + level; total = need; _next()
	func _box(w_: float, p: Vector3, c: int) -> Node3D:
		var n := Node3D.new()
		n.position = p
		vp.add_child(n)
		var m := MK.new()
		var col := Color(["c89a62", "b8875a", "d0a878"][c % 3])
		m.box(Vector3(0, H * .5, 0), Vector3(w_, H, .46), col)
		for z in 3:
			m.box(Vector3(0, H * (.2 + z * .3), .235), Vector3(w_ - .02, .018, .008), col.darkened(.25))
		m.box(Vector3(-w_ * .5 + .025, H * .5, .237), Vector3(.03, H, .01), col.darkened(.12)); m.box(Vector3(w_ * .5 - .025, H * .5, .237), Vector3(.03, H, .01), col.darkened(.12)); put(m, Vector3.ZERO, .006, n)
		if w_ > .30:
			var l := words(["TINS", "FRAGILE", "ROPE", "THIS WAY UP", "TEA", "CRABS", "BERNIE'S"][c % 7], Vector3(0, H * .5, .246), .075, Color("3a2a1c"), Vector3.ZERO, n)
			l.outline_size = 0
			fit(l, w_ * .8)
		return n
	func _next() -> void:
		if n_ >= need:
			finish()
			return
		n_ += 1; phase_ = 0.0 if n_ % 2 else PI; cur = _box(cw, Vector3(0, topy + .55, 0), n_); fall = false
	func tick(d: float) -> void:
		camy = lerpf(camy, maxf(0.0, topy - .75), d * 3.0); view()
		if cur and not fall:
			phase_ += d * (1.35 + n_ * .075 + level * .1)
			cur.position.x = sin(phase_ + PI * .5) * 1.05
			cur.rotation.z = cos(phase_ + PI * .5) * .06
		elif cur:
			cur.rotation.z = lerpf(cur.rotation.z, 0.0, d * 14.0)
			cur.position.y -= d * 4.2
			if cur.position.y <= topy:
				_land()
		if cur:
			hook.position = hook.position.lerp(Vector3(cur.position.x if not fall else hook.position.x, topy + .55 + H if not fall else topy + 1.0, 0), 1.0 - exp(-d * 25.0))
		for b_ in bits_:
			b_.v += Vector3(0, -7.0, 0) * d
			b_.n.position += b_.v * d
			b_.n.rotation.z += b_.s * d
		for b_ in bits_.duplicate():
			if b_.n.position.y < -1.0:
				b_.n.queue_free()
				bits_.erase(b_)
	func _land() -> void:
		var off: float = cur.position.x - cx; var over_ := absf(off); cur.position.y = topy; Au.play("thud", 1.0 - minf(.3, cw * .3), -1)
		if over_ >= cw * .92:
			bits_.append({n = cur, v = Vector3(signf(off) * 1.2, .5, .6), s = -signf(off) * 3.0})
			cur = null
			no_("OVER THE SIDE")
			await get_tree().create_timer(.5 if UI.auto.is_empty() else .01).timeout
			if not ended and not gone:
				_next()
		else:
			var m := 1.0 if over_ < .03 else (.85 if over_ < .08 else .6)
			if over_ < .03:
				cur.position.x = cx
				pop("DEAD ON", at(cur.position + Vector3(0, .3, .2)), Color("6af0d8"))
				Au.play("ok", 1.0 + row * .05, -4)
				row += 1
				cw = minf(.62, cw + .03)
			else:
				row = 0; var nw := cw - over_; var mid := cx + off * .5; var w_ := over_; var px := mid + signf(off) * (nw * .5 + w_ * .5); cur.queue_free(); cur = _box(nw, Vector3(mid, topy, 0), n_); var b_ := _box(w_, Vector3(px, topy, 0), n_ + 1); bits_.append({n = b_, v = Vector3(signf(off) * .9, .2, .4), s = -signf(off) * 2.0}); cx = mid; cw = maxf(nw, .16); Au.play("wood", .8, -6)
			good += m; topy += H; pile.append(cur); cur = null; _next()
	func tap(_p: Vector2, _i: int) -> void:
		if cur and not fall:
			fall = true
			Au.play("clank", 1.1, -8)
	func note_() -> String: return "%d OF %d" % [pile.size(), need]
	func bot(_d: float) -> void:
		ready_ = true
		if cur and not fall and absf(cur.position.x - cx) < .035:
			tap(Vector2.ZERO, 0)

## ------------------------------------------------------------ forty tonnes on a string
class Crane extends Job:
	var x := -2.2; var want := -2.2; var v := 0.0; var a := 0.0; var av := 0.0; var drop_ := 0.0; var ph := 0; var load_: Node3D; var trolley_: Node3D; var rope: MeshInstance3D; var n_ := 0; var need := 5; var slots := []; var goal := 0.0; var mark_: Node3D; var gust := 0.0; var wind := 0.0; var ship: Node3D; const TOP := 3.5
	func view() -> void: look(Vector3(0, 2.0, 8.4), Vector3(0, 1.55, 0), 8.2, 4.1)
	func build() -> void:
		wall(Color("8fc4de"), -9.0, 16.0)
		var m := MK.new()
		m.box(Vector3(0, -.55, -2), Vector3(26, .3, 12), Color("2f7a9a"))
		m.box(Vector3(-4.1, -.1, 0), Vector3(4.2, .9, 3.4), Color("9aa0a6"))
		m.box(Vector3(-2.04, .33, 0), Vector3(.12, .06, 3.4), Color("e8b83c"))
		for i in 5:
			m.box(Vector3(-12 + i * 6, .3, -7.5), Vector3(5, .9 + (i % 2) * .7, 1), Color("5f8a8a"))
		m.box(Vector3(0, TOP + .12, -.3), Vector3(9.4, .16, .2), Color("e8a83c"))
		for i in 24:
			m.cyl(Vector3(-4.6 + i * .4, TOP + .12, -.3), Vector3(-4.4 + i * .4, TOP + .42, -.3), .02, .02, 5, Color("c88a2c"))
		m.box(Vector3(0, TOP + .44, -.3), Vector3(9.4, .06, .08), Color("e8a83c"))
		m.box(Vector3(-3.6, 1.9, -.5), Vector3(.22, 3.4, .22), Color("e8a83c"))
		put(m, Vector3.ZERO, .012)
		ship = Node3D.new(); vp.add_child(ship); var s := MK.new(); s.box(Vector3(1.4, -.05, 0), Vector3(5.0, .8, 1.7), Color("7a2a34"), Vector2(.94, .9)); s.box(Vector3(1.4, .37, 0), Vector3(5.1, .06, 1.75), Color("e9eef2")); s.box(Vector3(3.3, .95, 0), Vector3(.95, 1.1, 1.3), Color("fbf8ee")); s.box(Vector3(3.3, 1.25, .66), Vector3(.75, .25, .02), Color("23303a")); s.cyl(Vector3(3.4, 1.5, 0), Vector3(3.4, 1.95, 0), .16, .14, 14, Color("c8503c")); put(s, Vector3.ZERO, .010, ship); words("BERNICE II", Vector3(1.0, -.05, .86), .26, CREAM, Vector3.ZERO, ship)
		for i in 5:
			slots.append(-.55 + i * .68)
		trolley_ = Node3D.new(); vp.add_child(trolley_); var q := MK.new(); q.box(Vector3.ZERO, Vector3(.5, .14, .4), Color("23303a")); put(q, Vector3.ZERO, .008, trolley_); rope = glow(Vector3(.022, 1, .022), Vector3.ZERO, Color("23262e")); mark_ = Node3D.new(); vp.add_child(mark_); var k := MK.new(); k.cyl(Vector3(0, .0, 0), Vector3(0, .30, 0), .002, .12, 4, UI.ACID); put(k, Vector3.ZERO, .006, mark_)
	func extra() -> void: b("low", "LOWER", 0, _low, UI.CORAL, 230.0)
	func start() -> void: need = 5; total = need; n_ = 0; _next()
	func _next() -> void:
		if n_ >= need:
			finish()
			return
		goal = slots[[2, 0, 4, 1, 3][n_]]
		n_ += 1
		load_ = Node3D.new()
		vp.add_child(load_)
		var m := MK.new()
		var c := Color(["c8503c", "2f6fa8", "d8a03c", "3f8f6a", "8a5fb0"][n_ - 1])
		m.box(Vector3(0, -.24, 0), Vector3(.62, .46, .9), c)
		for i in 7:
			m.box(Vector3(-.26 + i * .087, -.24, .455), Vector3(.022, .42, .02), c.darkened(.18))
		m.box(Vector3(0, .0, 0), Vector3(.66, .04, .94), c.darkened(.3))
		put(m, Vector3.ZERO, .008, load_)
		x = -2.9
		want = x
		v = 0.0
		a = .18
		av = 0.0
		drop_ = 0.0
		ph = 0
	func _len() -> float: return 1.15 + drop_
	func tip() -> Vector3: return Vector3(x + sin(a) * _len(), TOP - cos(a) * _len(), 0)
	func tick(d: float) -> void:
		ship.position.y = sin(t * .9) * .05
		if load_ == null:
			return
		if ready_:
			gust -= d
			if gust <= 0.0:
				gust = R.randf_range(1.2, 2.8)
				wind = R.randf_range(-.5, .5) * (.5 + level * .25)
		var nv := clampf((want - x) * 2.2, -1.9, 1.9); var acc := clampf((nv - v) / maxf(d, .001), -3.4, 3.4); v += acc * d; x = clampf(x + v * d, -3.4, 3.6); av += (-9.8 / _len() * sin(a) * .45 - acc * cos(a) / _len() * .55 + wind * .35 - av * .30) * d; a = clampf(a + av * d, -.8, .8)
		if ph == 1:
			drop_ += d * 1.25
			if tip().y - .48 <= .42 + ship.position.y:
				var e := absf(tip().x - goal); ph = 2; var m := 1.0 if e < .09 else (.75 if e < .18 else (.35 if e < .32 else 0.0)); good += m; Au.play("slam" if m > 0.0 else "splash", .8, -2); pop("SWEET AS A NUT" if m == 1.0 else ("NEAR ENOUGH" if m == .75 else ("BERNIE'S WINCING" if m > 0.0 else "THAT'S GOING ON THE FORM")), at(tip()), Color("6af0d8") if m > .5 else Color("ff6a5a")); cam.v_offset = .05; var q := load_; load_ = null
				if m > 0.0:
					q.reparent(ship)
					create_tween().tween_property(q, "position", Vector3(goal if m > .5 else q.position.x, .88, 0), .15)
					q.rotation.z = 0.0
				else:
					create_tween().tween_property(q, "position:y", -2.0, .8)
				await get_tree().create_timer(.9 if UI.auto.is_empty() else .01).timeout
				if gone or ended:
					return
				cam.v_offset = 0.0; _next(); return
		trolley_.position = Vector3(x, TOP, 0); var p := tip(); load_.position = p; load_.rotation.z = a * .6; rope.position = (Vector3(x, TOP, 0) + p) * .5; rope.scale = Vector3(1, _len(), 1); rope.rotation.z = a; mark_.position = Vector3(goal, .48 + .08 * sin(t * 6.0) + ship.position.y, .2)
	func _low() -> void:
		ready_ = true
		if ph == 0 and load_:
			ph = 1
			Au.play("whirr", .7, -4)
	func tap(p: Vector2, _i: int) -> void: drag(p, Vector2.ZERO, 0)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if ph == 0:
			want = clampf(ray_z(p, 0.0).x, -3.4, 3.6)
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		want = goal
		if ph == 0 and load_ and absf(x - goal) < .05 and absf(a) < .05 and absf(av) < .08 and absf(v) < .05:
			_low()

## ------------------------------------------------------------ boats into berths, or cars into bays: draw each one its way in
class Routes extends Job:
	var craft := []; var bays := []; var pen := -1; var n_ := 0; var need := 9; var nxt := 0.0; var cars := false; var dots_ := []; const HX := 3.1; const HZ := 1.75
	func view() -> void: look(Vector3(0, 5.4, 2.7), Vector3(0, 0, .05), 6.9, 4.1)
	func build() -> void:
		cars = o.get("who", "") == "cars"; var m := MK.new()
		if cars:
			ground(Color("5a5f68"), 0.0, Vector2(16, 12))
			for i in 4:
				m.box(Vector3(-2.4 + i * 1.6 - .8, .004, -1.55), Vector3(.05, .008, 1.1), Color("f4f6f8"))
			m.box(Vector3(4.0 - .8, .004, -1.55), Vector3(.05, .008, 1.1), Color("f4f6f8"))
			m.box(Vector3(0, .05, -2.3), Vector3(16, .2, .3), Color("9aa0a6"))
			m.box(Vector3(0, .2, -3.4), Vector3(16, .4, 1.9), Color("5f8f4a"))
		else:
			ground(Color("2f86a8"), 0.0, Vector2(16, 12))
			m.box(Vector3(0, .12, -2.5), Vector3(16, .5, 1.1), Color("a8a29a"))
			m.box(Vector3(0, .38, -1.99), Vector3(16, .06, .10), Color("e9eef2"))
			for i in 5:
				m.box(Vector3(-3.2 + i * 1.6, .10, -1.5), Vector3(.14, .16, 1.0), Color("9a6a42"))
				for z in 2:
					m.cyl(Vector3(-3.2 + i * 1.6, -.1, -1.8 + z * .7), Vector3(-3.2 + i * 1.6, .34, -1.8 + z * .7), .05, .05, 8, Color("6a4630"))
			for i in 46:
				var w := Vector3(R.randf_range(-4.6, 4.6), .006, R.randf_range(-.8, 2.4))
				m.box(w, Vector3(R.randf_range(.18, .42), .006, .025), Color("7cc0d4") if i % 3 else Color("bfe6ee"))
			for i in 2:
				var e := -1.0 if i == 0 else 1.0
				m.box(Vector3(e * 4.25, .10, .5), Vector3(.9, .30, 4.2), Color("8f8a84"))
				for z in 4:
					m.cyl(Vector3(e * 3.9, .24, -1.0 + z * .9), Vector3(e * 3.9, .40, -1.0 + z * .9), .05, .06, 10, Color("2b303a"))
		put(m, Vector3.ZERO, .010); var cs := [Color("e8503c"), Color("f0c83c"), Color("3fb06a"), Color("8a5fd0")]
		for i in 4:
			var p := Vector3(-2.4 + i * 1.6, 0, -1.45)
			var q := MK.new()
			q.box(Vector3(0, .012, 0), Vector3(1.15, .012, .95), cs[i].darkened(.1))
			put(q, p, .0)
			words(["A", "B", "C", "D"][i], p + Vector3(0, .03, .02), .5, CREAM, Vector3(-PI * .5, 0, 0))
			bays.append([p, cs[i]])
		for i in 130:
			var d := glow(Vector3(.07, .02, .07), Vector3(0, -2, 0), CREAM)
			dots_.append(d)
	func start() -> void: need = 9 + level; total = need
	func _craft(i: int) -> Node3D:
		var n := Node3D.new(); vp.add_child(n); var c: Color = bays[i][1]
		if cars:
			var q := Turn.build("car:%s:%s" % [["hatch", "city", "estate", "saloon"].pick_random(), c.to_html(false)])
			q.scale = Vector3.ONE * .20
			n.add_child(q)
			return n
		var m := MK.new(); m.box(Vector3(0, .06, .0), Vector3(.30, .14, .56), c, Vector2(1.12, 1.06)); m.box(Vector3(0, .06, -.36), Vector3(.20, .13, .18), c, Vector2(.9, .6)); m.box(Vector3(0, .135, 0), Vector3(.26, .012, .56), Color("d8b88a")); m.box(Vector3(0, .21, .10), Vector3(.20, .15, .22), Color("fbf8ee")); m.box(Vector3(0, .24, -.012), Vector3(.17, .07, .01), Color("23303a")); m.cyl(Vector3(0, .28, .12), Vector3(0, .48, .12), .012, .008, 6, Color("6a4630")); put(m, Vector3.ZERO, .006, n); return n
	func tick(d: float) -> void:
		if ready_ and not ended:
			nxt -= d
			if nxt <= 0.0 and n_ < need:
				nxt = maxf(3.4, 6.2 - level * .5 - n_ * .2)
				n_ += 1
				_spawn()
			for c in craft.duplicate():
				if c.out:
					c.fade -= d
					c.n.scale = Vector3.ONE * maxf(.01, c.fade / .5)
					if c.fade <= 0.0:
						craft.erase(c)
						c.n.queue_free()
						continue
				if c.out:
					continue
				c.wait = maxf(0.0, c.wait - d)
				var p: Vector3 = c.n.position
				var to: Vector3 = p + c.dir * .4
				if not c.path.is_empty():
					to = c.path[0]
					if p.distance_to(to) < .10:
						c.path.pop_front()
				var dr: Vector3 = to - p
				dr.y = 0
				if dr.length() > .01:
					c.dir = c.dir.slerp(dr.normalized(), minf(1.0, d * 5.0)).normalized()
				if c.wait <= 0.0:
					c.n.position += c.dir * d * (.52 + level * .05)
					c.n.position.y = .0 if cars else sin(t * 2.0 + c.s) * .015
					c.n.rotation.y = atan2(-c.dir.x, -c.dir.z)
				if c.path.is_empty():
					if absf(p.x) > HX + .25:
						c.dir.x = -signf(p.x) * absf(c.dir.x) if c.dir.x * p.x > 0 else c.dir.x
					if p.z > HZ + .2 and c.dir.z > 0:
						c.dir.z *= -1
					if p.z < -.6 and c.dir.z < 0:
						c.dir.z *= -1
				for i in 4:
					if p.distance_to(bays[i][0]) < .42:
						c.out = true
						c.fade = .5
						if i == c.k:
							yes_("IN", at(p))
							Au.play("bell" if false else ("horn" if cars else "ding"), 1.3, -8)
						else:
							no_("WRONG " + ("BAY" if cars else "BERTH"), at(p))
				if c.out:
					if pen >= 0 and craft[mini(pen, craft.size() - 1)] == c:
						pen = -1
					continue
				for e in craft:
					if e != c and not e.out and not c.out and p.distance_to(e.n.position) < .34:
						c.out = true
						e.out = true
						c.fade = .5
						e.fade = .5
						no_("CRUNCH", at(p))
						Au.play("crash", 1.0, -4)
						cam.v_offset = .05
			cam.v_offset = lerpf(cam.v_offset, 0.0, d * 6.0)
			if n_ >= need and craft.is_empty():
				finish()
		var di := 0
		for c in craft:
			if not c.out:
				for i in range(0, c.path.size(), 2):
					if di < dots_.size():
						dots_[di].position = c.path[i] + Vector3(0, .03, 0)
						di += 1
		for i in range(di, dots_.size()):
			dots_[i].position.y = -2.0
	func _spawn() -> void:
		var k := R.randi() % 4; var n := _craft(k); var s := R.randi() % 3; var p: Vector3 = [Vector3(-HX - .5, 0, R.randf_range(.4, 1.5)), Vector3(HX + .5, 0, R.randf_range(.4, 1.5)), Vector3(R.randf_range(-2.4, 2.4), 0, HZ + .5)][s]
		var room := -1.0
		for tr in 12: # comes in wherever there's most water
			var q: Vector3 = [Vector3(-HX - .5, 0, R.randf_range(.2, 1.7)), Vector3(HX + .5, 0, R.randf_range(.2, 1.7)), Vector3(R.randf_range(-2.4, 2.4), 0, HZ + .5)][tr % 3]
			var near := 3.0
			for e in craft:
				for z: Vector3 in [e.n.position, e.n.position + e.dir * .8] + e.path:
					near = minf(near, z.distance_to(q))
			if near + R.randf() * .4 > room:
				room = near + R.randf() * .4
				p = q
		var dr := (Vector3(R.randf_range(-.8, .8), 0, .3) - p).normalized(); n.position = p; craft.append({n = n, k = k, path = [], dir = dr, out = false, fade = 0.0, s = R.randf() * 9.0, wait = 0.0}); n.rotation.y = atan2(-dr.x, -dr.z); Au.play("horn", 1.6 if cars else .6, -14)
	func tap(p: Vector2, _i: int) -> void:
		pen = -1
		var bd := 80.0
		for i in craft.size():
			if not craft[i].out:
				var d := at(craft[i].n.position + Vector3(0, .1, 0)).distance_to(p)
				if d < bd:
					bd = d
					pen = i
		if pen >= 0:
			craft[pen].path = []
			Au.play("tick", 1.0, -4)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if pen < 0 or pen >= craft.size() or craft[pen].out:
			return
		var g := ray(p, 0.0); g.y = 0; var l: Array = craft[pen].path; var f: Vector3 = l[-1] if not l.is_empty() else craft[pen].n.position; var n := 0
		while f.distance_to(g) > .08 and n < 30 and l.size() < 90:
			f = f.move_toward(g, .08)
			l.append(f)
			n += 1
	func lift(_p: Vector2, _i: int) -> void: pen = -1
	func note_() -> String: return "%d STILL TO COME" % (need - n_)
	func _meets(c: Dictionary) -> bool: ## would a straight run in now meet anybody?
		var v := .52 + level * .05
		var to: Vector3 = bays[c.k][0]
		if craft.any(func(e): return e != c and not e.out and not e.path.is_empty() and e.n.position.distance_to(to) > .9):
			return c.n.position.z > -.2
		for e in craft:
			if e == c or e.out:
				continue
			for i in 24:
				var u := i * .25 * v
				var q: Vector3 = e.n.position + e.dir * u
				if not e.path.is_empty():
					q = e.path[mini(e.path.size() - 1, int(u / .08))]
				if c.n.position.move_toward(to, u).distance_to(q) < .55:
					return true
		return false
	func bot(_d: float) -> void:
		ready_ = true
		for i in craft.size():
			var c: Dictionary = craft[i]
			if c.out or not c.path.is_empty() or c.has("told"):
				continue
			if c.n.position.distance_to(Vector3.ZERO) < 3.2 and _meets(c):
				continue
			c.told = true
			tap(at(c.n.position + Vector3(0, .1, 0)), 0)
			if pen < 0:
				c.erase("told")
				return
			drag(at(Vector3(bays[c.k][0].x, 0, .2)), Vector2.ZERO, 0); drag(at(bays[c.k][0]), Vector2.ZERO, 0); lift(Vector2.ZERO, 0); return

## ------------------------------------------------------------ four nuts and a wheel
class Wheel extends Job:
	var nuts := []; var ph := 0; var n_ := 0; var need := 2; var hub: Node3D; var whl: Node3D; var sp: Node3D; var pick_ := -1; var was_a := 0.0; var car_: Node3D; var busy_ := 0.0; var order := []; var wx := 0.0; const C := Vector3(0, .36, .0)
	func view() -> void: look(Vector3(0, .46, 2.0), Vector3(0, .40, 0), 2.1, 1.06)
	func build() -> void:
		ground(Color("6a7078"), 0.0, Vector2(12, 8)); wall(Color("3a5a6a"), -2.6, 4.0, Color("2a3a48")); bit("toolwall", Vector3(-1.9, 0, -2.3)); bit("drums", Vector3(2.0, 0, -2.0)); sp = Node3D.new(); vp.add_child(sp); var m := MK.new(); m.cyl(Vector3(0, 0, -.02), Vector3(0, 0, .05), .036, .036, 12, Color("c7cfd8")); m.cyl(Vector3(0, 0, .04), Vector3(.28, .0, .06), .016, .018, 10, Color("dfe6ec")); m.cyl(Vector3(.20, 0, .055), Vector3(.34, 0, .063), .026, .026, 10, Color("c8443c")); put(m, Vector3.ZERO, .005, sp); sp.position = Vector3(.8, .3, .5)
	func start() -> void: need = 2; total = need * 9; _next()
	func _wheel(flat: bool) -> Node3D:
		var n := Node3D.new(); vp.add_child(n); var m := MK.new(); var ty := Color("23262c"); var rr := .33; m.cyl(Vector3(0, 0, -.18), Vector3(0, 0, .0), rr, rr, 40, ty); m.cyl(Vector3(0, 0, .0), Vector3(0, 0, .022), rr, rr * .88, 40, ty); m.cyl(Vector3(0, 0, .0225), Vector3(0, 0, .024), rr * .70, rr * .70, 34, Color("5a626c") if flat else Color("c7cfd8"))
		for i in 5:
			var a := i * TAU / 5.0 + .3
			m.box(Vector3.ZERO, Vector3.ONE * .001, ty)
			m.cyl(Vector3(cos(a), sin(a), 0) * .07 + Vector3(0, 0, .03), Vector3(cos(a), sin(a), 0) * rr * .66 + Vector3(0, 0, .024), .034, .026, 8, Color("8a94a0") if flat else Color("eef2f6"))
		m.cyl(Vector3(0, 0, .02), Vector3(0, 0, .045), .165, .155, 28, Color("8a94a0") if flat else Color("eef2f6"))
		for i in 20:
			var a2 := i * TAU / 20.0
			m.box(Vector3(cos(a2) * (rr + .002), sin(a2) * (rr + .002), -.09), Vector3(.03, .03, .15), ty.lightened(.06))
		put(m, Vector3.ZERO, .006, n)
		if flat:
			n.scale = Vector3(1.0, .94, 1.0)
		return n
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		if car_:
			car_.queue_free()
			for q in nuts:
				q.n.queue_free()
		if whl:
			whl.queue_free()
		nuts.clear(); ph = 0; var cn: String = ["hatch", "estate", "van", "saloon"][(n_ + level) % 4]; car_ = Node3D.new(); vp.add_child(car_); var c := Turn.build("car:%s:%s" % [cn, ["c8443c", "2f6fa8", "3f8f6a", "e8c83c"][n_ % 4]]); var L: Dictionary = Car.info[cn]; c.rotation.y = PI * .5; car_.add_child(c); var z1: float = float(L.get("zf", L.L * .31)); car_.position = Vector3(z1 * 1.0, .02, -float(L.W) * .5 - .03); hub = Node3D.new(); vp.add_child(hub); var h := MK.new(); h.cyl(C + Vector3(0, 0, -.16), C + Vector3(0, 0, -.02), .35, .35, 32, Color("15181e")); h.cyl(C + Vector3(0, 0, -.03), C + Vector3(0, 0, .0), .22, .22, 30, Color("8a6a54")); h.cyl(C, C + Vector3(0, 0, .03), .07, .07, 18, Color("5a626c")); put(h, Vector3.ZERO, .004, hub)
		whl = _wheel(true)
		whl.position = C
		for i in 5:
			var a := i * TAU / 5.0 + PI * .5
			var q := Node3D.new()
			q.position = C + Vector3(cos(a), sin(a), 0) * .125 + Vector3(0, 0, .050)
			vp.add_child(q)
			var m := MK.new()
			m.cyl(Vector3.ZERO, Vector3(0, 0, .045), .030, .026, 6, Color("d8b04a"))
			put(m, Vector3.ZERO, .004, q)
			nuts.append({n = q, h = q.position, turn = 0.0, done = false})
		order = [0, 2, 4, 1, 3]
	func _near(p: Vector2) -> int:
		var bst := -1
		var bd := 120.0
		for i in 5:
			if not nuts[i].done:
				var d := at(nuts[i].h).distance_to(p)
				if d < bd:
					bd = d
					bst = i
		return bst
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		if ph in [0, 2]:
			pick_ = _near(p)
			if pick_ < 0:
				return
			was_a = (p - at(nuts[pick_].h)).angle(); Au.play("clank", 1.3, -8)
		elif ph == 1:
			wx = p.x
			pick_ = 9
	var turned := 0.0
	func drag(p: Vector2, r: Vector2, _i: int) -> void:
		if pick_ < 0 or busy_ > 0.0:
			return
		if ph == 1:
			var g := ray_z(p, .2)
			whl.position = Vector3(g.x, maxf(.33, g.y), .22)
			if absf(g.x) > .78:
				_swap()
			return
		if pick_ > 4:
			return
		var q: Dictionary = nuts[pick_]
		var v := p - at(q.h)
		if v.length() < 14.0:
			return
		var a := v.angle()
		var da := wrapf(a - was_a, -PI, PI)
		was_a = a
		if absf(da) > 1.2:
			return
		q.turn += absf(da) * (1.0 - level * .05)
		turned += absf(da)
		sp.rotation.z -= da
		q.n.rotation.z -= da
		if turned > .75:
			turned = 0.0
			Au.play("ratchet" if ph == 2 else "spanner", 1.2, -10)
		if q.turn > 7.0:
			q.done = true; q.turn = 0.0; pick_ = -1; good += .9 if ph == 0 else .9; Au.play("clink" if ph == 0 else "clunk", .8, -2); pop("LOOSE" if ph == 0 else "TIGHT", at(q.h), Color("6af0d8"), 34)
			if ph == 0:
				create_tween().tween_property(q.n, "position", Vector3(-.75 + nuts.find(q) * .07, .03, .45), .25)
			if nuts.all(func(z): return z.done):
				if ph == 0:
					ph = 1
					pop("PULL IT OFF", at(C + Vector3(0, .45, 0)), CREAM)
				else:
					yes_("DONE", at(C + Vector3(0, .45, 0)), 0.0)
					busy_ = .8
					ph = 3
	func _swap() -> void:
		pick_ = -1; busy_ = .7; var old := whl; var s := signf(old.position.x); Au.play("thud"); var tw := create_tween(); tw.tween_property(old, "position:x", s * 3.0, .25); tw.parallel().tween_property(old, "rotation:z", -s * 6.0, .25); tw.tween_callback(old.queue_free); whl = _wheel(false); whl.position = Vector3(-s * 2.4, .36, .25); var t2 := create_tween(); t2.tween_interval(.18); t2.tween_property(whl, "position", C + Vector3(0, 0, .2), .25); t2.parallel().tween_property(whl, "rotation:z", s * 6.0 + .0, .25); t2.tween_property(whl, "position", C, .1); t2.tween_callback(func(): Au.play("clang", .9, -6))
		for i in 5:
			nuts[i].done = false
			nuts[i].turn = 0.0
			var t3 := create_tween()
			t3.tween_interval(.5 + i * .03)
			t3.tween_property(nuts[i].n, "position", nuts[i].h, .15)
		ph = 2
	func lift(_p: Vector2, _i: int) -> void:
		if ph == 1 and whl:
			create_tween().tween_property(whl, "position", C + Vector3(0, 0, .05), .12)
		pick_ = -1
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and ph == 3 and not ended:
				_next()
		var to := Vector3(.85, .30, .5)
		if pick_ >= 0 and pick_ < 5:
			to = nuts[pick_].h + Vector3(0, 0, .03)
		sp.position = sp.position.lerp(to, 1.0 - exp(-d * 18.0))
	func draw_(_c: Control) -> void:
		if busy_ > 0.0 or ended:
			return
		if ph in [0, 2]:
			for q in nuts:
				if not q.done:
					var c := at(q.h)
					hud.draw_arc(c, 26.0, -PI * .5, -PI * .5 + TAU * (q.turn / 7.0), 24, UI.TEAL, 7.0)
					hud.draw_arc(c, 31.0, t * 3.0, t * 3.0 + 1.2, 10, Color(GOLD, .8), 3.0)
		elif ph == 1:
			var c2 := at(C)
			tx(">>>", c2 + Vector2(170 + sin(t * 6.0) * 12, 10), 48, GOLD)
			tx("<<<", c2 + Vector2(-250 - sin(t * 6.0) * 12, 10), 48, GOLD)
	func note_() -> String: return "%s   %d OF %d" % [["NUTS OFF", "WHEEL OFF", "NUTS ON", "NEXT"][ph], mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ > 0.0:
			return
		if ph == 1:
			tap(at(C), 0)
			drag(at(Vector3(.9, .4, .2)), Vector2.ZERO, 0)
			return
		if ph == 3:
			return
		for i in 5:
			if not nuts[i].done:
				_spin(i)
				return
	func _spin(i: int) -> void:
		var c := at(nuts[i].h)
		tap(c + Vector2(16, 0), 0)
		var s := 1
		while pick_ == i and s < 60:
			drag(c + Vector2.from_angle(s * .5) * 30.0, Vector2.ZERO, 0)
			s += 1

## ------------------------------------------------------------ on the bench: screws, a burnt bit, a good bit
class Mend extends Job:
	var ph := 0; var screws := []; var lid: Node3D; var case_: Node3D; var parts := []; var bad := 0; var hunt := false; var pick_ := -1; var was_a := 0.0; var box_ := []; var n_ := 0; var need := 1; var busy_ := 0.0; var dr: Node3D; var turned := 0.0; var smoke := []; var what_ := "telly"; const K := ["fuse", "coil", "chip", "cap", "cell", "cog"]
	func view() -> void: look(Vector3(0, 1.22, .90), Vector3(0, .03, .02), 1.85, 1.06)
	func build() -> void:
		top(Color("8a6a4c"), 3.8, 1.9)
		wall(Color("4a5a5a"), -1.5)
		var m := MK.new()
		m.box(Vector3(0, .004, .03), Vector3(1.06, .008, .86), Color("2f6a5a"))
		for i in 9:
			m.box(Vector3(-.48 + i * .12, .009, .03), Vector3(.003, .001, .84), Color("4f8a7a"))
		put(m)
		prod("toolbox", Vector3(1.05, 0, -.42), .30)
		prod("mug", Vector3(-1.02, 0, -.46), .12)
		dr = Node3D.new()
		vp.add_child(dr)
		var s := MK.new()
		s.cyl(Vector3.ZERO, Vector3(.0, .14, .0), .008, .008, 8, Color("dfe6ec"))
		s.cyl(Vector3(0, .14, 0), Vector3(0, .27, 0), .026, .022, 12, Color("e8503c"))
		put(s, Vector3.ZERO, .004, dr)
		dr.position = Vector3(.62, .02, .32)
		dr.rotation.z = -1.3
		for i in 6:
			var q := SphereMesh.new()
			q.radius = .025
			q.height = .05
			q.radial_segments = 8
			q.rings = 4
			var e := MeshInstance3D.new()
			e.mesh = q
			var mt := Cab.flat(Color(.3, .3, .34, .5)).duplicate()
			mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			e.material_override = mt
			vp.add_child(e)
			e.visible = false
			smoke.append(e)
	func _part(k: String, burnt: bool, p: Vector3, to: Node) -> Node3D:
		var n := Node3D.new(); n.position = p; to.add_child(n); var m := MK.new(); var D := func(c: String) -> Color: return Color("2a2018") if burnt else Color(c)
		match k:
			"fuse":
				m.cyl(Vector3(-.045, .018, 0), Vector3(.045, .018, 0), .016, .016, 12, D.call("dff0f4"))
				for e: float in [-1.0, 1.0]:
					m.cyl(Vector3(e * .034, .018, 0), Vector3(e * .052, .018, 0), .019, .019, 12, Color("c7cfd8"))
			"coil":
				m.cyl(Vector3(0, 0, 0), Vector3(0, .05, 0), .022, .022, 14, Color("3a3f4a"))
				for i in 5:
					m.cyl(Vector3(0, .005 + i * .009, 0), Vector3(0, .011 + i * .009, 0), .036, .036, 16, D.call("d8803c"))
			"chip":
				m.box(Vector3(0, .014, 0), Vector3(.10, .02, .05), D.call("23303a"))
				for i in 5:
					for e: float in [-1.0, 1.0]:
						m.box(Vector3(-.04 + i * .02, .006, e * .031), Vector3(.008, .012, .014), Color("d8dfe6"))
			"cap":
				m.cyl(Vector3.ZERO, Vector3(0, .07, 0), .026, .026, 16, D.call("3f6fd8"))
				m.cyl(Vector3(0, .07, 0), Vector3(0, .072, 0), .022, .022, 16, Color("c7cfd8"))
			"cell":
				m.cyl(Vector3(-.05, .024, 0), Vector3(.045, .024, 0), .024, .024, 14, D.call("e8c83c"))
				m.cyl(Vector3(.045, .024, 0), Vector3(.055, .024, 0), .010, .010, 10, Color("c7cfd8"))
			"cog":
				m.cyl(Vector3(0, .006, 0), Vector3(0, .026, 0), .036, .036, 20, D.call("c89a3c"))
				for i in 10:
					var a := i * TAU / 10.0
					m.box(Vector3(cos(a) * .042, .016, sin(a) * .042), Vector3(.016, .020, .016), D.call("c89a3c"))
		put(m, Vector3.ZERO, .0035, n); return n
	func start() -> void: what_ = o.get("who", ["telly", "radio", "toaster", "lamp"].pick_random()); need = 2; total = need * 6; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		if case_:
			case_.queue_free()
			for q in box_:
				q.n.queue_free()
		ph = 0
		screws.clear()
		parts.clear()
		box_.clear()
		things.clear()
		case_ = Node3D.new()
		vp.add_child(case_)
		var hue := Color(["6a4630", "3a6a8a", "c8443c", "d8c8a0"][(n_ + what_.length()) % 4])
		var m := MK.new()
		for e: float in [-1.0, 1.0]:
			m.box(Vector3(e * .41, .05, 0), Vector3(.03, .10, .58), hue)
			m.box(Vector3(0, .05, e * .28), Vector3(.82, .10, .03), hue)
		m.box(Vector3(0, .012, 0), Vector3(.80, .012, .55), Color("2f7a52"))
		for i in 11:
			m.box(Vector3(-.35 + i * .07, .0185, R.randf_range(-.2, .2)), Vector3(.005, .001, R.randf_range(.1, .4)), Color("8ad0a0"))
			m.box(Vector3(R.randf_range(-.2, .2), .0185, -.24 + i * .047), Vector3(R.randf_range(.1, .6), .001, .005), Color("8ad0a0"))
		put(m, Vector3.ZERO, .005, case_)
		var ks := K.duplicate()
		ks.shuffle()
		bad = R.randi() % 6
		for i in 6:
			var p := Vector3(-.25 + (i % 3) * .25, .018, -.12 + (i / 3) * .25)
			parts.append({n = _part(ks[i], i == bad, p, case_), k = ks[i], p = p, out = false})
		lid = Node3D.new()
		lid.position = Vector3(0, .106, 0)
		case_.add_child(lid)
		var l := MK.new()
		l.box(Vector3.ZERO, Vector3(.86, .018, .60), hue.lightened(.12))
		for i in 7:
			l.box(Vector3(-.18 + i * .06, .011, .0), Vector3(.022, .006, .26), hue.darkened(.35))
		put(l, Vector3.ZERO, .005, lid)
		write(["DO NOT OPEN", "NO USER PARTS INSIDE", "WARRANTY VOID"].pick_random(), lid, Vector3(0, .010, -.22), .040, Color("fff6e4"))
		for i in 4:
			var p := Vector3((-1 if i % 2 == 0 else 1) * .385, .118, (-1 if i < 2 else 1) * .255)
			var s := Node3D.new()
			s.position = p
			vp.add_child(s)
			var q := MK.new()
			q.cyl(Vector3.ZERO, Vector3(0, .012, 0), .026, .024, 16, Color("dfe6ec"))
			q.box(Vector3(0, .0125, 0), Vector3(.036, .002, .007), Color("3a3f4a"))
			q.box(Vector3(0, .0125, 0), Vector3(.007, .002, .036), Color("3a3f4a"))
			put(q, Vector3.ZERO, .003, s)
			screws.append({n = s, h = p, turn = 0.0, done = false})
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		if ph in [0, 3]:
			pick_ = -1
			var bd := 110.0
			for i in 4:
				if not screws[i].done:
					var d := at(screws[i].h).distance_to(p)
					if d < bd:
						bd = d
						pick_ = i
			if pick_ >= 0:
				was_a = (p - at(screws[pick_].h)).angle()
		elif ph == 1:
			for i in 6:
				if at(parts[i].p).distance_to(p) < 62.0:
					if i != bad:
						no_("THAT ONE'S FINE", p, .5)
						return
					yes_("TOASTED", p); ph = 2; var n: Node3D = parts[i].n; var tw := create_tween(); tw.tween_property(n, "position", Vector3(-.85, .02, .35), .25); tw.parallel().tween_property(n, "rotation:y", 4.0, .25); _offer(); return
		elif ph == 2:
			grab(p)
			haul(p, .10)
	func _offer() -> void:
		var ks := K.duplicate()
		ks.erase(parts[bad].k)
		ks.shuffle()
		ks = ks.slice(0, 3)
		ks.append(parts[bad].k)
		ks.shuffle()
		for i in 4:
			var n := _part(ks[i], false, Vector3(-.45 + i * .30, .012, .62), vp)
			box_.append(thing(n, .09, {k = ks[i]}))
		var tw := create_tween(); tw.tween_property(cam, "position:z", cam.position.z + .12, .3)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if ph == 2:
			haul(p, .10)
			return
		if pick_ < 0 or busy_ > 0.0 or not ph in [0, 3]:
			return
		var q: Dictionary = screws[pick_]
		var v := p - at(q.h)
		if v.length() < 10.0:
			return
		var a := v.angle()
		var da := wrapf(a - was_a, -PI, PI)
		was_a = a
		if absf(da) > 1.3:
			return
		q.turn += absf(da)
		turned += absf(da)
		q.n.rotation.y -= da
		dr.rotation.y -= da
		if turned > .9:
			turned = 0.0
			Au.play("ratchet", 1.6, -12)
		if ph == 0:
			q.n.position.y = q.h.y + q.turn * .006
		else:
			q.n.position.y = q.h.y + maxf(0.0, 5.0 - q.turn) * .006
		if q.turn > 5.0:
			q.done = true
			pick_ = -1
			good += .5
			Au.play("clink", 1.2, -6)
			if ph == 0:
				create_tween().tween_property(q.n, "position", Vector3(.70 + (screws.find(q) % 2) * .07, .012, -.05 + screws.find(q) * .05), .2)
			if screws.all(func(z): return z.done):
				if ph == 0:
					ph = 1
					busy_ = .4
					Au.play("clank", .9, -4)
					var tw := create_tween()
					tw.tween_property(lid, "position", Vector3(0, .5, -.9), .35)
					tw.parallel().tween_property(lid, "rotation:x", -1.1, .35)
				else:
					yes_("IT WORKS", size * Vector2(.5, .4))
					ph = 4
					busy_ = 1.0
					Au.play("switch")
					Au.play("ding", 1.2, -4)
					for i in 5:
						glow(Vector3(.022, .006, .26), lid.position + Vector3(-.12 + i * .06, .014, 0), Color("ffe48a"), case_)
	func lift(p: Vector2, _i: int) -> void:
		pick_ = -1
		if ph != 2 or carry.is_empty():
			return
		var q := carry; carry = {}; var h: Vector3 = parts[bad].p
		if at(h).distance_to(p) < 95.0:
			if q.k != parts[bad].k:
				no_("WON'T FIT", p, .4)
				q.to = q.home
				return
			q.to = h; q.live = false; yes_("", Vector2.INF); Au.play("switch"); ph = 3; busy_ = .5; var tw := create_tween(); tw.tween_interval(.12); tw.tween_property(lid, "position", Vector3(0, .106, 0), .25); tw.parallel().tween_property(lid, "rotation:x", 0.0, .25); tw.tween_callback(func(): Au.play("clunk")); tw.tween_property(cam, "position:z", cam.position.z - .12, .2)
			for i in 4:
				screws[i].done = false
				screws[i].turn = 0.0
				var t2 := create_tween()
				t2.tween_interval(.3)
				t2.tween_property(screws[i].n, "position", screws[i].h + Vector3(0, .03, 0), .15)
		else:
			q.to = q.home
	func tick(d: float) -> void:
		ease_(d)
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and ph == 4 and not ended:
				_next()
		var on_ := pick_ >= 0 and ph in [0, 3]; var to: Vector3 = screws[pick_].n.position + Vector3(0, .01, 0) if on_ else Vector3(.64, .03, .34); dr.position = dr.position.lerp(to, 1.0 - exp(-d * 18.0)); dr.rotation.z = lerp_angle(dr.rotation.z, 0.0 if on_ else -1.35, d * 14.0)
		for i in smoke.size():
			smoke[i].visible = ph == 1 and busy_ <= 0.0
			var u := fmod(t * .5 + i / 6.0, 1.0)
			if not parts.is_empty():
				smoke[i].position = parts[bad].p + Vector3(sin(t * 2.0 + i) * .02, .05 + u * .22, 0)
				smoke[i].scale = Vector3.ONE * (.3 + u) * (1.0 if level < 3 else .5)
	func draw_(_c: Control) -> void:
		if busy_ <= 0.0 and ph in [0, 3]:
			for q in screws:
				if not q.done:
					var c := at(q.h)
					hud.draw_arc(c, 32.0, -PI * .5, -PI * .5 + TAU * (q.turn / 5.0), 24, UI.TEAL, 7.0)
					hud.draw_arc(c, 38.0, t * 3.0, t * 3.0 + 1.2, 10, Color(GOLD, .8), 3.0)
	func note_() -> String: return ["SCREWS OUT", "WHAT'S BURNT?", "FIND ONE LIKE IT", "SCREWS BACK", "LOVELY"][ph] + "   %d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ > 0.0:
			return
		match ph:
			0, 3:
				for i in 4:
					if not screws[i].done:
						var c := at(screws[i].h)
						tap(c + Vector2(24, 0), 0)
						var s := 1
						while pick_ == i and s < 60:
							drag(c + Vector2.from_angle(s * .5) * 24.0, Vector2.ZERO, 0)
							s += 1
					if not screws[i].done:
						return
			1:
				tap(at(parts[bad].p), 0)
			2:
				for q in box_:
					if q.k == parts[bad].k and q.live:
						tap(at(q.n.position), 0)
						lift(at(parts[bad].p), 0)
						return

## ------------------------------------------------------------ the chain's off
class Chain extends Job:
	var ph := 0; var ang := 0.0; var was_a := 0.0; var on_ := false; var wh: Node3D; var links := []; var slack := 1.0; const A := Vector3(-.42, .0, 0); const B := Vector3(.52, .02, 0); const RA := .20; const RB := .10; var hook := Vector3.ZERO; var turned := 0.0; var slip := 0.0; var n_ := 0
	func view() -> void: look(Vector3(0, .06, 1.9), Vector3(.02, .02, 0), 1.9, .98)
	func build() -> void:
		wall(Color("4f6f7a"), -1.6, 4.0); ground(Color("8a929a"), -.72, Vector2(8, 6)); var m := MK.new(); var fr := Color("c8443c"); m.cyl(A + Vector3(0, 0, -.10), A + Vector3(-.10, .9, -.10), .030, .030, 12, fr); m.cyl(A + Vector3(0, 0, -.10), B + Vector3(0, 0, -.10), .018, .016, 10, fr); m.cyl(B + Vector3(0, 0, -.10), A + Vector3(-.09, .8, -.10), .015, .015, 10, fr); m.cyl(A + Vector3(0, 0, -.10), A + Vector3(-.9, .55, -.10), .032, .030, 12, fr); put(m, Vector3.ZERO, .006)
		var w_ := MK.new()
		for i in 40:
			var a := i * TAU / 40.0
			var a2 := (i + 1) * TAU / 40.0
			w_.cyl(B + Vector3(cos(a), sin(a), 0) * .62 + Vector3(0, 0, -.14), B + Vector3(cos(a2), sin(a2), 0) * .62 + Vector3(0, 0, -.14), .030, .030, 6, Color("23262c"))
		for i in 18:
			var a3 := i * TAU / 18.0
			w_.cyl(B + Vector3(0, 0, -.14), B + Vector3(cos(a3), sin(a3), 0) * .60 + Vector3(0, 0, -.14), .003, .003, 4, Color("c7cfd8"))
		put(w_, Vector3.ZERO, .004); var s := MK.new(); _cog(s, B, RB, 14); put(s, Vector3.ZERO, .004); wh = Node3D.new(); wh.position = A; vp.add_child(wh); var q := MK.new(); _cog(q, Vector3.ZERO, RA, 26); q.cyl(Vector3(0, 0, .03), Vector3(.0, -.34, .05), .022, .018, 10, Color("dfe6ec")); q.box(Vector3(0, -.36, .09), Vector3(.14, .035, .10), Color("23262c")); q.cyl(Vector3(0, 0, .0), Vector3(0, 0, .05), .04, .04, 14, Color("5a626c")); put(q, Vector3.ZERO, .005, wh)
		for i in 74:
			var l := MK.new()
			l.box(Vector3.ZERO, Vector3(.030, .014, .018), Color("8a94a0") if i % 2 else Color("3a3f4a"))
			links.append(put(l, Vector3.ZERO, .002))
	func _cog(m: MK, c: Vector3, r: float, n: int) -> void:
		m.cyl(c + Vector3(0, 0, -.008), c + Vector3(0, 0, .008), r * .93, r * .93, 36, Color("c7cfd8"))
		for i in n:
			var a := i * TAU / n
			m.cyl(c + Vector3(cos(a), sin(a), 0) * r * .88, c + Vector3(cos(a), sin(a), 0) * r * 1.04, .012, .004, 6, Color("c7cfd8"))
		for i in 5:
			var a2 := i * TAU / 5.0
			m.cyl(c + Vector3(cos(a2), sin(a2), 0) * r * .55 + Vector3(0, 0, .0085), c + Vector3(cos(a2), sin(a2), 0) * r * .55 + Vector3(0, 0, .0095), r * .17, r * .17, 12, Color("4a525c"))
	func start() -> void: total = 2; hook = Vector3(-.28, -.50, .05)
	func _loop(k: float) -> Array: ## k 0: hanging off the front; 1: on and round both
		var l := []; var rb := RB + .004; var ra := RA + .004; var up := Vector3(A.x, A.y + ra, 0); var ub := Vector3(B.x, B.y + rb, 0); var dn := Vector3(A.x, A.y - ra, 0); var db := Vector3(B.x, B.y - rb, 0); var pts := []
		for i in 9:
			var a := PI * .5 - i * PI / 8.0
			pts.append(B + Vector3(cos(a), sin(a), 0) * rb)
		if ph == 0:
			pts.append((db + hook) * .5 + Vector3(0, -.10, 0))
			for i in 5:
				var a := -PI * .35 - i * PI * .30 / 4.0 * 2.0
				pts.append(hook + Vector3(cos(a), sin(a), 0) * .07)
			pts.append((ub + hook) * .5 + Vector3(-.06, -.12, 0))
		else:
			for i in 13:
				var a := -PI * .5 - i * PI / 12.0
				var on := float(i) / 12.0 <= k
				pts.append(A + Vector3(cos(a), sin(a), 0) * (ra if on else ra + .05 + .03 * sin(i)))
		pts.append(pts[0])
		var L := 0.0
		for i in pts.size() - 1:
			L += pts[i].distance_to(pts[i + 1])
		var st := L / links.size()
		var acc := 0.0
		var ix := 0
		for i in links.size():
			var s := fposmod(i * st + ang * RA * .5, L)
			acc = 0.0
			ix = 0
			while ix < pts.size() - 2 and acc + pts[ix].distance_to(pts[ix + 1]) < s:
				acc += pts[ix].distance_to(pts[ix + 1])
				ix += 1
			var e: Vector3 = pts[ix]; var f: Vector3 = pts[ix + 1]; l.append([e.lerp(f, clampf((s - acc) / maxf(.0001, e.distance_to(f)), 0, 1)), atan2(f.y - e.y, f.x - e.x)])
		return l
	func tap(p: Vector2, _i: int) -> void: on_ = true; was_a = (p - at(A)).angle()
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if not on_:
			return
		if ph == 0:
			var g := ray_z(p, .05)
			hook = g
			if hook.distance_to(A + Vector3(0, -RA, 0)) < .07:
				ph = 1
				good += 1.0
				Au.play("clink", .9)
				pop("ON THE TEETH. NOW WALK IT ROUND", at(A + Vector3(0, .45, 0)), Color("6af0d8"), 34)
				ang = 0.0
				was_a = (p - at(A)).angle()
			return
		if ph != 1:
			return
		var a := (p - at(A)).angle()
		var da := wrapf(a - was_a, -PI, PI)
		was_a = a
		if absf(da) > 1.2:
			return
		if absf(da) > .30:
			slip += absf(da)
			if slip > 1.6:
				slip = 0.0
				ang = maxf(0.0, ang - 1.2)
				no_("SLOWER", at(A), .08)
		ang += maxf(0.0, da)
		turned += absf(da)
		if turned > .35:
			turned = 0.0
			Au.play("ratchet", 1.3, -12)
		if ang > TAU * 1.05:
			ph = 2
			good += 1.0
			Au.play("clang", 1.5, -4)
			pop("SPINNING LIKE NEW", at(Vector3(0, .5, 0)), Color("6af0d8"), 50)
			await get_tree().create_timer(1.0 if UI.auto.is_empty() else .01).timeout
			finish()
	func lift(_p: Vector2, _i: int) -> void:
		on_ = false
		if ph == 0:
			hook = Vector3(-.28, -.50, .05)
	func tick(d: float) -> void:
		if ph == 2:
			ang += d * 9.0
			if fmod(t, .4) < d:
				Au.play("ratchet", 2.0, -14)
		wh.rotation.z = ang
		var l := _loop(clampf(ang / (TAU * .9), 0.0, 1.0) if ph == 1 else 1.0)
		for i in links.size():
			links[i].position = l[i][0] + Vector3(0, 0, .002)
			links[i].rotation.z = l[i][1]
	func draw_(_c: Control) -> void:
		if ph == 0:
			var c := at(hook)
			hud.draw_arc(c, 46.0 + sin(t * 6.0) * 5.0, 0, TAU, 30, GOLD, 5.0)
			var c2 := at(A + Vector3(0, -RA, 0))
			hud.draw_arc(c2, 26.0, 0, TAU, 24, UI.TEAL, 5.0)
		elif ph == 1:
			hud.draw_arc(at(A), 150.0, t * 2.0, t * 2.0 + 1.6, 20, GOLD, 6.0)
	func note_() -> String: return ["DRAG IT UP TO THE BOTTOM OF THE BIG COG", "ROUND AND ROUND", "DONE"][ph]
	func bot(_d: float) -> void:
		ready_ = true
		if ph == 0:
			tap(at(hook), 0)
			drag(at(A + Vector3(0, -RA, .05)), Vector2.ZERO, 0)
		elif ph == 1:
			on_ = true
			var a := was_a + .2
			drag(at(A) + Vector2.from_angle(a) * 120.0, Vector2.ZERO, 0)

## ------------------------------------------------------------ keep the chalk line under the needle
class Sew extends Job:
	var far := 0.0; var off := 0.0; var go_ := 0.0; var cloth: Node3D; var line_ := []; var st := []; var needle: Node3D; var on_ := false; var errs := 0.0; var n_ := 0; var w_ := 0.0; var nextst := 0.0; var len_ := 5.2; var tug := 0.0
	func view() -> void: look(Vector3(0, .88, .98), Vector3(0, .02, .02), 1.5, .90)
	func build() -> void:
		top(Color("b98a5c"), 3.8, 2.2); wall(Color("e4d4dc"), -1.5); cloth = Node3D.new(); vp.add_child(cloth); var m := MK.new(); m.box(Vector3(.46, .22, -.06), Vector3(.28, .46, .30), Color("2a3a4a")); m.box(Vector3(.10, .42, -.06), Vector3(.60, .13, .22), Color("2a3a4a")); m.box(Vector3(-.16, .34, -.06), Vector3(.13, .24, .20), Color("2a3a4a")); m.cyl(Vector3(.61, .38, -.06), Vector3(.66, .38, -.06), .09, .09, 24, Color("d8b04a")); m.cyl(Vector3(.10, .485, -.06), Vector3(.10, .56, -.06), .026, .022, 14, Color("c8443c")); m.box(Vector3(.12, .01, -.05), Vector3(1.0, .02, .52), Color("c7cfd8")); put(m, Vector3(.16, 0, -.10)); words("DORSET ROSE", Vector3(.30, .42, .02), .055, Color("f0d890"))
		needle = Node3D.new()
		vp.add_child(needle)
		var n := MK.new()
		n.cyl(Vector3.ZERO, Vector3(0, .16, 0), .002, .005, 8, Color("eef2f6"))
		n.cyl(Vector3(0, .13, 0), Vector3(0, .24, 0), .012, .012, 10, Color("8a94a0"))
		put(n, Vector3.ZERO, .002, needle)
		var f := MK.new()
		for e: float in [-1.0, 1.0]:
			f.box(Vector3(e * .018, .034, .01), Vector3(.014, .006, .07), Color("dfe6ec"))
		put(f, Vector3(0, 0, 0), .003)
	func _x(z: float) -> float: return (.12 * sin(z * 1.9 + 1.0) + .07 * sin(z * 4.1 + level)) * (1.0 + level * .12)
	func start() -> void:
		total = 1.0
		var c := Color(["3a5a9a", "7a2f5a", "2f6a5a"].pick_random())
		var m := MK.new()
		m.box(Vector3(0, .024, -len_ * .5 + .2), Vector3(1.1, .006, len_ + 1.4), c)
		for i in 40:
			m.box(Vector3(R.randf_range(-.5, .5), .0275, -R.randf() * len_), Vector3(.05, .0006, .05), c.lightened(.10))
		put(m, Vector3.ZERO, .004, cloth)
		for i in 130:
			var z := i * len_ / 129.0
			var l := glow(Vector3(.011, .002, .026), Vector3(_x(z), .0285, -z), Color("fbf8ee"), cloth)
			l.rotation.y = -atan2(_x(z + .05) - _x(z), .05) * -1.0
			line_.append(l)
			l.visible = i % 2 == 0
	func tap(p: Vector2, _i: int) -> void: on_ = true; w_ = p.x
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: off = clampf(off - (p.x - w_) / size.x * 1.35, -.42, .42) if false else clampf(off + (p.x - w_) / size.x * 1.35, -.42, .42); w_ = p.x
	func lift(_p: Vector2, _i: int) -> void: on_ = false
	func tick(d: float) -> void:
		if ready_ and not ended:
			go_ = lerpf(go_, 1.0 if on_ else .0, d * 5.0); var sp := go_ * (.150 + level * .012); far += sp * d; tug = lerpf(tug, R.randf_range(-1, 1), d * 2.0); off += tug * d * .05 * go_
			nextst -= sp * d
			if nextst <= 0.0 and go_ > .1:
				nextst = .028
				var e := absf(-off - _x(far))
				errs += minf(1.0, e / .05)
				n_ += 1
				var s := glow(Vector3(.006, .003, .020), Vector3(-off, .0295, -far), Color("ffd23c") if e < .03 else (Color("ff9a5a") if e < .06 else Color("ff4a4a")), cloth)
				st.append(s)
				if n_ % 3 == 0:
					Au.play("tick", .7, -10)
			if far >= len_ - .1:
				finish(_mark())
		cloth.position = Vector3(off, 0, far); needle.position = Vector3(0, .030 + .030 * (1.0 + sin(t * 46.0)) * .5 * go_ + (.03 if go_ < .05 else 0.0), 0)
	func _mark() -> float: return clampf(1.12 - errs / maxf(n_, 1) * .75, 0.0, 1.0) * clampf(far / (len_ - .12), 0.0, 1.0)
	func timeup() -> void: finish(_mark())
	func note_() -> String: return "%d%% SEWN. HOLD TO SEW, SLIDE TO STEER" % int(100.0 * far / len_)
	func bot(d: float) -> void: ready_ = true; on_ = true; off = lerpf(off, -_x(far), minf(1.0, d * 12.0))

## ------------------------------------------------------------ down to the line, not past it
class Haircut extends Job:
	var locks := []; var head_: Human; var n_ := 0; var need := 3; var sc: Node3D; var busy_ := 0.0; var snip_ := 0.0; var bits_ := []; var hue := Color.BROWN; var at_ := Vector3.ZERO; var bad_ := 0; var nipped := 0
	func view() -> void: look(Vector3(0, 1.66, -1.30), Vector3(0, 1.50, 0), 1.25, .74)
	func build() -> void:
		var m := MK.new()
		m.box(Vector3(0, 1.5, 2.2), Vector3(8, 4, .1), Color("d8c8a8"))
		m.box(Vector3(0, .55, 2.12), Vector3(8, 1.2, .1), Color("8fb0a0"))
		m.box(Vector3(-1.0, 1.7, 2.1), Vector3(.9, .9, .06), Color("fbf8ee"))
		m.box(Vector3(-1.0, 1.7, 2.06), Vector3(.78, .78, .02), Color("a8d4ea"))
		m.box(Vector3(1.15, 1.9, 2.0), Vector3(1.1, .6, .3), Color("c89a62"))
		put(m, Vector3.ZERO, .006)
		var s2 := MK.new()
		for i in 2:
			var e := -1.0 if i == 0 else 1.0
			s2.cyl(Vector3(0, 0, 0), Vector3(e * .012, .10, 0), .006, .003, 6, Color("eef2f6"))
			s2.cyl(Vector3(0, 0, 0), Vector3(-e * .020, -.06, 0), .005, .005, 6, Color("23262c"))
			s2.cyl(Vector3(-e * .026, -.080, -.004), Vector3(-e * .026, -.080, .004), .020, .020, 12, Color("23262c"))
		sc = Node3D.new(); vp.add_child(sc); put(s2, Vector3.ZERO, .003, sc); sun.rotation_degrees = Vector3(-40, 200, 0)
	func start() -> void: need = 3; total = 0; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		if head_:
			head_.queue_free()
			for q in locks:
				q.n.queue_free()
		locks.clear(); var l := Look.fresh(R).duplicate(true); l.hat = 0; l.merge({hair = 0}, true); hue = Look.hair_of(l); l.hair = 1 if l.sex == 1 else 2; head_ = who(l, Vector3(0, 0, 0), "idle", 0.0); head_.play("sit") if false else null; var cp := MK.new(); cp.cyl(Vector3(0, 1.10, 0), Vector3(0, 1.40, 0), .34, .10, 26, Color(["3f7fa8", "7a2f5a", "2f6a5a"][n_ % 3])); put(cp, Vector3.ZERO, .006, head_)
		await get_tree().process_frame
		if gone:
			return
		var hd := head_.skel.global_transform * head_.skel.get_bone_global_pose(4); var c := hd.origin + Vector3(0, .11, 0); var base := .30 + R.randf() * .06
		for row in 2:
			for i in 13:
				var a := lerpf(-1.18, 1.18, i / 12.0) + row * .09
				if absf(a) < .58 and row == 1:
					continue
				var fr := absf(a) < .58; var top_ := c + Vector3(sin(a) * (.110 + row * .006), .075 if not fr else .085, -cos(a) * (.105 + row * .006)); var ln := R.randf_range(.10, .17) if fr else base + R.randf_range(-.02, .10); var goal := .065 if fr else .17
				if goal >= ln - .02:
					goal = ln - .05
				var n := Node3D.new(); n.position = top_; vp.add_child(n); locks.append({n = n, a = a, l = ln, g = goal, done = false}); _lock(locks[-1]); total += 1.0
		busy_ = 0.0
	func _lock(q: Dictionary) -> void:
		for c in q.n.get_children():
			c.queue_free()
		var m := MK.new()
		var pts := []
		var out := Vector3(sin(q.a), 0, -cos(q.a))
		for i in 6:
			var u := i / 5.0
			pts.append(Vector3(0, -q.l * u, 0) + out * (.020 * sin(u * PI * .8)) + Vector3(0, .0, 0))
		m.strand(pts, .021, .012 if not q.done else .018, .5, hue.darkened(.06 * (locks.find(q) % 3)), 6, out)
		put(m, Vector3.ZERO, .003, q.n)
	func tap(p: Vector2, _i: int) -> void:
		if busy_ > 0.0:
			return
		snip_ = .22; Au.play("snip", 1.0, -1); var bst := {}; var bd := 54.0
		for q in locks:
			if q.done:
				continue
			var x := at(q.n.position)
			var y := at(q.n.position - Vector3(0, q.l, 0))
			if p.y < x.y + 8 or p.y > y.y + 26:
				continue
			var d := absf(p.x - x.x)
			if d < bd:
				bd = d
				bst = q
		var g := ray_z(p, -.16)
		at_ = g
		if bst.is_empty():
			return
		var cut := clampf((p.y - at(bst.n.position).y) / maxf(1.0, at(bst.n.position - Vector3(0, .1, 0)).y - at(bst.n.position).y) * .1, .015, bst.l); var e: float = cut - bst.g; var fall := MK.new(); fall.strand([Vector3.ZERO, Vector3(.004, -maxf(.01, bst.l - cut) * .5, 0), Vector3(0, -maxf(.012, bst.l - cut), 0)], .019, .010, .5, hue, 6, Vector3.FORWARD); var n := put(fall, bst.n.position - Vector3(0, cut, .01), .002); bits_.append({n = n, v = Vector3(R.randf_range(-.1, .1), -.2, -.1)})
		bst.l = cut
		if e > .035:
			pop("MORE", p, CREAM, 28)
			_lock(bst)
		elif e > -.028:
			bst.done = true
			good += 1.0
			pop("SNIP", p, Color("6af0d8"), 28)
			_lock(bst)
		else:
			bst.done = true
			good += .2
			bad_ += 1
			no_(["OH", "IT'LL GROW", "HATS ARE IN"][bad_ % 3], p)
			_lock(bst)
			head_.emote(-.6)
		if locks.all(func(q): return q.done):
			busy_ = 1.1
			head_.emote(.9 if bad_ < 4 else -.8)
			Au.play("good", 1.0, -3)
			bad_ = 0
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
		snip_ = maxf(0.0, snip_ - d); sc.position = sc.position.lerp(at_ + Vector3(.0, -.02, -.04), 1.0 - exp(-d * 24.0)); sc.rotation = Vector3(0, 0, PI * .5 + .15 * sin(snip_ * 60.0)); sc.scale = Vector3.ONE
		for b_ in bits_:
			b_.v.y -= 2.4 * d
			b_.n.position += b_.v * d
			b_.n.rotation.z += d * 3.0
		for b_ in bits_.duplicate():
			if b_.n.position.y < .8:
				b_.n.queue_free()
				bits_.erase(b_)
	func draw_(_c: Control) -> void:
		if busy_ > 0.0:
			return
		for q in locks:
			if not q.done:
				var p := at(q.n.position - Vector3(0, q.g, 0))
				hud.draw_line(p + Vector2(-15, 0), p + Vector2(15, 0), UI.INK, 9.0)
				hud.draw_line(p + Vector2(-13, 0), p + Vector2(13, 0), UI.TEAL, 5.0)
	func note_() -> String: return "HEAD %d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0:
			for q in locks:
				if not q.done:
					tap(at(q.n.position - Vector3(0, q.g + .004, 0)), 0)
					return
