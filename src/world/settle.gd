class_name Settle
extends RefCounted
## Sitting on a sofa, lying on it, getting into bed, picking up the guitar. He stays there until the stick is pushed.
static var on := {}        # {seat, yaw, stand, kind: sit / lie / bed / guitar, item, x}
const SOFAS := ["sofa", "sofa2", "sofa_tat", "sofa_3", "sofa_ch", "arm", "arm_w", "bean"]
static func bed(k: String) -> bool: return k.begins_with("bed")
static func find(w: World, item: String, d) -> Array: ## which piece of furniture that was
	if w.inside == null: return []
	var pp: Vector3 = d.pos if d is Dictionary and d.has("pos") else w.player.global_position - World.IN; var b := []; var bd := 1e9
	for e in w.inside.layout: if e[0] == item: var q := Vector2(e[1] - pp.x, e[2] - pp.z).length(); if q < bd: bd = q; b = e
	return b
static func has(w: World, l: Array) -> bool: return w.inside != null and w.inside.layout.any(func(e): return e[0] in l)
static func to(w: World, item: String, d, how: String) -> bool:
	var e := find(w, item, d); if e.is_empty(): return false
	var x := Plan.xf(e[1], e[2], e[3]); var bb := Plan.bb(item); var yaw := x.basis.get_euler().y; var p := w.player; var dx := 0.0 if item in ["arm", "arm_w", "bean"] or bed(item) else signf((x.affine_inverse() * (p.global_position - World.IN)).x + .001) * .40; var o := {item = item, x = x, kind = "sit"}
	if bed(item):
		var s := signf((x.affine_inverse() * (p.global_position - World.IN)).x + .001); if not w.inside.plan.can_stand(_flat(x * Vector3(s * (float(bb[1]) + .32), 0, 0))): s = -s
		if not w.inside.plan.can_stand(_flat(x * Vector3(s * (float(bb[1]) + .32), 0, 0))): o.stand = p.global_position
		else: o.stand = World.IN + x * Vector3(s * (float(bb[1]) + .32), 0, .1)
		var hh := Quilt.top(item) - .04; o.low = item == "bed_mat"; o.sx = s * minf(.36, maxf(0.0, float(Quilt.BED[Plan.mesh_of(item)][1]) - .44)); o.edge = World.IN + x * Vector3(s * (float(Quilt.BED[Plan.mesh_of(item)][1]) - .20), hh - (.12 if o.low else .47), .1); o.edge_yaw = yaw - s * PI * .5; o.seat = World.IN + x * Vector3(o.sx, hh, (float(bb[3]) + float(bb[4])) * .5 + .02); o.yaw = yaw; o.kind = "bed"
	elif item == "guitar":
		o.stand = World.IN + x * Vector3(0, 0, float(bb[3]) - .55)
		if not w.inside.plan.can_stand(_flat(o.stand - World.IN)): o.stand = p.global_position
	else: o.stand = World.IN + x * Vector3(dx, 0, float(bb[3]) - .34); o.seat = World.IN + x * Vector3(dx, -.0, -.10); o.yaw = yaw
	o.stand = _near(w, o.stand); o.stand.y = p.global_position.y; await walk(w, o.stand); if w.inside == null or p.dead: return false
	on = o; on.busy = true; p.collision_layer = 0; p.collision_mask = 0; p.velocity = Vector3.ZERO; p.h.flex.stop(); p.h.flex.feet = false
	if item == "guitar": await _turn(w, yaw + PI, .3); p.h.play("pick", 1.3, true); await _hold(w, .5); o.kind = "guitar"; _strum(w); await _face(w, yaw); on.erase("busy"); return true
	if bed(item):
		var Q: Quilt = w.inside.quilt(_v(x.origin)); o.cover = Q; _bag(p, false); var s0: float = (x.affine_inverse() * (o.stand - World.IN)).x
		await change(w, true); await into(w, o, s0 > 0.0)
	else:
		_bag(p, false); chair(w, Seat.near(w.inside, Transform3D(Basis(Vector3.UP, o.yaw), o.seat - World.IN), 1.3), "sofa"); await _turn(w, o.yaw, .34); await _go(w, o.seat, o.yaw, "sofa" if how == "" and dx > 0.0 else "sit", .55); if how == "lie": await lie(w)
	on.erase("busy"); return true
## Round the furniture, never through it.
static func walk(w: World, to: Vector3) -> void:
	for q in route(w.inside.plan, _flat(w.player.global_position - World.IN), _flat(to - World.IN)):
		var g := World.IN + Vector3(q.x, 0, q.y); g.y = w.player.global_position.y; await w.steps(g, maxf(.1, w.player.global_position.distance_to(g) / 1.8)); if w.inside == null or w.player.dead: return
static func route(pl: Plan, a: Vector2, b: Vector2) -> Array:
	if _open(pl, a, b): return [b]
	var c := .2
	var key := func(v: Vector2) -> Vector2i: return Vector2i(roundi(v.x / c), roundi(v.y / c))
	var s: Vector2i = key.call(a); var e: Vector2i = key.call(b); var from := {s: s}; var q := [s]; var hd := 0
	while hd < q.size() and not from.has(e):
		var u: Vector2i = q[hd]; hd += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var n := u + d; if not from.has(n) and (n == e or pl.can_stand(Vector2(n) * c)): from[n] = u; q.append(n)
	if not from.has(e): return [b]
	var way := [b]; var k: Vector2i = e
	while k != s: k = from[k]; way.push_front(Vector2(k) * c)
	var o := []; var i := 0; var at := a # and cut the corners that can be cut
	while i < way.size():
		var j := way.size() - 1
		while j > i and not _open(pl, at, way[j]): j -= 1
		o.append(way[j]); at = way[j]; i = j + 1
	return o
static func _open(pl: Plan, a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / .1)
	for i in range(1, n): if not pl.can_stand(a.lerp(b, float(i) / n)): return false
	return true
static func _near(w: World, at: Vector3) -> Vector3: ## the closest bit of clear floor
	var c := _flat(at - World.IN); var b := c; var bd := 1.3
	for i in range(-9, 10): for j in range(-9, 10): var v := c + Vector2(i, j) * .1; if v.distance_to(c) < bd and w.inside.plan.can_stand(v): bd = v.distance_to(c); b = v
	return World.IN + Vector3(b.x, 0, b.y)
static func _flat(v: Vector3) -> Vector2: return Vector2(v.x, v.z)
static func _face(w: World, yaw: float) -> void: var p := w.player; var y0 := p.rotation.y; await CarDoor.over(w, .6, func(k): p.rotation.y = lerp_angle(y0, yaw, smoothstep(0, 1, k))) # back round to the room
static func _hold(w: World, s: float) -> void: await CarDoor.over(w, s, func(_k): pass)
static func _turn(w: World, yaw: float, s: float) -> void: var p := w.player; var y0 := p.rotation.y; p.h.play("idle"); await CarDoor.over(w, s, func(k): p.rotation.y = lerp_angle(y0, yaw, smoothstep(0, 1, k)))
static func _go(w: World, at: Vector3, yaw: float, a: String, s: float) -> void: ## from one pose to the next, all in one movement
	if on.get("chair", {}).size() > 0 and a in Seat.SAT: at += Basis(Vector3.UP, yaw) * (Seat.solve(w.player.h, a, on.chair).by as Vector3)
	var p := w.player; var f := p.global_position; var y0 := p.rotation.y; p.h.cur = a; p.h.ap.speed_scale = 1.0; p.h.ap.play(p.h._clip(a), s * .9); await CarDoor.over(w, s, func(k): var g := smoothstep(0, 1, k); p.global_position = f.lerp(at, g); p.rotation.y = lerp_angle(y0, yaw, g))
## What this seat is really like, so that he sits on it and not in it
static func chair(w: World, t: PackedVector3Array, a: String) -> void:
	var h := w.player.h; Seat.off(h); on.chair = Seat.find(t, Seat.joint(h, a).z); if not on.chair.is_empty(): Seat.perch(h, on.chair)
static func rest() -> String: return {bed = "sleep", lie = "lie", guitar = "guitar"}.get(on.kind, "sofa" if on.item in SOFAS else "sit")
static func phone() -> String: return {bed = "bedphone", lie = "bedphone", guitar = "phone"}.get(on.kind, "sofaphone" if on.item in SOFAS else "sitphone")
static func _v(q: Vector3) -> Vector3: return Vector3(q.x, 0, q.z)
static func nod_off(w: World) -> void: ## eyes close, one long breath, and gone
	var h := w.player.h; var a: Abed = on.get("abed"); await CarDoor.over(w, 1.1, func(g): h.shut = smoothstep(.15, .55, g) - .35 * smoothstep(.55, .68, g) + .35 * smoothstep(.72, .9, g)); h.shut = 1.0
	if a: a.breath = 1.6
static func lounge(w: World, dt: float) -> void: ## lying there: still, or propped up a little with the phone and the covers down to his waist
	var a: Abed = on.abed; var ph := w.player.h.cur == "bedphone"; var g := move_toward(float(on.get("prop", 0.0)), 1.0 if ph else 0.0, dt * 2.6); if g == float(on.get("prop", 0.0)) and on.has("rest"): return
	if ph and g > .45 and w.player.h.held == null: w.player.h.hold("phone"); on.held = true
	elif not ph and g < .6 and on.has("held"): on.erase("held"); w.player.h.hold("")
	if not on.has("rest"): on.rest = a.c.duplicate()
	on.prop = g; var e := smoothstep(0.0, 1.0, g); var r: Dictionary = on.rest; a.arms = 1.0 - e; a.c.lean = lerpf(r.lean, 85.0, e); a.c.curl = lerpf(r.curl, 9.0, e); a.c.nod = lerpf(r.nod, float(r.nod) + 9.0, e); a.c.turn = lerpf(r.turn, 0.0, e); a.c.tip = lerpf(r.tip, 0.0, e); a.c.over = lerpf(1.0, 0.0, e); a.c.q = lerpf(Abed.COVER, .56, e); a.quilt.set_to(a.c.q)
static func _bag(p: Player, back: bool) -> void: ## nobody goes to bed with a bag on
	if not p.h is Hero: return
	if back: (p.h as Hero).fit(); return
	var a: Array = (p.h as Hero).cloth.get_shader_parameter("pat"); a = a.duplicate(); for i in [10, 11]: a[i] = Vector4(-1, 0, 0, 0)
	(p.h as Hero).cloth.set_shader_parameter("pat", a)
static func can_lie() -> bool: return on.get("kind", "") == "sit" and on.item in ["sofa", "sofa2", "sofa_tat", "sofa_3", "sofa_ch"]
static func lie(w: World) -> void: var x: Transform3D = on.x; on.kind = "lie"; await _go(w, World.IN + x * Vector3(.10, .40, -.02), float(on.yaw) + PI * .5, "lie", .85)
static func sit(w: World) -> void: on.kind = "sit"; await _go(w, on.seat, on.yaw, "sofa", .8)
## Into bed and out again: src/world/abed.gd has the movement, this moves him with it
## Coat and jeans are no good in bed: a blink, and he is in his pyjamas; another when he gets up, and he is dressed. Wet or filthy ones stay where they are
static var _wore := ""
static func change(w: World, to_bed: bool) -> void:
	if not G.s.look.get("hero", true) or w.inside == null: return
	if to_bed:
		if Outfit.on() == "pjs" or Outfit.damp("pjs") or Outfit.dirt("pjs") > 90.0: _wore = ""; return
		_wore = Outfit.on()
	elif _wore == "" or Outfit.on() != "pjs": return
	var k := "pjs" if to_bed else (_wore if not Outfit.damp(_wore) else "own"); var l := CanvasLayer.new(); l.layer = 40; var r := ColorRect.new(); r.color = Color(.05, .06, .11, 0.0); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.add_child(r); w.add_child(l)
	await CarDoor.over(w, .20, func(g): r.color.a = g); Au.play("cloth", .9, -3); Outfit.put(k); _wore = "" if not to_bed else _wore
	if to_bed: _bag(w.player, false)
	await CarDoor.over(w, .12, func(_g): pass); await CarDoor.over(w, .26, func(g): r.color.a = 1.0 - g); l.queue_free()
static func into(w: World, o: Dictionary, right: bool) -> void:
	var p := w.player; var a := Abed.on(p.h); a.bed = Transform3D((o.x as Transform3D).basis, World.IN + (o.x as Transform3D).origin); a.quilt = o.cover; a.size(o.item, 1.0 if right else -1.0); o.abed = a; o.was = p.global_transform
	var y0 := wrapf(rad_to_deg(p.rotation.y - a.bed.basis.get_euler().y) * a.sd, -240.0, 120.0); a.off = -1.0; if Outfit.on() == "pjs" and not Outfit.barefoot(): Outfit.put("pjs")
	var n := a.get_in(y0, a.quilt.k > .5, not Outfit.barefoot()); a.c = a.at(0.0); a.w = 0.0; a.arms = 1.0; a.breath = 0.0; p.h.play("idle"); o.k0 = a.quilt.k; o.did = 0
	await CarDoor.over(w, n / PACE, func(g): _follow(w, o, g * n))
	p.h.cur = "sleep"; a.w = 1.0; a.breath = 1.0
const PACE := 1.12 # how briskly
static func _follow(w: World, o: Dictionary, t: float) -> void:
	var p := w.player; var a: Abed = o.abed; a.c = a.at(t); a.w = minf(1.0, maxf(a.w, t / .30)); var c := a.c; a.quilt.set_to(c.q); var up: float = smoothstep(40.0, 85.0, float(c.lean)); a.breath = up
	var hip := a.bed * Vector3(float(c.hx) * a.sd, 0, c.hz); hip.y = lerpf(World.IN.y, float(o.seat.y), up); p.global_position = hip; p.rotation.y = a.bed.basis.get_euler().y + deg_to_rad(float(c.yaw)) * a.sd
	if up > .5 and p.h.cur != "sleep": p.h.cur = "sleep"; p.h.ap.play(p.h._clip("sleep"), .5)
	elif up < .4 and p.h.cur == "sleep" and int(o.did) > 3: p.h.play("idle")
	if int(o.did) == 0 and float(c.q) < .8 and float(o.k0) > .5: o.did = 1; Au.play("cloth", .7, -1)
	if int(o.did) < 2 and a.off > 0.0 and t > a.off: o.did = 2; shoes(w, o, true)
	if int(o.did) in [0, 1, 2] and up > .15 and t > 1.5: o.did = 3; Au.play("cloth", .65, -1)
static func shoes(w: World, o: Dictionary, off: bool) -> void: ## off, and left by the bed where he will find them
	var h: Hero = w.player.h as Hero; if h == null: return
	if off:
		var l := Outfit.left(h); if l: w.inside.add_child(l); l.transform = Transform3D(Basis(Vector3.UP, (o.abed as Abed).bed.basis.get_euler().y - PI * .5 * (o.abed as Abed).sd), ((o.abed as Abed).bed.origin - World.IN) + (o.abed as Abed).bed.basis * Vector3(((o.abed as Abed).stand() + .01) * (o.abed as Abed).sd, 0, .105)); o.shoes = l
	elif is_instance_valid(o.get("shoes")): o.shoes.queue_free(); o.erase("shoes")
	h.unshod = off; h.fit(); _bag(w.player, false)
static func out_of(w: World, o: Dictionary) -> void:
	var p := w.player; var a: Abed = o.abed; a.arms = 1.0; o.did = 4; o.k0 = 0.0; a.off = -1.0; var n := a.get_out(o.has("shoes"), a.quilt.k); p.h.shut = 0.0; if not o.has("shoes"): a.off = -1.0
	var step := func(g: float) -> void:
		_follow(w, o, g * n)
		if a.off > 0.0 and g * n > a.off and o.has("shoes"): shoes(w, o, false)
	await CarDoor.over(w, n / PACE, step)
	p.h.play("idle"); await CarDoor.over(w, .22, func(g): a.w = 1.0 - g)
	o.stand = _near(w, Vector3(p.global_position.x, World.IN.y, p.global_position.z)); if p.global_position.distance_to(o.stand) > .02: p.global_position = o.stand
static func up(w: World) -> void: ## on his feet again
	if on.is_empty(): return
	var p := w.player; var o := on; on.busy = true
	if o.kind == "guitar": p.h.wear("")
	elif o.kind == "bed":
		await out_of(w, o); await change(w, false)
	else:
		if o.kind == "lie": await sit(w)
		await _go(w, o.stand, o.yaw, "idle", .5)
	drop(w)
static func drop(w: World) -> void: ## and straight away, if something else has moved him
	if on.is_empty(): return
	if on.has("shoes"): shoes(w, on, false)
	if on.kind != "guitar" and not on.get("out", false): _bag(w.player, true)
	if on.has("cover") and is_instance_valid(on.cover): (on.cover as Quilt).set_to(minf(on.cover.k, .10))
	if on.has("abed") and is_instance_valid(on.abed): (on.abed as Abed).let_go()
	on = {}; if w.inside and is_instance_valid(w.inside.guitar): w.inside.guitar.visible = true
	var p := w.player; p.collision_layer = 2; p.collision_mask = 3; p.h.hold(""); p.h.wear(""); p.h.play("idle"); p.h.flex.feet = true
static func _strum(w: World) -> void:
	var p := w.player; p.h.wear("guitar"); p.h.play("guitar"); on.next = 0.0
	if is_instance_valid(w.inside.guitar): w.inside.guitar.visible = false
static func tick(w: World, mv: Vector2, dt: float) -> void:
	if w.inside == null and not on.get("out", false): drop(w); return
	if on.has("busy"): return
	if w.player.h.cur in ["idle", "phone"] and not w.player.h.ap.current_animation.is_empty(): w.player.h.play(rest()) # whatever he just did, he did it from where he is
	if on.kind == "bed" and on.has("abed"): lounge(w, dt)
	if on.kind == "guitar": # he only knows the one tune
		on.next = float(on.next) - dt
		if on.next <= 0.0: on.n = int(on.get("n", -1)) + 1; on.next = .34; var tune := [0, 4, 7, 12, 7, 4, -3, 0, 4, 9, 4, 0, -5, -1, 2, 7, 2, -1, -7, -3, 0, 5, 2, -1]; Au.play("chime", pow(2.0, (tune[on.n % tune.size()] - 5) / 12.0), -16)
	if mv.length() > .45: w.acts.run("getup", null)
static func ctx(w: World) -> Array:
	if on.get("out", false): return Touch.seated()
	var o := []; var k: String = on.kind
	if k == "bed": o.append(["GO TO SLEEP", "dosleep", null, UI.ACID])
	elif k == "guitar": o.append(["PRACTISE PROPERLY", "practise", null, UI.ACID]); o.append(["NOODLE FOR AN HOUR", "dotune", null, UI.PAPER])
	else:
		if has(w, ["tv1", "tv2", "tv_unit", "tvstage"]) and (w.in_home != -1 or not has(w, ["tv1"]) or int(G.s.flags.get("telly", 0)) > 0): o.append(["WATCH TELLY", "dorelax", "telly", UI.ACID])
		if w.in_home != -1 and has(w, ["desk_pc"]) and not has(w, ["gb_loom"]): o.append(["USE THE PC", "relax", "desk_pc", UI.PAPER])
		for q in Rigs.BOX: if w.in_home != -1 and has(w, [q]): o.append(["USE THE PC" if q == "gb_loom" else "PLAY THE " + str(Rigs.BOX[q].n), "relax", q, UI.PAPER])
		o.append(["PUT YOUR FEET UP FOR AN HOUR", "dorelax", "", UI.ACID if o.is_empty() else UI.PAPER])
		if k == "lie": o.append(["HAVE A NAP", "dorelax", "nap", UI.PAPER]); o.append(["SIT UP", "dosit", null, UI.PAPER])
		elif can_lie(): o.append(["LIE DOWN", "dolie", null, UI.PAPER])
	o.append(["GET UP" if k != "guitar" else "PUT IT DOWN", "getup", null, UI.PAPER]); return o
