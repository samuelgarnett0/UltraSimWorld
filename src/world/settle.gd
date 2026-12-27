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
		var hh := .16 if item == "bed_mat" else .50; o.edge = World.IN + x * Vector3(s * (float(bb[1]) - .22), hh - .47, .1); o.edge_yaw = yaw - s * PI * .5; o.seat = World.IN + x * Vector3(s * minf(.36, float(bb[1]) - .45), hh, (float(bb[3]) + float(bb[4])) * .5 + .02); o.yaw = yaw; o.kind = "bed"
	elif item == "guitar":
		o.stand = World.IN + x * Vector3(0, 0, float(bb[3]) - .55)
		if not w.inside.plan.can_stand(_flat(o.stand - World.IN)): o.stand = p.global_position
	else: o.stand = World.IN + x * Vector3(dx, 0, float(bb[3]) - .34); o.seat = World.IN + x * Vector3(dx, -.0, -.10); o.yaw = yaw
	o.stand = _near(w, o.stand); o.stand.y = p.global_position.y; await w.steps(o.stand, clampf(p.global_position.distance_to(o.stand) / 1.8, .1, 1.6)); if w.inside == null or p.dead: return false
	on = o; p.collision_layer = 0; p.collision_mask = 0; p.velocity = Vector3.ZERO; p.h.flex.stop(); p.h.flex.feet = false
	if item == "guitar": await _turn(w, yaw + PI, .3); p.h.play("pick", 1.3, true); await _hold(w, .5); o.kind = "guitar"; _strum(w); await _face(w, yaw); return true
	if bed(item):
		await _turn(w, o.edge_yaw, .3); await _go(w, o.edge, o.edge_yaw, "sit", .55); await _hold(w, .25); await _go(w, o.seat, o.yaw, "sleep", .85)
	else:
		await _turn(w, o.yaw, .34); await _go(w, o.seat, o.yaw, "sofa" if how == "" and dx > 0.0 else "sit", .55); if how == "lie": await lie(w)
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
	var p := w.player; var f := p.global_position; var y0 := p.rotation.y; p.h.cur = a; p.h.ap.speed_scale = 1.0; p.h.ap.play(p.h._clip(a), s * .9); await CarDoor.over(w, s, func(k): var g := smoothstep(0, 1, k); p.global_position = f.lerp(at, g); p.rotation.y = lerp_angle(y0, yaw, g))
static func can_lie() -> bool: return on.get("kind", "") == "sit" and on.item in ["sofa", "sofa2", "sofa_tat", "sofa_3", "sofa_ch"]
static func lie(w: World) -> void: var x: Transform3D = on.x; on.kind = "lie"; await _go(w, World.IN + x * Vector3(.10, .40, -.02), float(on.yaw) + PI * .5, "lie", .85)
static func sit(w: World) -> void: on.kind = "sit"; await _go(w, on.seat, on.yaw, "sofa", .8)
static func up(w: World) -> void: ## on his feet again
	if on.is_empty(): return
	var p := w.player; var o := on
	if o.kind == "guitar": p.h.wear("")
	elif o.kind == "bed": await _go(w, o.edge, o.edge_yaw, "sit", .8); await _go(w, o.stand, o.edge_yaw, "idle", .5)
	else:
		if o.kind == "lie": await sit(w)
		await _go(w, o.stand, o.yaw, "idle", .5)
	drop(w)
static func drop(w: World) -> void: ## and straight away, if something else has moved him
	if on.is_empty(): return
	on = {}; if w.inside and is_instance_valid(w.inside.guitar): w.inside.guitar.visible = true
	var p := w.player; p.collision_layer = 2; p.collision_mask = 3; p.h.hold(""); p.h.wear(""); p.h.play("idle"); p.h.flex.feet = true
static func _strum(w: World) -> void:
	var p := w.player; p.h.wear("guitar"); p.h.play("guitar"); on.next = 0.0
	if is_instance_valid(w.inside.guitar): w.inside.guitar.visible = false
static func tick(w: World, mv: Vector2, dt: float) -> void:
	if w.inside == null and not on.get("out", false): drop(w); return
	if on.kind == "guitar": # he only knows the one tune
		on.next = float(on.next) - dt
		if on.next <= 0.0: on.n = int(on.get("n", -1)) + 1; on.next = .34; var tune := [0, 4, 7, 12, 7, 4, -3, 0, 4, 9, 4, 0, -5, -1, 2, 7, 2, -1, -7, -3, 0, 5, 2, -1]; Au.play("chime", pow(2.0, (tune[on.n % tune.size()] - 5) / 12.0), -16)
	if mv.length() > .45: w.acts.run("getup", null)
static func ctx(w: World) -> Array:
	if on.get("out", false): return Touch.seated()
	var o := []; var k: String = on.kind
	if k == "bed": o.append(["GO TO SLEEP", "dosleep", null, UI.ACID])
	elif k == "guitar": o.append(["PRACTISE FOR AN HOUR", "dotune", null, UI.ACID])
	else:
		if has(w, ["tv1", "tv2", "tv_unit", "tvstage"]) and (w.in_home != -1 or not has(w, ["tv1"]) or int(G.s.flags.get("telly", 0)) > 0): o.append(["WATCH TELLY", "dorelax", "telly", UI.ACID])
		o.append(["PUT YOUR FEET UP FOR AN HOUR", "dorelax", "", UI.ACID if o.is_empty() else UI.PAPER])
		if k == "lie": o.append(["HAVE A NAP", "dorelax", "nap", UI.PAPER]); o.append(["SIT UP", "dosit", null, UI.PAPER])
		elif can_lie(): o.append(["LIE DOWN", "dolie", null, UI.PAPER])
	o.append(["GET UP" if k != "guitar" else "PUT IT DOWN", "getup", null, UI.PAPER]); return o
