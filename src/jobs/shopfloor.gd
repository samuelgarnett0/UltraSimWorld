class_name Shopfloor
extends RefCounted
## Jobs with a counter in front of them: tills, shelves, change, paperwork, drawers, receipts.

## ------------------------------------------------------------ the tills
class Till extends Job:
	const G_ := [["beans", "BEANS", .85, .13], ["milk", "MILK", 1.45, .20], ["bread", "BREAD", 1.20, .18], ["crisps", "CRISPS", 1.10, .17], ["cheese", "CHEESE", 2.60, .12], ["eggs", "EGGS", 1.95, .15], ["cola", "COLA", 1.85, .19], ["soup", "SOUP", .95, .12], ["pizzabox", "PIZZA", 3.20, .20], ["shampoo", "SHAMPOO", 2.40, .17], ["lettuce", "LETTUCE", .75, .15], ["teabag", "TEA", 2.30, .14], ["cream", "CREAM", 1.35, .12], ["flour", "FLOUR", .99, .16], ["cake", "CAKE", 4.50, .18]]
	const A18 := [["wine", "WINE", 7.50, .26], ["whisky", "WHISKY", 16.0, .25], ["cans4", "LAGER", 5.00, .16], ["gbeer", "PALE ALE", 2.10, .20], ["spray", "SPRAY PAINT", 6.00, .18]]
	const LOOSE := [["apples", "APPLES", 1.60, .13], ["banana", "BANANAS", .90, .14], ["carrot", "CARROTS", .60, .13], ["potato", "POTATOES", 1.15, .13], ["onion", "ONIONS", .80, .12]]
	var belt := []; var bag := 0; var sum := 0.0; var ided := false; var cust: Human; var laser: MeshInstance3D; var flash_ := 0.0; var line := []; var disp: Label3D; var scale_: Label3D; var q_ := []; var nxt := 0.0; var who_ := 0
	func view() -> void: look(Vector3(.06, 1.12, 1.46), Vector3(.06, .24, -.10), 2.8, 1.46)
	func start() -> void:
		var n := 13 + level
		var l := []
		for i in n:
			l.append((A18 if R.randf() < .20 else (LOOSE if R.randf() < .22 else G_)).pick_random())
		if not l.any(func(x): return x in A18):
			l[4] = A18[0]
		q_ = l; total = n; _next_face()
	func _next_face() -> void:
		if cust:
			cust.queue_free()
		who_ += 1; cust = who(Look.fresh(R).duplicate(true), Vector3(.10, -1.0, -1.02), "idle", PI); cust.rotation.y = PI - .1; ided = false; btns.id.visible = true; cust.emote(.4)
	func extra() -> void: b("id", "SEE SOME ID", 0, _id, UI.ACID, 250.0)
	func _id() -> void:
		ready_ = true
		if not ided:
			ided = true
			cust.play("use", 1.2, true)
			Au.play("card")
			pop("BORN 1987", at(Vector3(.1, .45, -1.0)), Color("6af0d8"), 40)
	func build() -> void:
		wall(Color("2f6f6a"), -2.2, 3.2, Color("d9e6dc")); var m := MK.new(); m.box(Vector3(0, -.06, 0), Vector3(3.6, .10, 1.02), Color("c9d2da")); m.box(Vector3(0, -.50, .48), Vector3(3.5, .80, .06), Color("1f7f78")); m.box(Vector3(-.98, .0, -.05), Vector3(1.42, .024, .56), Color("23262e")); m.box(Vector3(-.98, .012, .255), Vector3(1.46, .05, .04), Color("e9eef2")); m.box(Vector3(-.98, .012, -.355), Vector3(1.46, .05, .04), Color("e9eef2"))
		m.box(Vector3(.0, .004, -.04), Vector3(.42, .03, .50), Color("aab4be")); m.box(Vector3(.0, .016, .02), Vector3(.24, .012, .22), Color("101820")); m.box(Vector3(.0, .17, -.31), Vector3(.30, .32, .05), Color("e9eef2")); m.box(Vector3(.0, .19, -.282), Vector3(.20, .18, .012), Color("101820")); m.box(Vector3(1.05, .0, -.02), Vector3(1.15, .02, .62), Color("b6c0c8")); m.box(Vector3(.42, .02, .36), Vector3(.30, .05, .22), Color("e9eef2")); put(m)
		for i in 12:
			line.append(glow(Vector3(.016, .004, .54), Vector3(-1.6 + i * .12, .014, -.05), Color("3a3f4a")))
		laser = glow(Vector3(.20, .004, .006), Vector3(0, .028, .02), Color("ff3040")); var s := MK.new(); s.box(Vector3(.42, .30, -.36), Vector3(.34, .22, .05), Color("23262e")); s.cyl(Vector3(.42, -.02, -.37), Vector3(.42, .22, -.37), .018, .018, 10, Color("8a94a0")); put(s); glow(Vector3(.30, .18, .004), Vector3(.42, .30, -.333), Color("0c2b2a")); disp = words("£0.00", Vector3(.42, .30, -.325), .085, Color("7dffcf")); scale_ = words("", Vector3(0, .19, -.27), .05, Color("ffcf5a")); disp.outline_size = 0; scale_.outline_size = 0
		for i in 2:
			var bg := MK.new()
			bg.box(Vector3(0, .15, 0), Vector3(.34, .30, .24), Color("e8f2ee") if i == 0 else Color("fbf6ea"), Vector2(1.04, 1.04))
			bg.box(Vector3(0, .15, .121), Vector3(.20, .10, .004), Color("1f9f92"))
			bg.box(Vector3(0, .301, 0), Vector3(.31, .004, .21), Color("47504f"))
			put(bg, Vector3(.96 + i * .44, 0, -.12))
		prod("gift", Vector3(1.46, 0, .26), .10); prod("mints", Vector3(.58, .0, .34), .07)
	func tick(d: float) -> void:
		for i in line.size():
			line[i].position.x = -1.62 + fposmod(i * .12 + (t * .12 if _room() else 0.0), 1.36)
		if ready_ and not ended:
			nxt -= d
			if nxt <= 0.0 and not q_.is_empty() and belt.size() < 5:
				var k: Array = q_.pop_front(); nxt = maxf(1.0, 2.3 - level * .22); var n := prod(k[0], Vector3(-1.72, .016, -.05 + R.randf_range(-.08, .08)), float(k[3]) * 1.12, R.randf_range(-.5, .5)); var q := thing(n, .10, {k = k, scan = false, w = 0.0}); belt.append(q)
				if k in A18 and R.randf() < .5 and belt.size() == 1:
					_next_face()
			var x := -.36
			for q in belt:
				if q != carry:
					q.n.position = q.n.position.move_toward(Vector3(x, .016, q.home.z), d * .5)
					x -= .27
		if not carry.is_empty():
			var p: Vector3 = carry.n.position; var on_: bool = absf(p.x) < .15 and absf(p.z - .02) < .22
			if on_ and not carry.scan:
				if carry.k in LOOSE:
					carry.w += d
					scale_.text = "%.2f kg" % (minf(carry.w / .45, 1.0) * (.3 + carry.k[2] * .4))
					if carry.w > .45:
						_beep(carry)
				elif carry.k in A18 and not ided:
					if not carry.has("told"):
						carry.told = true
						no_("18! ASK FOR ID", at(Vector3(0, .35, 0)), .5)
				else:
					_beep(carry)
			elif not on_ and carry.k in LOOSE and not carry.scan:
				carry.w = 0.0
				scale_.text = ""
		ease_(d); flash_ = maxf(0.0, flash_ - d * 4.0); laser.scale = Vector3(1, 1, 1 + flash_ * 9.0); cam.h_offset = 0.0
	func _room() -> bool: return belt.size() < 5 and not q_.is_empty()
	func _beep(q: Dictionary) -> void: q.scan = true; sum += q.k[2]; disp.text = G.gbp(sum); Au.play("beep", 1.15, -4); flash_ = 1.0; pop("%s  %s" % [q.k[1], G.gbp(q.k[2])], at(Vector3(0, .40, -.2)), CREAM, 34)
	func tap(p: Vector2, _i: int) -> void: grab(p); haul(p)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: haul(p, .07)
	func lift(_p: Vector2, _i: int) -> void:
		if carry.is_empty():
			return
		var q := carry; carry = {}; q.erase("to")
		if q.n.position.x > .50:
			q.live = false; belt.erase(q); var s := bag % 2; bag += 1; q.to = Vector3(.96 + s * .44, .30, -.12); Au.play("cloth", 1.0, -3); var tw := create_tween(); tw.tween_interval(.15); tw.tween_property(q.n, "scale", Vector3.ONE * .01, .18); tw.tween_callback(func(): things.erase(q); q.n.queue_free())
			if q.scan:
				good += 1.0
			else:
				no_("THAT WASN'T SCANNED", at(Vector3(.9, .4, 0)))
			if belt.is_empty() and q_.is_empty():
				good += clampf(left_ / limit, 0.0, .3) * total * .1
				finish()
	func note_() -> String: return "%d TO GO" % (q_.size() + belt.size())
	func bot(_d: float) -> void:
		for q in belt:
			if not q.n.position.x < -.8:
				if q.k in A18:
					_id()
		if belt.is_empty() or belt[0].n.position.x < -.5:
			ready_ = true
			return
		var q: Dictionary = belt[0]
		var a: Vector3 = q.n.position
		tap(at(a + Vector3(0, .03, 0)), 0)
		if carry.is_empty():
			return
		for i in 70:
			drag(at(Vector3(0, .07, .02)), Vector2.ZERO, 0)
			tick(.016)
		for i in 40:
			drag(at(Vector3(.9, .07, 0)), Vector2.ZERO, 0)
			tick(.016)
		lift(Vector2.ZERO, 0)

## ------------------------------------------------------------ filling up the shelves
class Shelf extends Job:
	const S := ["beans", "milk", "bread", "crisps", "cheese", "eggs", "cola", "soup", "flour", "teabag", "rice", "coffeej", "jam", "sugar", "oil", "tuna", "shampoo", "cream"]
	var gaps := []; var trolley := []; var lit := {}
	func view() -> void: look(Vector3(0, .66, 2.55), Vector3(0, .36, 0), 2.9, 1.98)
	func build() -> void:
		wall(Color("e4ecea"), -.62, 3.2); ground(Color("b9c6cc"), -.42, Vector2(9, 5)); var m := MK.new(); m.box(Vector3(0, .62, -.34), Vector3(2.30, 1.62, .04), Color("d5dde2"))
		for r in 4:
			m.box(Vector3(0, .30 + r * .36 - .02, -.14), Vector3(2.30, .03, .40), Color("f4f8f8"))
			m.box(Vector3(0, .30 + r * .36 - .03, .062), Vector3(2.30, .05, .012), Color("1f9f92"))
		for sx: float in [-1.0, 1.0]:
			m.box(Vector3(sx * 1.17, .52, -.14), Vector3(.05, 1.86, .44), Color("8a98a4"))
		put(m); words("FRESH & SAVE", Vector3(0, 1.50, -.20), .12, Color("1f7f78"))
	func start() -> void:
		var ks := S.duplicate()
		ks.shuffle()
		var n := 8 + level * 2
		var at_ := []
		for r in 4:
			for c in 6:
				at_.append([r, c])
		for i in at_.size():
			var k: String = ks[(at_[i][0] * 3 + at_[i][1] / 2) % ks.size()]; at_[i].append(k)
		at_.shuffle(); var mine := at_.slice(0, n)
		for q in at_:
			var p := Vector3(-.94 + q[1] * .376, .30 + q[0] * .36 - .002, -.10)
			if q in mine:
				gaps.append({p = p, k = q[2], full = false, n = glow(Vector3(.26, .008, .26), p + Vector3(0, .004, 0), Color("ffcf5a"))})
			else:
				for z in 2:
					prod(q[2], p + Vector3(.0, 0, .05 - z * .14), .21)
			if q[1] % 2 == 0:
				var l := words(_nm(q[2]), Vector3(p.x + .19, p.y - .03, .072), .036, Color("fff6e4"))
				l.outline_size = 0
		total = n
		var ord := mine.duplicate()
		ord.shuffle()
		for q in ord:
			trolley.append(q[2])
		for i in 4:
			_deal()
	func _nm(k: String) -> String: return {teabag = "TEA", coffeej = "COFFEE", bread = "BREAD", oil = "OLIVE OIL", tuna = "TUNA"}.get(k, k.to_upper())
	func _deal() -> void:
		if trolley.is_empty():
			return
		var used := things.map(func(q): return q.slot)
		for s in 4:
			if not s in used:
				var k: String = trolley.pop_front()
				var n := prod(k, Vector3(-.66 + s * .44, -.18, .62), .24)
				thing(n, .13, {k = k, slot = s, to = Vector3(-.66 + s * .44, -.18, .62)})
				return
	func tick(d: float) -> void:
		ease_(d)
		for q in gaps:
			if not q.full:
				q.n.scale = Vector3.ONE * (1.0 + .08 * sin(t * 5.0))
	func tap(p: Vector2, _i: int) -> void: grab(p); drag(p, Vector2.ZERO, 0)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if not carry.is_empty():
			var g := ray_z(p, .18)
			carry.to = Vector3(g.x, g.y - .10, .18)
	func lift(p: Vector2, _i: int) -> void:
		if carry.is_empty():
			return
		var q := carry; carry = {}; var g := ray_z(p, -.05); var bst := {}; var bd := .24
		for z in gaps:
			if not z.full:
				var d := Vector2(g.x - z.p.x, g.y - .10 - z.p.y).length()
				if d < bd:
					bd = d
					bst = z
		if bst.is_empty():
			q.to = q.home
			return
		if bst.k != q.k:
			no_("THAT'S %s" % _nm(bst.k), at(bst.p), .34)
			q.to = q.home
			return
		bst.full = true; bst.n.visible = false; q.live = false; q.to = bst.p; q.slot = -1; yes_("", Vector2.INF); Au.play("tin" if q.k in ["beans", "soup", "tuna"] else "drop"); _deal()
		if gaps.all(func(z): return z.full):
			finish()
	func note_() -> String: return "%d TO FILL" % gaps.filter(func(z): return not z.full).size()
	func bot(_d: float) -> void:
		for q in things:
			if q.live and q.slot >= 0:
				for z in gaps:
					if not z.full and z.k == q.k:
						tap(at(q.home), 0)
						lift(at(z.p + Vector3(0, .10, .05)), 0)
						return
		ready_ = true

## ------------------------------------------------------------ counting money out
class Change extends Job:
	const V := [50.0, 20.0, 10.0, 5.0, 2.0, 1.0, .5, .2, .1, .05]; const NC := {50.0: "c2605a", 20.0: "8a5fb0", 10.0: "c9803c", 5.0: "4f8f9a"}
	var want := 0.0; var put_ := 0.0; var pile := []; var spots := []; var asked := 0; var need := 7; var cust: Human; var disp: Label3D; var mine: Label3D; var dud := -1; var notes_ := []; var bad := false
	func view() -> void: look(Vector3(0, 1.25, 1.22), Vector3(0, .17, -.06), 2.3, 1.42)
	func build() -> void:
		wall(Color("2c4a6e"), -2.0, 3.2)
		top(Color("8a5a3a"), 3.6, 1.3, .0)
		var m := MK.new()
		m.box(Vector3(0, .012, .34), Vector3(1.90, .03, .46), Color("2a303c"))
		for i in 4:
			m.box(Vector3(-.72 + i * .36, .030, .24), Vector3(.33, .012, .20), Color("3b4452"))
		for i in 6:
			m.cyl(Vector3(-.75 + i * .30, .026, .47), Vector3(-.75 + i * .30, .034, .47), .068, .068, 20, Color("3b4452"))
		m.box(Vector3(0, .004, -.16), Vector3(.94, .012, .32), Color("2f7a5a"))
		put(m)
		for i in V.size():
			var p := Vector3(-.72 + i * .36, .045, .24) if i < 4 else Vector3(-.75 + (i - 4) * .30, .040, .47)
			spots.append(p)
			for z in 3:
				_money(V[i], p + Vector3(.004 * z, .006 * z, .003 * z), vp)
		var s := MK.new(); s.box(Vector3(-.86, .17, -.22), Vector3(.52, .28, .06), Color("23262e")); put(s); glow(Vector3(.46, .22, .004), Vector3(-.86, .17, -.188), Color("0c2b2a")); disp = words("", Vector3(-.86, .17, -.18), .10, Color("7dffcf")); disp.outline_size = 0; mine = words("", Vector3(0, .012, -.03), .065, CREAM, Vector3(-PI * .5, 0, 0)); var tin := MK.new(); tin.box(Vector3(.84, .05, -.20), Vector3(.34, .10, .24), Color("b23a3a")); tin.box(Vector3(.84, .101, -.20), Vector3(.20, .004, .03), Color("14101c")); put(tin); words("DUDS", Vector3(.84, .05, -.075), .07)
	func _money(v: float, p: Vector3, to: Node, fake := false) -> Node3D:
		var n := Node3D.new(); n.position = p; to.add_child(n); var m := MK.new(); var big := 1.35
		if v >= 5.0:
			var c := Color(NC[v])
			var h := Vector3(.145 + v * .0004, .003, .078) * 1.7
			m.box(Vector3.ZERO, h, c.lightened(.30))
			m.box(Vector3(0, .0005, 0), Vector3(h.x - .02, .0035, h.z - .02), c.lightened(.12))
			m.ball(Vector3(-h.x * .27, .002, 0), Vector3(.028, .0025, .036), Color("f4e6d2"))
			put(m, Vector3.ZERO, .002, n)
			if not fake:
				glow(Vector3(.014, .0042, h.z), Vector3(h.x * .16, .0005, 0), Color("dfe8ea"), n)
			write("£%d" % int(v), n, Vector3(h.x * .32, -.001, .0), .050, c.darkened(.55)); return n
		var r: float = {2.0: .046, 1.0: .038, .5: .044, .2: .035, .1: .038, .05: .028}[v] * big
		m.cyl(Vector3.ZERO, Vector3(0, .009, 0), r, r, 7 if v in [.5, .2] else 24, Color("d9b24a") if v in [2.0, 1.0] else Color("c7cfd8"))
		if v == 2.0:
			m.cyl(Vector3.ZERO, Vector3(0, .0095, 0), r * .70, r * .70, 24, Color("d3d9e0"))
		put(m, Vector3.ZERO, .002, n); write(("£%d" % int(v)) if v >= 1.0 else "%dp" % roundi(v * 100), n, Vector3(0, .005, 0), r * .85, Color("3a3020")); return n
	func start() -> void: need = 7 + level; total = need; _ask()
	func _ask() -> void:
		for q in pile:
			q[1].queue_free()
		pile.clear()
		put_ = 0.0
		asked += 1
		if asked > need:
			finish()
			return
		if cust:
			cust.queue_free()
		cust = who(Look.fresh(R).duplicate(true), Vector3(.30, -1.06, -1.05))
		want = snappedf([R.randf_range(1, 12), R.randf_range(8, 60), R.randf_range(30, 180)][clampi((asked + level) / 3, 0, 2)], .05)
		disp.text = G.gbp(want)
		mine.text = ""
		bad = R.randf() < .30
		if notes_.size() > 0:
			notes_[0].queue_free()
		notes_.clear()
		if bad:
			var v: float = [20.0, 50.0].pick_random()
			notes_ = [_money(v, Vector3(.46, .03, -.34), vp, true), v]
			notes_[0].rotation.y = .2
			cust.play("use", 1.0, true)
			pop("\"AND CHANGE THIS, WOULD YOU?\"", size * Vector2(.5, .22), CREAM, 30)
	func tap(p: Vector2, _i: int) -> void:
		if notes_.size() > 0 and at(notes_[0].position).distance_to(p) < 70.0:
			Au.play("notes")
			var n: Node3D = notes_[0]
			notes_.clear()
			bad = false
			yes_("NO SILVER STRIP. A DUD", Vector2.INF, .3)
			total += .3
			var tw := create_tween()
			tw.tween_property(n, "position", Vector3(.84, .12, -.20), .3)
			tw.tween_callback(n.queue_free)
			return
		for q in pile:
			if at(q[2]).distance_to(p) < 42.0:
				pile.erase(q)
				put_ -= q[0]
				q[1].queue_free()
				Au.play("coin", .9, -6)
				_sum()
				return
		var bst := -1; var bd := 74.0
		for i in spots.size():
			var d := at(spots[i]).distance_to(p)
			if d < bd:
				bd = d
				bst = i
		if bst < 0:
			return
		var v: float = V[bst]; var k := pile.filter(func(q): return (q[0] >= 5.0) == (v >= 5.0)).size(); var to := Vector3(-.34 + (k % 5) * .17, .014 + k * .002, -.24) if v >= 5.0 else Vector3(-.38 + (k % 9) * .095, .016, -.115 + (k / 9) * .07); var n := _money(v, spots[bst], vp); create_tween().tween_property(n, "position", to, .16).set_trans(Tween.TRANS_CUBIC); pile.append([v, n, to]); put_ += v; Au.play("notes" if v >= 5.0 else "coin", 1.0, -3); _sum()
	func _sum() -> void:
		mine.text = G.gbp(put_) if put_ > 0.0 else ""; mine.modulate = UI.CORAL if put_ > want + .001 else CREAM
		if absf(put_ - want) < .004:
			if bad:
				no_("YOU CHANGED A DUD", Vector2.INF, .3)
				total += .3
			else:
				pass
			yes_("TO THE PENNY")
			cust.emote(.9)
			var k := asked
			await get_tree().create_timer(.7 if UI.auto.is_empty() else .01).timeout
			if k == asked and not ended:
				_ask()
	func note_() -> String: return "%d OF %d" % [mini(asked, need), need]
	func tick(_d: float) -> void: pass
	func bot(_d: float) -> void:
		ready_ = true
		if notes_.size() > 0:
			poke(notes_[0].position)
			return
		for i in V.size():
			if V[i] <= want - put_ + .004:
				poke(spots[i])
				return

## ------------------------------------------------------------ a desk, a rule, a pile of forms and two stamps
class Desk extends Job:
	const WHAT := {retail = "rota", kitchen = "menu", bank = "loan", homes = "offer", garage = "jobcard", pt = "member", school = "trip", casino = "marker", health = "theatre_", tech = "deploy"}
	var doc := {}; var page: Node3D; var n_ := 0; var need := 8; var st := []; var busy_ := 0.0; var rule := ""; var rl: Label3D
	func view() -> void: look(Vector3(0, 1.42, .98), Vector3(0, .0, .04), 1.75, 1.08)
	func build() -> void:
		top(Color("7a4a32"), 3.6, 1.5); wall(Color("3a4a62"), -1.5); var m := MK.new(); m.box(Vector3(0, .004, .08), Vector3(.86, .008, .76), Color("2f5a4a")); put(m); bit("l_laptop", Vector3(-1.05, 0, -.40), .4) ; prod("mug", Vector3(1.05, 0, -.46), .12); bit("c_post", Vector3(-1.02, 0, .32), .2)
		for i in 2:
			var s := MK.new()
			var c: Color = [Color("2f9f6a"), Color("c8443c")][i]
			s.box(Vector3(0, .03, 0), Vector3(.20, .06, .13), c)
			s.cyl(Vector3(0, .06, 0), Vector3(0, .13, 0), .028, .034, 14, Color("3a2a22"))
			s.ball(Vector3(0, .15, 0), Vector3(.046, .036, .046), Color("3a2a22"))
			var k := put(s, Vector3(.72, 0, -.12 + i * .34))
			st.append(k)
			words(["YES", "NO"][i], Vector3(.72, .035, -.045 + i * .34), .06)
		var card := sheet(.60, .44, Color("ffe9a0"), Vector3(-.80, .003, -.02)); card.rotation.y = .07; write("THE RULE", card, Vector3(0, 0, -.165), .050, Color("a0442c")); rl = write("", card, Vector3(0, 0, .03), .036, Color("2a2230"), .54)
	func start() -> void: need = 7 + level; total = need; _new()
	func _new() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		doc = Papers.make(WHAT.get(o.get("who", "retail"), "rota"), R, n_ / 3 + level / 2); rl.text = doc.rule; page = sheet(.64, .72, Color("fbf8ee"), Vector3(0, .016, -1.2)); write(doc.title, page, Vector3(0, 0, -.30), .050, Color("23406a")); fit(page.get_child(1), .58)
		for i in doc.rows.size():
			var a := write(doc.rows[i][0], page, Vector3(-.15, 0, -.19 + i * .092), .034, Color("6a7080"))
			fit(a, .26)
			var v := write(doc.rows[i][1], page, Vector3(.16, 0, -.19 + i * .092), .042, Color("1b2230"))
			fit(v, .28)
		create_tween().tween_property(page, "position:z", .08, .28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Au.play("paper"); busy_ = .25
	func _stamp(yes: bool) -> void:
		if busy_ > 0.0 or n_ > need:
			return
		busy_ = 9.0; var s: Node3D = st[0 if yes else 1]; var h := s.position; var tw := create_tween(); tw.tween_property(s, "position", Vector3(.10, .12, .26), .12); tw.tween_property(s, "position:y", .02, .05); tw.tween_callback(func(): Au.play("stamp"); var l := write("APPROVED" if yes else "REFUSED", page, Vector3(.05, .002, .22), .085, Color("2f9f6a") if yes else Color("c8443c")); l.rotation.y = .18; cam.v_offset = .006); tw.tween_property(s, "position", h, .16)
		await get_tree().create_timer(.42 if UI.auto.is_empty() else .01).timeout
		if gone or ended:
			return
		cam.v_offset = 0.0
		if yes == doc.ok:
			yes_(["RIGHT", "SHARP EYES", "GOOD"].pick_random())
		else:
			no_(doc.why)
		var p := page
		var t2 := create_tween()
		t2.tween_interval(.35 if yes == doc.ok else 1.1)
		t2.tween_property(p, "position:x", 2.2 if yes else -2.2, .2)
		t2.tween_callback(p.queue_free)
		await get_tree().create_timer((.35 if yes == doc.ok else 1.1) if UI.auto.is_empty() else .01).timeout
		if gone or ended:
			return
		_new()
	func tap(p: Vector2, _i: int) -> void:
		for i in 2:
			if at(st[i].position + Vector3(0, .05, 0)).distance_to(p) < 95.0:
				_stamp(i == 0)
	func tick(d: float) -> void:
		if busy_ < 5.0:
			busy_ = maxf(0.0, busy_ - d)
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if busy_ <= 0.0:
			poke(st[0 if doc.ok else 1].position + Vector3(0, .05, 0))

## ------------------------------------------------------------ drawers
class Filing extends Job:
	const F := ["Abbott", "Achebe", "Bagshaw", "Bowyer", "Chubb", "Cripps", "Dade", "Ellery", "Fry", "Gale", "Hallett", "Hardy", "Ingram", "Jolliffe", "Keates", "Lush", "Mowlam", "Nutley", "Okoro", "Penhale", "Quick", "Rawles", "Samways", "Stickland", "Toop", "Udall", "Vine", "Wallbridge", "Yeo", "Zeal"]
	const GUESTS := ["Mr & Mrs Toop", "A Dr Keates", "The Hardys", "Miss Achebe", "A man called Clive"]
	var dr := []; var cur := {}; var n_ := 0; var need := 14; var cuts := []; var seen := []
	func view() -> void: look(Vector3(0, .90, 2.05), Vector3(0, .22, -.15), 2.7, 1.62)
	func build() -> void:
		var inn: bool = o.get("who", "") == "hotel"; wall(Color("54443c") if not inn else Color("2c4a5a"), -.95); top(Color("6b4630"), 3.6, .8, .55); var four: bool = level > 0; cuts = ["A-D", "E-H", "I-M", "N-R", "S-Z"] if not four else ["A-C", "D-G", "H-K", "L-N", "O-R", "S-Z"]
		for i in cuts.size():
			var c := i % 3; var r := i / 3; var x := (c - 1) * .74 if i < 3 else ((i - 3) - (cuts.size() - 4) * .5) * .74; var p := Vector3(x, .56 - r * .42, -.62); var m := MK.new(); m.box(p, Vector3(.70, .38, .46), Color("5f7a6a")); put(m); var f := Node3D.new(); f.position = p + Vector3(0, 0, .24); vp.add_child(f); var q := MK.new(); q.box(Vector3.ZERO, Vector3(.66, .34, .03), Color("7f9c8a")); q.box(Vector3(0, -.08, .03), Vector3(.20, .025, .03), Color("d9dfe4")); q.box(Vector3(0, .06, .018), Vector3(.28, .11, .006), Color("fbf8ee")); q.box(Vector3(0, -.14, -.16), Vector3(.60, .02, .30), Color("7f9c8a")); put(q, Vector3.ZERO, .004, f); var l := words(cuts[i], Vector3(0, .06, .026), .09, Color("23303a"), Vector3.ZERO, f); l.outline_size = 0; dr.append(f)
	func start() -> void: need = 14 + level * 2; total = need; _new()
	func _new() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		var nm: String = F.pick_random()
		while nm in seen.slice(-8):
			nm = F.pick_random()
		seen.append(nm); var n := Node3D.new(); n.position = Vector3(R.randf_range(-.08, .08), .012, .95); vp.add_child(n); var m := MK.new(); m.box(Vector3.ZERO, Vector3(.48, .018, .34), Color(["e8c98a", "e2b8a0", "b8d0c0"].pick_random())); m.box(Vector3(-.13, .0, -.185), Vector3(.18, .016, .05), Color("f2dcae")); m.box(Vector3(.01, .003, .0), Vector3(.44, .018, .30), Color("fbf8ee")); put(m, Vector3.ZERO, .003, n); var l := write(nm.to_upper(), n, Vector3(0, .008, -.01), .085); fit(l, .42); write(["re: a hedge", "re: a dog", "re: the boat", "re: a wall", "re: nothing, really", "re: her brother"].pick_random(), n, Vector3(0, .008, .09), .040, Color("7a8090")); cur = thing(n, .22, {k = nm, snd = "paper", to = Vector3(0, .012, .50)})
	func _of(nm: String) -> int:
		for i in cuts.size():
			if nm[0] >= cuts[i][0] and nm[0] <= cuts[i][2]:
				return i
		return 0
	func _under(p: Vector2) -> int:
		var bst := -1
		var bd := 130.0
		for i in dr.size():
			var d := at(dr[i].position).distance_to(p)
			if d < bd:
				bd = d
				bst = i
		return bst
	func tick(d: float) -> void:
		ease_(d); var u := _under(at(carry.n.position)) if not carry.is_empty() else -1
		for i in dr.size():
			dr[i].position.z = lerpf(dr[i].position.z, -.38 + (.20 if i == u else 0.0), 1.0 - exp(-d * 14.0))
		if not carry.is_empty():
			carry.n.rotation.x = lerp_angle(carry.n.rotation.x, .9, d * 9.0)
		elif not cur.is_empty() and cur.live:
			cur.n.rotation.x = lerp_angle(cur.n.rotation.x, 0.0, d * 9.0)
	func tap(p: Vector2, _i: int) -> void: grab(p); drag(p, Vector2.ZERO, 0)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void:
		if carry.is_empty():
			return
		var a := ray(p, .1); var z := clampf(a.z, -.10, .6); var g := ray_z(p, z); carry.to = Vector3(g.x, maxf(.05, g.y), z)
	func lift(p: Vector2, _i: int) -> void:
		if carry.is_empty():
			return
		var q := carry
		carry = {}
		var u := _under(p)
		if u < 0:
			q.to = Vector3(0, .012, .50)
			return
		q.live = false; things.erase(q); q.to = dr[u].position; var tw := create_tween(); tw.tween_property(q.n, "position", dr[u].position + Vector3(0, -.05, -.05), .12); tw.parallel().tween_property(q.n, "scale", Vector3.ONE * .4, .12); tw.tween_callback(q.n.queue_free); Au.play("slide", 1.5, -7)
		if u == _of(q.k):
			yes_("", Vector2.INF)
			Au.play("door", 1.5, -8)
		else:
			no_("%s IS %s" % [q.k.to_upper(), cuts[_of(q.k)]], at(dr[u].position))
		_new()
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if not cur.is_empty() and cur.live and cur.n.position.z < .6:
			tap(at(cur.n.position), 0)
			lift(at(dr[_of(cur.k)].position), 0)

## ------------------------------------------------------------ this pile, that pile, the other pile
class Sorting extends Job:
	const SETS := {
		fish = {bins = ["MACKEREL", "CRAB", "THE GULL'S"], cols = ["3f7fa8", "c8603c", "6a6f78"], things = []},
		flip = {bins = ["KEEP", "SELL", "THE TIP"], cols = ["3f8f6a", "d8a03c", "6a6f78"], things = [["lp1", 0], ["lp2", 0], ["cardalbum", 0], ["glasses", 1], ["teddy", 1], ["chess", 1], ["kettle", 1], ["lantern", 1], ["jigsaw", 1], ["mess", 2], ["fixit", 2], ["paper", 2], ["balaclava", 2], ["robotb", 0]]},
		wash = {bins = ["WHITES", "COLOURS", "WOOL: BY HAND"], cols = ["e8eef2", "b0533f", "6a5fa0"], things = []}}
	var bins := []; var cur := {}; var n_ := 0; var need := 16; var set_ := {}; var nxt := 0.0; var live_ := []; var kind_ := "flip"
	func view() -> void: look(Vector3(0, 1.25, 1.50), Vector3(0, .07, .06), 2.1, 1.12)
	func build() -> void:
		kind_ = o.get("who", "flip"); set_ = SETS[kind_]; var c := {fish = Color("7f95a0"), flip = Color("8a6a4c"), wash = Color("c6d6da")}[kind_] as Color; top(c, 3.8, 1.9); wall({fish = Color("2f5f78"), flip = Color("6a5448"), wash = Color("4f8f9a")}[kind_], -1.6)
		for i in 3:
			var m := MK.new()
			var h := Color(set_.cols[i])
			var p := Vector3((i - 1) * .78, 0, -.52)
			for e: Array in [[Vector3(-.30, .13, 0), Vector3(.03, .26, .46)], [Vector3(.30, .13, 0), Vector3(.03, .26, .46)], [Vector3(0, .13, -.22), Vector3(.62, .26, .03)], [Vector3(0, .13, .22), Vector3(.62, .26, .03)], [Vector3(0, .01, 0), Vector3(.60, .02, .44)]]:
				m.box(e[0], e[1], h if e[1].y > .1 else h.darkened(.5))
			put(m, p)
			bins.append(p)
			var l := words(set_.bins[i], p + Vector3(0, .13, .245), .085)
			fit(l, .56)
		var b_ := MK.new(); b_.box(Vector3(0, .01, .34), Vector3(3.8, .02, .42), Color("2a303a")); put(b_)
	func start() -> void: need = 15 + level * 2; total = need
	func _make(i: int) -> Dictionary:
		var n: Node3D; var x := -1.9
		if kind_ == "flip":
			var q: Array = set_.things.pick_random()
			n = prod(q[0], Vector3(x, .02, .34), .24, R.randf_range(-.6, .6))
			return {n = n, k = q[1]}
		n = Node3D.new(); n.position = Vector3(x, .04, .34); vp.add_child(n); var m := MK.new()
		if kind_ == "fish":
			var k := i % 3 if R.randf() < .4 else R.randi() % 3
			if k == 1:
				Stalls.plush("crab", Color(["c8502c", "b8442c", "d8703c"].pick_random()), m, Vector3(0, -.02, 0), 1.25)
			else:
				var c := Color("4f8fb0") if k == 0 else Color("8a8f86")
				for s in 7:
					var u := s / 6.0
					var r := sin(u * PI * .92 + .18) * .050
					m.ball(Vector3(-.16 + u * .30, .0, 0), Vector3(.045, maxf(.014, r * .75), maxf(.012, r)), c.lerp(Color("dfe8ea"), .25 if s % 2 else 0.0))
				m.box(Vector3(.185, .0, 0), Vector3(.06, .012, .10), c.darkened(.15))
				m.ball(Vector3(-.155, .020, .024), Vector3(.011, .011, .011), Color("fbf8ee"))
				m.ball(Vector3(-.158, .024, .029), Vector3(.006, .006, .006), Color("101018"))
				if k == 2:
					for s in 3:
						m.cyl(Vector3(-.08 + s * .07, .035, -.03), Vector3(-.06 + s * .07, .040, .035), .006, .006, 6, Color("5a6058"))
					m.ball(Vector3(.02, .05, 0), Vector3(.02, .02, .02), Color("7ac05a")) # it has gone off
			put(m, Vector3.ZERO, .004, n); return {n = n, k = k}
		var k2 := R.randi() % 3; var col: Color = [Color("f6f8fa"), Color(["c8443c", "3f7fd8", "3f9f5a", "e8a03c", "2a3050"].pick_random()), Color(["b8a08a", "8a7a9a", "9a8a6a"].pick_random())][k2]; var sock := R.randf() < .4
		if sock:
			m.box(Vector3(0, .0, -.05), Vector3(.08, .03, .18), col)
			m.box(Vector3(.045, .0, .055), Vector3(.16, .03, .075), col)
			m.box(Vector3(0, .001, -.145), Vector3(.084, .032, .03), col.darkened(.2) if k2 else Color("c8d2da"))
		else:
			m.box(Vector3.ZERO, Vector3(.20, .03, .26), col)
			for e: float in [-1.0, 1.0]:
				m.box(Vector3(e * .135, 0, -.075), Vector3(.10, .028, .10), col, Vector2.ONE)
			m.box(Vector3(0, .002, -.12), Vector3(.08, .03, .03), col.darkened(.35))
		if k2 == 2:
			for s in 5:
				m.box(Vector3(0, .016, -.09 + s * .045), Vector3(.18 if not sock else .06, .006, .018), col.lightened(.18))
		put(m, Vector3.ZERO, .004, n); n.rotation.y = R.randf_range(-.5, .5); return {n = n, k = k2}
	func tick(d: float) -> void:
		if ready_ and not ended:
			nxt -= d
			if nxt <= 0.0 and n_ < need:
				nxt = maxf(.95, 1.9 - level * .15 - n_ * .03)
				n_ += 1
				var q := _make(n_)
				live_.append(thing(q.n, .15, {k = q.k, snd = "splash" if kind_ == "fish" else ("cloth" if kind_ == "wash" else "drop")}))
			for q in live_.duplicate():
				if q != carry and q.live:
					q.n.position.x += d * (.42 + level * .04)
					q.n.position.z = lerpf(q.n.position.z, .34, d * 8.0)
					q.n.position.y = lerpf(q.n.position.y, .04, d * 8.0)
				if q.n.position.x > 1.55 and q != carry:
					live_.erase(q)
					things.erase(q)
					q.n.queue_free()
					no_("MISSED ONE", at(Vector3(1.2, .1, .34)))
			if n_ >= need and live_.is_empty():
				finish()
		if not carry.is_empty() and carry.has("to"):
			carry.n.position = carry.n.position.lerp(carry.to, 1.0 - exp(-d * 20.0))
	func tap(p: Vector2, _i: int) -> void: grab(p); haul(p, .16)
	func drag(p: Vector2, _r: Vector2, _i: int) -> void: haul(p, .16)
	func lift(p: Vector2, _i: int) -> void:
		if carry.is_empty():
			return
		var q := carry
		carry = {}
		q.erase("to")
		var g := ray(p, .16)
		if g.z > .0:
			return
		var b_ := clampi(roundi(g.x / .78) + 1, 0, 2); q.live = false; live_.erase(q); things.erase(q); var tw := create_tween(); tw.tween_property(q.n, "position", bins[b_] + Vector3(0, .05, 0), .14); tw.tween_property(q.n, "scale", Vector3.ONE * .01, .1); tw.tween_callback(q.n.queue_free); Au.play("splash" if kind_ == "fish" else "drop", 1.0, -5)
		if b_ == q.k:
			yes_("", Vector2.INF)
		else:
			no_({fish = "SNIFF IT FIRST", flip = "THAT WAS WORTH SOMETHING" if b_ == 2 else "NOBODY WANTS THAT", wash = "PINK. ALL OF IT, PINK"}[kind_], at(bins[b_]))
	func note_() -> String: return "%d TO GO" % (need - n_ + live_.size())
	func bot(_d: float) -> void:
		ready_ = true
		if not live_.is_empty():
			var q: Dictionary = live_[0]
			if q.n.position.x > -1.1:
				tap(at(q.n.position), 0)
				lift(at(bins[q.k] + Vector3(0, .16, 0)), 0)

## ------------------------------------------------------------ receipts that have to add up
class Ledger extends Job:
	const WHAT := ["Chalk", "Diesel", "Stamps", "Lunch, 'client'", "Nails", "Paint", "A ladder", "Tea bags", "Printer ink", "Parking", "Rope", "Window cleaner", "Flowers", "Bin bags", "Light bulbs", "A new kettle"]
	var rec := []; var want := 0.0; var n_ := 0; var need := 5; var l_want: Label3D; var l_sum: Label3D; var ans := []; var busy_ := false; var bank_: Node3D
	func view() -> void: look(Vector3(0, 1.38, .92), Vector3(0, 0, .02), 2.0, 1.12)
	func build() -> void:
		wall(Color("5a6a7a"), -1.2); top(Color("a07a52"), 3.6, 1.5); bank_ = sheet(.56, .80, Color("eef4fb"), Vector3(.74, .004, .0)); write("BANK STATEMENT", bank_, Vector3(0, 0, -.32), .046, Color("23406a")); write("one payment out", bank_, Vector3(0, 0, -.20), .034, Color("7a8090")); l_want = write("", bank_, Vector3(0, 0, -.08), .10, Color("1b2230")); write("yours so far", bank_, Vector3(0, 0, .10), .034, Color("7a8090")); l_sum = write("", bank_, Vector3(0, 0, .22), .09, Color("2f9f6a")); prod("mug", Vector3(-1.05, 0, -.45), .12); prod("papers", Vector3(1.2, 0, -.5), .14)
	func start() -> void: need = 4 + mini(level, 2); total = need; _new()
	func _new() -> void:
		n_ += 1
		if n_ > need:
			finish()
			return
		for q in rec:
			q.n.queue_free()
		rec.clear(); var ks := WHAT.duplicate(); ks.shuffle(); var m := 6; var used := []; ans = range(m); ans.shuffle(); ans = ans.slice(0, 2 if n_ < 3 else 3); want = 0.0
		for i in m:
			var v := 0.0
			while v == 0.0 or v in used:
				v = snappedf(R.randf_range(1.5, 30.0), .5 if n_ < 4 else .25)
			used.append(v)
			if i in ans:
				want += v
			var n := sheet(.30, .34, Color("fffdf4"), Vector3(-.92 + (i % 3) * .43, .004 + i * .001, -.20 + (i / 3) * .42)); n.rotation.y = R.randf_range(-.10, .10); var a := write(ks[i], n, Vector3(0, 0, -.09), .042, Color("4a5060")); fit(a, .26); write(G.gbp(v), n, Vector3(0, 0, .05), .070); rec.append({n = n, v = v, on = false})
		l_want.text = G.gbp(want); l_sum.text = ""; Au.play("paper"); busy_ = false
	func got_() -> float: return rec.reduce(func(a, q): return a + (q.v if q.on else 0.0), 0.0)
	func tap(p: Vector2, _i: int) -> void:
		if busy_:
			return
		for q in rec:
			if at(q.n.position).distance_to(p) < 78.0:
				q.on = not q.on; Au.play("paper", 1.2, -3); create_tween().tween_property(q.n, "position:y", .07 if q.on else .006, .12); var s := got_(); l_sum.text = G.gbp(s) if s > 0.0 else ""; l_sum.modulate = UI.CORAL if s > want + .001 else Color("2f9f6a")
				if absf(s - want) < .004:
					busy_ = true
					yes_("THAT'S IT")
					Au.play("stamp")
					await get_tree().create_timer(.8 if UI.auto.is_empty() else .01).timeout
					if not ended and not gone:
						_new()
				elif s > want:
					pop("TOO MUCH", at(bank_.position), Color("ff6a5a"), 36)
				return
	func tick(_d: float) -> void: pass
	func note_() -> String: return "%d OF %d" % [mini(n_, need), need]
	func bot(_d: float) -> void:
		ready_ = true
		if not busy_:
			for i in rec.size():
				if rec[i].on != (i in ans):
					poke(rec[i].n.position)
					return
