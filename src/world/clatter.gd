class_name Clatter
extends Node3D
## Things answer when they are walked, run or driven into: they rock, go over, get kicked along or drop what is on them, and each stuff has its own noise.
## Everything here sleeps until something is touched, so it costs nothing to have it all over town.
const CELL := 6.0
## what it's made of, how heavy (light things are kicked along, middling ones rock and go over if you hit them hard, heavy ones only shudder), half width, height
const T := {"wheelie": ["plastic", 2, .30, 1.0], "cone": ["plastic", 1, .20, .5], "aboard": ["wood", 1, .30, 1.0], "s:aboard": ["wood", 1, .30, 1.0], "newsbox": ["metal", 2, .30, 1.0], "s:bin2": ["metal", 3, .30, 1.1], "bin_": ["metal", 3, .30, 1.1], "s:pillarbox": ["metal", 3, .30, 1.5], "postbox": ["metal", 3, .30, 1.5], "phonebox": ["glass", 3, .55, 2.3], "s:bollard": ["metal", 3, .14, 1.0], "bollard": ["metal", 3, .14, 1.0], "s:bench": ["wood", 3, .85, .9], "bench": ["wood", 3, .85, .9], "s:tub": ["wood", 3, .55, .8], "s:trolleys": ["wire", 3, .9, 1.0], "s:rollcage": ["wire", 2, .42, 1.6], "s:lowcage": ["wire", 2, .42, 1.0], "deckchair": ["wood", 2, .32, .9], "pots": ["pot", 1, .24, .4], "bags": ["soft", 1, .34, .5], "cafeset": ["metal", 3, .75, .8], "cabinet": ["metal", 3, .45, 1.2], "meter": ["metal", 3, .2, 1.2],
	"b:binbags": ["soft", 1, .40, .5], "b:boxes": ["card", 1, .40, .6], "b:crates": ["wood", 2, .45, .8], "b:kegs": ["metal", 2, .45, .7], "b:eurobin": ["metal", 3, .7, 1.2], "b:skip": ["metal", 3, 1.2, 1.2], "b:pallets": ["wood", 3, .6, .6], "b:football": ["ball", 1, .16, .22], "b:gnome": ["pot", 1, .16, .5], "b:trike": ["metal", 1, .32, .5], "b:barrow": ["metal", 2, .45, .6], "b:bbq": ["metal", 2, .35, .9], "b:birdbath": ["pot", 2, .28, .8], "b:birdtable": ["wood", 2, .28, 1.4], "b:pots": ["pot", 1, .28, .4], "b:airer": ["wire", 2, .5, 1.0], "b:compost": ["wood", 3, .5, .8], "b:fridge": ["metal", 3, .36, 1.5], "b:sofa_old": ["soft", 3, .8, .8], "b:tyres": ["soft", 3, .4, .6], "b:trolley_d": ["wire", 2, .4, .9], "b:easel": ["wood", 2, .35, 1.4], "b:stool": ["wood", 1, .2, .5], "b:tackle": ["plastic", 1, .22, .3], "b:amp": ["wood", 2, .3, .6], "b:radio": ["plastic", 1, .2, .3], "b:roadworks": ["plastic", 2, .6, 1.0], "b:soapbox": ["wood", 2, .3, .4], "b:lobsterpots": ["wood", 3, .6, .7], "b:swing_g": ["metal", 3, 1.0, 1.8], "b:bike": ["wire", 2, .5, 1.0], "bikes": ["wire", 3, .8, 1.0], "b:scarecrow": ["wood", 2, .3, 1.7], "b:noticeboard": ["wood", 3, .6, 1.8],
	"c:flytip": ["card", 3, 1.2, .9], "hedge": ["leaf", 3, .7, 1.2], "shrub": ["leaf", 3, .5, .9], "b:hedge": ["leaf", 3, .7, 1.2], "b:topiary": ["leaf", 3, .5, 1.2], "b:fence": ["wood", 3, .95, 1.8], "b:fence_b": ["wood", 3, .95, 1.8], "b:fence_old": ["wood", 3, .95, 1.8], "b:picket": ["wood", 3, .95, 1.0], "b:chain": ["wire", 3, 1.2, 1.8], "b:ironrail": ["metal", 3, 1.0, 1.1], "b:rail5": ["wood", 3, 1.2, 1.1], "b:gate": ["wood", 3, .6, 1.4], "rail": ["metal", 3, .8, 1.0], "b:shed": ["wood", 3, 1.3, 2.0], "b:shed_b": ["wood", 3, 1.3, 2.0], "b:shed_g": ["wood", 3, 1.3, 2.0], "b:greenhouse": ["glass", 3, 1.3, 2.0]}
const STAND := ["hedge", "shrub", "fence", "picket", "chain", "rail", "gate", "shed", "greenhouse", "pillarbox", "postbox", "phonebox", "bollard", "bikes", "skip", "swing", "tub", "noticeboard", "cabinet", "meter"] # answers with a noise, but it's set in the ground
static var at := {} # Vector2i -> [[name, MultiMesh, number in it, where it stands, middle of the lot, the lot]]
static func wipe() -> void: at.clear()
static func note(nm: String, mi: MultiMeshInstance3D, i: int, x: Transform3D) -> void:
	if not T.has(nm): return
	var k := _k(x.origin); if not at.has(k): at[k] = []
	at[k].append({nm = nm, mi = mi, i = i, x = x, t = T[nm], now = x})
static func _k(p: Vector3) -> Vector2i: return Vector2i(floori(p.x / CELL), floori(p.z / CELL))
static func near(p: Vector3, more := .35) -> Dictionary: ## the piece this point is touching
	var c := _k(p); var b := {}; var bd := 9.0
	for i in range(-1, 2):
		for j in range(-1, 2):
			for q in at.get(c + Vector2i(i, j), []):
				var o: Vector3 = q.now.origin; var d := Vector2(o.x - p.x, o.z - p.z).length() - float(q.t[2]); if d < more and d < bd and absf(o.y - p.y) < 1.6: bd = d; b = q
	return b
## ---------------------------------------------------------------- the noises
static func noise(kind: String, k: float) -> void: ## k 0..1, how hard
	var v := lerpf(-17.0, -3.0, clampf(k, 0, 1))
	match kind:
		"metal": Au.play("clang", randf_range(.85, 1.15), v)
		"wire": Au.play("rattle", randf_range(.9, 1.15), v)
		"plastic": Au.play("clunk", randf_range(.9, 1.15), v)
		"glass": Au.play("rattle", 1.6, v - 3.0); Au.play("clunk", 1.5, v - 5.0)
		"pot": Au.play("clunk", 1.7, v)
		"wood": Au.play("wood", randf_range(.8, 1.05), v + 2.0)
		"card": Au.play("step", .55, v + 2.0)
		"leaf": Au.play("hiss", 1.8, v - 6.0)
		"ball": Au.play("fall", 1.9, v)
		_: Au.play("fall", 1.35, v - 2.0)
## ---------------------------------------------------------------- being hit
var w: World; var live := []; var loose := []; var over := []; var sweep := 0.0; var said := 0.0; var last_kind := ""
func _init(world: World) -> void: w = world; name = "Clatter"
func hit(p: Vector3, dir: Vector3, imp: float) -> String: ## he has run into something out of doors. Says what it was made of, or "" for a plain wall
	var q := near(p); if q.is_empty(): return ""
	var k := clampf(imp / 6.0, .1, 1.0); last_kind = q.t[0]; noise(q.t[0], k); dir.y = 0; dir = dir.normalized()
	if STAND.any(func(s): return (q.nm as String).contains(s)): return q.t[0]
	_move(q, dir, imp); return q.t[0]
func _move(q: Dictionary, dir: Vector3, imp: float) -> void:
	if q.get("busy", false) or not is_instance_valid(q.mi): return
	var wt: int = q.t[1]; var go := (wt == 1 and imp > 1.0) or (wt == 2 and imp > 4.2)
	if q.get("down", false): go = false
	q.busy = true; live.append({q = q, dir = dir, t = 0.0, v = dir * imp * (.42 if wt == 1 else .10) if go or wt == 1 else Vector3.ZERO, amp = clampf(imp * [.0, .10, .045, .008][wt], .004, .22), over = go and q.t[0] != "ball", spin = randf_range(-1, 1) * (1.2 if wt == 1 else .3), from = q.now, bang = false}); set_process(true)
func _process(d: float) -> void:
	said -= d; var i := live.size() - 1
	while i >= 0:
		if _step(live[i], d): live[i].q.busy = false; live.remove_at(i)
		i -= 1
	_loose(d); sweep -= d
	if sweep < 0.0: # stood up again once nobody is about
		sweep = 4.0; var c := w.player.global_position
		for j in range(over.size() - 1, -1, -1):
			var q: Dictionary = over[j]
			if not is_instance_valid(q.mi): over.remove_at(j)
			elif c.distance_to(q.now.origin) > 75.0 and not q.get("busy", false): _stand(q, q.x); q.now = q.x; q.down = false; over.remove_at(j)
	if live.is_empty() and loose.is_empty() and over.is_empty(): set_process(false)
func _step(m: Dictionary, d: float) -> bool: # one thing rocking, tipping or skidding. True when it has finished
	var q: Dictionary = m.q; if not is_instance_valid(q.mi): return true
	m.t += d; var x: Transform3D = m.from; var ax := Vector3.UP.cross(m.dir).normalized(); var ball: bool = q.t[0] == "ball"
	if m.v.length() > .05:
		var to: Vector3 = m.v * d; var a: Vector3 = m.from.origin + Vector3(0, .16, 0)
		if get_world_3d().direct_space_state:
			var ray := PhysicsRayQueryParameters3D.create(a, a + to + m.v.normalized() * (float(q.t[2]) + .06), 1); ray.hit_from_inside = false; var h := get_world_3d().direct_space_state.intersect_ray(ray)
			if not h.is_empty() and h.normal.y < .5 and (h.position as Vector3).distance_to(q.x.origin) > .6: var n: Vector3 = h.normal; n.y = 0; m.v = m.v.bounce(n.normalized()) * (.55 if ball else .2); to = Vector3.ZERO; if m.v.length() > 1.0: noise(q.t[0], .3)
		m.from.origin += to; m.from.origin.y = Town.height(m.from.origin.x, m.from.origin.z) + (q.x.origin.y - Town.height(q.x.origin.x, q.x.origin.z)); m.v = m.v.move_toward(Vector3.ZERO, (1.3 if ball else 6.5) * d)
		if ball: m.from.basis = Basis(ax, to.length() / .11) * m.from.basis
		else: m.from.basis = Basis(Vector3.UP, m.spin * d * m.v.length()) * m.from.basis
		x = m.from
	if m.over:
		var T0 := .52; var u := clampf(m.t / T0, 0.0, 1.0); var ang := (PI * .5) * u * u; var after: float = m.t - T0
		if after > 0.0:
			if not m.bang: m.bang = true; noise(q.t[0], .75); w.kick(.02); if q.nm == "wheelie": _spill_bin(m)
			ang -= absf(sin(after * 11.0)) * .16 * exp(-after * 6.0)
		x = _about(x, ax, ang, m.dir * float(q.t[2]) * .8)
		if after > .8 and m.v.length() < .05: _settle(q, x); return true
	elif ball:
		if m.v.length() < .06: q.now = m.from; _stand(q, m.from); if not q in over: over.append(q); return true
	else:
		var a2: float = m.amp * exp(-m.t * 4.2) * sin(m.t * 17.0); x = _about(x, ax, absf(a2) * signf(a2), m.dir * float(q.t[2]) * .8 * signf(a2))
		if m.t > 1.1 and m.v.length() < .05: q.now = m.from; _stand(q, m.from); if m.from.origin.distance_to(q.x.origin) > .02 and not q in over: over.append(q); return true
	_stand(q, x); return false
static func _about(x: Transform3D, ax: Vector3, a: float, edge: Vector3) -> Transform3D: # tipped over the edge it is standing on
	var pv := x.origin + edge; var r := Basis(ax, a); return Transform3D(r * x.basis, pv + r * (x.origin - pv))
func _stand(q: Dictionary, x: Transform3D) -> void:
	var o: Vector3 = (q.mi as Node3D).position; var l := x; l.origin -= o; (q.mi as MultiMeshInstance3D).multimesh.set_instance_transform(q.i, l)
	if q.t[1] < 3: _shape(q, x)
func _shape(q: Dictionary, x: Transform3D) -> void: # what you bump into goes with it
	if not q.has("cs"):
		q.cs = null; var bd := .5; var o: Vector3 = q.x.origin
		for s in w.town.sbody.get_children():
			if s is CollisionShape3D and absf(s.position.x - o.x) < .5 and absf(s.position.z - o.z) < .5 and s.shape is BoxShape3D and maxf(s.shape.size.x, s.shape.size.z) < 1.7: var e := Vector2(s.position.x - o.x, s.position.z - o.z).length(); if e < bd: bd = e; q.cs = s; q.cs0 = s.transform
	if q.cs != null and is_instance_valid(q.cs): q.cs.transform = x * (q.x as Transform3D).affine_inverse() * q.cs0
func _settle(q: Dictionary, x: Transform3D) -> void: q.now = x; q.down = true; _stand(q, x); if not q in over: over.append(q)
func _spill_bin(m: Dictionary) -> void:
	var o: Vector3 = m.from.origin + m.dir * 1.0; for i in 3: drop(["packbox", "gbeer", "crisps", "pizzabox", "cola", "beans", "paper"].pick_random(), o + Vector3(randf_range(-.2, .2), .35, randf_range(-.2, .2)), (m.dir + Vector3(randf_range(-.5, .5), .2, randf_range(-.5, .5))) * randf_range(.8, 1.8), w)
## Light things in the way of his feet are kicked along, solid or not
var rustle := 0.0
func feet(p: Vector3, vel: Vector3) -> float: ## says how much of his pace he keeps: a bush gives way, but slowly
	var v := Vector3(vel.x, 0, vel.z); var sp := v.length(); if sp < .6: return 1.0
	for l in loose:
		if not l.n.visible: continue
		var to: Vector3 = l.n.global_position - p; if absf(to.y) < .5 and Vector2(to.x, to.z).length() < .34 and l.still: l.v = v * .9 + Vector3(randf_range(-.4, .4), 1.1, randf_range(-.4, .4)); l.still = false; l.w = Vector3(randf_range(-9, 9), randf_range(-5, 5), randf_range(-9, 9)); noise(l.kind, .25); set_process(true)
	if w.inside: return 1.0
	var q := near(p + v.normalized() * .1, .16); if q.is_empty(): return 1.0
	if q.nm == "shrub":
		if Vector2(q.now.origin.x - p.x, q.now.origin.z - p.z).length() > .52: return 1.0
		if Time.get_ticks_msec() - rustle > 420.0: rustle = Time.get_ticks_msec(); noise("leaf", clampf(sp / 6.0, .2, .8)); _move(q, v.normalized(), 9.0)
		return .80
	if int(q.t[1]) != 1 or q.get("busy", false): return 1.0
	var to: Vector3 = q.now.origin - p; to.y = 0; if to.dot(v) < 0.0: return 1.0
	noise(q.t[0], clampf(sp / 7.0, .15, .8)); _move(q, (to.normalized() * .6 + v.normalized()).normalized(), maxf(sp, 1.05))
	if w.player.h.flex.st.is_empty() and sp > 3.0: w.player.h.flex.shove(-v.normalized(), .4)
	return 1.0
## ---------------------------------------------------------------- indoors: shelves drop what is on them
const STUFF := [["metal", "k_ fridge fryer filing locker cage stand shelfr rail radiator washer dryer weights safe till rack rackd wm_ dw_ ck_ ff_ sink hob oven bath barrier armour trolley selfco counterm hoover microwave tatbed"], ["glass", "cabinet_g drinkf mirror pawncase vapecab cakecab tank tvwall tvbank shower gelato specwall icebox chill salad"], ["soft", "sofa bed_ arm bean pouffe mat dogbed towels bagp umb coats dummy curtain planes"], ["leaf", "plant hplant flowers flowerwall cactus tree"], ["plastic", "vending arcade slotm pusher claw toilet basin crate binp chair cooler"]]
static func stuff(k: String) -> String:
	for s in STUFF:
		for a in (s[1] as String).split(" "): if k.begins_with(a): return s[0]
	return "wood"
const ON := {aisle = "beans tomtin soup crisps crispsv rice tuna spag noodles", gond = "beans soup teabag coffeej crisps choc", dumpbin = "crisps choc nuts", drinkf = "cola pop energy cherry", fridge = "milk cola pop", baskets = "apple orange", breadrack = "bread loaf", magrack = "magazine paper", bookw = "book1 book2 book3 book4 book6 book7", shelf_bk = "book7 book8 book6 book2", shelfw = "gbeer wine whisky", backbar = "gbeer", winer = "wine", vegstall = "apple orange onion", shoewall = "trainers boots", pharmwall = "pills plasters vitamins bandage", sweetwall = "aniseed choc", toywall = "robotb jigsaw", shelf_cu = "mug book7", recbin = "lp1 lp2 lp5", counter = "mints choc", bookp = "book1 book2 book3", hifi = "lp1", leaflets = "map tide", paintst = "paintt", crates_b = "gbeer", serve = "", w_ = ""}
const TUT := ["Oi! Watch it!", "You're picking those up.", "Mind the shelves!", "That's coming off somebody's wages. Mine.", "Every day. Every single day.", "Break it, you've bought it.", "Are you all right? The shelf isn't.", "Clean-up. Again."]
func indoor(p: Vector3, n: Vector3, imp: float) -> String:
	var I: Node3D = w.inside; if not I is Interior: return ""
	var l := I.to_local(p); var best := ""; var bd := .30
	for it in I.layout:
		var k: String = it[0]; if k.contains(":") or Plan.flat(k) or k in Interior.SOFT: continue
		var r := Plan.rect_of(k, it[1], it[2], it[3]); var c := Vector2(clampf(l.x, r.position.x, r.end.x), clampf(l.z, r.position.y, r.end.y)); var d := c.distance_to(Vector2(l.x, l.z)); if d < bd: bd = d; best = k
	if best == "": return ""
	var s := stuff(best); noise(s, clampf(imp / 6.0, .1, 1.0)); last_kind = s
	if imp > 2.4:
		var o := ""; for k in ON: if best.begins_with(k): o = ON[k]
		if o != "" and loose.size() < 14:
			for i in (3 if imp > 4.4 else 1): drop(o.split(" ")[randi() % o.split(" ").size()], p + Vector3(0, randf_range(.9, 1.35) - (p.y - I.global_position.y), 0) + n * .30 + n.cross(Vector3.UP) * randf_range(-.45, .45), n * randf_range(.5, 1.3) + Vector3(randf_range(-.4, .4), randf_range(.3, 1.0), randf_range(-.4, .4)), I)
			if said <= 0.0 and w.in_home == -1: _tut()
	return s
func _tut() -> void:
	var b: Node3D = null; var bd := 9.0
	for h in w.inside.find_children("*", "Human", true, false): if h.visible and h != w.player.h: var d: float = h.global_position.distance_to(w.player.global_position); if d < bd: bd = d; b = h
	if b: said = 14.0; get_tree().create_timer(.7).timeout.connect(func(): if is_instance_valid(b) and w.inside: w.bark(b, TUT.pick_random(), 2.0))
## A thing off a shelf, falling, bouncing and coming to rest
func drop(m: String, p: Vector3, v: Vector3, home: Node3D) -> void:
	if Street._index("goods").man.get(m) == null: return
	var n := Node3D.new(); var mi := MeshInstance3D.new(); mi.mesh = Street.mesh("goods", m); var bb := mi.mesh.get_aabb(); mi.position = -bb.get_center(); n.add_child(mi); home.add_child(n); n.global_position = p; n.rotation = Vector3(randf() * .6, randf() * TAU, randf() * .6)
	var kind := "metal" if m in ["beans", "tomtin", "soup", "tuna", "cola", "pop", "energy", "cherry", "paintt"] else ("pot" if m in ["gbeer", "wine", "whisky", "aniseed", "coffeej", "mug"] else ("soft" if m in ["bread", "apple", "orange", "onion", "crisps", "crispsv", "rice"] else "card"))
	loose.append({n = n, v = v, w = Vector3(randf_range(-7, 7), randf_range(-4, 4), randf_range(-7, 7)), z = bb.size, kind = kind, still = false, t = 0.0, home = home, hits = 0}); set_process(true)
func _loose(d: float) -> void:
	for i in range(loose.size() - 1, -1, -1):
		var l: Dictionary = loose[i]
		if not is_instance_valid(l.n) or not is_instance_valid(l.home) or (l.home != w and w.inside != l.home):
			if is_instance_valid(l.n): l.n.queue_free()
			loose.remove_at(i); continue
		l.t += d; if l.home == w and l.t > 25.0 and l.n.global_position.distance_to(w.player.global_position) > 40.0: l.n.queue_free(); loose.remove_at(i); continue
		if l.still: continue
		var n: Node3D = l.n; l.v.y -= 9.8 * d; var a := n.global_position; var b: Vector3 = a + l.v * d
		var sp := get_world_3d().direct_space_state
		if sp: var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(a, b + Vector3(l.v.x, 0, l.v.z).normalized() * .05, 1)); if not h.is_empty() and h.normal.y < .5: var hn: Vector3 = h.normal; l.v = Vector3(l.v.x, l.v.y, l.v.z).bounce(hn) * .35; b = a
		var fl: float = l.home.global_position.y if l.home != w else Town.height(b.x, b.z)
		var hh: float = absf(n.global_basis.x.y) * l.z.x * .5 + absf(n.global_basis.y.y) * l.z.y * .5 + absf(n.global_basis.z.y) * l.z.z * .5 # half its height as it lies now
		if b.y < fl + hh:
			b.y = fl + hh; var f: float = absf(l.v.y)
			if f > .8: noise(l.kind, clampf(f / 9.0, .05, .5)); l.v = Vector3(l.v.x * .6, f * .32, l.v.z * .6); l.w *= .55; l.hits += 1
			else: # lies down on whichever side is nearest
				l.v = Vector3(l.v.x, 0, l.v.z).move_toward(Vector3.ZERO, 5.0 * d); l.w = l.w.move_toward(Vector3.ZERO, 40.0 * d); var q := n.global_basis.orthonormalized(); var best := 0; for j in 3: if absf(q[j].y) > absf(q[best].y): best = j
				var up := Vector3.UP * signf(q[best].y); var ax := q[best].cross(up); if ax.length() > .004: n.global_basis = Basis(ax.normalized(), minf(q[best].angle_to(up), 7.0 * d)) * q
				elif l.v.length() < .05: l.still = true
		n.global_position = b; if l.w.length() > .01: n.global_basis = (Basis(l.w.normalized(), l.w.length() * d) * n.global_basis).orthonormalized()
