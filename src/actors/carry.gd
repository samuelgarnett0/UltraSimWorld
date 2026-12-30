class_name Carry
extends Node3D
## What he is carrying home. Carrier bags and shopping baskets hang from the hands by their own weight, swing when he moves, and are kept off his legs.
## The shopping itself, until it is put away: G.s.haul = {bags: ["costless", ...], items: [["i:eggs", 2], ...], worth}
const GRIP := Vector3(-.036, -.088, -.012)
const ROOM := .186 # how far out from the middle the side of a leg gets
class Bag:
	var n: MeshInstance3D; var side := 0; var deep := .15; var tall := .42; var a := Vector2.ZERO; var v := Vector2.ZERO; var out := 0.0; var splay := 0.0; var firm := false; var down := Vector3.INF
var h: Human; var bags := []; var _p := [Vector3.ZERO, Vector3.ZERO]; var _pv := [Vector3.ZERO, Vector3.ZERO]; var kind := ""; var _ac := [Vector3.ZERO, Vector3.ZERO]

static func on(who: Human) -> Carry:
	if who.has_meta("carry") and is_instance_valid(who.get_meta("carry")): return who.get_meta("carry")
	var c := Carry.new(); c.h = who; c.process_priority = 60; who.add_child(c); who.set_meta("carry", c); return c
static func off(who: Human) -> void: if who and who.has_meta("carry") and is_instance_valid(who.get_meta("carry")): (who.get_meta("carry") as Carry).show_(""); 
## "" for nothing, "basket:7" for a basket with seven things in it, or "bags:costless,bakery"
func show_(k: String) -> void:
	if k == kind: return
	kind = k; for b: Bag in bags: b.n.queue_free()
	bags = []
	if k.begins_with("basket:"): _add(basket(int(k.get_slice(":", 1))), 0, .24, .30); (bags[-1] as Bag).firm = true
	elif k.begins_with("left:"): var l := k.get_slice(":", 1).split(","); for i in mini(l.size(), 2): _add(bag(l[i], i), 1, .15, .42); (bags[-1] as Bag).splay = i * .37
	elif k.begins_with("down:"): # stood beside him while he sits: "down:0.45:costless,bakery" is how high the floor or seat is
		var l := k.get_slice(":", 2).split(","); for i in l.size(): _add(bag(l[i], i), 1, .15, .42); (bags[-1] as Bag).down = Vector3(float(k.get_slice(":", 3)) if k.get_slice_count(":") > 3 else .50, float(k.get_slice(":", 1)) + .425, -.02 - .20 * i)
	elif k.begins_with("bags:"):
		var l := k.get_slice(":", 1).split(","); for i in l.size(): _add(bag(l[i], i), 1 - i % 2, .15, .42); (bags[-1] as Bag).splay = .37 if i > 1 else 0.0
	if k.begins_with("down:"):
		if h.fing: h.fing.load_ = Vector2.ZERO
	elif h.fing: h.fing.load_ = Vector2(1.0 if bags.any(func(b): return b.side == 0) else 0.0, 1.0 if bags.any(func(b): return b.side == 1) else 0.0)
	if h.flex: h.flex.wide = 1.0 if k.begins_with("basket:") else 0.0; h.flex.load_ = h.fing.load_ if h.fing else Vector2.ZERO
	_p = [Vector3.ZERO, Vector3.ZERO]
func _add(m: MeshInstance3D, side: int, deep: float, tall: float) -> void: var b := Bag.new(); b.n = m; b.side = side; b.deep = deep; b.tall = tall; add_child(m); bags.append(b)
var _due := 0.0; var _tied := false
func _process(d: float) -> void: # hung only once the body has finished moving for this frame: the arm that is read any sooner is not yet the arm that is drawn
	if bags.is_empty() or h == null or h.skel == null: return
	if not _tied: _tied = true; h.skel.skeleton_updated.connect(func(): if _due > 0.0: var dd := _due; _due = 0.0; _hang(dd))
	if _due > .12: _due = 0.0; _hang(d) # nothing moves him just now
	_due += d
func _hang(d: float) -> void:
	if bags.is_empty() or h == null or h.skel == null or not is_visible_in_tree(): return
	d = clampf(d, .001, .05); var g := h.global_transform; var inv := g.affine_inverse(); var acc := [Vector3.ZERO, Vector3.ZERO]; var at := [Vector3.ZERO, Vector3.ZERO]
	for s in 2:
		var x := h.skel.global_transform * h.skel.get_bone_global_pose(Human.HA_R if s == 0 else Human.HA_L); var p := x * (GRIP if s == 0 else Vector3(-GRIP.x, GRIP.y, GRIP.z)); at[s] = p
		if _p[s] == Vector3.ZERO or p.distance_to(_p[s]) > 1.0: _pv[s] = Vector3.ZERO
		else: var v: Vector3 = (p - _p[s]) / d; _ac[s] = (_ac[s] as Vector3).lerp(inv.basis * ((v - _pv[s]) / d).limit_length(14.0), 1.0 - exp(-d * 9.0)); acc[s] = _ac[s]; _pv[s] = _pv[s].lerp(v, 1.0 - exp(-d * 22.0))
		_p[s] = p
	for b: Bag in bags:
		if b.down != Vector3.INF: b.n.transform = Transform3D(Basis(Vector3.UP, .2), b.down); continue
		var L := b.tall * .72; var ac: Vector3 = acc[b.side]; var sx := 1.0 if b.side == 0 else -1.0 # his right hand is on +x
		b.v += (-b.a * 9.8 / L - b.v * 4.2 + Vector2(ac.z, -ac.x) / L * .55) * d; b.a += b.v * d; b.a = b.a.clamp(Vector2(-.38, -.30), Vector2(.38, .30))
		var o: Vector3 = inv * at[b.side]; var need: float = ROOM + b.deep * .5 - absf(o.x); b.out = lerpf(b.out, clampf(need / b.tall * 1.3, 0.0, .55), 1.0 - exp(-d * 18.0)) # leans away from the leg rather than through it
		var o0 := b.out + b.splay; var rz := sx * clampf(b.a.y * sx + o0, o0, .85)
		if b.firm: rz = clampf(b.a.y * .5, -.10, .10); o.x += sx * clampf(need, 0.0, .05) * .5
		var low := maxf(0.0, .03 + b.tall - o.y); b.n.transform = Transform3D(Basis.from_euler(Vector3(b.a.x, 0, rz)), o + Vector3(0, low, 0)) # and never through the floor
# ------------------------------------------------------------ what they look like
const LOOK := {"costless": ["f4f6fa", "19808a", "c9f227"], "": ["c8a678", "8a5f38", "f4ead4"]}
static func bag(k: String, seed_ := 0) -> MeshInstance3D:
	var r := RandomNumberGenerator.new(); r.seed = hash([k, seed_]); var m := MK.new(); var paper := not LOOK.has(k); var c: Array = LOOK.get(k, LOOK[""]); var c0 := Color(c[0]); var c1 := Color(c[1]) if not paper else Trading.hue(k); var c2 := Color(c[2])
	# height, half its length, half its thickness
	var P := [[-.115, .118, .030], [-.150, .132, .052], [-.220, .140, .070], [-.300, .142, .075], [-.370, .134, .072], [-.415, .112, .056], [-.425, .070, .032]] if not paper else [[-.120, .120, .062], [-.200, .122, .064], [-.300, .122, .064], [-.400, .122, .064], [-.405, .116, .060]]
	var N := 14; var ring := []
	for i in P.size():
		var l := []
		for j in N: var a := j * TAU / N; var q := Vector2(cos(a), sin(a)); var p := .42 if not paper else .16; var x := signf(q.x) * pow(absf(q.x), p + .15); var z := signf(q.y) * pow(absf(q.y), p); var cr := 0.0 if paper else r.randf_range(-.006, .006); l.append(Vector3(z * (float(P[i][2]) + cr), float(P[i][0]) + cr * .5, x * (float(P[i][1]) + cr)))
		ring.append(l)
	for i in P.size() - 1:
		for j in N: var k2 := (j + 1) % N; var band: bool = i == (2 if not paper else 1); m.quad(ring[i][j], ring[i][k2], ring[i + 1][k2], ring[i + 1][j], c1 if band else (c0 if i < P.size() - 2 else c0.darkened(.10)))
	var bot := []; for j in N: bot.append(ring[-1][j])
	for j in range(1, N - 1): m.tri(bot[0], bot[j], bot[j + 1], c0.darkened(.2))
	for s: float in [-1.0, 1.0]: # the handles, up into the hand
		var hx := s * (.026 if not paper else .058); var pr := Vector3(hx, float(P[0][0]) - .01, -.055)
		for q in [Vector3(hx * .6, -.055, -.050), Vector3(s * .006, -.012, -.030), Vector3(s * .004, .002, 0), Vector3(s * .006, -.012, .030), Vector3(hx * .6, -.055, .050), Vector3(hx, float(P[0][0]) - .01, .055)]: m.cyl(pr, q, .0085 if not paper else .0042, .0085 if not paper else .0042, 6, c0.darkened(.06) if not paper else c0.darkened(.3)); pr = q
	for s: float in [-1.0, 1.0]: m.box(Vector3(s * (float(P[3][2]) + .001 if not paper else .0650), -.262 if not paper else -.30, 0), Vector3(.003, .036, .070), c2) # the badge
	# whatever would not go down
	match (seed_ + r.randi() % 3) % 4 if not paper else 9:
		0: m.cyl(Vector3(.0, -.20, .03), Vector3(.01, -.035, .085), .021, .018, 9, Color("d9a45a")); m.ball(Vector3(-.01, -.115, -.05), Vector3(.030, .034, .040), Color("5a9a48"), 9, 6)
		1: m.cyl(Vector3(0, -.16, -.05), Vector3(0, -.085, -.05), .024, .024, 12, Color("f8f8f4")); m.cyl(Vector3(0, -.085, -.05), Vector3(0, -.070, -.05), .015, .015, 10, Color("3a7ac8")); m.box(Vector3(0, -.115, .045), Vector3(.045, .07, .06), Color("e8a53a"))
		2: for q in 5: m.cyl(Vector3(0, -.16, .02 + q * .008), Vector3(r.randf_range(-.02, .02), -.045 - r.randf() * .02, .03 + q * .016), .006, .004, 5, Color("6fae4c"))
		3: m.box(Vector3(0, -.105, .0), Vector3(.05, .06, .10), Color("c8424a")); m.ball(Vector3(0, -.110, -.075), Vector3.ONE * .032, Color("e87a30"), 10, 7)
	return _done(m)
static func basket(n: int) -> MeshInstance3D:
	var m := MK.new(); var c := Color("19808a"); var y0 := -.29; var hl := .190; var hw := .118; var top := -.125; var r := RandomNumberGenerator.new(); r.seed = 5
	m.box(Vector3(0, y0, 0), Vector3(hw * 1.75, .010, hl * 1.80), c.darkened(.25))
	for s: float in [-1.0, 1.0]:
		m.box(Vector3(s * hw, top, 0), Vector3(.022, .026, hl * 2 + .022), c.lightened(.12)); m.box(Vector3(0, top, s * hl), Vector3(hw * 2, .026, .022), c.lightened(.12)); m.box(Vector3(s * hw * .985, top - .045, 0), Vector3(.006, .066, hl * 2), c); m.box(Vector3(0, top - .045, s * hl * .985), Vector3(hw * 2, .066, .006), c)
		for i in 9: var z := lerpf(-hl, hl, i / 8.0); m.cyl(Vector3(s * hw, top, z), Vector3(s * hw * .88, y0, z * .9), .0036, .0036, 5, c, false)
		for i in 5: var x := lerpf(-hw, hw, i / 4.0); m.cyl(Vector3(x, top, s * hl), Vector3(x * .88, y0, s * hl * .9), .0036, .0036, 5, c, false)
		for q: float in [.33, .66]: var y := lerpf(top, y0, q); var f := lerpf(1.0, .88, q); m.box(Vector3(s * hw * f, y, 0), Vector3(.005, .006, hl * 2 * f), c); m.box(Vector3(0, y, s * hl * f), Vector3(hw * 2 * f, .006, .005), c)
	for s: float in [-1.0, 1.0]: # two hoops, one from each end of the rim, that meet in the fist
		var pr := Vector3(-hw * .96, top + .004, s * hl * .52)
		for q in [Vector3(-hw * .90, top + .055, s * hl * .44), Vector3(-hw * .55, -.030, s * .060), Vector3(-.045, -.004, s * .014), Vector3(.045, -.004, s * .014), Vector3(hw * .55, -.030, s * .060), Vector3(hw * .90, top + .055, s * hl * .44), Vector3(hw * .96, top + .004, s * hl * .52)]: m.cyl(pr, q, .0085, .0085, 8, Color("f1efe6")); m.ball(q, Vector3.ONE * .0085, Color("f1efe6"), 8, 5); pr = q
	var C := ["e8a53a", "c8424a", "f4f4ee", "5a9a48", "7a5ab0", "e87a30", "3a7ac8", "d9a45a"]; for i in mini(n, 12):
		var col := Color(C[(i * 5 + 1) % 8]); var x: float = [-.055, .05][i % 2] + r.randf_range(-.012, .012); var z := -.13 + (i / 2) % 3 * .125; var y := y0 + .045 + (i / 6) * .070
		match i % 3:
			0: m.box(Vector3(x, y, z), Vector3(.062, .085, .085), col)
			1: m.cyl(Vector3(x, y - .035, z), Vector3(x, y + .040, z), .033, .033, 12, col); m.cyl(Vector3(x, y + .040, z), Vector3(x, y + .044, z), .034, .034, 12, Color("d8dce6"))
			2: m.ball(Vector3(x, y, z), Vector3.ONE * .038, col, 10, 7)
	return _done(m)
static func _done(m: MK) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m.commit(Mats.toon(.0045)); return n
# ------------------------------------------------------------ the shopping
static func haul() -> Dictionary: return G.s.get("haul", {})
static func got(shop: String, items: Array, worth: float) -> void: ## paid for (or not) and in a bag
	var q := haul(); if q.is_empty(): q = {bags = [], items = [], worth = 0.0}; G.s.haul = q
	var n := 0; for i in items: n += int(i[1])
	q.items.append_array(items); q.worth = float(q.worth) + worth
	for i in clampi(ceili(n / 6.0), 1, 4): if q.bags.size() < 4: q.bags.append(shop)
static func none() -> void: G.s.erase("haul")
static func take_back() -> String: ## somebody else has it now
	var q := haul(); if q.is_empty(): return ""
	for i in q.items:
		var id: String = str(i[0]).get_slice(":", 1)
		match str(i[0])[0]:
			"i": _less(Pantry.box(), id, int(i[1]) * int(Pantry.ING[id][2]))
			"x": _less(G.s.get("snacks", {}), id, int(i[1]))
			"k": Pantry.kit().erase(id)
	var n: int = q.bags.size(); none(); return "the shopping" if n < 2 else "all %d bags of shopping" % n
static func _less(d: Dictionary, id: String, n: int) -> void: if d.has(id): d[id] = int(d[id]) - n; if d[id] <= 0: d.erase(id)
static func want(p: Player) -> String: ## what should be in his hands this minute
	var w := p.w; if p.dead or w == null: return ""
	var bg := ",".join(PackedStringArray(haul().get("bags", [])))
	if p.car: return "" if bg == "" or not p.car.L.has("seat") else "down:.42:%s:%.2f" % [bg, -2.0 * float(p.car.L.seat[0]) / .9] # on the passenger seat
	if bg != "" and p.h.cur == "window": return "down:.45:" + bg # on the empty seat beside him
	if bg != "" and w.rides.on and not w.inside: return "bags:" + bg # over the handlebars
	if w.rides.on or not Settle.on.is_empty(): return "down:0:" + bg if bg != "" and not w.rides.on and Settle.on.get("out", false) else ""
	if w.inside and w.acts and w.acts.trade.count() > 0: return "basket:%d" % w.acts.trade.count()
	var q := haul(); return "" if q.is_empty() or w.fighting() or w.in_home != -1 and w.burgle.is_empty() else ("left:" if p.h.held else "bags:") + ",".join(PackedStringArray(q.bags))
## Home. The bags go down by the door, and everything finds its shelf.
static func unpack(w: World) -> void:
	var q := haul(); var n: int = q.bags.size(); var p := w.player; var c := on(p.h); c.show_("bags:" + ",".join(PackedStringArray(q.bags)))
	if UI.auto.is_empty(): p.h.play("kneel"); await w.get_tree().create_timer(.5).timeout
	var side := p.global_basis.x; var fl := p.global_position.y
	for i in n: # they stand on the floor until he next goes out
		var b := bag(q.bags[i], i); w.inside.add_child(b); b.global_position = p.global_position + side * (.42 + .20 * (i / 2)) * (1.0 if i % 2 == 0 else -1.0) + Vector3(0, .425, 0) - p.global_basis.z * .12; b.global_position.y = fl + .425; b.rotation.y = p.rotation.y + .2 - i * .3
	c.show_(""); none(); Au.play("wood", .8); if UI.auto.is_empty(): await w.get_tree().create_timer(.35).timeout
	p.h.play("idle"); UI.toast("Shopping put away.", UI.TEAL)

