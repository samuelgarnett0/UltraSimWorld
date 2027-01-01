class_name Cabs extends Buses
## Harbour Cars, and lifts from people who like you. Ring, say where, and a car drives to where you are standing and takes you there.
const BASE := 3.6; const SEATP := .92
const WAITY := ["Two minutes, love. He's just at the lights.", "On its way. Look for the black saloon.", "Be about five minutes. Bit busy, it's the weather."]
const CABBY := [["Been far today?", "Traffic's murder down the front. It's that crossing.", "I had that weatherman in here once. Shorter than you'd think."], ["You local? Thought so. You've got the look of somebody who's given up on the bus.", "Twenty-two years I've done this. Never been to Portland. Don't trust it."], ["My daughter's at the college. Marine biology. She wants to talk to whales.", "I said, what are they going to say? She's not spoken to me since."], ["Mind if I have the radio on? It's the shipping forecast.", "Lovely, that. Better than a holiday."], ["They want to pedestrianise the harbour. PEDESTRIANISE it.", "I said to him, I said, where am I meant to park?"]]
var who := {}; var wait_t := -1.0; var kind := ""; var fare := 0.0; var shade_ := ""; var driver: Human; var stale := 0.0; var num := 7

func setup(world: World) -> void:
	w = world; pull = 1.0; body = AnimatableBody3D.new(); body.sync_to_physics = false; body.collision_layer = 2; body.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(1.8, 1.3, 4.5); cs.shape = bx; cs.position.y = .85; body.add_child(cs); add_child(body); body.position.y = -90
	nose = Node3D.new(); tail = Node3D.new(); _car("taxi", "")
func _car(tp: String, col: String) -> void:
	if b and kind == tp and shade_ == col: return
	if b: b.remove_child(nose); b.remove_child(tail); b.queue_free(); driver = null
	kind = tp; shade_ = col; var c := Car.make(tp, col); add_child(c); c.process_mode = Node.PROCESS_MODE_DISABLED; c.collision_layer = 0; c.collision_mask = 0; b = c; nose.position.z = -1.4; tail.position.z = 1.4; b.add_child(nose); b.add_child(tail); b.visible = false
## The kerb nearest to p, on the side of the road p is on: laid out like a bus stop
func kerb(p: Vector3, nm: String, over := false) -> Dictionary: # over = across the road from there
	if p.z < Land.EDGE and w.town.land: return _lane(p, nm, over)
	var T := w.town; var best := {}; var bd := 1e9; p = Bend.un(p) # worked out on paper, where the streets are straight
	for i in T.grid.size():
		for j: int in T.gtadj[i]:
			var A: Vector3 = T.grid[i]; var B: Vector3 = T.grid[j]; var u := B - A; u.y = 0; var L := u.length(); if L < 36.0: continue
			u /= L; var out := Vector3(-u.z, 0, u.x); var r := p - A; r.y = 0; if (r.dot(out) > 0.0) != over and i in T.gtadj[j]: continue # the other side of the road goes the other way
			var x := clampf(r.dot(u), 19.0, L - 15.0); var q := A + u * x; var d := Vector2(q.x - p.x, q.z - p.z).length(); if d >= bd: continue
			bd = d
			for o in [0.0, 3.0, -3.0, 6.0, -6.0, 9.0, -9.0, 12.0, -12.0, 15.0, -15.0]: # a gap between the parked cars, to get in and out through
				var x2 := clampf(x + o, 19.0, L - 15.0); if _gap(Bend.at(A + u * x2 - out * 3.38)): q = A + u * x2; break
			var c := T.chain(i, j); var n := clampi(int(q.distance_to(A) / L * (c.size() - 1)), 0, c.size() - 2); var U := Bend.dir(q.x, q.z, u).normalized(); var O := Vector3(-U.z, 0, U.x); q = Bend.at(q); var cl := 99.0
			for m in c.size() - 1: var dd := Geometry3D.get_closest_point_to_segment(q * Vector3(1, 0, 1), T.nodes[c[m]] * Vector3(1, 0, 1), T.nodes[c[m + 1]] * Vector3(1, 0, 1)).distance_to(q * Vector3(1, 0, 1)); if dd < cl: cl = dd; n = m
			var k := q - O * Town.HW; var bay := k + O * (Town.HW - pull); bay.y = Town.height(bay.x, bay.z); var at_ := k - O * .75; at_.y = Town.height(at_.x, at_.z); best = {p = at_, out = O, d = U, nm = nm, e = [c[n], c[n + 1]], bay = bay, sh = at_}
	return best
## The same out in the county, along whatever road goes by: never on the motorway or a roundabout, and on a slip road only at the services
func _lane(p: Vector3, nm: String, over: bool) -> Dictionary:
	var best := {}; var bd := 1e9; var flat := Vector3(1, 0, 1)
	for r in w.town.land.roads:
		var one: bool = r.way == 1; if r.ring or (one and over) or r.k in ["m", "p", "w", "d", "t"] or not r.has("nd"): continue
		var at: Array = r.nd.keys(); at.sort()
		for e in at.size() - 1:
			var a: int = at[e]; var z: int = at[e + 1]; if r.nd[a] == r.nd[z]: continue
			for i in range(a, z):
				var A: Vector3 = r.p[i]; var B: Vector3 = r.p[i + 1]; var q := Geometry3D.get_closest_point_to_segment(p * flat, A * flat, B * flat); var d := q.distance_to(p * flat) + (60.0 if one else 0.0); if d >= bd: continue
				var ends := minf(q.distance_to(r.p[0] * flat), q.distance_to(r.p[-1] * flat)); if ends < 9.0 and r.p.size() > 8: continue # clear of the junction
				var u := ((B - A) * flat).normalized(); if u == Vector3.ZERO: continue
				var O := Vector3(-u.z, 0, u.x); var n := [r.nd[a], r.nd[z]]
				if not one and ((p - q).dot(O) > 0.0) != over: u = -u; O = -O; n.reverse()
				bd = d; var bay := q - O * pull; bay.y = Town.height(bay.x, bay.z); var on := q - O * (float(r.hw) + .75); on.y = Town.height(on.x, on.z); best = {p = on, out = O, d = u, nm = nm, e = n, bay = bay, sh = on}
	return best
func _gap(p: Vector3) -> bool:
	for i in w.parking.slots.size(): if absf(w.parking.slots[i][0].x - p.x) < 5.2 and absf(w.parking.slots[i][0].z - p.z) < 5.2 and w.parking.slots[i][0].distance_to(p) < 4.9: return false
	return true
## Drop him on whichever side of the road saves going right round the block
func side(a: Dictionary, to: Vector3, nm: String) -> Dictionary:
	var z := kerb(to, nm); var y := kerb(to, nm, true); if y.is_empty() or z.is_empty() or y.p.distance_to(to) > z.p.distance_to(to) + 16.0: return z
	stops = [a, z]; ride_way(0, 1); var m := cum[-1]; stops = [a, y]; ride_way(0, 1); return y if cum[-1] < m * .6 and y.bay.distance_to(a.bay) >= 26.0 else z
func price(m: float) -> float: return snappedf((BASE + m * .0125) * (1.35 if G.is_night() or G.weekday() >= 5 else 1.0) * Feats.with("away", .8), .1)
func plan(from: Vector3, to: Vector3) -> Dictionary: ## {fare, mins, line} for a journey, or nothing if it's round the corner
	var keep := [way, cum, s, stops]; var a := kerb(from, ""); var z := side(a, to, "") if not a.is_empty() else {}; if a.is_empty() or z.is_empty() or a.bay.distance_to(z.bay) < 26.0: way = keep[0]; cum = keep[1]; s = keep[2]; stops = keep[3]; return {}
	stops = [a, z]; ride_way(0, 1); var o := {m = cum[-1], fare = price(cum[-1]), mins = mins(0, 1), line = way.duplicate()}; way = keep[0]; cum = keep[1]; s = keep[2]; stops = keep[3]; return o
func mins(i: int, j: int) -> float: ride_way(i, j); return ceilf(1.0 + cum[-1] / 38.0)
func busy() -> bool: return st != "off" or wait_t >= 0.0

## Order one. mate = {} for a taxi, or {id, name, look, rel} for a friend
func call_for(to: Vector3, nm: String, mate := {}) -> bool:
	if busy(): UI.toast("There's already one on its way.", UI.MUTE); return false
	var from := w.outside_pos(); var a := kerb(from, "Pick-up"); var z := side(a, to, nm) if not a.is_empty() else {}; if a.is_empty() or z.is_empty() or a.bay.distance_to(z.bay) < 26.0: UI.toast("You could spit on it from here. Walk.", UI.MUTE); return false
	stops = [a, z]; who = mate; fare = 0.0 if not mate.is_empty() else plan(from, to).fare
	if mate.is_empty(): _car("taxi", "")
	else: var r := RandomNumberGenerator.new(); r.seed = hash(mate.id); _car(["hatch", "city", "estate", "saloon"][r.randi() % 4], Car.COLS[r.randi() % Car.COLS.size()])
	num = 2 + randi() % 38; wait_t = randf_range(9.0, 16.0) * (1.6 if G.is_night() and G.weekday() < 4 else 1.0); return true
func sign_() -> String: return "YOUR TAXI  ·  %d" % num if who.is_empty() else str(who.name).split(" ")[0].to_upper()
func tick(dt: float, p: Vector3) -> void:
	if film: return
	_pool(p)
	match st:
		"off":
			if wait_t < 0.0: return
			if wait_t > 0.0: wait_t = maxf(0.0, wait_t - dt); return
			if w.inside or w.player.car: stale += dt; if stale > 240.0: wait_t = -1.0; stale = 0.0; UI.toast("Your lift gave up and went." if not who.is_empty() else "Your taxi gave up and went.", UI.MUTE)
			if w.inside or w.player.car: return
			wait_t = -1.0; stale = 0.0; at = 0; arrive_way(0); _put(0.0, true); v = 7.0; _show(true); _faces(); st = "come"; goal = cum[-1]; UI.toast("%s is just coming round the corner." % str(who.name).split(" ")[0] if not who.is_empty() else "Car %d is coming for you. Black saloon, sign over the roof." % num, UI.TEAL)
		"come":
			_go(dt, goal); if goal - s < .06: v = 0.0; st = "stand"; t = 50.0; kept = false; Au.play("horn", 1.35, -12)
		"stand":
			(b as Car).lights(1.0 if fmod(t, 1.1) > .55 and t > 20.0 else w.dn_night()) # a flash of the lights: over here
			t -= dt; if t < 20.0 and not kept: kept = true; Au.play("horn", 1.35, -8); UI.toast("They won't wait for ever.", UI.CORAL)
			if t < 0.0 or b.global_position.distance_to(p) > 110.0: leave_way(at); _put(0.0, true); st = "go"; if not who.is_empty(): Folk.like(G.s.known[who.id], -5.0) if G.s.known.has(who.id) else null
		"go":
			_go(dt, 9999.0); if s >= cum[-1] - .5 or p.distance_to(b.global_position) > 120.0: _show(false); st = "off"
	if st in ["come", "go"] and v > 2.6 and w.player.car == null and not w.inside:
		var l := b.global_transform.affine_inverse() * p; if absf(l.x) < 1.1 and absf(l.z) < 2.5 and absf(l.y) < 2.0: w.player.struck((-b.global_basis.z + b.global_basis.x * signf(l.x) * .6).normalized(), v); v *= .3; Au.play("thud", .8, 2)
## Somebody from work who has offered: weekday mornings, outside your place, if you're about
func _pool(p: Vector3) -> void:
	var id: String = G.s.flags.get("pool", ""); if id == "" or busy() or G.weekday() > 4 or G.s.job.id == "" or int(G.s.flags.get("pooled", -1)) == int(G.s.day) or int(G.s.job.worked) == int(G.s.day): return
	var C: Dictionary = DB.CAREERS[G.s.job.id]; var due_: float = C.start * 60.0 - 38.0; if G.s.min < due_ or G.s.min > due_ + 26.0 or not w.town.places.has(C.place): return
	var hm: Vector3 = w.town.places.flat.pos if int(G.s.home) < 0 else w.town.buildings[int(G.s.home)].door; if hm.distance_to(w.outside_pos()) > 70.0: return
	G.s.flags.pooled = int(G.s.day); var m := mate(id); if m.is_empty(): return
	if call_for(w.town.places[C.place].pos, "Work", m): UI.toast("%s: \"Outside yours in two. Lift to work?\"" % str(m.name).split(" ")[0], UI.TEAL)
static func mate(id: String) -> Dictionary:
	if id.begins_with("f:"): var k := id.substr(2); return {id = k, name = DB.FRIENDS[k].name, look = Interior.friend_look(k), rel = G.s.friends[k][0] * 20.0}
	if not G.s.known.has(id): return {}
	var p: Dictionary = G.s.known[id]; return {id = id, name = p.name, look = Folk.looks(p), rel = float(p.rel)}
static func works_with(id: String) -> bool:
	if G.s.job.id == "": return false
	var pl: String = DB.CAREERS[G.s.job.id].place
	if id.begins_with("f:"): return DB.FRIENDS[id.substr(2)].place == pl
	var c: String = G.s.known[id].get("cast", ""); return c != "" and Cast.P.has(c) and Cast.P[c][4] == pl

## The phone: ring the firm, or ask somebody. True when something is coming and the phone can go away.
func ring() -> bool:
	if busy(): await UI.note("Harbour Cars", "\"He's on his way, love. He's always on his way.\"", UI.BLUE); return false
	var q: Array = await MapView.whither(w, self, false); if q.is_empty(): return false
	if G.s.cash + G.s.bank < price(0.0): UI.toast("You haven't got the fare.", UI.CORAL); return false
	if not call_for(q[0], q[1]): return false
	Au.play("beep"); UI.toast("\"%s\"" % WAITY.pick_random(), UI.TEAL); return true
func ask(id: String) -> bool:
	var m := mate(id); var f: String = str(m.name).split(" ")[0]; var k := "lift_" + str(m.id)
	if busy(): UI.toast("You've already got one coming.", UI.MUTE); return false
	if int(G.s.flags.get(k, -9)) >= int(G.s.day) - 1: UI.toast("%s: \"I'm not a taxi!\"" % f, UI.MUTE); return false
	if G.h() < 6.5 or G.h() > 23.5: UI.toast("%s: \"Do you know what time it is?\"" % f, UI.MUTE); return false
	G.s.flags[k] = int(G.s.day)
	if randf() > .45 + m.rel * .006: UI.toast("%s: \"%s\"" % [f, ["Can't, sorry. I'm at work.", "Car's in the garage. Again.", "I've had two glasses of wine. No."].pick_random()], UI.MUTE); return false
	var q: Array = await MapView.whither(w, self, true); if q.is_empty(): G.s.flags.erase(k); return false
	if not call_for(q[0], q[1], m): G.s.flags.erase(k); return false
	UI.toast("%s: \"%s\"" % [f, ["Go on then. Be out front.", "Five minutes. You're buying the chips.", "On my way. Don't make me beep."].pick_random()], UI.TEAL); return true
func pool(id: String) -> void:
	var on_: bool = G.s.flags.get("pool", "") == id
	if on_: G.s.flags.erase("pool"); UI.toast("You'll make your own way in.", UI.MUTE)
	else: G.s.flags.pool = id; Au.play("good"); UI.toast("%s will pick you up on work days, about half an hour before you start." % str(mate(id).name).split(" ")[0], UI.TEAL)

# ------------------------------------------------------------ the car on its line
func _put(x: float, snap := false) -> void:
	s = x; var F := _pt(s); if snap: rear = F - (_pt(minf(s + 1.0, cum[-1])) - _pt(maxf(s - 1.0, 0.0))).normalized() * 2.6; if s < 3.0: rear = F - (_pt(2.0) - _pt(0.0)).normalized() * 2.6
	var h := F - rear; h.y = 0; h = h.normalized(); rear = F - h * 2.6; var c := F - h * 1.3; c.y = Town.height(c.x, c.z); b.global_position = c; b.rotation = Vector3(Hill.nose(c, h, 1.3), atan2(-h.x, -h.z), 0); body.global_transform = b.global_transform; for q in [nose, b, tail]: q.set_meta("v", v)
func _show(on: bool) -> void: b.visible = on; if not on: body.global_position.y = -90.0
func _roll(dt: float) -> void: var c: Car = b; c.speed = v; c._spin(dt, 0.0); c.lights(w.dn_night())
func _faces() -> void:
	if driver: driver.queue_free()
	var l: Dictionary = who.look.duplicate() if not who.is_empty() else Look.random(_rr()); l.hat = 0; driver = Human.make(l, 1); driver.close_ok = false; driver.process_mode = Node.PROCESS_MODE_ALWAYS; (b as Car).set_driver(driver)
func _rr() -> RandomNumberGenerator: var r := RandomNumberGenerator.new(); r.randomize(); return r
func _seat() -> void: # behind the driver's mate, by the kerbside window
	var c: Car = b; var X := c.body.global_transform * c.seat() * Transform3D(Basis(), Vector3(-2.0 * float(c.L.seat[0]) / .9, .02, SEATP)); var p := w.player; p.global_transform = Transform3D(Basis(X.basis.get_rotation_quaternion()), X.origin); p.scale = Vector3.ONE * .9; p.h.flex.feet = false
	if p.h.cur != "sit": p.h.flex.stop(); p.h.hold(""); p.h.play("sit")
	if p.h is Hero: (p.h as Hero).locks.aboard(c.body)
	var bg := ",".join(PackedStringArray(Carry.haul().get("bags", []))); Carry.on(p.h).show_("down:.42:%s:%.2f" % [bg, 2.0 * float(c.L.seat[0]) / .9] if bg != "" else "")
func can_board(p: Vector3) -> bool: return st == "stand" and b.global_position.distance_to(p) < 4.7
func _beat() -> float:
	await get_tree().process_frame; var dt := minf(get_process_delta_time(), .05); w._crowd(dt); w._traffic(dt); _roll(dt)
	for q in w.cars: if q.mode == "traffic" and q.visible: var l: Vector3 = (q.global_position - b.global_position) * b.global_basis; if absf(l.x) < 2.0 and l.z < 0.0 and l.z > -15.0: w._garage(w.cars.find(q))
	return dt
func board() -> void:
	if st != "stand": return
	st = "held"; var p := w.player; var c: Car = b; p.collision_layer = 0; p.collision_mask = 0; p.h.flex.feet = false; var side: Vector3 = b.global_transform * Vector3(-c.spec[1] * .5 - .42, 0, .75); side.y = p.global_position.y; await w.steps(side, clampf(p.global_position.distance_to(side) / 1.7, .2, 1.8))
	p.rotation.y = atan2(-b.global_basis.x.x, -b.global_basis.x.z); p.h.play("use", 1.4, true); Au.play("door"); await get_tree().create_timer(.4).timeout; await ride(0, 1)
func ride(i: int, j: int) -> void:
	var p := w.player; film = Control.new(); film.set_meta("film", true); film.mouse_filter = Control.MOUSE_FILTER_STOP; UI._open(film); skip_ = false; film.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: skip_ = true); var line := [""]
	film.draw.connect(func():
		var z := film.size; film.draw_rect(Rect2(0, 0, z.x, z.y * .085), Color.BLACK); film.draw_rect(Rect2(0, z.y * .915, z.x, z.y * .085 + 1), Color.BLACK); film.draw_string(UI.F_BOLD, Vector2(z.x - 190 - UI.margin(), z.y - 18), "TAP TO SKIP", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, .6))
		if line[0] != "": var fw := UI.F_BODY.get_string_size(line[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; film.draw_string_outline(UI.F_BODY, Vector2((z.x - fw) * .5, z.y * .87), line[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 9, Color(0, 0, 0, .9)); film.draw_string(UI.F_BODY, Vector2((z.x - fw) * .5, z.y * .87), line[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE))
	var m := mins(i, j); var len_ := cum[-1]; var A: Dictionary = stops[i]; var Z: Dictionary = stops[j]; var fast := not UI.auto.is_empty() or DisplayServer.get_name() == "headless"; var d := 0.0
	var talk: Array = CABBY.pick_random() if who.is_empty() else [["So what's the hurry?", "You could just get a car, you know."], ["Seatbelt. I'm not explaining you to your mum.", "Did you hear about the harbour master? No? Ask me later."], ["Sorry about the smell. It's the dog. I don't have a dog.", "Anyway. How's things with you?"]].pick_random()
	if not fast: await _cut()
	w.cam_hard = _view; _put(0.0, true); v = 0.0; _seat(); Au.play("door", .9)
	var e0 := _spot([A.bay + A.out * 5.2 + A.d * 8.5, A.bay + A.out * 6.4 + A.d * 7.0, A.bay + A.out * 4.6 + A.d * 11.0], 1.3, A.bay); cam = [Transform3D(Basis.looking_at(A.bay + Vector3(0, .9, 0) - e0), e0), 44.0]
	if not fast: _open_cut()
	while d < 3.4 and not skip_ and not fast:
		var dt := await _beat(); d += dt; if d > .5: v = move_toward(v, 8.0, dt * 2.6); _put(minf(s + v * dt, len_ - 1.0)); _seat()
		cam = [Transform3D(Basis.looking_at(b.global_position + Vector3(0, .9, 0) - e0), e0), 44.0]
	if not skip_ and not fast: await _cut()
	G.advance(m); w.refresh()
	if not skip_ and not fast and len_ > 60.0: # alongside, looking in at him
		_put(clampf(len_ * .30, 6.0, maxf(6.0, len_ - 60.0)), true); _seat(); w.fill_streets(); _open_cut(); d = 0.0; v = 9.4
		while d < 8.4 and not skip_ and s < len_ - 16.0:
			var dt := await _beat(); d += dt; line[0] = talk[0] if d > .8 and d < 4.2 else (talk[1] if d > 4.6 and d < 8.2 else ""); film.queue_redraw(); var a := _pt(s); var n := _pt(s + 6.0) - a; var bend := absf(angle_difference(b.rotation.y, atan2(-n.x, -n.z))); v = move_toward(v, lerpf(9.4, 4.4, smoothstep(.06, .5, bend)), dt * 4.0); _put(s + v * dt); _seat(); var X := b.global_transform
			var o := Vector3(-3.1, 1.42, -1.3 + d * .12) + Vector3(sin(d * 1.9) * .012, sin(d * 2.7) * .010, 0); if d > 4.4: o = Vector3(2.9, 1.5, -2.7 + d * .06)
			cam = [X * Transform3D(Basis.looking_at(Vector3(-.25, 1.05, .35) - o), o), 38.0]
		line[0] = ""; film.queue_redraw(); if not skip_: await _cut()
	_put(maxf(0.0, len_ - (20.0 if not fast and not skip_ else 0.0)), true); _seat(); w.fill_streets(); TownMap.mark(Z.p, 60.0); var e1 := _spot([Z.bay + Z.out * .9 + Z.d * 7.6, Z.bay + Z.out * 1.8 + Z.d * 8.6, Z.bay + Z.out * .4 + Z.d * 6.4], 1.75, Z.bay); cam = [Transform3D(Basis.looking_at(Z.bay + Vector3(0, 1.0, 0) - e1), e1), 48.0]; if not fast: _open_cut()
	v = 7.0; at = j
	while cum[-1] - s > .06 and not fast: var dt := await _beat(); v = minf(v, sqrt(maxf(0.0, 3.6 * (cum[-1] - s))) + .05); _put(minf(s + v * dt, cum[-1])); _seat()
	_put(cum[-1], true); v = 0.0; Au.play("door"); await _off(j); w.cam_hard = Callable(); w.cam_over = null; w.cam_yaw = atan2(Z.out.x, Z.out.z) + .5; UI._close(film); film = null; st = "stand"; t = 2.5; kept = true; await _settle()
func _off(j: int) -> void:
	var p := w.player; var q: Dictionary = stops[j]; p.scale = Vector3.ONE; p.global_position = b.global_transform * Vector3(-(b as Car).spec[1] * .5 - .35, 0, .75); p.rotation = Vector3(0, atan2(q.out.x, q.out.z), 0); p.h.go(1.2); var to: Vector3 = q.p; to.y = Town.height(to.x, to.z); var tw := create_tween(); tw.tween_property(p, "global_position", to, .85); await tw.finished; p.h.play("idle"); p.collision_layer = 2; p.collision_mask = 3; w.place(to)
func _settle() -> void: ## the fare, or the thanks
	if not who.is_empty():
		if G.s.known.has(who.id): Folk.like(G.s.known[who.id], 2.0)
		G.s.needs.social = minf(100.0, G.s.needs.social + 8.0); UI.toast("%s drops you off." % str(who.name).split(" ")[0], UI.TEAL); return
	if G.pay(fare): UI.toast("%s on the meter." % G.gbp(fare), UI.TEAL); return
	var i := await UI.talk("DRIVER", ["%s, please, boss." % G.gbp(fare), "What do you mean, you haven't got it?"], {col = UI.CORAL, choices = ["Give them what you've got", "Run for it"]})
	if i == 0: G.pay(minf(fare, G.s.cash)); UI.toast("\"That'll have to do. Don't ring us again this week.\"", UI.MUTE)
	else: w.report("Making off without payment", .9, 7.0); G.add_xp("fitness", 15); UI.toast("\"OI!\"", UI.CORAL)
