class_name Crowd
extends Node
## Everybody on their feet in a shop, and what they are doing there. Customers wander from shelf to shelf, take things down, stop for a
## word, queue, pay and leave, and somebody else comes in. Floor staff fill shelves; whoever is behind the counter turns to see to things.
class Who:
	var h: Human; var st := "do"; var t := 0.0; var job := {}; var path := PackedVector2Array(); var left := 3; var wait := 0.0; var worker := false; var clerk := false; var box: CollisionShape3D; var pace := 1.1; var gait := "walk"
	var home := Vector3.ZERO; var turn := 0.0; var tap := 0.0; var got := 0; var till := -1; var spot := -1; var with: Who; var said := false; var line := 0.0; var lure := 0.0; var lure_do := ""; var lure_rot := 0.0
var I: Interior; var w: World; var g: Raid; var all: Array[Who] = []; var jobs := []; var tills := []; var free := PackedVector2Array(); var r := RandomNumberGenerator.new(); var still := false; var door_t := 0.0; var open := false; var paid := 0; var trips := 0
const SHELF := ["aisle", "shelfr", "fridge", "drinkf", "gond", "stand", "dumpbin", "magrack", "rail", "shelf_t", "vapecab", "bookw", "shelf_bk", "pawncase", "salebin", "paintst", "icebox", "shelf_cu", "cabinet_g", "recbin", "vegstall", "curios", "rockstand", "newsr", "shoes", "crates_b", "flowers", "bakery", "cardcat"]
const PLAY := ["slotm", "arcade", "claw", "pinball", "quizm", "changem", "juke", "vending", "cooler", "selfco", "bacct"]
const LOOK := ["mirror_3", "dummy", "globe", "bust", "tank", "wm_new", "ck_new", "tvstage", "plinth", "gclock", "wardrobe", "guitar", "record", "fire_s"]
const WATCH := ["bjt", "roul", "crapt", "pokt", "pool", "dfloor", "dj"]
const LIFT := ["weights", "dumbr"]
const BASKET := ["costless", "offie", "hardware"]
const UP := ["idle", "browse", "phone", "talk", "talk2", "tea", "use", "foldarms", "lift", "sad"] # on their feet, with nowhere they have to be
const SORRY := ["'Scuse me.", "Sorry, can I just...", "Mind your back, love.", "Coming through.", "You in the queue, or...?", "Sorry, sorry."]

static func make(i: Interior) -> Crowd:
	if i.key in ["home", "lobby", "court", "cell"] or i.people.is_empty(): return null
	var c := Crowd.new(); c.I = i; i.add_child(c); return c
func _ready() -> void:
	w = I.get_parent() as World; r.seed = hash([I.key, I.at, G.s.day, int(G.h() * 4.0)])
	if w == null: set_process(false); return
	I.plan._walkable(I.layout); g = Raid.new(); g.w = w; g.I = I; g._grid() # only for finding the way about; it is never put in the room
	_find_jobs(); _find_tills()
	for h: Human in I.people:
		var m: Dictionary = h.get_meta("who", {}); if m.is_empty() or m.get("friend", "") != "" and not m.get("on", false): continue
		var q := Who.new(); q.h = h; q.home = h.position; q.turn = h.rotation.y; q.box = h.get_meta("box") if h.has_meta("box") else null
		if m.get("on", false):
			if h.cur in ["browse", "lift"]: q.worker = true
			elif h.cur in ["serve", "idle"] or h.cur.begins_with("stand_"): q.clerk = true
			else: continue
		elif not (h.cur in UP or h.cur.begins_with("stand_") or h.cur == "idle2") or h.position.y > .05: continue
		q.gait = "walk_f" if int(m.look.get("sex", 0)) == 1 else "walk"; if m.look.get("old", false): q.gait = "walk_old"
		q.pace = r.randf_range(.92, 1.22) * (.72 if q.gait == "walk_old" else 1.0); q.t = r.randf_range(1.0, 9.0); q.left = r.randi_range(1, 5); all.append(q)
		if q.clerk: q.t = r.randf_range(5.0, 16.0)
func _exit_tree() -> void: if g: g.free(); g = null

# ---------------------------------------------------------------- what there is to do in here
func ok(p: Vector2) -> bool: return I.plan.can_stand(p) and not (absf(p.x) < .8 and p.y > I.size.y * .5 - 1.5)
func _find_jobs() -> void:
	for it in I.layout:
		var k: String = it[0]; var kind := "shelf" if k in SHELF else "play" if k in PLAY else "look" if k in LOOK else "watch" if k in WATCH else "lift" if k in LIFT else ""; if kind == "": continue
		var x := Plan.xf(it[1], it[2], it[3]); var b := Plan.bb(k); var faces := [-1.0, 1.0] if k in ["aisle", "gond", "dumpbin", "salebin", "stand", "shelf_t"] or kind == "watch" else [-1.0]
		for f: float in faces:
			var wide: float = b[1] - b[0]; var n := maxi(1, int(wide / 1.05))
			for i in n:
				var u := lerpf(b[0], b[1], (i + .5) / n); var got := false
				for d: float in [.30, .40, .50, .62, .76]:
					var p := x * Vector3(u, 0, (b[3] - d) if f < 0.0 else (b[4] + d)); if not ok(Vector2(p.x, p.z)): continue
					var to := x.basis * Vector3(0, 0, -f); jobs.append({k = kind, of = k, at = Vector3(p.x, 0, p.z), rot = atan2(-to.x, -to.z)}); got = true; break
				if got and kind == "play": break
	for q in I.fronts_ if I.get("fronts_") != null else []: # looking in the windows
		if not q.has("w"): continue
		for s: float in [-.34, .34]: var p: Vector3 = q.at + q.out * .95 + (q.out as Vector3).cross(Vector3.UP) * s * q.w; if ok(Vector2(p.x, p.z)): jobs.append({k = "look", of = "window", at = Vector3(p.x, 0, p.z), rot = atan2(q.out.x, q.out.z)})
	var h := I.size * .5
	for i in 60: # and simply standing about, somewhere out of the way
		var p := Vector2(r.randf_range(-h.x, h.x), r.randf_range(-h.y, h.y)); if ok(p) and p.y > -h.y * .4: free.append(p)
func _find_tills() -> void:
	for h: Human in I.people:
		var m: Dictionary = h.get_meta("who", {}); if not m.get("on", false) or m.get("friend", "") == "okafor" or not (h.cur in ["serve", "scan", "idle"] or h.cur.begins_with("stand_")): continue
		if I.folk.get("clerk") != h and h.cur != "scan": continue
		var f := -h.basis.z; var head := Vector2.INF
		for i in 14: var p := h.position + f * (.65 + i * .14); if ok(Vector2(p.x, p.z)): head = Vector2(p.x, p.z); break
		if head == Vector2.INF: continue
		var line := [head]; var dir := Vector2(f.x, f.z) if h.cur != "scan" else Vector2(0, -1)
		while line.size() < 5: # the queue goes back into the room, bending round whatever is in the way
			var bs := -9.0; var best := Vector2.INF
			for a in 16:
				var d := Vector2.from_angle(a * TAU / 16.0); var p: Vector2 = line[-1] + d * .82; if not ok(p) or not g._open(line[-1], p) or line.slice(0, -1).any(func(q): return (q as Vector2).distance_to(p) < .8): continue
				if I.pts.any(func(q): return q.act == "exit" and Vector2(q.pos.x, q.pos.z).distance_to(p) < 1.3): continue
				var s := d.dot(dir); if s > bs: bs = s; best = p
			if best == Vector2.INF: break
			dir = dir.lerp((best - line[-1]).normalized(), .5).normalized(); line.append(best)
		tills.append({h = h, line = line, q = [], busy = 0.0})

# ---------------------------------------------------------------- frame by frame
func _process(dt: float) -> void:
	dt = minf(dt, .05); if w.inside != I: return
	var hold := w.busyact or w.player.dead
	if hold:
		if not still: for q in all: if is_instance_valid(q.h) and Human.stride(q.h.cur): q.h.play("idle")
		still = true; return
	still = false; if door_t > 0.0: door_t -= dt; if door_t <= 0.0 and open: open = false; I.swing(false, .4)
	for q in all:
		if not is_instance_valid(q.h): continue
		if q.lure > 0.0: _lured(q, dt)
		elif q.clerk: _clerk(q, dt)
		else: _one(q, dt)
		if q.box and q.box.position.distance_squared_to(q.h.position + Vector3(0, .9, 0)) > .0004: q.box.position = q.h.position + Vector3(0, .9, 0)
## Somebody has given them something else to look at. When it's over they go back to what they were doing
func _lured(q: Who, dt: float) -> void:
	q.lure -= dt
	if q.lure <= 0.0:
		q.lure = 0.0; q.h.hold(""); q.job = {}; q.path = g.way(q.h.position, q.home) if q.h.position.distance_to(q.home) > .4 else PackedVector2Array()
		if q.path.is_empty(): _now(q, "do", 6.0); q.h.play("idle")
		else: _now(q, "back"); if not q.clerk: q.job = {k = "stand", at = q.home, rot = q.turn}; _now(q, "walk")
		return
	if not q.path.is_empty() and not _walk(q, dt): return
	q.h.rotation.y = lerp_angle(q.h.rotation.y, q.lure_rot, 1.0 - exp(-dt * 7.0)); var want: String = {look = "browse", lift = "lift", phone = "phone"}.get(q.lure_do, "idle")
	if q.h.cur != want: q.h.play(want); q.h.hold("phone" if want == "phone" else "")
func spot_near(p: Vector3) -> Vector3: ## the nearest bit of floor somebody can stand on
	var b := Vector3.INF; for f in free: var c := Vector3(f.x, 0, f.y); if b == Vector3.INF or c.distance_to(p) < b.distance_to(p): b = c
	return b
func here(q: Who) -> bool: return q.h.visible
func _taken(p: Vector3, me: Who, gap := .72) -> bool:
	for q in all: if q != me and here(q) and ((q.job.has("at") and (q.job.at as Vector3).distance_to(p) < gap) or q.h.position.distance_to(p) < gap): return true
	for h in I.people: if is_instance_valid(h) and h != me.h and h.visible and h.position.distance_to(p) < gap: return true
	return (w.player.global_position - World.IN).distance_to(p) < .9
func _now(q: Who, st: String, t := 0.0) -> void: q.st = st; q.t = t; q.wait = 0.0
func _go(q: Who, j: Dictionary, st := "walk") -> bool:
	q.path = g.way(q.h.position, j.at); if q.path.is_empty(): return false
	q.job = j; _now(q, st); return true
func _next(q: Who) -> void: ## done here: what now?
	if q.with: q.with.with = null; q.with = null
	q.left -= 1
	if not q.worker and q.left < 0:
		if q.till < 0 and q.got > 0 and _join(q): return
		if q.got == 0 or tills.is_empty(): if _leave(q): return
		q.left = 1
	var roll := r.randf()
	if not q.worker and roll < .16: # somebody they know
		for o in all:
			if o == q or not here(o) or o.st != "do" or o.with or o.clerk or o.worker or o.job.is_empty(): continue
			var s := o.h.basis.x * (1.0 if r.randf() < .5 else -1.0) * .85 + o.h.basis.z * .25; var p: Vector3 = o.h.position + s
			if ok(Vector2(p.x, p.z)) and not _taken(p, q, .6) and _go(q, {k = "chat", at = p, rot = atan2(s.x, s.z)}): q.with = o; o.with = q; o.t = maxf(o.t, 14.0); return
	var pool := jobs.filter(func(j): return j != q.job and (not q.worker or j.k == "shelf") and not _taken(j.at, q)) if roll < .88 or q.worker else []
	for i in 6: # mostly whatever is near, now and then the far end of the shop
		if pool.is_empty(): break
		var a: Dictionary = pool[r.randi() % pool.size()]; var b: Dictionary = pool[r.randi() % pool.size()]; if r.randf() < .7 and (b.at as Vector3).distance_to(q.h.position) < (a.at as Vector3).distance_to(q.h.position): a = b
		if _go(q, a): return
		pool.erase(a)
	for i in 8:
		if free.is_empty(): break
		var p: Vector2 = free[r.randi() % free.size()]; var at := Vector3(p.x, 0, p.y); if not _taken(at, q, .9) and _go(q, {k = "stand", at = at, rot = r.randf() * TAU}): return
	_now(q, "do", r.randf_range(3.0, 7.0)); q.job = {k = "stand", at = q.h.position, rot = q.h.rotation.y}; q.h.play("idle")
func _begin(q: Who) -> void: ## got there
	var j := q.job; _now(q, "do", r.randf_range(5.0, 11.0)); q.tap = 0.0; q.line = 0.0
	match j.k:
		"shelf": q.h.play("lift" if q.worker and r.randf() < .4 else "browse")
		"play": q.h.play("idle"); q.t = r.randf_range(9.0, 24.0) if not j.of in ["vending", "cooler", "changem", "selfco"] else 4.0
		"look": q.h.play("foldarms" if r.randf() < .5 else "idle")
		"watch": q.h.play("foldarms" if r.randf() < .6 else "idle"); q.t = r.randf_range(10.0, 22.0)
		"lift": q.h.play("lift"); q.t = r.randf_range(9.0, 16.0)
		"chat":
			q.t = r.randf_range(8.0, 15.0)
			if q.with and is_instance_valid(q.with.h) and q.with.st == "do": q.h.play("talk2"); q.with.t = q.t + .4; q.with.h.play("talk"); q.with.job.rot = atan2(-(q.h.position.x - q.with.h.position.x), -(q.h.position.z - q.with.h.position.z))
			else: q.with = null; q.h.play("idle"); q.t = 2.0
		_: q.h.play("phone" if r.randf() < .55 else "idle"); q.h.hold("phone" if q.h.cur == "phone" and q.got == 0 else _carry(q))
	if j.k != "stand": q.h.hold("" if j.k in ["shelf", "lift"] and q.got == 0 else _carry(q))
func _carry(q: Who) -> String: return "" if q.worker or q.got == 0 else ("bag" if q.till == -2 else "basket" if I.key in BASKET else "")

func _one(q: Who, dt: float) -> void:
	q.t -= dt
	match q.st:
		"do":
			if q.job.has("rot"): q.h.rotation.y = lerp_angle(q.h.rotation.y, q.job.rot, 1.0 - exp(-dt * 7.0))
			if q.job.get("k", "") == "play": # a press, a look, another press
				q.tap -= dt; if q.tap <= 0.0: q.tap = r.randf_range(1.5, 3.2); q.h.play("use", 1.2, true)
				elif q.h.cur == "use" and not q.h.ap.is_playing(): q.h.play("idle")
			if q.t <= 0.0:
				if q.job.get("k", "") == "shelf" and not q.worker and not tills.is_empty() and r.randf() < .72: q.got += 1; q.h.hold(_carry(q))
				_next(q)
		"walk": if _walk(q, dt): _begin(q)
		"line":
			var T: Dictionary = tills[q.till]; var i: int = T.q.find(q); var me := q.h.position
			if i < q.spot and not _body(T.line[i], q): q.spot = i; q.path = g.way(me, Vector3(T.line[i].x, 0, T.line[i].y)); q.path.append(T.line[i])
			if not _walk(q, dt): return
			var to: Vector3 = (T.h as Human).position - me if q.spot == 0 else Vector3(T.line[q.spot - 1].x - me.x, 0, T.line[q.spot - 1].y - me.z); q.h.rotation.y = lerp_angle(q.h.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-dt * 7.0))
			if q.spot > 0:
				q.line += dt; if q.line > 5.0 and q.h.cur == "idle" and q.got < 2: q.h.play("phone"); q.h.hold("phone"); return
			else:
				if T.busy <= 0.0: T.busy = r.randf_range(5.0, 9.0); q.h.hold(_carry(q)); q.h.play("idle"); if (T.h as Human).cur != "scan": T.h.play("serve")
				T.busy -= dt
				if T.busy < 1.0 and not q.said: q.said = true; q.h.play("use", 1.0, true); (T.h as Human).talk(1.6); Au.play("beep", 1.0, -17.0)
				if T.busy <= 0.0: T.q.erase(q); T.busy = 0.0; q.till = -2; paid += 1; q.h.hold("bag"); if not _leave(q): _next(q)
		"out":
			var z := I.size.y * .5; if not open and q.h.position.z > z - 1.7 and absf(q.h.position.x) < .9: _door()
			if _walk(q, dt): q.h.visible = false; _solid(q, false); trips += 1; _now(q, "away", r.randf_range(7.0, 26.0))
		"away":
			if q.t <= 0.0 and not _near_door():
				if all.any(func(o): return o != q and here(o) and (o.st in ["out", "in"] or absf(o.h.position.x) < .9 and o.h.position.z > I.size.y * .5 - 2.2)): q.t = 1.0 # let them out first
				else: _arrive(q)
		"in": if _walk(q, dt): q.left = r.randi_range(2, 5); _next(q)
func _near_door() -> bool: var p := w.player.global_position - World.IN; return p.z > I.size.y * .5 - 2.2 and absf(p.x) < 1.6
func _door() -> void: open = true; door_t = 1.5; I.swing(true, .3); Au.play("door", 1.0, -9.0)
func _solid(q: Who, on: bool) -> void: if q.box: q.box.disabled = not on
func _leave(q: Who) -> bool:
	if I.front == null or _near_door(): return false
	var z := I.size.y * .5; if not _go(q, {k = "out", at = Vector3(0, 0, z - 1.0)}, "out"): return false
	q.path.append(Vector2(0, z - .2)); q.path.append(Vector2(.1, z + 1.3)); q.h.hold(_carry(q)); return true
## Somebody new, in their own clothes, from the same street
func _arrive(q: Who) -> void:
	var z := I.size.y * .5; var l := Look.default(); l.merge(Look.random(r), true); var old := q.h; var n := Human.make(l, 1); I.add_child(n); I.people[I.people.find(old)] = n; n.set_meta("who", {look = l, cast = "", chatted = false, nerve = .2, on = false, friend = "", k = I.key}); old.queue_free()
	q.h = n; n.position = Vector3(.1, 0, z + 1.2); n.rotation.y = 0.0; q.gait = "walk_f" if int(l.get("sex", 0)) == 1 else "walk"; if l.get("old", false): q.gait = "walk_old"
	q.pace = r.randf_range(.92, 1.22) * (.72 if q.gait == "walk_old" else 1.0); q.got = 0; q.till = -1; q.said = false; q.job = {}; _solid(q, true); _door(); q.path = PackedVector2Array([Vector2(0, z - .3), Vector2(r.randf_range(-.4, .4), z - 1.5)]); _now(q, "in")
func _join(q: Who) -> bool:
	var best := -1; for i in tills.size(): if (tills[i].q as Array).size() < (tills[i].line as Array).size() and (best < 0 or tills[i].q.size() < tills[best].q.size()): best = i
	if best < 0: return false
	var T: Dictionary = tills[best]; var s: int = T.q.size(); var p: Vector2 = T.line[s]; if not _go(q, {k = "line", at = Vector3(p.x, 0, p.y)}, "line"): return false
	T.q.append(q); q.till = best; q.spot = s; q.said = false; q.line = 0.0; return true
func _body(p: Vector2, me: Who) -> bool: ## somebody is stood on it
	for h in I.people: if is_instance_valid(h) and h != me.h and h.visible and Vector2(h.position.x, h.position.z).distance_to(p) < .55: return true
	var u := w.player.global_position - World.IN; return Vector2(u.x, u.z).distance_to(p) < .6

## Along the path. Stops for whoever is in the way, then goes round them. True once there.
func _walk(q: Who, dt: float) -> bool:
	var h := q.h
	if q.path.is_empty():
		if Human.stride(h.cur): h.play("idle")
		return true
	var a := Vector2(h.position.x, h.position.z); var d := q.path[0] - a; var L := d.length(); if L < .06: q.path.remove_at(0); return false
	var dir := d / L; var b := _ahead(q, a, dir)
	if b != null and L > .1 and (q.wait >= 0.0 or b is Player):
		q.wait += dt; if Human.stride(h.cur): h.play("idle")
		if q.wait > 1.1 + float(h.get_instance_id() % 7) * .12:
			q.wait = 0.0
			if b is Player: if not q.said and w._bark == null: q.said = true; w.bark(h, SORRY[r.randi() % SORRY.size()], 1.5)
			var end := q.path[-1]; if q.st in ["out", "in"]: q.wait = 0.0 if b is Player else -1.2; return false # waits by the door, then squeezes past
			var shut := []; for o in I.people + [w.player]: # the way round everybody who isn't moving
				if not is_instance_valid(o) or o == h or not o.visible: continue
				var p: Vector3 = o.position if o is Human else w.player.global_position - World.IN; if p.distance_to(h.position) > 3.0: continue
				var c := Vector2i(int((p.x + I.size.x * .5) / .2), int((p.z + I.size.y * .5) / .2))
				for i in range(-2, 3): for j in range(-2, 3): var e := c + Vector2i(i, j); if Vector2(i, j).length() < 2.6 and g.g.is_in_boundsv(e) and not g.g.is_point_solid(e): g.g.set_point_solid(e, true); shut.append(e)
			var np := g.way(h.position, Vector3(end.x, 0, end.y)); for e in shut: g.g.set_point_solid(e, false)
			if np.size() > 0 and np[-1].distance_to(end) < .3: q.path = np; q.path[-1] = end
			elif q.st == "walk": _next(q)
		return false
	q.wait = maxf(0.0, q.wait - dt) if q.wait >= 0.0 else minf(0.0, q.wait + dt); var y := atan2(-dir.x, -dir.y); var off := absf(angle_difference(h.rotation.y, y)); h.rotation.y = lerp_angle(h.rotation.y, y, 1.0 - exp(-dt * 8.0)); var near := 0.0 if q.path.size() > 1 else 1.0
	var s := q.pace * clampf(1.2 - off, .12, 1.0) * lerpf(1.0, clampf(L / .5, .45, 1.0), near); a += dir * minf(L, s * dt); h.position = Vector3(a.x, 0, a.y); h.go(maxf(s, .5), "walk_push" if false else q.gait); return false
func _ahead(q: Who, a: Vector2, dir: Vector2) -> Variant:
	var p := w.player.global_position - World.IN; var v := Vector2(p.x, p.z) - a; if v.length() < .72 and v.normalized().dot(dir) > .35: return w.player
	for h in I.people:
		if not is_instance_valid(h) or h == q.h or not h.visible or h.position.y > .3: continue
		v = Vector2(h.position.x, h.position.z) - a; if v.length() < .60 and v.normalized().dot(dir) > .35: return h
	return null

## Behind the counter: serves whoever is at the front, and in between sees to the shelf behind and has a stretch
func _clerk(q: Who, dt: float) -> void:
	q.t -= dt; var T = null; for e in tills: if e.h == q.h: T = e
	var wanted: bool = T != null and (T.q.size() > 0 or _body(T.line[0], q))
	if wanted and q.st != "do": _now(q, "do", r.randf_range(4.0, 9.0)); q.job = {}
	if q.st == "back":
		if not _walk(q, dt): return
		_now(q, "do", 6.0)
	if q.st == "do":
		q.h.rotation.y = lerp_angle(q.h.rotation.y, q.turn, 1.0 - exp(-dt * 6.0)); var d := q.home - q.h.position; d.y = 0.0
		if d.length() > .03: q.h.position += d.normalized() * minf(d.length(), .7 * dt); q.h.go(.7, q.gait); return
		if Human.stride(q.h.cur): q.h.play("serve")
		if q.t <= 0.0 and not wanted:
			var s := r.randf_range(-1.1, 1.1); var p := q.home + Basis(Vector3.UP, q.turn).x * s; var c := Vector2(p.x, p.z)
			for it in I.layout: if Plan.box_has(it[0]) and not Plan.flat(it[0]) and Plan.rect_of(it[0], it[1], it[2], it[3]).grow(.20).has_point(c): p = q.home; break
			for h in I.people: if is_instance_valid(h) and h != q.h and Vector2(h.position.x, h.position.z).distance_to(Vector2(p.x, p.z)) < .75: p = q.home; break
			if absf(p.x) > I.size.x * .5 - .35 or absf(p.z) > I.size.y * .5 - .35: p = q.home
			q.job = {at = p, rot = q.turn + (PI if r.randf() < .65 else 0.0), a = ["browse", "browse", "foldarms", "phone"][r.randi() % 4]}; _now(q, "off", r.randf_range(5.0, 10.0))
		return
	var e: Vector3 = q.job.at - q.h.position; e.y = 0.0
	if e.length() > .04: q.h.position += e.normalized() * minf(e.length(), .7 * dt); q.h.rotation.y = lerp_angle(q.h.rotation.y, atan2(-e.x, -e.z), 1.0 - exp(-dt * 7.0)); q.h.go(.7, q.gait); return
	q.h.rotation.y = lerp_angle(q.h.rotation.y, q.job.rot, 1.0 - exp(-dt * 6.0)); if Human.stride(q.h.cur) or q.h.cur == "serve": q.h.play(q.job.a); q.h.hold("phone" if q.job.a == "phone" else "")
	if q.t <= 0.0: q.h.hold(""); _now(q, "do", r.randf_range(9.0, 20.0)); q.h.play("serve")
