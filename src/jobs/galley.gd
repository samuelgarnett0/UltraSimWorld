class_name Galley
extends RefCounted
## Hot, wet, sticky and delicate: the fryer, the pumps, the coffee machine, the piping bag, the sponge and the tray.

## ------------------------------------------------------------ six pans at once
class Fryer extends Job:
	const F := {chips = ["CHIPS", 6.5, "f0d070"], fish = ["FISH", 8.0, "f2e2b8"], sausage = ["SAUSAGE", 5.0, "e8a890"]}; const KS := ["chips", "fish", "sausage"]
	var vats := []; var orders := []; var wraps := []; var made := 0; var need := 6; var bub := []; var nxt := 0.0; var trays := []
	func view() -> void: look(Vector3(-.10, 1.22, 1.30), Vector3(-.10, .04, .02), 2.35, 1.24)
	func build() -> void:
		var hot: bool = o.get("who", "") in ["van", "kebab"]; wall(Color("dfe8e6") if not hot else Color("c8553c"), -1.0, 3.0, Color("9fb4b8")); top(Color("c3ccd4"), 3.8, 1.9, 0.0, Color("8a98a4"))
		for i in 3:
			var p := Vector3((i - 1) * .62 + .08, 0, -.34); var m := MK.new(); m.box(Vector3(0, .01, 0), Vector3(.56, .05, .50), Color("8f9ba6")); m.box(Vector3(0, .036, 0), Vector3(.48, .02, .42), Color("e0a030")); put(m, p); var bk := Node3D.new(); bk.position = p + Vector3(0, .035, 0); vp.add_child(bk); var w_ := MK.new()
			for x in 7:
				w_.cyl(Vector3(-.18 + x * .06, .02, -.16), Vector3(-.18 + x * .06, .02, .16), .004, .004, 6, Color("dfe6ec"))
			for z in 2:
				w_.cyl(Vector3(-.19, .07, -.17 + z * .34), Vector3(.19, .07, -.17 + z * .34), .007, .007, 6, Color("dfe6ec"))
				w_.cyl(Vector3(-.19 + z * .38, .07, -.17), Vector3(-.19 + z * .38, .07, .17), .007, .007, 6, Color("dfe6ec"))
			w_.cyl(Vector3(0, .08, .17), Vector3(0, .15, .34), .012, .012, 8, Color("23262e"))
			put(w_, Vector3.ZERO, .003, bk)
			var bb := []
			for z in 10:
				var s := SphereMesh.new()
				s.radius = .014
				s.height = .028
				s.radial_segments = 8
				s.rings = 4
				var q := MeshInstance3D.new()
				q.mesh = s
				q.material_override = Cab.flat(Color("ffe9a8"))
				vp.add_child(q)
				q.visible = false
				bb.append(q)
			vats.append({p = p, bk = bk, food = {}, c = 0.0, bb = bb, lab = words("", p + Vector3(0, .30, -.1), .07)})
		for i in 3:
			var p2 := Vector3(-1.02, 0, -.10 + i * .30)
			var m2 := MK.new()
			m2.box(Vector3(0, .02, 0), Vector3(.46, .05, .27), Color("aab4be"))
			m2.box(Vector3(0, .045, 0), Vector3(.42, .01, .23), Color("7f8a96"))
			put(m2, p2)
			trays.append(p2)
			for z in 2:
				_food(KS[i], p2 + Vector3(-.09 + z * .18, .05, 0), 0.0, vp)
		for i in 3:
			var s2 := sheet(.44, .40, Color("fdf9ec"), Vector3(-.36 + i * .56, .006, .40))
			wraps.append({n = s2, o = {}})
	func _food(k: String, p: Vector3, c: float, to: Node) -> Node3D:
		var n := Node3D.new(); n.position = p; to.add_child(n); var m := MK.new(); var col := _tone(k, c); var r := RandomNumberGenerator.new(); r.seed = 7
		match k:
			"chips":
				for i in 16:
					var a := r.randf() * TAU
					var q := Vector3(r.randf_range(-.08, .08), .012 + (i / 6) * .016, r.randf_range(-.06, .06))
					m.cyl(q - Vector3(cos(a), 0, sin(a)) * .038, q + Vector3(cos(a), r.randf_range(-.1, .2), sin(a)) * .038, .0095, .0095, 5, col.darkened(r.randf() * .10))
			"fish":
				for i in 7:
					var u := i / 6.0
					m.ball(Vector3(-.11 + u * .22, .026, sin(u * 5.0) * .010), Vector3(.040, .026, .052 * sin(u * PI * .8 + .5)), col.darkened((i % 2) * .05))
			"sausage":
				m.cyl(Vector3(-.085, .026, 0), Vector3(.085, .026, .01), .026, .026, 12, col)
				m.ball(Vector3(-.085, .026, 0), Vector3(.026, .026, .026), col)
				m.ball(Vector3(.085, .026, .01), Vector3(.026, .026, .026), col)
		put(m, Vector3.ZERO, .003, n); n.set_meta("k", k); return n
	func _tone(k: String, c: float) -> Color: var raw := Color(F[k][2]); var gold := Color("d98a24") if k != "sausage" else Color("8a4420"); return raw.lerp(gold, clampf(c, 0, 1)) if c <= 1.0 else gold.lerp(Color("1c1210"), clampf((c - 1.18) * 2.2, 0, 1))
	func start() -> void: need = 6 + level; total = need
	func _order() -> void:
		for q in wraps:
			if q.o.is_empty() and made < need:
				made += 1
				var n := 1 if made < 3 else (2 if level < 2 else R.randi_range(2, 3))
				var l := []
				for i in n:
					l.append(KS[R.randi() % 3])
				q.o = {want = l, got = [], marks = [], t = 0.0}; Au.play("ding", 1.2, -8); q.n.visible = true; return
	func tick(d: float) -> void:
		if ready_ and not ended:
			nxt -= d
			if nxt <= 0.0:
				nxt = maxf(4.0, 7.0 - level * .7)
				_order()
		for i in 3:
			var v: Dictionary = vats[i]; var on_: bool = not v.food.is_empty()
			if on_:
				var was: float = v.c
				v.c += d / F[v.food.k][1] * (1.0 + level * .06)
				var st := int(was * 12)
				if int(v.c * 12) != st:
					var old: Node3D = v.food.n
					v.food.n = _food(v.food.k, old.position, v.c, v.bk)
					old.queue_free()
				if fmod(t, 2.3) < d:
					Au.play("fry", 1.0, -8)
				if was < 1.0 and v.c >= 1.0:
					Au.play("ding", 1.5, -6)
				v.lab.text = "%s" % ("RAW" if v.c < .6 else ("NEARLY" if v.c < .9 else ("NOW" if v.c < 1.25 else "BURNING"))); v.lab.modulate = Color("9fd8ff") if v.c < .6 else (CREAM if v.c < .9 else (Color("7dff9a") if v.c < 1.25 else UI.CORAL)); v.lab.scale = Vector3.ONE * (1.0 + (.12 * absf(sin(t * 7.0)) if v.c >= .9 else 0.0))
			else:
				v.lab.text = ""
			for z in v.bb.size():
				var s: MeshInstance3D = v.bb[z]
				s.visible = on_
				if on_:
					var u := fmod(t * 1.7 + z * .37, 1.0)
					s.position = v.p + Vector3(sin(z * 2.4) * .17, .046 + u * .012, cos(z * 1.7) * .14)
					s.scale = Vector3.ONE * (.4 + u) * (1.0 - u * .6)
			v.bk.position.y = lerpf(v.bk.position.y, .012 if on_ else .05, d * 8.0)
		for q in wraps:
			if not q.o.is_empty():
				q.o.t += d
		if not carry.is_empty():
			carry.n.position = carry.n.position.lerp(carry.to, 1.0 - exp(-d * 20.0))
		if ready_ and made >= need and wraps.all(func(q): return q.o.is_empty()):
			finish()
	func tap(p: Vector2, _i: int) -> void:
		for i in 3:
			if at(trays[i]).distance_to(p) < 85.0:
				carry = {n = _food(KS[i], trays[i] + Vector3(0, .1, 0), 0.0, vp), k = KS[i], c = 0.0, to = Vector3.ZERO}
				Au.play("drop", 1.1, -6)
				drag(p, Vector2.ZERO, 0)
				return
		for v in vats:
			if not v.food.is_empty() and at(v.p + Vector3(0, .06, .04)).distance_to(p) < 95.0:
				carry = {n = _food(v.food.k, v.p + Vector3(0, .1, 0), v.c, vp), k = v.food.k, c = v.c, to = Vector3.ZERO, from = v}
				v.food.n.queue_free()
				v.food = {}
				Au.play("splash", 1.4, -12)
				drag(p, Vector2.ZERO, 0)
				return
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if not carry.is_empty():
			var g := ray(p, .14)
			carry.to = Vector3(g.x, .14, g.z)
	func lift(p: Vector2, _i: int) -> void:
		if carry.is_empty():
			return
		var q := carry; carry = {}; q.n.queue_free()
		for v in vats:
			if v.food.is_empty() and at(v.p).distance_to(p) < 110.0 and (q.c == 0.0 or q.has("from")):
				v.food = {k = q.k, n = _food(q.k, Vector3(0, .02, 0), q.c, v.bk)}
				v.c = q.c
				if q.c == 0.0:
					Au.play("fry", 1.1, -2)
		if vats.any(func(v): return v.c == q.c and not v.food.is_empty() and at(v.p).distance_to(p) < 110.0):
			return
		for w_ in wraps:
			if w_.o.is_empty() or at(w_.n.position).distance_to(p) > 120.0:
				continue
			var left: Array = w_.o.want.duplicate()
			for g in w_.o.got:
				left.erase(g)
			if not q.k in left:
				no_("THEY DIDN'T ORDER THAT", at(w_.n.position))
				return
			if q.c < .6:
				no_("IT'S RAW", at(w_.n.position))
				return
			w_.o.got.append(q.k); w_.o.marks.append(1.0 if q.c >= .9 and q.c < 1.25 else (.6 if q.c < 1.5 else .15)); _food(q.k, Vector3(-.10 + w_.o.got.size() * .07, .006, R.randf_range(-.05, .05)), q.c, w_.n); Au.play("paper", 1.2, -4)
			if w_.o.got.size() == w_.o.want.size():
				var m: float = w_.o.marks.reduce(func(a, x): return a + x, 0.0) / w_.o.marks.size(); good += m * (1.0 if w_.o.t < 26.0 else .8); pop(["CREMATED", "PASSABLE", "LOVELY", "PERFECT"][clampi(int(m * 3.99), 0, 3)], at(w_.n.position), Color("6af0d8") if m > .7 else Color("ff6a5a")); Au.play("ok"); var n: Node3D = w_.n; w_.o = {}; nxt = minf(nxt, 1.0); var tw := create_tween(); tw.tween_property(n, "position:z", 1.6, .25); tw.tween_callback(func(): for c in n.get_children().slice(1): c.queue_free())
				tw.tween_property(n, "position:z", .40, .01)
			return
		if q.c > 0.0:
			pop("IN THE BIN", p, Color("ff6a5a"), 30)
	func draw_(_c: Control) -> void:
		for i in 3:
			if wraps[i].o.is_empty():
				continue
			var p := at(wraps[i].n.position + Vector3(0, 0, -.26)); var y := 0
			for k in KS:
				var n: int = wraps[i].o.want.count(k)
				if n == 0:
					continue
					var g: int = wraps[i].o.got.count(k)
					slab("%s%s" % [F[k][0], " x%d" % n if n > 1 else ""], p + Vector2(-64, -18 - y * 38), 23, CREAM if g < n else Color("7dff9a"), GOLD if g < n else Color("7dff9a"))
					y += 1
	func note_() -> String: return "%d ORDERS TO GO" % (need - made + wraps.filter(func(q): return not q.o.is_empty()).size())
	func bot(_d: float) -> void:
		ready_ = true
		for v in vats:
			if not v.food.is_empty() and v.c > .98:
				for w_ in wraps:
					if not w_.o.is_empty():
						var l: Array = w_.o.want.duplicate()
						for g in w_.o.got:
							l.erase(g)
				var did := false
				for w_ in wraps:
					if w_.o.is_empty() or did:
						continue
					var l: Array = w_.o.want.duplicate()
					for g in w_.o.got:
						l.erase(g)
					if v.food.k in l:
						tap(at(v.p + Vector3(0, .06, .04)), 0)
						lift(at(w_.n.position), 0)
						did = true
						break
				if did:
					return
		var want := []
		for w_ in wraps:
			if not w_.o.is_empty():
				var l: Array = w_.o.want.duplicate()
				for g in w_.o.got:
					l.erase(g)
				want += l
		for v in vats:
			if not v.food.is_empty():
				want.erase(v.food.k)
		if want.is_empty():
			return
		for v in vats:
			if v.food.is_empty():
				tap(at(trays[KS.find(want[0])]), 0)
				lift(at(v.p), 0)
				return

## ------------------------------------------------------------ behind the bar
class Pour extends Job:
	const B := [["GOLDEN ALE", "e8a428", .16], ["DARK HORSE STOUT", "2a1610", .26], ["CLOUDY CIDER", "e8d070", .05], ["RED SNAPPER", "b8442c", .12]]
	var lev := 0.0; var head_ := 0.0; var on_pump := false; var done_ := 0; var need := 8; var glass: Node3D; var liq: MeshInstance3D; var foam: MeshInstance3D; var line_ := .8; var cur := 0; var pumps := []; var jet: MeshInstance3D; var wait_ := 0.0; var guest: Human; var asked := -1; var hand_ := 0.0; var hid := -1
	const H := .30; const RR := .085
	func view() -> void: look(Vector3(0, .62, 1.75), Vector3(0, .40, -.10), 2.1, 1.34)
	func build() -> void:
		wall(Color("3a2230"), -1.9, 3.2, Color("5a3424"))
		top(Color("6b3d26"), 3.8, 1.0, 0.0, Color("4a2a1c"))
		for i in 9:
			bit("pubtable" if i % 3 == 1 else "stool_b", Vector3(-2.2 + i * .55, -.95, -2.0 - (i % 2) * .5), i * .7)
		bit("dartb", Vector3(1.55, -1.0, -1.80))
		bit("pic_sea", Vector3(-1.55, -.95, -1.80))
		bit("w_m_quiz", Vector3(-.85, -.85, -1.80))
		bit("juke", Vector3(1.05, -.95, -1.55))
		var m := MK.new()
		m.box(Vector3(0, .012, -.02), Vector3(1.9, .02, .34), Color("2a303a"))
		for i in 20:
			m.box(Vector3(-.90 + i * .095, .024, -.02), Vector3(.018, .006, .30), Color("8a94a0"))
		m.cyl(Vector3(-.72, .0, -.30), Vector3(-.72, .44, -.30), .035, .035, 14, Color("d8b04a")); m.cyl(Vector3(.72, .0, -.30), Vector3(.72, .44, -.30), .035, .035, 14, Color("d8b04a")); m.cyl(Vector3(-.80, .46, -.30), Vector3(.80, .46, -.30), .042, .042, 14, Color("d8b04a")); put(m)
		for i in 4:
			var n := Node3D.new()
			n.position = Vector3(-.54 + i * .36, .50, -.28)
			vp.add_child(n)
			var q := MK.new()
			q.cyl(Vector3.ZERO, Vector3(0, .24, 0), .020, .034, 12, Color("2a1a14"))
			q.box(Vector3(0, .13, .034), Vector3(.13, .15, .016), Color(B[i][1]).lightened(.1))
			put(q, Vector3.ZERO, .004, n)
			var l := words(B[i][0].replace(" ", "\n"), Vector3(0, .13, .046), .030, Color("fff6e4"), Vector3.ZERO, n)
			l.outline_size = 8
			pumps.append(n)
			var z := MK.new()
			z.cyl(Vector3(0, .46, 0), Vector3(0, .42, .09), .016, .014, 10, Color("d8b04a"))
			z.cyl(Vector3(0, .42, .09), Vector3(0, .38, .09), .014, .012, 10, Color("d8b04a"))
			put(z, Vector3(n.position.x, 0, -.28))
	func start() -> void: need = 7 + level; total = need; _next()
	func _next() -> void:
		if done_ >= need:
			finish()
			return
		asked = R.randi() % 4
		lev = 0.0
		head_ = 0.0
		cur = -1
		line_ = R.randf_range(.62, .86)
		if glass:
			glass.queue_free()
		glass = Node3D.new()
		glass.position = Vector3(pumps[asked].position.x, .03, -.19)
		vp.add_child(glass)
		var g := MK.new()
		for i in 3:
			g.cyl(Vector3(0, i * .0, 0), Vector3(0, .012, 0), RR * .82, RR * .82, 22, Color("e4f2f6"))
		put(g, Vector3.ZERO, .002, glass); var c := CylinderMesh.new(); c.bottom_radius = RR * .84; c.top_radius = RR * 1.08; c.height = H; c.radial_segments = 24; c.cap_top = false; c.cap_bottom = false; var gm := StandardMaterial3D.new(); gm.albedo_color = Color(.85, .95, 1, .22); gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.cull_mode = BaseMaterial3D.CULL_DISABLED; gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; var gn := MeshInstance3D.new(); gn.mesh = c; gn.material_override = gm; gn.position.y = H * .5; glass.add_child(gn)
		liq = glow(Vector3.ONE * .01, Vector3.ZERO, Color(B[asked][1]), glass); foam = glow(Vector3.ONE * .01, Vector3.ZERO, Color("fff6e0"), glass); liq.visible = false; foam.visible = false
		var rim := TorusMesh.new(); rim.inner_radius = RR * 1.02; rim.outer_radius = RR * 1.14; rim.rings = 24; rim.ring_segments = 6; var rn := MeshInstance3D.new(); rn.mesh = rim; rn.material_override = Cab.flat(UI.TEAL); rn.position.y = H * line_; rn.scale = Vector3(1, .6, 1); glass.add_child(rn)
		if guest:
			guest.queue_free()
		guest = who(Look.fresh(R).duplicate(true), Vector3([-.36, 0.0, .36][R.randi() % 3] * 1.25, -.98, -1.05))
		guest.talk(1.2)
		if not jet:
			jet = glow(Vector3(.016, 1, .016), Vector3.ZERO, Color.WHITE)
			jet.visible = false
		Au.play("clink", 1.0, -4)
	func tick(d: float) -> void:
		var i := cur if on_pump and cur >= 0 and not ended and wait_ <= 0.0 else -1
		if wait_ > 0.0:
			wait_ -= d
			if wait_ <= 0.0 and not ended:
				_next()
		for z in 4:
			pumps[z].rotation.x = lerpf(pumps[z].rotation.x, .75 if z == i else 0.0, d * 10.0)
		if jet:
			jet.visible = i >= 0
		if i >= 0:
			lev += d * (.34 + level * .03) * (1.0 - lev * .25)
			head_ = minf(float(B[i][2]), head_ + d * .12)
			if fmod(t, .9) < d:
				Au.play("hiss", 1.6, -18)
			var y0 := .03 + H * lev; jet.position = Vector3(pumps[i].position.x, (.40 + y0) * .5, -.19); jet.scale = Vector3(1, maxf(.01, .40 - y0), 1); (jet.material_override as StandardMaterial3D).albedo_color = Color(B[i][1])
			if lev > 1.02:
				lev = 1.0
				_judge()
		else:
			head_ = maxf(0.0, head_ - d * .03)
		if glass and liq and lev > .005:
			_fill(liq, .012, H * maxf(.0, lev - head_ * .5))
			_fill(foam, H * maxf(0.0, lev - head_ * .5), H * (lev + head_ * .25))
	func _fill(n: MeshInstance3D, a: float, b_: float) -> void:
		n.visible = b_ > a + .001; var c: CylinderMesh = n.mesh if n.mesh is CylinderMesh else CylinderMesh.new(); c.radial_segments = 24; c.bottom_radius = RR * lerpf(.80, 1.04, a / H); c.top_radius = RR * lerpf(.80, 1.04, minf(1.0, b_ / H)); c.height = maxf(.001, b_ - a); n.mesh = c; n.scale = Vector3.ONE; n.position.y = (a + b_) * .5
	func tap(p: Vector2, _i: int) -> void:
		if wait_ > 0.0:
			return
		var bst := -1
		var bd := 110.0
		for z in 4:
			var d := absf(at(pumps[z].position + Vector3(0, .1, 0)).x - p.x)
			if d < bd:
				bd = d
				bst = z
		if bst < 0:
			return
		if bst != asked:
			no_("THEY SAID " + B[asked][0], at(pumps[asked].position), .25)
			return
		cur = bst; on_pump = true; Au.play("wood", .8, -10)
	func lift(_p: Vector2, _i: int) -> void:
		if on_pump:
			on_pump = false
			if lev > .25:
				_judge()
	func _judge() -> void:
		on_pump = false; done_ += 1; wait_ = .9; var e := absf(lev - line_); var m := 1.0 if e < .035 else (.75 if e < .08 else (.4 if e < .16 else 0.0)); good += m; pop("TO THE LINE" if m == 1.0 else ("THAT'LL DO" if m == .75 else ("SHORT MEASURE" if lev < line_ else ("ALL OVER THE BAR" if lev > .98 else "TOO MUCH"))), at(Vector3(glass.position.x, .44, 0)), Color("6af0d8") if m >= .75 else Color("ff6a5a")); Au.play("ok" if m >= .75 else "no", 1.0, -3); guest.emote(m * 1.6 - .7); Au.play("clink", .9, -3)
	func draw_(_c: Control) -> void:
		if asked >= 0 and guest and wait_ <= 0.0:
			slab("\"%s, PLEASE\"" % B[asked][0], at(Vector3(pumps[asked].position.x, .30, .2)) - Vector2(140, -130), 30)
	func note_() -> String: return "%d OF %d" % [mini(done_ + 1, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if wait_ > 0.0:
			return
		if not on_pump:
			tap(at(pumps[asked].position + Vector3(0, .1, 0)), 0)
		elif lev >= line_ - .01:
			lift(Vector2.ZERO, 0)

## ------------------------------------------------------------ the morning rush
class Coffee extends Job:
	const C := [["FLAT WHITE", .55, .62], ["LATTE", .40, .66], ["ESPRESSO", .80, 0.0], ["CAPPUCCINO", .50, .58], ["HOT MILK", 0.0, .60]]
	var n_ := 0; var need := 7; var cur := []; var shot := -1.0; var milk := -1.0; var hold_ := ""; var cup: Node3D; var liq: MeshInstance3D; var jug: Node3D; var dials := []; var guest: Human; var wait_ := 0.0; var jets := []; var steam := []
	func view() -> void: look(Vector3(0, .62, 1.55), Vector3(0, .34, -.10), 2.0, 1.24)
	func build() -> void:
		wall(Color("e8d8c0"), -1.9, 3.2, Color("7a4a32"))
		top(Color("8a5a3a"), 3.8, 1.0, 0.0, Color("4a3024"))
		var m := MK.new()
		m.box(Vector3(0, .36, -.34), Vector3(1.30, .44, .34), Color("c8443c"))
		m.box(Vector3(0, .59, -.34), Vector3(1.34, .03, .38), Color("d8dfe6"))
		m.box(Vector3(0, .02, -.20), Vector3(1.20, .04, .42), Color("aab4be"))
		for i in 16:
			m.box(Vector3(-.55 + i * .073, .043, -.14), Vector3(.018, .006, .28), Color("5a646e"))
		m.cyl(Vector3(-.34, .22, -.12), Vector3(-.34, .17, -.12), .055, .050, 18, Color("d8dfe6")); m.cyl(Vector3(-.39, .195, -.10), Vector3(-.52, .19, .02), .014, .020, 10, Color("2a1a14")); m.cyl(Vector3(.34, .30, -.15), Vector3(.37, .16, -.06), .010, .008, 10, Color("e8eef2")); m.cyl(Vector3(-.50, .0, -.34), Vector3(-.50, .60, -.34), .02, .02, 8, Color("8a94a0")); put(m)
		for i in 2:
			var d_ := Node3D.new()
			d_.position = Vector3(-.34 + i * .68, .42, -.165)
			vp.add_child(d_)
			var q := MK.new()
			q.cyl(Vector3(0, 0, -.01), Vector3(0, 0, .006), .115, .115, 30, Color("fbf8ee"))
			q.cyl(Vector3(0, 0, .006), Vector3(0, 0, .009), .020, .020, 12, Color("23262e"))
			put(q, Vector3.ZERO, .004, d_)
			var z := Node3D.new()
			d_.add_child(z)
			var nd := MK.new()
			nd.box(Vector3(0, .045, .010), Vector3(.010, .09, .004), Color("c8443c"))
			put(nd, Vector3.ZERO, .002, z)
			var ar := Node3D.new()
			d_.add_child(ar)
			dials.append([d_, z, ar])
			words(["SHOT", "STEAM"][i], Vector3(-.34 + i * .68, .585, -.14), .052)
		prod("mug", Vector3(.98, 0, -.22), .13); prod("coffeej", Vector3(-1.0, 0, -.24), .18); prod("cake", Vector3(1.24, 0, -.2), .20)
		for i in 2:
			jets.append(glow(Vector3(.008, .09, .008), Vector3(-.352 + i * .024, .125, .02 - .12), Color("4a2412")))
		for i in 8:
			var s := SphereMesh.new()
			s.radius = .03
			s.height = .06
			s.radial_segments = 10
			s.rings = 5
			var q2 := MeshInstance3D.new()
			q2.mesh = s
			var sm := Cab.flat(Color(1, 1, 1, .35)).duplicate()
			sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			q2.material_override = sm
			vp.add_child(q2)
			q2.visible = false
			steam.append(q2)
	func start() -> void: need = 6 + level; total = need; _next()
	func _arc(i: int, want: float) -> void:
		var p: Node3D = dials[i][2]
		for c in p.get_children():
			c.queue_free()
		if want <= 0.0:
			return
		var m := MK.new()
		for s in 7:
			var a := _a(want - .07 + s * .14 / 6.0)
			m.ball(Vector3(-sin(a), cos(a), 0) * .096 + Vector3(0, 0, .008), Vector3(.014, .014, .004), Color("2f9f6a"))
		put(m, Vector3.ZERO, .002, p)
	func _a(v: float) -> float: return lerpf(2.3, -2.3, clampf(v, 0, 1))
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		cur = C[R.randi() % C.size()]
		shot = -1.0 if cur[1] > 0.0 else 0.0
		milk = -1.0 if cur[2] > 0.0 else 0.0
		_arc(0, cur[1])
		_arc(1, cur[2])
		if cup:
			cup.queue_free()
			jug.queue_free()
		cup = Node3D.new(); cup.position = Vector3(-.34, .045, -.10); vp.add_child(cup); var m := MK.new(); m.cyl(Vector3.ZERO, Vector3(0, .07, 0), .034, .050, 20, Color("fbf8ee")); m.cyl(Vector3(0, .071, 0), Vector3(0, .0715, 0), .044, .044, 20, Color("2a1a14")); m.cyl(Vector3(.045, .05, 0), Vector3(.075, .035, 0), .007, .007, 6, Color("fbf8ee")); put(m, Vector3.ZERO, .004, cup); liq = glow(Vector3(.06, .003, .06), Vector3(0, .0735, 0), Color("5a2c16"), cup); liq.visible = false
		jug = Node3D.new(); jug.position = Vector3(.36, .045, -.06); vp.add_child(jug); var j := MK.new(); j.cyl(Vector3.ZERO, Vector3(0, .11, 0), .050, .042, 20, Color("d8dfe6")); j.cyl(Vector3(0, .111, 0), Vector3(0, .1115, 0), .037, .037, 20, Color("fbf8f0")); j.cyl(Vector3(.05, .09, 0), Vector3(.09, .05, 0), .008, .008, 6, Color("d8dfe6")); put(j, Vector3.ZERO, .004, jug); jug.visible = cur[2] > 0.0
		if guest:
			guest.queue_free()
		guest = who(Look.fresh(R).duplicate(true), Vector3(.0 + (.35 if n_ % 2 else -.35), -.58, -.95)); guest.talk(1.0)
	var run := 0.0
	func tick(d: float) -> void:
		if wait_ > 0.0:
			wait_ -= d
			if wait_ <= 0.0 and not ended:
				_next()
		if hold_ != "" and wait_ <= 0.0 and not ended:
			run += d * (.42 + level * .03)
			if hold_ == "shot" and fmod(t, 1.1) < d:
				Au.play("hiss", .7, -16)
			if hold_ == "milk" and fmod(t, .9) < d:
				Au.play("hiss", 1.2 + run * .6, -11)
			if run >= 1.0:
				_stop()
		for i in 2:
			var v: float = run if hold_ == ["shot", "milk"][i] else maxf(0.0, [shot, milk][i])
			dials[i][1].rotation.z = lerp_angle(dials[i][1].rotation.z, _a(v), 1.0 - exp(-d * 16.0)) if false else _a(v)
		for q in jets:
			q.visible = hold_ == "shot"
		for i in steam.size():
			steam[i].visible = hold_ == "milk"
			if hold_ == "milk":
				var u := fmod(t * .9 + i / 8.0, 1.0)
				steam[i].position = Vector3(.37 + sin(i * 2.1 + t) * .03 * u, .17 + u * .13, -.02)
				steam[i].scale = Vector3.ONE * (.5 + u * 1.6)
	func _in(p: Vector2) -> String: return "shot" if p.x < size.x * .5 else "milk"
	func tap(p: Vector2, _i: int) -> void:
		if wait_ > 0.0 or hold_ != "":
			return
		var k := _in(p)
		if (k == "shot" and shot >= 0.0) or (k == "milk" and milk >= 0.0):
			return
		hold_ = k; run = 0.0; Au.play("switch")
	func lift(_p: Vector2, _i: int) -> void:
		if hold_ != "":
			_stop()
	func _stop() -> void:
		var w_: float = cur[1] if hold_ == "shot" else cur[2]
		var e := absf(run - w_)
		var m := 1.0 if e < .05 else (.7 if e < .10 else (.3 if e < .2 else 0.0))
		if hold_ == "shot":
			shot = run
			liq.visible = true
		else:
			milk = run
		pop("LOVELY" if m == 1.0 else ("FINE" if m == .7 else (("WEAK" if run < w_ else "BITTER") if hold_ == "shot" else ("COLD" if run < w_ else "SCALDED"))), at(Vector3(-.34 if hold_ == "shot" else .34, .30, 0)), Color("6af0d8") if m >= .7 else Color("ff6a5a")); good += m * (.5 if cur[1] > 0.0 and cur[2] > 0.0 else 1.0); hold_ = ""; Au.play("switch", .8)
		if shot >= 0.0 and milk >= 0.0:
			wait_ = 1.0
			Au.play("clink")
			guest.emote(.8 if m >= .7 else -.5)
			if cur[2] > 0.0:
				(liq.material_override as StandardMaterial3D).albedo_color = Color("d8a878")
				liq.visible = true
				create_tween().tween_property(jug, "position", Vector3(-.24, .16, -.06), .25)
	func draw_(_c: Control) -> void:
		if guest and not cur.is_empty() and wait_ <= 0.0:
			slab("\"%s\"" % cur[0], Vector2(size.x * .5 - 90, size.y * .80), 32)
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if wait_ > 0.0:
			return
		if hold_ == "":
			tap(Vector2(size.x * (.2 if shot < 0.0 else .8), 300), 0)
		elif run >= (cur[1] if hold_ == "shot" else cur[2]) - .01:
			lift(Vector2.ZERO, 0)

## ------------------------------------------------------------ the piping bag
class Icing extends Job:
	var blob := []
	var path := []; var done_ := 0; var err := 0.0; var n_ := 0; var need := 3; var cake: Node3D; var guide_ := []; var bag: Node3D; var on_ := false; var last := Vector3.ZERO; var pts := 0; var spin := 0.0; var busy_ := 0.0; const Y := .19
	func view() -> void: look(Vector3(0, 1.28, .72), Vector3(0, .12, -.02), 1.45, .98)
	func build() -> void: top(Color("d9b98c"), 3.8, 1.9); wall(Color("f0d8dc"), -1.4); prod("flour", Vector3(-.92, 0, -.42), .24); prod("eggs", Vector3(-.90, 0, .10), .18); prod("sugar", Vector3(.98, 0, -.40), .20); prod("strawb", Vector3(.95, 0, .12), .16); bag = Node3D.new(); vp.add_child(bag); var m := MK.new(); m.cyl(Vector3.ZERO, Vector3(.012, .04, .008), .006, .014, 12, Color("c7cfd8")); m.cyl(Vector3(.012, .04, .008), Vector3(.05, .17, .05), .016, .050, 14, Color("fbf8ee")); m.cyl(Vector3(.05, .17, .05), Vector3(.065, .22, .065), .050, .016, 14, Color("fbf8ee")); put(m, Vector3.ZERO, .004, bag); bag.position = Vector3(.5, .2, .3)
	func start() -> void: need = 3 + level / 2; total = need; _next()
	func _shape(k: int) -> Array:
		var l := []
		for i in 97:
			var u := i / 96.0; var a := u * TAU - PI * .5; var p := Vector2.ZERO
			match k % 5:
				0:
					p = Vector2(cos(a), sin(a)) * .215
				1:
					p = Vector2(cos(a), sin(a)) * (.165 + .045 * cos(a * 6.0))
				2:
					var z := u * TAU
					p = Vector2(pow(sin(z), 3.0) * .20, -(13.0 * cos(z) - 5.0 * cos(2 * z) - 2.0 * cos(3 * z) - cos(4 * z)) * .0125)
				3:
					p = Vector2(cos(a), sin(a)) * lerpf(.225, .045, u) if true else p
					p = Vector2(cos(a * 2.0), sin(a * 2.0)) * lerpf(.225, .05, u)
				4:
					p = Vector2(cos(a), sin(a)) * ([.22, .12][0] if int(u * 10.0) % 2 == 0 else .22)
					var v := u * 10.0
					var i0 := floorf(v)
					var f := v - i0
					var pa := Vector2.from_angle(i0 * TAU / 10.0 - PI * .5) * (.225 if int(i0) % 2 == 0 else .115)
					var pb := Vector2.from_angle((i0 + 1) * TAU / 10.0 - PI * .5) * (.225 if int(i0 + 1) % 2 == 0 else .115)
					p = pa.lerp(pb, f)
			l.append(Vector3(p.x, Y + .004, p.y - .02))
		return l
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		if cake:
			cake.queue_free()
		cake = Node3D.new(); cake.position = Vector3(0, 0, -.02); vp.add_child(cake); var c := Color(["f6c8d4", "c8e6dc", "f4e2b8", "cfd8f4"][(n_ + level) % 4]); var m := MK.new(); m.cyl(Vector3.ZERO, Vector3(0, .012, 0), .36, .36, 40, Color("e9eef2")); m.cyl(Vector3(0, .012, 0), Vector3(0, Y - .012, 0), .285, .285, 44, c); m.cyl(Vector3(0, Y - .012, 0), Vector3(0, Y, 0), .285, .272, 44, c.lightened(.2))
		for i in 30:
			var a := i * TAU / 30.0
			m.ball(Vector3(cos(a) * .288, .030, sin(a) * .288), Vector3(.026, .022, .026), Color("fffaf2"))
		put(m, Vector3.ZERO, .004, cake)
		path = _shape((n_ - 1 + level) % 5)
		done_ = 0
		err = 0.0
		pts = 0
		guide_.clear()
		for i in range(0, 96, 2):
			guide_.append(glow(Vector3(.010, .002, .010), path[i] - cake.position, c.darkened(.45), cake))
	func tap(p: Vector2, _i: int) -> void:
		var g := ray(p, Y)
		if busy_ > 0.0:
			return
		if g.distance_to(path[mini(done_, 96)]) < .10:
			on_ = true
			last = path[done_]
		else:
			pop("START WHERE YOU LEFT OFF", p, CREAM, 28)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if not on_ or busy_ > 0.0:
			return
		var g := ray(p, Y) ; var tr := 0
		while g.distance_to(last) > .010 and tr < 14:
			tr += 1; last = last.move_toward(g, .010); var best_i := done_; var bd := 9.0
			for i in range(done_, mini(97, done_ + 7)):
				var d: float = path[i].distance_to(last)
				if d < bd:
					bd = d
					best_i = i
			err += minf(bd, .06)
			pts += 1
			if bd < .055:
				done_ = best_i
			elif bd > .09:
				on_ = false
				no_("SQUIGGLE", p)
				break
			if blob.is_empty():
				for z in 2:
					var m := MK.new()
					m.ball(Vector3.ZERO, [Vector3(.013, .011, .013), Vector3(.011, .013, .011)][z], [Color("fffaf2"), Color("fff2e6")][z])
					blob.append(m.commit(Mats.toon(.0025)))
			var bl := MeshInstance3D.new()
			bl.mesh = blob[pts % 2]
			bl.position = last - cake.position + Vector3(0, .002, 0)
			cake.add_child(bl)
			if best_i / 2 < guide_.size():
				guide_[best_i / 2].visible = false
			if pts % 14 == 0:
				Au.play("cloth", 1.6, -16)
			if done_ >= 92:
				_done()
				return
	func _done() -> void:
		on_ = false; busy_ = 1.1; var e := err / maxf(pts, 1); var m := clampf(1.15 - e / .035, 0.0, 1.0); good += m; pop(["WONKY", "HOMEMADE", "VERY NICE", "LIKE A SHOP'S"][clampi(int(m * 3.99), 0, 3)], at(Vector3(0, Y, 0)), Color("6af0d8") if m > .5 else Color("ff6a5a"), 54); Au.play("good" if m > .5 else "no", 1.0, -3)
		for i in 8:
			var a := i * TAU / 8.0
			var q := MK.new()
			q.ball(Vector3.ZERO, Vector3(.020, .020, .020), Color("d8324a"))
			q.cyl(Vector3(0, .016, 0), Vector3(.008, .045, 0), .002, .0015, 5, Color("4a8a3a"))
			put(q, Vector3(cos(a) * .255, Y + .014, sin(a) * .255), .003, cake)
	func lift(_p: Vector2, _i: int) -> void: on_ = false
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			cake.rotation.y += d * 2.4
			if busy_ <= 0.0 and not ended:
				_next()
		bag.position = bag.position.lerp((last if on_ else (path[mini(done_, 96)] if path.size() > 0 else Vector3.ZERO) + Vector3(.02, .05 + .012 * sin(t * 4.0), .02)) + Vector3(0, .012, 0), 1.0 - exp(-d * 20.0)) if busy_ <= 0.0 else bag.position.lerp(Vector3(.52, .2, .3), d * 6.0)
	func note_() -> String: return "%d OF %d   %d%%" % [mini(n_, need), need, int(done_ / .96)]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ > 0.0:
			return
		if not on_:
			tap(at(path[done_]), 0)
		for i in range(done_, mini(97, done_ + 8)):
			drag(at(path[i]), Vector2.ZERO, 0)
			if not on_:
				return

## ------------------------------------------------------------ elbow grease: a stack of plates, a car, a fence or the machines at the gym
class Scrub extends Job:
	var dirt := []; var n_ := 0; var need := 5; var body: Node3D; var sp: Node3D; var mode := "plates"; var busy_ := 0.0; var was := Vector2.ZERO; var at_ := Vector2(-999, 0); var suds := []; var snd := 0.0; var start_n := 1; var aim_ := Vector3.BACK; var all_ := 0; var gone_ := 0
	func view() -> void:
		match mode:
			"plates":
				look(Vector3(0, 1.20, .84), Vector3(0, .02, .02), 1.7, 1.02)
			"car":
				look(Vector3(0, 1.5, 4.3), Vector3(0, .62, 0), 4.9, 2.3)
			"fence":
				look(Vector3(0, 1.0, 3.1), Vector3(0, .72, 0), 4.2, 1.9)
			_:
				look(Vector3(.0, 1.45, 3.0), Vector3(0, .86, 0), 3.1, 2.35)
	func build() -> void:
		mode = o.get("who", "plates"); sp = Node3D.new(); vp.add_child(sp); var m := MK.new()
		match mode:
			"plates":
				top(Color("aab8c0"), 3.8, 1.9); wall(Color("dfe8e6"), -1.3, 3.0, Color("9fb4b8")); var s := MK.new(); s.box(Vector3(0, .0, .06), Vector3(1.20, .03, .92), Color("8f9ba6")); s.box(Vector3(0, .012, .06), Vector3(1.10, .02, .82), Color("9fd4e0")); s.cyl(Vector3(0, 0, -.50), Vector3(0, .34, -.50), .022, .022, 12, Color("dfe6ec")); s.cyl(Vector3(0, .34, -.50), Vector3(0, .30, -.28), .020, .018, 12, Color("dfe6ec")); put(s); m.box(Vector3(0, .018, 0), Vector3(.15, .036, .10), Color("f2c83a")); m.box(Vector3(0, .042, 0), Vector3(.15, .014, .10), Color("3f9f5a"))
			"car":
				ground(Color("8a929a"), 0.0, Vector2(14, 9))
				wall(Color("b8543c"), -2.4, 4.4)
				m.box(Vector3(0, 0, .03), Vector3(.24, .16, .09), Color("f2c83a"))
				need = 2
			"fence":
				ground(Color("6fa04c"), 0.0, Vector2(14, 7))
				wall(Color("9fc8e0"), -3.6, 7.0)
				m.cyl(Vector3(0, .10, .05), Vector3(0, .26, .10), .018, .022, 10, Color("c89a5a"))
				m.box(Vector3(0, .04, .03), Vector3(.18, .07, .05), Color("aab4be"))
				m.box(Vector3(0, -.03, .02), Vector3(.18, .08, .035), Color("2f6a3a"))
				need = 3
			_:
				ground(Color("3a3f4a"), 0.0, Vector2(12, 7))
				wall(Color("e4b03c"), -1.9, 4.2)
				m.box(Vector3(0, 0, .03), Vector3(.22, .03, .18), Color("e8f4f8"))
				m.box(Vector3(.02, .02, .03), Vector3(.18, .03, .14), Color("bfe0ea"))
				need = 3
		put(m, Vector3.ZERO, .006, sp); sp.position = Vector3(.5, .1, .4)
		for i in 14:
			var s2 := SphereMesh.new()
			s2.radius = .02
			s2.height = .04
			s2.radial_segments = 8
			s2.rings = 4
			var q := MeshInstance3D.new()
			q.mesh = s2
			q.material_override = Cab.flat(Color("f4fbff"))
			vp.add_child(q)
			q.visible = false
			suds.append([q, 0.0, Vector3.ZERO])
	func start() -> void:
		if mode == "plates":
			need = 5 + level
		total = need; _next()
	func _next() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		if body:
			var was_ := body
			create_tween().tween_property(was_, "position:x", 7.0 if mode != "plates" else 2.6, .3).finished.connect(was_.queue_free)
		body = Node3D.new(); vp.add_child(body); dirt.clear(); var n := 34
		match mode:
			"plates":
				var m := MK.new(); var c := Color(["fbfbf6", "dbe8f2", "f6e4cc"][n_ % 3]); m.cyl(Vector3.ZERO, Vector3(0, .012, 0), .22, .33, 44, c); m.cyl(Vector3(0, .012, 0), Vector3(0, .022, 0), .33, .345, 44, c); m.cyl(Vector3(0, .0225, 0), Vector3(0, .0235, 0), .300, .300, 44, Color("3f7fa8")); m.cyl(Vector3(0, .0236, 0), Vector3(0, .0246, 0), .288, .288, 44, c.darkened(.04)); put(m, Vector3.ZERO, .004, body); body.position = Vector3(0, .03, .05)
				for i in n:
					var a := R.randf() * TAU
					var r := sqrt(R.randf()) * .27
					var q := MK.new()
					var z := R.randf_range(.018, .045)
					q.ball(Vector3.ZERO, Vector3(z, .004, z * R.randf_range(.6, 1.0)), Color(["7a4a1c", "b8442c", "d8a83c", "5a7a3a", "3a2a1c"].pick_random()))
					var d := put(q, Vector3(cos(a) * r, .027, sin(a) * r), .002, body)
					dirt.append([d, 1.0])
			"car":
				var c2 := Turn.build("car:%s:%s" % [["hatch", "estate", "saloon"].filter(func(k): return Car.info.has(k)).pick_random() if not Car.info.is_empty() else "hatch", ["c8443c", "2f6fa8", "e8ecef"].pick_random()]); body.add_child(c2); c2.rotation.y = PI * .5; n = 46; var L: Dictionary = Car.info[(c2.get_child(0) as Car).type]
				for i in n * 3:
					if dirt.size() >= n:
						break
					var h := touch_(c2, Vector3(R.randf_range(-.48, .48) * float(L.L), R.randf_range(.16, 1.1), 4.0), Vector3.FORWARD)
					if h.is_empty() or h[1].z < .3:
						continue
					var q := MK.new()
					var z := R.randf_range(.05, .12)
					var c3 := Color(["6a5238", "7a6248", "54402c"].pick_random())
					for k in 4:
						q.ball(Vector3(cos(k * 2.1) * z * .6, sin(k * 2.1) * z * .45, 0) * (1.0 if k else 0.0), Vector3(z, z * .7, .010) * (1.0 if k == 0 else R.randf_range(.35, .6)), c3)
					var d := put(q, h[0], .0, body)
					face_(d, h[1])
					d.rotate_object_local(Vector3.BACK, R.randf() * TAU)
					dirt.append([d, 1.0])
			"fence":
				var f := MK.new()
				for i in 17:
					f.box(Vector3(-2.0 + i * .25, .66, 0), Vector3(.23, 1.22, .04), Color("b09a78").darkened(R.randf() * .12))
					f.box(Vector3(-2.0 + i * .25, 1.30, 0), Vector3(.13, .08, .04), Color("b09a78"))
				put(f, Vector3.ZERO, .006, body)
				n = 84
				for i in 84:
					var q := MK.new()
					q.box(Vector3.ZERO, Vector3(.24, .22, .012), Color("2f7a42").darkened(R.randf() * .08))
					var d := put(q, Vector3(-1.98 + (i % 17) * .2475, .17 + (i / 17) * .245, .026), .0, body)
					d.visible = false
					dirt.append([d, 1.0])
			_:
				bit(["tread", "bench", "bike_x"][(n_ - 1) % 3], Vector3.ZERO, .9 if n_ != 2 else .5, 1.25, body); n = 30; var w0 := cam.global_position
				for i in 900:
					if dirt.size() >= n:
						break
					var h := touch_(body, w0, (Vector3(R.randf_range(-1.2, 1.2), R.randf_range(.1, 1.7), 0) - w0).normalized())
					if h.is_empty() or dirt.any(func(k): return k[0].get_meta("mark").distance_to(h[0]) < .055):
						continue
					var q := MK.new()
					var z := R.randf_range(.028, .05)
					q.ball(Vector3.ZERO, Vector3(z, z * .8, .006), Color("a8d4e8"))
					q.ball(Vector3(-z * .3, z * .3, .004), Vector3(z * .3, z * .2, .004), Color.WHITE)
					var d := put(q, h[0], .003, body)
					d.set_meta("mark", h[0])
					face_(d, h[1])
					dirt.append([d, 1.0])
		start_n = dirt.size()
	func _rub(p: Vector2, r: Vector2) -> void:
		at_ = p
		if busy_ > 0.0 or ended:
			return
		var rad := size.y * (.085 if mode != "fence" else .075); var hit_ := 0
		for q in dirt:
			if q[1] <= 0.0:
				continue
			if at(q[0].global_position).distance_to(p) < rad:
				q[1] -= clampf(r.length() / size.y * (5.5 if mode != "fence" else 12.0), 0.0, .6) * (1.0 - level * .05); hit_ += 1
				if q[1] <= 0.0:
					if mode == "fence":
						q[0].visible = true
					else:
						q[0].visible = false
				elif mode != "fence":
					q[0].scale = Vector3.ONE * (.35 + .65 * q[1])
		if r.length() > 2.0:
			snd -= r.length()
			if snd <= 0.0:
				snd = 260.0
				Au.play("cloth" if mode != "fence" else "scrape", R.randf_range(1.0, 1.3), -8)
			for s in suds:
				if s[1] <= 0.0 and R.randf() < .18 and mode != "fence":
					s[1] = 1.0
					s[2] = sp.position + Vector3(R.randf_range(-.1, .1), .02, R.randf_range(0, .05)) * (1.0 if mode == "plates" else 2.4)
					break
		if dirt.filter(func(q): return q[1] > 0.0).size() <= int(start_n * .04):
			_clean()
	func _clean() -> void:
		busy_ = .75
		for q in dirt:
			if mode == "fence":
				q[0].visible = true
			else:
				q[0].visible = false
		yes_({plates = "SQUEAKY", car = "LIKE NEW", fence = "GREEN", gym = "SPOTLESS"}.get(mode, "CLEAN")); Au.play("dish" if mode == "plates" else "pop")
		for i in 6:
			var s := MK.new()
			s.ball(Vector3.ZERO, Vector3(.004, .05, .004) * (1.0 if mode == "plates" else 4.0), Color.WHITE)
			s.ball(Vector3.ZERO, Vector3(.05, .004, .004) * (1.0 if mode == "plates" else 4.0), Color.WHITE)
			var k := put(s, dirt[R.randi() % dirt.size()][0].position + Vector3(0, .05, .05), .0, body)
			create_tween().tween_property(k, "scale", Vector3.ONE * .01, .7)
	func tap(p: Vector2, _i: int) -> void: was = p; _rub(p, Vector2.ZERO)
	func drag(p: Vector2, r: Vector2, _i: int) -> void: _rub(p, r if r != Vector2.ZERO else p - was); was = p
	func lift(_p: Vector2, _i: int) -> void: at_ = Vector2(-999, 0)
	func tick(d: float) -> void:
		if busy_ > 0.0:
			busy_ -= d
			if busy_ <= 0.0 and not ended:
				_next()
		if at_.x > -900.0:
			var g := ray(at_, .06) if mode == "plates" else ray_z(at_, {car = 1.0, fence = .06}.get(mode, .75))
			sp.position = sp.position.lerp(g, 1.0 - exp(-d * 30.0))
		for s in suds:
			s[0].visible = s[1] > 0.0
			if s[1] > 0.0:
				s[1] -= d * 1.4
				s[0].position = s[2] + Vector3(0, (1.0 - s[1]) * .03, 0)
				s[0].scale = Vector3.ONE * (.4 + s[1]) * (1.0 if mode == "plates" else 2.6)
	func timeup() -> void: good += (1.0 - dirt.filter(func(q): return q[1] > 0.0).size() / float(start_n)) * .9; finish()
	func note_() -> String: return "%d OF %d   %d%%" % [mini(n_, need), need, 100 - int(100.0 * dirt.filter(func(q): return q[1] > 0.0).size() / maxf(start_n, 1))]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ > 0.0:
			return
		for q in dirt:
			if q[1] > 0.0:
				var p := at(q[0].global_position)
				tap(p, 0)
				for i in 3:
					drag(p + Vector2(20, 0), Vector2(20, 0), 0)
				drag(p, Vector2(-20, 0), 0)
			if q[1] > 0.0:
				return

## ------------------------------------------------------------ a tray of other people's drinks
class Tray extends Job:
	var ang := 0.0; var vel := 0.0; var push_ := 0.0; var gl := []; var far := 0.0; var tray_: Node3D; var lost := 0; var crowd_ := []; var gust := 0.0; var step_t := 0.0; var me := 0.0
	func view() -> void: look(Vector3(0, 1.78, 1.45), Vector3(0, 1.12, -.7), 2.3, 1.6)
	func build() -> void:
		var hue := Color("7a1f3c")
		ground(hue, 0.0, Vector2(9, 60), -24.0)
		for i in 16:
			var m := MK.new()
			for sx: float in [-1.0, 1.0]:
				m.box(Vector3(sx * 3.1, 1.5, 0), Vector3(.1, 3.0, 3.0), Color("3a1a34"))
				m.box(Vector3(sx * 3.02, 1.6, 0), Vector3(.05, 1.5, .5), Color("e8b84a"))
			m.box(Vector3(0, .006, 0), Vector3(.9, .004, 1.1), Color("94304c"))
			var n := put(m, Vector3(0, 0, -i * 3.0), .0)
			crowd_.append([n, -i * 3.0, 48.0])
		for i in 8:
			var k: String = ["slotm", "roul", "bjt", "slotm"][i % 4]
			var n := bit(k, Vector3((-1 if i % 2 else 1) * 2.25, 0, -i * 4.0 - 3.0), PI * .5 * (1 if i % 2 else -1))
			crowd_.append([n, -i * 4.0 - 3.0, 32.0])
		for i in 5:
			var h := who(Look.fresh(R).duplicate(true), Vector3((-1 if i % 2 else 1) * R.randf_range(1.15, 1.6), 0, -i * 5.0 - 5.0), "idle", 0.0)
			h.rotation.y = R.randf_range(0, TAU)
			crowd_.append([h, -i * 5.0 - 5.0, 25.0])
		tray_ = Node3D.new(); tray_.position = Vector3(0, 1.10, .25); vp.add_child(tray_); var m2 := MK.new(); m2.cyl(Vector3.ZERO, Vector3(0, .014, 0), .34, .36, 44, Color("d8dfe6")); m2.cyl(Vector3(0, .0142, 0), Vector3(0, .016, 0), .32, .32, 44, Color("2a303c")); put(m2, Vector3.ZERO, .005, tray_)
	func start() -> void:
		total = 7
		for i in 7:
			var a := i * TAU / 6.0; var p := Vector3(cos(a) * .20, .016, sin(a) * .20) if i < 6 else Vector3(0, .016, 0); var n := Node3D.new(); n.position = p; tray_.add_child(n); var m := MK.new(); var c := Color(["e8a428", "c8324a", "7ae0c8", "f6e6a0"][i % 4])
			if i % 2:
				m.cyl(Vector3.ZERO, Vector3(0, .006, 0), .034, .034, 18, Color("e4f2f6"))
				m.cyl(Vector3(0, .006, 0), Vector3(0, .07, 0), .005, .005, 8, Color("e4f2f6"))
				m.cyl(Vector3(0, .07, 0), Vector3(0, .13, 0), .012, .05, 18, c)
			else:
				m.cyl(Vector3.ZERO, Vector3(0, .10, 0), .036, .040, 18, c)
				m.cyl(Vector3(0, .10, 0), Vector3(0, .125, 0), .040, .041, 18, Color("fff6e0") if i % 4 == 0 else Color("e4f2f6"))
			put(m, Vector3.ZERO, .004, n); gl.append({n = n, p = Vector2(p.x, p.z), h = p, s = 0.0, off = false})
	func tick(d: float) -> void:
		if ready_ and not ended:
			far += d * 1.5
			gust -= d
			if gust <= 0.0:
				gust = R.randf_range(.5, 1.3) * (1.0 - level * .08)
				vel += R.randf_range(.55, 1.15) * (1.0 + level * .12) * (1 if R.randf() < .5 else -1) * .8
			vel += (ang * 2.4 + push_ * 4.6) * d
			vel *= exp(-d * 1.1)
			ang = clampf(ang + vel * d, -.75, .75)
			step_t += d * 1.5
			if step_t > .55:
				step_t = 0.0
				Au.play("stepsoft", 1.0, -2)
			for g in gl:
				if g.off:
					g.v += Vector3(0, -6.0, 0) * d
					g.n.position += g.v * d
					g.n.rotation += Vector3(3, 0, 4) * d
					continue
				g.s = maxf(0.0, g.s + (absf(ang) - .26) * d * 2.2)
				g.n.position = g.h + Vector3(signf(ang) * g.s * .12, 0, 0)
				if fmod(t + g.h.x, .31) < d and absf(ang) > .22:
					Au.play("clink", R.randf_range(.9, 1.2), -16)
				if g.n.position.x * signf(ang) > .33 or g.s > 1.0:
					g.off = true
					g.v = Vector3(signf(ang) * .8, .3, .2)
					lost += 1
					Au.play("glass", 1.0, -4)
					pop("OH NO", at(tray_.global_position + Vector3(signf(ang) * .3, 0, 0)), Color("ff6a5a"))
					if lost >= 7:
						finish(0.0)
			if left_ < .05 or far > limit * 1.5 - .5:
				pass
			for c in crowd_:
				var z: float = c[1] + far * 1.15
				c[0].position.z = fposmod(z + c[2] - 2.0, c[2]) - c[2] + 2.0
			cam.h_offset = .02 * sin(t * 5.6); cam.v_offset = .012 * absf(sin(t * 5.6))
		tray_.rotation.z = -ang; tray_.rotation.x = .03 * sin(t * 5.0)
	func _side(p: Vector2) -> void: push_ = clampf((p.x / size.x - .5) * 3.0, -1.0, 1.0)
	func tap(p: Vector2, _i: int) -> void: _side(p)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: _side(p)
	func lift(_p: Vector2, _i: int) -> void: push_ = 0.0
	func timeup() -> void: good = 7 - lost; finish()
	func note_() -> String: return "%d STILL STANDING" % (7 - lost)
	func draw_(_c: Control) -> void: var c := Vector2(size.x * .5, size.y * .88); UI.slab(hud, Rect2(c.x - 170, c.y - 9, 340, 18), Color(0, 0, 0, .7), 6); UI.slab(hud, Rect2(c.x - 50, c.y - 9, 100, 18), Color(UI.TEAL, .6), 4); hud.draw_circle(c + Vector2(clampf(ang / .5, -1, 1) * 165, 0), 15, CREAM if absf(ang) < .26 else UI.CORAL)
	func bot(_d: float) -> void: ready_ = true; push_ = clampf(-(ang * 2.2 + vel * 1.1), -1, 1)
