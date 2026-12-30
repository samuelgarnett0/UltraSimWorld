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
	o.stand = _near(w, o.stand); o.stand.y = p.global_position.y; await walk(w, o.stand); if w.inside == null or p.dead: return false
	on = o; p.collision_layer = 0; p.collision_mask = 0; p.velocity = Vector3.ZERO; p.h.flex.stop(); p.h.flex.feet = false
	if item == "guitar": await _turn(w, yaw + PI, .3); p.h.play("pick", 1.3, true); await _hold(w, .5); o.kind = "guitar"; _strum(w); await _face(w, yaw); return true
	if bed(item):
		var ed := Vector3(o.edge.x, World.IN.y, o.edge.z); chair(w, Seat.near(w.inside, Transform3D(Basis(Vector3.UP, o.edge_yaw), ed - World.IN), 1.3), "sit"); if not o.chair.is_empty(): o.edge = ed # on the side of the mattress, not in it
		_bag(p, false); await _turn(w, o.edge_yaw, .3); await _go(w, o.edge, o.edge_yaw, "sit", .55); await _hold(w, .30); Au.play("whoosh", .7, -14)
		var md: Vector3 = (o.edge as Vector3).lerp(o.seat, .55); md.y = o.seat.y; await _go(w, md, lerp_angle(o.edge_yaw, o.yaw, .62), "bedin", .75); await _go(w, o.seat, o.yaw, "sleep", .80); _covers(w, true)
	else:
		_bag(p, false); chair(w, Seat.near(w.inside, Transform3D(Basis(Vector3.UP, o.yaw), o.seat - World.IN), 1.3), "sofa"); await _turn(w, o.yaw, .34); await _go(w, o.seat, o.yaw, "sofa" if how == "" and dx > 0.0 else "sit", .55); if how == "lie": await lie(w)
	return true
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
## The covers come up over him, or go back. A quilted sheet with his shape under it.
static func _covers(w: World, up_: bool) -> void:
	if not on.has("cover"):
		var m := MeshInstance3D.new(); m.material_override = Mats.toon(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.add_child(m); m.global_transform = Transform3D(Basis(Vector3.UP, on.yaw), on.seat); on.cover = m
	var c: MeshInstance3D = on.cover; var tw := c.create_tween(); if up_: Au.play("whoosh", .55, -12)
	tw.tween_method(func(k: float): c.mesh = _quilt(k), 0.0 if up_ else 1.0, 1.0 if up_ else 0.0, .55 if up_ else .25).set_trans(Tween.TRANS_SINE); if not up_: tw.tween_callback(func(): c.visible = false)
static func _quilt(k: float) -> ArrayMesh: ## k: how far up it has come, 0 rolled at his feet, 1 to his chest. Local: his feet are at -z, his hips at 0
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var NX := 18; var NZ := 26; var z0 := -1.04; var z1 := lerpf(-.80, .27, k); var P := []; var C := []
	for j in NZ + 1:
		var u := float(j) / NZ; var z := lerpf(z0, z1, u); var top: float = lerpf(.230, .305, smoothstep(-.9, -.1, z)) + .165 * smoothstep(-.66, -.80, z)
		var fold := smoothstep(.90, .97, u) * .030; var wd: float = .36 + .02 * sin(z * 5.0)
		for i in NX + 1:
			var x := lerpf(-.52, .52, float(i) / NX); var e := absf(x) / .52; var y: float = .105 + (top - .105) * pow(maxf(0.0, cos(clampf(x / (wd * 1.55), -1, 1) * PI * .5)), .75) + .010 * sin(x * 17.0 + z * 6.0) * sin(z * 11.0) + fold - .085 * smoothstep(.88, 1.0, e); if u > .985: y -= .05
			P.append(Vector3(x, y, z)); C.append(Color("cfc8b8") if u > .905 else (Color("1b3650") if posmod(int(i / 3) + int((z - z0) / .20), 2) == 0 else Color("244563")))
	for j in NZ:
		for i in NX:
			var a := j * (NX + 1) + i; for q: int in [a, a + NX + 1, a + 1, a + 1, a + NX + 1, a + NX + 2]: st.set_color(C[a]); st.set_smooth_group(0); st.add_vertex(P[q])
	st.generate_normals(); return st.commit()
static func _bag(p: Player, back: bool) -> void: ## nobody goes to bed with a bag on
	if not p.h is Hero: return
	if back: (p.h as Hero).fit(); return
	var a: Array = (p.h as Hero).cloth.get_shader_parameter("pat"); a = a.duplicate(); for i in [10, 11]: a[i] = Vector4(-1, 0, 0, 0)
	(p.h as Hero).cloth.set_shader_parameter("pat", a)
static func can_lie() -> bool: return on.get("kind", "") == "sit" and on.item in ["sofa", "sofa2", "sofa_tat", "sofa_3", "sofa_ch"]
static func lie(w: World) -> void: var x: Transform3D = on.x; on.kind = "lie"; await _go(w, World.IN + x * Vector3(.10, .40, -.02), float(on.yaw) + PI * .5, "lie", .85)
static func sit(w: World) -> void: on.kind = "sit"; await _go(w, on.seat, on.yaw, "sofa", .8)
static func up(w: World) -> void: ## on his feet again
	if on.is_empty(): return
	var p := w.player; var o := on
	if o.kind == "guitar": p.h.wear("")
	elif o.kind == "bed":
		_covers(w, false); await _hold(w, .22); var md: Vector3 = (o.edge as Vector3).lerp(o.seat, .55); md.y = o.seat.y; await _go(w, md, lerp_angle(o.edge_yaw, o.yaw, .62), "bedin", .7); await _go(w, o.edge, o.edge_yaw, "sit", .8); await _go(w, o.stand, o.edge_yaw, "idle", .5)
	else:
		if o.kind == "lie": await sit(w)
		await _go(w, o.stand, o.yaw, "idle", .5)
	drop(w)
static func drop(w: World) -> void: ## and straight away, if something else has moved him
	if on.is_empty(): return
	if on.kind != "guitar" and not on.get("out", false): _bag(w.player, true)
	if on.has("cover") and is_instance_valid(on.cover): on.cover.queue_free()
	on = {}; if w.inside and is_instance_valid(w.inside.guitar): w.inside.guitar.visible = true
	var p := w.player; p.collision_layer = 2; p.collision_mask = 3; p.h.hold(""); p.h.wear(""); p.h.play("idle"); p.h.flex.feet = true
static func _strum(w: World) -> void:
	var p := w.player; p.h.wear("guitar"); p.h.play("guitar"); on.next = 0.0
	if is_instance_valid(w.inside.guitar): w.inside.guitar.visible = false
static func tick(w: World, mv: Vector2, dt: float) -> void:
	if w.inside == null and not on.get("out", false): drop(w); return
	if w.player.h.cur in ["idle", "phone"] and not w.player.h.ap.current_animation.is_empty(): w.player.h.play(rest()) # whatever he just did, he did it from where he is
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
