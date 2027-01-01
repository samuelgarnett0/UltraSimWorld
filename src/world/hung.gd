class_name Hung
## His own paintings: up on the walls at home, or out on the pavement with a price on.
const Z := Vector2(.84, .63)

static func frame(tex: Texture2D, z := Z, inside := true) -> MeshInstance3D: ## a picture in a dark frame with a cream mount, facing +Z
	var V := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array()
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col, uv := false) -> void:
		var n := V.size(); V.append_array([a, b, c, d]); I.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
		for i in 4: C.append(Color(col).srgb_to_linear()); U.append([Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)][i] if uv else Vector2(-1, 0))
	var ring := func(w0: float, h0: float, z0: float, w1: float, h1: float, z1: float, cols: Array) -> void: # four sides between two rectangles: left, top, right, bottom
		var p := [Vector3(-w0, -h0, z0), Vector3(-w0, h0, z0), Vector3(w0, h0, z0), Vector3(w0, -h0, z0)]; var q := [Vector3(-w1, -h1, z1), Vector3(-w1, h1, z1), Vector3(w1, h1, z1), Vector3(w1, -h1, z1)]
		for i in 4: var j := (i + 1) % 4; quad.call(p[i], p[j], q[j], q[i], cols[i])
	var x := z.x * .5; var y := z.y * .5; var o := .072; var m := .036
	ring.call(x + o, y + o, 0.0, x + o, y + o, .030, ["1b1f26", "3a424e", "1b1f26", "101318"]); ring.call(x + o, y + o, .030, x + m, y + m, .030, ["2f353f", "39414c", "2a3038", "252a32"]); ring.call(x + m, y + m, .030, x + m, y + m, .014, ["14171c", "0d0f13", "14171c", "3a424e"])
	ring.call(x + m, y + m, .014, x, y, .014, ["efece2", "e2ded2", "efece2", "f6f4ee"]); quad.call(Vector3(-x, -y, .014), Vector3(-x, y, .014), Vector3(x, y, .014), Vector3(x, -y, .014), "ffffff", true)
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_INDEX] = I; var ms := ArrayMesh.new(); ms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mt := ShaderMaterial.new(); mt.shader = preload("res://src/gfx/picture.gdshader"); mt.set_shader_parameter("art", tex); mt.set_shader_parameter("inside", 1.0 if inside else 0.0); ms.surface_set_material(0, mt)
	var mi := MeshInstance3D.new(); mi.mesh = ms; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi

# ------------------------------------------------------------ on the wall at home
static func here(w: World) -> bool: return w != null and w.inside != null and w.in_key == "home" and w.in_home != -1 and w.burgle.is_empty()
static func up(id: int) -> Array: return Easel.mine().filter(func(p): return str(p.get("hung", "")) == str(id))
static func cosy(id: int) -> float: ## how much nicer the place is for having them
	var c := 0.0
	for p in up(id): c += 4.0 + 10.0 * float(p.q)
	return minf(c, 60.0)
static func dress(I: Interior, id: int) -> void:
	var l := up(id); if l.is_empty(): return
	var s := spots(I)
	for i in mini(l.size(), s.size()):
		var q: Dictionary = s[i][0]; var n: Vector3 = q.n; var p: Vector3 = q.at + n * (Plan.T + .004); if absf(n.z) > .5: p.x = s[i][1]
		else: p.z = s[i][1]
		p.y = 1.60 if I.hi > 2.4 else 1.42; var mi := frame(Easel.pic(l[i])); mi.transform = Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), p); I.add_child(mi); q.nodes.append(mi); q.erase("h")
## Clear bits of wall wide enough for a frame, the back wall of the biggest room first
static func spots(I: Interior) -> Array:
	var P := I.plan; var o := []; var half := Z.x * .5 + .10; var rooms := range(P.rooms.size()).filter(func(i): return not P.rooms[i].k in ["bath", "nook"]); rooms.sort_custom(func(a, b): return P.rooms[a].r.get_area() > P.rooms[b].r.get_area())
	for s in [0, 3, 1]: for ri in rooms:
		var side := {}; for q in I.sides: if q.room == ri and q.s == s: side = q
		if side.is_empty(): continue
		var r: Rect2 = P.rooms[ri].r; var v: bool = s != 0; var a: float = (r.position.y if v else r.position.x) + half + .08; var b: float = (r.end.y if v else r.end.x) - half - .08; var t := a
		while t <= b:
			if _clear(I, ri, s, side, t, half): o.append([side, t]); t += half * 2.0 + .12
			else: t += .1
	return o
static func _clear(I: Interior, ri: int, s: int, side: Dictionary, t: float, half: float) -> bool:
	var P := I.plan; var v: bool = s != 0
	for q in P.win: if q[0] == ri and q[1] == s and absf(float(q[3]) - t) < half + (1.05 if q[2] == "window_f" else .92): return false
	for q in P.hang: if q[0] == ri and q[1] == s and absf(float(q[3]) - t) < half + float(Plan.bb(q[2])[1]) + .04: return false
	var at: Vector3 = side.at; var line: float = at.x if v else at.z
	for d in P.doors: if bool(d.v) == v and absf(float(d.at) - line) < .3 and absf(float(d.t) - t) < half + .68: return false
	var m := Vector2(at.x, t) if v else Vector2(t, at.z); var n2 := Vector2(side.n.x, side.n.z); var strip := Rect2(m, Vector2.ZERO).expand(m + n2 * .42).grow_individual(0.0 if v else half, half if v else 0.0, 0.0 if v else half, half if v else 0.0)
	if P.rooms[ri].hole != null and (P.rooms[ri].hole as Rect2).grow(.12).intersects(strip): return false
	for it in I.layout:
		if Plan.flat(it[0]) or not Plan.box.has(Plan.mesh_of(it[0])) and not Plan.KITS.has(it[0]): continue
		if float(Plan.bb(it[0])[2]) > (1.16 if I.hi > 2.4 else .98) and Plan.rect_of(it[0], it[1], it[2], it[3]).intersects(strip): return false
	return true

# ------------------------------------------------------------ a stall on the pavement
const WHO := [["A MAN IN A LINEN JACKET", 1.25, .9, ["Did you do these? Yourself?", "I had a boat once. It looked nothing like that."], 0, .4], ["A WOMAN WITH A WET DOG", 1.0, .6, ["Don't mind him, he likes blue.", "It'd go over the radiator. Everything goes over the radiator."], 1, .2],
	["SOMEBODY'S NAN", .85, .35, ["Ooh. Is that the sea front? It's been years since I was up the right end of it.", "My Derek painted. Fences, mostly."], 1, .99], ["A STUDENT", .55, .5, ["This is sick. Is it, like, a comment on something?", "I've got a wall and no money."], -1, -1.0],
	["A TOURIST", 1.45, .75, ["We are here for one day, and it is raining for most of it.", "I would like to take the town home, please."], -1, 0.0], ["A MAN WHO KNOWS ABOUT ART", 1.15, 1.0, ["Mm. Mm. Interesting use of... that.", "I'd have gone darker in the corner."], 0, .3], ["HALF OF A COUPLE", 1.05, .55, ["My other half likes it.", "I think it looks like the one from the dentist."], -1, .2]]
static func _like(r: RandomNumberGenerator, sex: int, yrs: float) -> Dictionary: ## a face to go with the name: which sex, and how old at least (.99 is a pensioner, below zero is young)
	var l := {}
	for go in 60:
		l = Look.random(r); var y: float = l.get("years", 0.0)
		if (sex < 0 or l.sex == sex) and (y <= .05 and not l.get("old", false) if yrs < 0.0 else (l.get("old", false) if yrs > .9 else y >= yrs)): break
	return l
static func can(p: Vector3) -> bool: ## where a stall is allowed: by the clock and along the sands
	if Easel.mine().is_empty() or G.town == null or G.h() < 9.0 or G.h() > 17.0 or int(G.s.flags.get("stall", -1)) == int(G.s.day): return false
	for k in ["clock", "park", "gallery"]: if G.town.places.has(k) and (G.town.places[k].pos as Vector3).distance_to(p) < 9.0: return true
	return false
static func stall(w: World) -> void:
	if w.dn.wet > .3: UI.toast("Not in this. They'd run.", UI.CORAL); return
	var l := Easel.mine().filter(func(q): return str(q.get("hung", "")) == ""); if l.is_empty(): UI.toast("They're all up on your own walls."); return
	l.sort_custom(func(a, b): return Easel.worth(a) > Easel.worth(b)); l = l.slice(0, 4)
	if not await UI.yes("Put a stall out?", "The council wants £6 for the pitch. You've %d to show, about three hours, and whoever happens to walk past." % l.size(), "SET UP", "NOT TODAY"): return
	if not G.pay_street(6.0): UI.toast("You haven't got the £6.", UI.CORAL); return
	G.s.flags.stall = int(G.s.day); w.busyact = true; var P := w.player; var fw := -P.global_basis.z; fw.y = 0; fw = fw.normalized(); var sd := fw.cross(Vector3.UP); var base := P.global_position; var kit: Array[Node3D] = []
	for i in l.size():
		var x: float = [-1.15, 1.15, -2.15, 2.15][i]; var p := base + sd * x + fw * (.12 if i < 2 else .42); p.y = Town.height(p.x, p.z); var e := MeshInstance3D.new(); e.mesh = Street.mesh("backs", "easel"); e.material_override = Mats.named("street"); e.transform = Transform3D(Basis(Vector3.UP, atan2(-fw.x, -fw.z)), p); w.add_child(e); kit.append(e)
		var f := frame(Easel.pic(l[i]), Vector2(.66, .495), false); f.transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, deg_to_rad(-8)), Vector3(0, 1.10, -.105)); e.add_child(f)
	var took := 0.0; var sold := 0; var order := WHO.duplicate(); order.shuffle(); P.h.play("idle"); var c := base + fw * 4.6 + sd * 1.0 + Vector3(0, 1.75, 0); w.cam_over = [Transform3D(Basis(), c).looking_at(base + Vector3(0, .95, 0)), 46.0]
	for turn in 3:
		if l.is_empty(): break
		if UI.auto.is_empty(): await UI.pass_time("Nobody's looking. Then somebody is", 55, {energy = -2.0, social = 3.0})
		else: G.advance(55)
		var q: Array = order[turn]; var r := RandomNumberGenerator.new(); r.randomize(); var h := Human.make(_like(r, q[4], q[5])); w.add_child(h); kit.append(h); var a := base + fw * 1.55; var b := a + sd * 5.0 * (1 if turn % 2 else -1); a.y = Town.height(a.x, a.z); b.y = Town.height(b.x, b.z)
		if UI.auto.is_empty():
			var t := 0.0; h.global_position = b; h.rotation.y = atan2(-(a - b).x, -(a - b).z)
			while t < 2.6: var dt := w.get_process_delta_time(); t += dt; h.global_position = b.lerp(a, minf(1.0, t / 2.6)); h.go(1.9); await w.get_tree().process_frame
		h.global_position = a; h.rotation.y = atan2(fw.x, fw.z); h.play("idle"); var pic: Dictionary = l[randi() % l.size()]; var got := await _haggle(w, h, q, pic)
		if got > 0.0: took += got; sold += 1; var at := l.find(pic); l.remove_at(at); G.s.artsold = int(G.s.get("artsold", 0)) + 1; Easel.bin(pic); _strike(kit, pic, at)
		h.visible = false
	for k in kit: if is_instance_valid(k): k.queue_free()
	w.cam_over = null; w.busyact = false; G.add_xp("business", 15 + sold * 20); G.add_xp("art", sold * 15); Gig.famed(sold * .8)
	if UI.auto.is_empty(): await UI.report("Packed up", [["Sold", "%d" % sold], ["In your pocket", took], ["The pitch", -6.0]], UI.TEAL, "You carry the rest home under one arm." if not l.is_empty() else "Nothing left to carry.")
static func _strike(kit: Array[Node3D], _p: Dictionary, at: int) -> void: ## one off the end: his easel folds away
	var es := kit.filter(func(k): return k is MeshInstance3D and k.visible); if at < es.size(): es[at].visible = false
static func _haggle(w: World, h: Human, q: Array, p: Dictionary) -> float:
	var v := Easel.worth(p); var top: float = v * float(q[1]) * randf_range(.85, 1.25) * Perk.w("ar_name", 1.15) * (1.0 + G.lvl("charisma") * .006 + Gig.fame() * .003); var o := {col = UI.TEAL}; if UI.auto.is_empty(): w.look_at_them(h)
	var hi := snappedf(v * 1.5, 1.0); var fair := snappedf(v, 1.0); var low := snappedf(v * .7, 1.0); var got := 0.0
	o.choices = ["%s." % G.gbp(hi), "%s to you." % G.gbp(fair), "%s. Cash." % G.gbp(low), "It isn't for sale, actually."]; var i := await UI.talk(q[0], [q[3][0], q[3][1], "How much is \"%s\"?" % p.nm], o); o.erase("choices")
	if i in [0, 1, 2]:
		var ask: float = [hi, fair, low][i]
		if ask <= top: got = ask; o.mood = .8; await UI.talk(q[0], [["Done. Can you put it in something?", "Sold. Don't tell anybody what I paid.", "I'll take it. Is it dry?"].pick_random()], o)
		else:
			var bid := snappedf(minf(top, ask * randf_range(.6, .85)), 1.0); o.choices = ["%s. Go on, then." % G.gbp(bid), "Meet me at %s." % G.gbp(snappedf((ask + bid) * .5, 1.0)), "No."]; o.mood = .3; var j := await UI.talk(q[0], ["%s? For that? I could do %s." % [G.gbp(ask), G.gbp(bid)]], o); o.erase("choices")
			if j == 0: got = bid
			elif j == 1:
				var mid := snappedf((ask + bid) * .5, 1.0); if mid <= top * 1.06 or randf() < .15 + G.lvl("charisma") * .01: got = mid; await UI.talk(q[0], [["You drive a hard bargain for somebody on a pavement.", "Go on. Before I think about it."].pick_random()], o)
				else: await UI.talk(q[0], ["No. I've got a bus. Good luck with it, though."], o)
	if got > 0.0: G.earn(got); G.add_xp("charisma", 15); Au.play("notes")
	if UI.auto.is_empty(): w.look_away()
	return got
