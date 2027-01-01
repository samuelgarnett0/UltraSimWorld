class_name Birds
extends Node3D
## Birds you can bother: pigeons and sparrows pecking about the pavement, gulls sat on lamps and post boxes, swans in the harbour.
## They strut, peck and look round; walk at them and they shuffle off, run at them and the whole flock goes up.
const KINDS := {pigeon = 1.0, pigeon2 = 1.0, gull = 1.42, sparrow = .50}
var w: World
var b := []       # {m, kind, s, st, t, p, v, yaw, home, perch, ph, fold, peck, amp}
var flocks := []  # {c: centre, kind, t}
var swans := []
var t := 0.0
var coo := 6.0

func setup(ww: World) -> void:
	w = ww
	for f in [["pigeon", 7], ["pigeon", 6], ["sparrow", 6]]:
		flocks.append({c = Vector3(0, -900, 0), t = 0.0, sparrow = f[0] == "sparrow"})
		for i in f[1]: _add(("pigeon2" if i % 3 == 1 else "pigeon") if f[0] == "pigeon" else "sparrow", flocks.size() - 1)
	for i in 5: _add("gull", -1)
	for i in 5: var m := _mesh("swan", 1.0); swans.append({m = m, p = Vector3(-22.0 + i * 13.0, Town.SEA, 176.0 + (i * 37) % 22), yaw = i * 1.7, t = float(i)})
func _mesh(nm: String, s: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Street.mesh("bits", nm); m.scale = Vector3.ONE * s; m.visibility_range_end = 60.0 if nm != "swan" else 130.0; add_child(m); return m
func _add(kind: String, fl: int) -> void: b.append({m = _mesh(kind, KINDS[kind]), kind = kind, s = KINDS[kind], fl = fl, st = "off", t = randf() * 3.0, p = Vector3(0, -900, 0), v = Vector3.ZERO, yaw = randf() * TAU, to = Vector3.ZERO, ph = randf() * TAU, fold = 1.0, peck = 0.0, want = 0.0, amp = 0.0, n = 0})

## A clear bit of paving: nothing overhead, nothing in the way.
func _spot(c: Vector3, r: float) -> Vector3:
	for i in 6:
		var a := randf() * TAU; var q := c + Vector3(cos(a), 0, sin(a)) * randf() * r; q.y = Town.height(q.x, q.z)
		if w.ray(q + Vector3(0, 7, 0), q + Vector3(0, .12, 0)).is_empty(): return q
	return Vector3.INF
func _seen(p: Vector3) -> bool: return w.on_screen(p) and p.distance_to(w.cam.global_position) < 48.0

func lure(c: Vector3) -> void: ## crumbs: every pigeon with any sense comes over
	var n := 0
	for q in b:
		if q.kind == "gull" or q.fl < 0 or n >= 9: continue
		var a := n * 2.4; var to := c + Vector3(cos(a), 0, sin(a)) * (.25 + .10 * n); to.y = Town.height(to.x, to.z)
		if q.st != "ground" or q.p.distance_to(c) > 14.0: # from round the corner, never out of thin air
			if q.st != "off" and _seen(q.p): continue
			var s := _spot(c + Vector3(cos(a * 1.7), 0, sin(a * 1.7)) * 7.0, 2.0)
			for i in 5: if s == Vector3.INF or _seen(s): s = _spot(c + Vector3(1, 0, 0).rotated(Vector3.UP, randf() * TAU) * 8.0, 3.0)
			if s == Vector3.INF or _seen(s): continue
			q.p = s; q.st = "ground"; q.fold = 1.0
		q.to = to; q.walk = q.p.distance_to(to) / .62; q.t = randf(); q.want = 0.0; n += 1
	for f in flocks: if f.c.distance_to(c) < 20.0: f.c = c
func startle(p: Vector3, r: float) -> void: ## a bang, a crash, a scream
	for q in b: if q.st in ["ground", "perch"] and q.p.distance_to(p) < r: _up(q, p)
func _up(q: Dictionary, from: Vector3) -> void:
	var d: Vector3 = q.p - from; d.y = 0; d = d.normalized().rotated(Vector3.UP, randf_range(-.7, .7)) if d.length() > .05 else Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	q.st = "fly"; q.t = 0.0; q.v = d * randf_range(2.6, 4.0) + Vector3(0, randf_range(2.6, 3.8), 0); q.life = randf_range(5.0, 9.0); q.turn = randf_range(-.8, .8)
	if t - _last > .35: _last = t; Au.play("flap", randf_range(.9, 1.15) * (1.4 if q.kind == "sparrow" else 1.0), -7.0 - minf(18.0, q.p.distance_to(w.player.global_position)) * .5)
	if q.kind == "gull": Au.play("gull", randf_range(.95, 1.2), -10)
var _last := -9.0

var _lm := []; var _lt := 0.0 # the lamps round here
func tick(dt: float, on: bool) -> void:
	visible = on; if not on: return
	t += dt; coo -= dt; _lt -= dt; var me := w.outside_pos(); var sp := Vector2(w.player.velocity.x, w.player.velocity.z).length() if not w.player.car else absf(w.player.car.speed)
	for f in flocks: # keep a flock somewhere up ahead, never popping into view
		f.t -= dt
		if f.t < 0.0 and f.c.distance_to(me) > 46.0:
			f.t = 1.0; var a := w.cam_yaw + randf_range(-1.2, 1.2); var c := me + Vector3(-sin(a), 0, -cos(a)) * randf_range(16, 40); c = _spot(c, 5.0)
			if c == Vector3.INF or _seen(c) and t > 1.0: continue
			f.c = c; f.t = 6.0; for q in b: if q.fl == flocks.find(f): var s := _spot(c, 2.4); if s != Vector3.INF: q.p = s; q.st = "ground"; q.t = randf() * 2.0; q.fold = 1.0; q.want = 0.0
	for q in b:
		if q.fl < 0 and (q.st == "off" or q.p.distance_to(me) > 60.0) and randf() < dt * 2.0: # a gull takes a lamp nobody is looking at
			if _lt <= 0.0: _lt = 3.0; _lm = Array(w.town.lamps).filter(func(z: Vector3) -> bool: return z.distance_squared_to(me) < 1764.0)
			var by := _lm; if by.is_empty(): continue
			var l: Vector3 = by[randi() % by.size()]; var top := l + Vector3(0, 6, 0)
			var h := w.ray(top, l - Vector3(0, 3.2, 0)); var s := Vector3(l.x, h.position.y if not h.is_empty() else l.y + .45, l.z); if s.y - l.y > 2.0 or (_seen(s) and t > 1.0) or b.any(func(o): return o != q and o.st == "perch" and o.p.distance_to(s) < 1.0): continue
			q.p = s; q.st = "perch"; q.fold = 1.0; q.t = randf_range(1, 5); q.yaw = randf() * TAU
		match q.st:
			"off": q.m.visible = false; continue
			"ground": _ground(q, dt, me, sp)
			"perch":
				q.t -= dt; q.amp = 0.0
				if q.t < 0: q.t = randf_range(1.5, 6.0); q.yaw += randf_range(-1.2, 1.2); q.want = [0.0, 0.0, .35, .8].pick_random()
				if q.p.distance_to(me) < 2.0 + sp * .55 and randf() < dt * 2.5: _up(q, me)
			"fly": _fly(q, dt, me)
		q.m.visible = true; q.m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q.p.distance_squared_to(me) < 400.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.peck = lerpf(q.peck, q.want, 1.0 - exp(-dt * 16.0)); var m: MeshInstance3D = q.m
		m.set_instance_shader_parameter("pose", Vector4(q.fold, q.peck, q.ph, q.amp)); var y: float = lerp_angle(m.rotation.y, q.yaw, 1.0 - exp(-dt * 9.0)); m.position = q.p; m.rotation = Vector3(q.get("pitch", 0.0), y, q.get("roll", 0.0)); m.scale = Vector3.ONE * float(q.s)
	for s in swans:
		s.t += dt; s.yaw += sin(s.t * .21 + s.p.x) * dt * .16; var d := Vector3(-sin(s.yaw), 0, -cos(s.yaw)); s.p += d * dt * (.22 + .10 * sin(s.t * .8))
		if s.p.z < 172.0 or s.p.z > 208.0 or absf(s.p.x) > 46.0 or absf(s.p.x) < 9.5 and s.p.z > 178.0: s.yaw = lerp_angle(s.yaw, atan2(-(signf(s.p.x) * 24.0 - s.p.x), -(188.0 - s.p.z)), 1.0 - exp(-dt * .9))
		s.m.position = s.p + Vector3(0, sin(s.t * 1.1) * .02, 0); s.m.rotation = Vector3(sin(s.t * .9) * .02, s.yaw, sin(s.t * .7) * .025)

func _ground(q: Dictionary, dt: float, me: Vector3, sp: float) -> void:
	var d: float = q.p.distance_to(me); var scare := 1.0 + sp * .50 if q.kind != "sparrow" else 1.6 + sp * .55
	if q.p.distance_to(me) > 58.0: q.st = "off"; return
	if d < scare * (1.0 if sp > 2.2 else .8): _up(q, me); startle(q.p, 1.5 if sp < 3.0 else 4.0); return
	for p in w.peds: if p.visible and p.global_position.distance_squared_to(q.p) < 1.0: q.to = q.p + (q.p - p.global_position).normalized() * 1.4; q.st = "ground"; q.walk = .9
	for c in w.cars: if c.visible and absf(c.speed) > 2.0 and c.global_position.distance_squared_to(q.p) < 30.0: _up(q, c.global_position); return
	q.t -= dt; q.walk = float(q.get("walk", 0.0)) - dt
	if d < 3.4 and sp > .4 and q.walk <= 0.0: q.to = q.p + (q.p - me).normalized().rotated(Vector3.UP, randf_range(-.6, .6)) * 1.2; q.walk = .8 # shuffles off, not that bothered
	if q.walk > 0.0:
		var v: Vector3 = q.to - q.p; v.y = 0
		if v.length() > .05: var u := v.normalized(); q.yaw = atan2(-u.x, -u.z); q.p += u * dt * (.62 if q.kind != "sparrow" else .9); q.p.y = Town.height(q.p.x, q.p.z) + (absf(sin(q.ph)) * .05 if q.kind == "sparrow" else 0.0); q.ph += dt * 22.0; q.amp = 1.0; q.want = -.10 + .10 * sin(q.ph)
		return
	q.amp = 0.0
	if q.t < 0.0:
		q.n += 1; var r := randf()
		if q.want > .5: q.want = 0.0; q.t = randf_range(.08, .35) if r < .7 else randf_range(.6, 2.0) # up from a peck
		elif r < .62: q.want = 1.0; q.t = .13
		elif r < .84: var c: Vector3 = flocks[q.fl].c; var a := randf() * TAU; q.to = q.p + Vector3(cos(a), 0, sin(a)) * randf_range(.3, .9) + (c - q.p) * .18; q.walk = randf_range(.5, 1.5); q.t = q.walk
		else: q.yaw += randf_range(-.9, .9); q.want = -.12; q.t = randf_range(.3, 1.2)
	if coo < 0.0 and d < 12.0 and q.kind != "sparrow": coo = randf_range(9, 24); Au.play("coo", randf_range(.92, 1.08), -13 - d * .6)

func _fly(q: Dictionary, dt: float, me: Vector3) -> void:
	q.t += dt; q.want = 0.0; q.fold = maxf(0.0, q.fold - dt * 9.0); var land: bool = q.has("land") and q.land != Vector3.INF; var hard: float = 1.0 if q.t < 1.6 or land else .75 + .25 * sin(q.t * 1.7); q.ph += dt * (30.0 if q.kind == "sparrow" else 19.0 if q.kind != "gull" else 11.0) * lerpf(.75, 1.0, hard); q.amp = lerpf(q.amp, hard, dt * 8.0)
	var v: Vector3 = q.v
	if not land:
		v = v.rotated(Vector3.UP, q.turn * dt); var top := 8.0 if q.kind != "gull" else 13.0; v.y = lerpf(v.y, 0.4 if q.p.y - Town.height(q.p.x, q.p.z) < top else -.4, dt * .9); var fl := Vector2(v.x, v.z).normalized() * lerpf(Vector2(v.x, v.z).length(), 7.2, dt * 1.1); v.x = fl.x; v.z = fl.y
		var ahead: Vector3 = q.p + v * .7; if randf() < dt * 8.0 and w.wall_between(q.p, ahead): v.y += 4.0; q.turn = -signf(q.turn) * 2.2 # up and over the roofs
		if q.t > q.life:
			q.life = q.t + 1.0
			if q.fl < 0: q.st = "off" if not _seen(q.p) else "fly"
			else: # come down with the others, wherever there is room
				var c: Vector3 = flocks[q.fl].c; if c.distance_to(me) < 6.0: c = _spot(me + Vector3(randf_range(-16, 16), 0, randf_range(-16, 16)), 4.0); if c != Vector3.INF: flocks[q.fl].c = c
				if c != Vector3.INF: q.land = _spot(c, 2.6)
	else:
		var to: Vector3 = q.land - q.p; var dist := to.length(); var want := to.normalized() * clampf(dist * 1.3, .9, 6.5); if Vector2(to.x, to.z).length() > 2.0: want.y = maxf(want.y, -2.4)
		v = v.lerp(want, 1.0 - exp(-dt * lerpf(11.0, 3.2, clampf(dist - .4, 0.0, 1.0)))) # surer the closer it gets
		if dist < .14: q.p = q.land; q.erase("land"); q.st = "ground"; q.v = Vector3.ZERO; q.t = randf_range(.3, 1.0); q.pitch = 0.0; q.roll = 0.0; q.amp = 0.0; q.fold = 1.0; return
		if dist < .5: q.fold = 0.0; q.pitch = lerpf(q.get("pitch", 0.0), .55, dt * 8.0) # flares to brake
	q.v = v; q.p += v * dt; q.yaw = atan2(-v.x, -v.z)
	if not (land and q.p.distance_to(q.land) < .5): q.pitch = lerpf(q.get("pitch", 0.0), clampf(v.y * .11, -.4, .6), dt * 6.0)
	q.roll = lerpf(q.get("roll", 0.0), clampf(float(q.turn) * .35, -.5, .5) if not land else 0.0, dt * 4.0)
	if q.p.distance_to(me) > 80.0: q.st = "off"; q.erase("land")
