class_name Herds
extends Node3D
## What stands in the county's fields: cows, sheep and the odd horse. Every field always has the same lot in it.
## They graze, wander, lie down at night and in the rain. Sheep bolt, cows come over for a look, horses mind their own business.
const CELL := 120.0; const REACH := 235.0; const LOSE := 275.0; const MOST := 22
const LOT := {cow = 7, sheep = 9, horse = 2}
var w: World; var herds := {}; var pool := {cow = [], sheep = [], horse = []}; var _t := 0.0; var _none := {}; var noise := 3.0

func setup(ww: World) -> void: w = ww
static func pasture(x: float, z: float) -> bool: return z < Land.EDGE - 12.0 and Land.mine(x, z) and Land.pal(x, z) < 4 and Land.soil(x, z) > 2.6
## What lives in this square of the county, or nothing
static func what(k: Vector2i) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = hash(k) + 77; var c := Vector2((k.x + r.randf_range(.3, .7)) * CELL, (k.y + r.randf_range(.3, .7)) * CELL); var kind: String = ["cow", "sheep", "cow", "sheep", "sheep", "cow", "horse", ""][r.randi() % 8]
	if kind == "" or not pasture(c.x, c.y) or not Land.road(c.x, c.y, 14.0).is_empty(): return {}
	for i in 8: var q := c + Vector2.from_angle(TAU * i / 8.0) * 15.0; if not pasture(q.x, q.y): return {}
	return {kind = kind, c = c, r = r.randf_range(12.0, 17.0), n = LOT[kind] - r.randi() % 2, coat = r.randi()}
static func hedge(a: Vector2, b: Vector2) -> bool: ## whether a hedge or a road is in the way
	for i in 6: var q := a.lerp(b, i / 5.0); if not pasture(q.x, q.y) or not Land.road(q.x, q.y, 1.5).is_empty(): return true
	var m := (a + b) * .5; var k := Vector2i(floori(m.x / Land.SQ), floori(m.y / Land.SQ))
	for x in 3: for y in 3: for e in Land._hed.get(k + Vector2i(x - 1, y - 1), []): if Geometry2D.segment_intersects_segment(a, b, e[0], e[1]) != null: return true
	return false
func clear() -> void: for k in herds.keys(): _drop(k)
func _drop(k: Vector2i) -> void:
	for o in herds[k].l: o.b.visible = false; o.solid.disabled = true; pool[o.kind].append(o)
	herds.erase(k)
func _beast(kind: String) -> Dictionary:
	if not pool[kind].is_empty(): return pool[kind].pop_back()
	var b := Beast.make(kind, "", randf_range(.94, 1.06)); add_child(b); b.mi.visibility_range_end = 26.0; b.lo.visibility_range_begin = 26.0; b.lo.visibility_range_end = 260.0
	var body := AnimatableBody3D.new(); body.sync_to_physics = false; body.collision_layer = 2; body.collision_mask = 0; var s := CollisionShape3D.new(); var x := BoxShape3D.new(); var L: float = b.info.L; x.size = Vector3(b.H * .42, b.H, L * 1.9); s.shape = x; s.position.y = b.H * .5; body.add_child(s); b.add_child(body)
	return {b = b, kind = kind, solid = s}
func _fill(k: Vector2i, h: Dictionary) -> void:
	h.l = []; var r := RandomNumberGenerator.new(); r.seed = int(h.coat); var cs: Array = Beast.coats(h.kind); var base: int = r.randi() % cs.size()
	for i in int(h.n):
		var p := Vector2.INF
		for j in 14:
			var q: Vector2 = h.c + Vector2.from_angle(r.randf() * TAU) * sqrt(r.randf()) * float(h.r)
			if pasture(q.x, q.y) and not hedge(h.c, q) and h.l.all(func(o): return o.p.distance_to(q) > 2.6): p = q; break
		if p == Vector2.INF: continue
		var o := _beast(h.kind); var coat: String = cs[base if h.kind != "horse" and r.randf() < .8 else r.randi() % cs.size()]; if h.kind == "cow" and base < 2: coat = cs[r.randi() % 2] # a herd is mostly of a sort
		for q in 2: var mi: MeshInstance3D = [o.b.mi, o.b.lo][q]; mi.mesh = Beast.mesh(h.kind, coat, q)
		o.p = p; o.yaw = r.randf() * TAU; o.v = 0.0; o.st = "graze"; o.t = r.randf_range(1.0, 14.0); o.to = p; o.h = h; o.b.visible = true; o.solid.disabled = true; _pose(o); o.b.snap(); _put(o); h.l.append(o)
func _pose(o: Dictionary) -> void: o.b.pose({sniff = 1.0 if o.st == "graze" else 0.0, lie = 1.0 if o.st == "lie" else 0.0, wag = .22 if o.st != "run" else .5, up = .42 if o.st != "run" else .7})
func _put(o: Dictionary) -> void:
	var f := Vector2(-sin(o.yaw), -cos(o.yaw)); var y := Land.level(o.p.x, o.p.y) - .12; var a := Land.soil(o.p.x + f.x * .8, o.p.y + f.y * .8); var c := Land.soil(o.p.x - f.x * .8, o.p.y - f.y * .8)
	o.b.position = Vector3(o.p.x, y, o.p.y); o.b.rotation = Vector3(clampf(atan2(a - c, 1.6), -.4, .4), o.yaw, 0)
func tick(dt: float, on: bool) -> void:
	if not Land.on: return
	var pp: Vector3 = w.player.global_position
	if not on or pp.z > Land.EDGE + 190.0:
		if not herds.is_empty(): clear()
		return
	_t -= dt
	if _t <= 0.0:
		_t = .35; var n := 0; var me := Vector2(pp.x, pp.z)
		for k in herds.keys(): if (herds[k].c as Vector2).distance_to(me) > LOSE: _drop(k)
		for k in herds: n += herds[k].l.size()
		var best := {}; var bk := Vector2i.ZERO; var bd := REACH
		for a in range(floori((me.x - REACH) / CELL), floori((me.x + REACH) / CELL) + 1): for b in range(floori((me.y - REACH) / CELL), floori((me.y + REACH) / CELL) + 1):
			var k := Vector2i(a, b); if herds.has(k): continue
			if not _none.has(k): _none[k] = what(k)
			var h: Dictionary = _none[k]; if h.is_empty(): continue
			var d: float = h.c.distance_to(me); if d < bd: bd = d; best = h; bk = k
		if not best.is_empty() and n + int(best.n) > MOST: # make room if something nearer wants in
			var far := Vector2i.ZERO; var fd := bd + 60.0; for k in herds: var d: float = herds[k].c.distance_to(me); if d > fd: fd = d; far = k
			if fd > bd + 60.0 and n - herds[far].l.size() + int(best.n) <= MOST: _drop(far)
			else: best = {}
		if not best.is_empty(): var h := best.duplicate(); herds[bk] = h; _fill(bk, h)
	var bed: bool = G.is_night() or w.dn.rainy > .75; noise -= dt
	for k in herds: for o in herds[k].l: _one(o, dt, pp, bed)
func _one(o: Dictionary, dt: float, pp: Vector3, bed: bool) -> void:
	var me := Vector2(pp.x, pp.z); var d: float = o.p.distance_to(me); var car: Car = w.player.car; var fast: float = absf(car.speed) if car else Vector2(w.player.velocity.x, w.player.velocity.z).length(); var h: Dictionary = o.h
	o.solid.disabled = d > 14.0; o.t -= dt; var was: String = o.st; o.b.look = w.player if d < 16.0 and o.st in ["stare", "come", "stand"] else null
	var scare := (17.0 if car else (10.0 if o.kind == "sheep" else 5.5)) if fast > 4.2 else (5.0 if o.kind == "sheep" else 0.0)
	if d < scare and o.st != "run":
		o.st = "run"; o.t = randf_range(2.2, 4.0); o.dir = (o.p - me).normalized().rotated(randf_range(-.5, .5)); _cry(o, d)
	match o.st:
		"graze", "stand", "stare", "lie":
			o.v = move_toward(o.v, 0.0, dt * 1.6)
			if o.kind == "cow" and o.st in ["graze", "stand"] and d < 15.0 and d > 5.0 and not car and randf() < dt * .22: o.st = "come"; o.t = 9.0 # nosy
			elif o.t <= 0.0:
				if o.st == "lie" and bed: o.t = 20.0
				elif bed and o.st != "lie" and randf() < .7: o.st = "lie"; o.t = randf_range(40, 90)
				else:
					var g := randf(); o.st = "graze" if g < .5 else ("walk" if g < .85 else "stand"); o.t = randf_range(7, 20) if o.st == "graze" else randf_range(3, 7)
					if o.st == "walk":
						o.to = h.c + Vector2.from_angle(randf() * TAU) * randf() * float(h.r); if hedge(o.p, o.to): o.st = "graze"; o.t = 4.0
						else: o.t = 25.0
					if d < 60.0 and randf() < .3: _cry(o, d)
		"walk": if _go(o, o.to, .75 if o.kind != "sheep" else .6, dt) or o.t <= 0.0: o.st = "graze"; o.t = randf_range(6, 16)
		"come":
			if d < 3.4 or o.t <= 0.0 or car: o.st = "stare"; o.t = randf_range(5, 11)
			elif hedge(o.p, o.p + (me - o.p).normalized() * 1.6) or _go(o, me, .95, dt): o.st = "stare"; o.t = randf_range(4, 9)
		"run":
			var to: Vector2 = o.p + o.dir * 3.0
			if hedge(o.p, to): o.dir = (h.c - o.p).normalized().rotated(randf_range(-1.2, 1.2)); to = o.p + o.dir * 3.0; if hedge(o.p, to): o.t = 0.0
			if o.t > 0.0: _go(o, to, {cow = 4.2, sheep = 4.6, horse = 7.0}[o.kind], dt)
			else: o.st = "stand"; o.t = randf_range(2, 5)
	if o.st != was: _pose(o)
	if o.v > .01 or d < 40.0: _put(o)
	o.b.tick(dt, o.v)
func _go(o: Dictionary, to: Vector2, sp: float, dt: float) -> bool:
	var u: Vector2 = to - o.p; if u.length() < .6: return true
	for q in o.h.l: # give each other room
		if q == o: continue
		var e: Vector2 = o.p - q.p; var l := e.length(); if l < 2.4 and l > .01: u += e / l * (2.4 - l) * u.length() * .6
	o.yaw = lerp_angle(o.yaw, atan2(-u.x, -u.y), 1.0 - exp(-dt * (1.6 if sp < 2.0 else 4.0))); o.v = move_toward(o.v, sp, dt * (1.2 if sp < 2.0 else 7.0)); var n: Vector2 = o.p + Vector2(-sin(o.yaw), -cos(o.yaw)) * o.v * dt
	if pasture(n.x, n.y) and Land.road(n.x, n.y, 1.0).is_empty(): o.p = n
	return false
func _cry(o: Dictionary, d: float) -> void:
	if noise > 0.0 or o.kind == "horse" or d > 70.0: return
	noise = randf_range(4.0, 11.0); Au.play("moo" if o.kind == "cow" else "baa", randf_range(.9, 1.1), -9.0 - d * .28)
