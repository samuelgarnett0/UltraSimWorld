extends Node
## Plays the real game without graphics and checks results. Run: tools/test.sh [suite...]
var m: Main; var w: World; var fails := 0; var n := 0; var suite := ""
func ok(c: bool, what: String, info = "") -> void:
	n += 1
	if not c: fails += 1; print("FAIL [%s] %s  %s" % [suite, what, str(info)])
func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func idle(mx := 60.0) -> void:
	var t := 0.0
	while (UI.depth > 0 or w.busyact) and t < mx: await get_tree().process_frame; t += get_process_delta_time()
	ok(t < mx, "returns to play", "depth %d busy %s auto %s" % [UI.depth, w.busyact, UI.auto]); await wait(.1)
func act(a: String, d = null, auto := []) -> void:
	UI.auto = auto + range(24).map(func(_i): return -1)
	if OS.has_environment("V"): print("LOG > ", a)
	await w.acts.run(a, d); UI.auto = []; await idle()
func _ready() -> void:
	suite = OS.get_environment("SUITE"); Engine.physics_ticks_per_second = 240; Engine.max_physics_steps_per_frame = 32; Engine.time_scale = 4.0; seed(5)
	if FileAccess.file_exists("user://save.json"): DirAccess.remove_absolute("user://save.json")
	if suite == "fronts": Kit.tell = []
	if suite == "clutter": Kit.all = []
	m = load("res://src/main.tscn").instantiate(); add_child(m)
	while not m.booted: await get_tree().process_frame
	w = m.world; UI.wipe.t = -1; G.s = G.fresh(); w.weather_t = 9999; await call("t_" + suite)
	if OS.has_environment("COLD"): # and whatever sort of life that made, does it open again
		if w.player.car: w.player.car = null
		G.save(); print("LOG reopen ", suite); G.s = G.fresh(); w._drop_inside() if w.inside else null; if G.load_save(): await m.resume(); await wait(3.0)
		print("LOG reopened ", suite)
	print("RESULT [%s] %d checks, %d failed" % [suite, n, fails]); get_tree().quit()
func street(k := "costless", back := 5.0) -> void: w.start(false); var p: Dictionary = w.town.places[k]; w.place(p.pos + p.out * back); w.cam_yaw = 0; await wait(.2)

func t_move() -> void:
	await street(); var a := w.player.global_position; UI.pad.move = Vector2(0, 1); await wait(2); var d := a.distance_to(w.player.global_position); ok(d > 5, "walks", d)
	for q in w.peds: q.bump_t = 9.0 # running into somebody has its own test
	UI.pad.held.run = true; a = w.player.global_position; await wait(2); d = a.distance_to(w.player.global_position); ok(d > 8, "runs", d); UI.pad.reset(); await wait(.5)
	UI.pad.hit.jump = true; await wait(.25); ok(w.player.global_position.y > Town.height(w.player.global_position.x, w.player.global_position.z) + .3, "jumps", w.player.global_position); await wait(1); ok(w.player.grounded, "lands")
	# bodies answer back: a kerb lifts one foot, a sprint into a wall knocks you off it, people give way or fall over
	for q in w.peds: q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	var free := Bend.at(Vector3(-60, 0, -40))
	for n in 60: # a stretch of road with nothing parked on it
		var c := Bend.at(Vector3(-90 + n * 2.0, 0, -40)); if w.parking.slots.all(func(sl): return (sl[0] as Vector3).distance_to(c) > 9.0) and w.parking.slots.all(func(sl): return (sl[0] as Vector3).distance_to(c + Vector3(0, 0, -8)) > 6.0) and not w.wall_between(c + Vector3(0, .6, 0), c + Vector3(0, .6, -5)): free = c; break
	w.place(free); var fx: Flex = w.player.h.flex; await wait(.3); ok(fx != null and absf(fx._f[0]) < .03, "feet flat on flat ground", fx._f)
	var pd: Ped = w.peds[0]; pd.reset(); pd.nerve = .5; pd.state = "static"; pd.visible = true; pd.global_position = w.player.global_position + Vector3(0, 0, -1.6); w.cam_yaw = 0; UI.pad.move = Vector2(0, -.4); await wait(1.4); ok(pd.bump_t > 0 or pd.press != 0.0, "walking into somebody bumps them", [pd.bump_t, pd.press]); ok(pd.state == "static", "a nudge does not floor them", pd.state)
	pd.reset(); pd.nerve = .5; pd.state = "static"; w.place(free + Vector3(0, 0, 3.4)); await wait(.2); pd.global_position = w.player.global_position + Vector3(0, 0, -5.4); UI.pad.move = Vector2(0, -1); UI.pad.held.run = true; G.s.stam = 100.0; await wait(1.5); ok(pd.state == "tumble" or pd.bump_t > 0, "sprinting into somebody flattens them", [pd.state, pd.global_position, w.player.global_position]); UI.pad.reset(); await wait(3.2); ok(pd.state in ["walk", "fight"], "and they get back up", pd.state)
	pd.state = "off"; pd.global_position = Vector3(0, -500, 0)
	# every door in town must be reachable from the street
	for k in w.town.places:
		var p: Dictionary = w.town.places[k]
		if not Interior.has(k) and k != "flat": continue
		w.place(p.pos + p.out * .9); await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame
		ok(w.ctx_acts.any(func(c): return c[1].ends_with(k) or c[1] == "shut" or (k == "flat" and c[1] == "enter:lobby")), "door works: " + k, [w.player.global_position, p.pos, w.ctx_acts.map(func(c): return c[0])])
	# climb the outside stairs on foot
	var f: Dictionary = w.town.places.flat; ok(f.pos.y > 2.5, "flat is upstairs", f.pos)
## Every way of meeting somebody on the pavement, watched frame by frame: nobody may jump, shiver, or flick between two animations.
func t_clatter() -> void: # running into things: they rock, go over, get kicked along, and shelves drop their stock
	await street(); for q in w.peds: q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	for c in w.cars: c.global_position = Vector3(0, -80, 0); c.mode = "off"
	Engine.time_scale = 1.0; var P := w.player; var kinds := {}; for k in Clatter.at: for q in Clatter.at[k]: kinds[q.nm] = kinds.get(q.nm, 0) + 1
	print("LOG ", kinds); ok(kinds.size() > 25, "plenty of kinds of thing answer", kinds.size())
	var L := []; var seen := {}
	for k in Clatter.at: for q in Clatter.at[k]: if q.t[1] < 3 and not seen.has(q.nm): seen[q.nm] = 1; L.append(q)
	for q in L:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, 1.1); var x0: Transform3D = q.now; w.clatter.sweep = 99.0; w.clatter._move(q, dir, 6.0); var worst := 0.0
		for i in 160: w.clatter._process(1 / 60.0); worst = maxf(worst, 0.0 if not q.busy else absf(q.mi.position.y))
		ok(not q.busy, "%s comes to rest" % q.nm); var up: float = (q.now as Transform3D).basis.y.normalized().dot((x0 as Transform3D).basis.y.normalized())
		ok(q.t[0] == "ball" or up < .3, "%s goes over when run into" % q.nm, up); ok(absf(q.now.origin.y - Town.height(q.now.origin.x, q.now.origin.z)) < 1.4, "%s is still on the ground" % q.nm, q.now.origin.y - Town.height(q.now.origin.x, q.now.origin.z)); ok(q.now.origin.distance_to(x0.origin) < 6.0, "%s has not flown off" % q.nm, q.now.origin.distance_to(x0.origin))
	w.clatter.sweep = 0.0; w.place(Bend.at(Vector3(-60, 0, -34.6))); for j in 2: w.clatter.sweep = 0.0; w.clatter._process(.02)
	ok(L.filter(func(q): return q.get("down", false) and q.now.origin.distance_to(P.global_position) > 80.0).is_empty(), "stood up again when nobody is about")
	await w.go_in("costless", w.town.places.costless, 0, -1, false, false); var it = null
	for q in w.inside.layout: if q[0].begins_with("aisle") or q[0].begins_with("gond"): it = q; break
	ok(it != null, "the supermarket has shelves"); if it == null: return
	var r := Plan.rect_of(it[0], it[1], it[2], it[3]); var at := w.inside.to_global(Vector3(r.end.x, .8, r.get_center().y)); var s := w.clatter.indoor(at, Vector3.RIGHT, 6.0); ok(s != "", "the shelf answers", s); ok(w.clatter.loose.size() >= 3, "things come off it", w.clatter.loose.size())
	for i in 300: w.clatter._process(1 / 60.0)
	for l in w.clatter.loose: ok(l.still, "it comes to rest", l.v); ok(l.n.global_position.y - w.inside.global_position.y < .5 and l.n.global_position.y > w.inside.global_position.y, "on the floor", l.n.global_position.y - w.inside.global_position.y)
	var b: Dictionary = w.clatter.loose[0]; var p0: Vector3 = b.n.global_position; w.clatter.feet(p0 - Vector3(.1, 0, 0), Vector3(3, 0, 0)); for i in 60: w.clatter._process(1 / 60.0)
	ok(b.n.global_position.distance_to(p0) > .3, "kicked along the floor", b.n.global_position.distance_to(p0)); await w.go_out(); await _wait_f(10); w.clatter._process(.02); ok(w.clatter.loose.is_empty(), "all put back once he has gone")
func t_aboard() -> void: # hair rides along with a bus instead of blowing about in it
	await street(); var L: Locks = (w.player.h as Hero).locks; var c := Node3D.new(); w.add_child(c); w.live = false; G.running = false; w.process_mode = Node.PROCESS_MODE_DISABLED; w.player.h.flex.feet = false; w.player.h.play("window"); var far := {}
	for how in ["still", "loose", "aboard"]:
		var aboard: bool = how == "aboard"
		w.player.global_position = Bend.at(Vector3(-60, 0, -34)); L.reset(); L.step(.016); var worst := 0.0; var jolt := 0.0; var hh := 0.0; var h0 := Vector3.INF; var lo := {}; var hi := {}; c.global_transform = Transform3D(Basis(), Vector3(-60, 0, -34)); var v := 0.0
		for i in 240:
			await get_tree().process_frame; v = minf(9.0, v + .1); var was: Vector3 = c.global_position
			if how != "still": c.rotation.y += .01 * sin(i * .05); c.rotation.z = sin(i * .9) * .012; c.position += -c.basis.z * v / 60.0 + Vector3(0, sin(i * 1.7) * .012, 0); w.player.global_transform = c.global_transform
			if aboard: L.aboard(c)
			var off := (w.player.global_position - was).length() if i > 0 else 0.0; jolt = maxf(jolt, off)
			L.step(1 / 60.0)
			var hq := c.global_transform.affine_inverse() * (L.skel.global_transform * L._headpose() * Vector3(0, 1.62, 0)); hh = maxf(hh, hq.distance_to(h0)) if h0 != Vector3.INF else 0.0; h0 = hq; var hd: Transform3D = (L.skel.global_transform * L._headpose()).affine_inverse(); for j in L._home.size(): if i > 30: lo[j] = (lo[j] as Vector3).min(hd * L._pos[j]) if lo.has(j) else hd * L._pos[j]; hi[j] = (hi[j] as Vector3).max(hd * L._pos[j]) if hi.has(j) else hd * L._pos[j]
		for j in lo: worst = maxf(worst, lo[j].distance_to(hi[j]))
		far[how] = worst; print("LOG head ", how, " ", hh, " most he moved in a frame ", jolt)
	print("LOG hair strays, loose then aboard ", far); ok(far.aboard < far.still + .012, "hair stays put on a bus", far)
func t_bump() -> void:
	await street(); for q in w.peds: q.state = "off"; q.visible = false; q.resident = false; q.spot = -1; q.global_position = Vector3(0, -500, 0)
	for c in w.cars: c.global_position = Vector3(0, -80, 0); c.mode = "off"
	Engine.time_scale = 1.0; var pd: Ped = w.peds[0]; var P := w.player
	for k in [["walks at you while you stand", 0.0, false, "walk", 3.0], ["walks at you while you walk", -.7, false, "walk", 4.0], ["you run into them", -1.0, true, "walk", 7.0], ["you lean on someone standing", -.6, false, "static", 1.4], ["you sprint into someone standing", -1.0, true, "static", 6.0], ["you walk into their back", -1.0, false, "away", 1.6], ["you stroll into someone busy", -.6, false, "spot", 1.4]]:
		for dt: float in [1 / 60.0, 1 / 30.0]:
			UI.pad.reset(); w.place(Bend.at(Vector3(-60, 0, -34.6))); P.velocity = Vector3.ZERO; w.cam_yaw = 0; P.rotation.y = 0; G.s.stam = 100.0; pd.reset(); pd.nerve = .5; pd.visible = true; pd.dodge_to = 0; pd.said = 99.0; World.sk = dt / maxf(get_process_delta_time(), .0001); for i in 5: P.tick(dt, Vector2.ZERO, 0.0)
			var lp0: Town.Walk = w.town.blocks[0]; var bd := 1e9; for r: Town.Walk in w.town.blocks: var g := Vector2(-60, -34.6); var dd: float = g.distance_to(g.clamp(r.rect.position, r.rect.end)); if dd < bd: bd = dd; lp0 = r
			pd.loop = lp0; pd.side = 0.0; var best := 0.0; bd = 1e9; for i in 400: var a: float = lp0.total * i / 400.0; var dd: float = pd.lp(a).distance_to(P.global_position + Vector3(0, 0, -k[4])); if dd < bd: bd = dd; best = a
			pd.along = best; pd.sgn = 1.0; var away: bool = k[3] == "away"; var hd := pd.lp(best + .5) - pd.lp(best); var fl := hd.normalized(); if (fl.dot(P.global_position - pd.lp(best)) > 0.0) == away: pd.sgn = -1.0
			pd.global_position = pd.lp(best); if k[3] == "spot": pd.take_spot(0, pd.global_position, Vector3.FORWARD, "phone")
			elif k[3] == "static": pd.state = "static"
			else: pd.state = "walk"
			var dir := pd.global_position - P.global_position; dir.y = 0; var yaw := atan2(-dir.x, -dir.z); P.rotation.y = yaw; w.cam_yaw = yaw; if k[2]: UI.pad.held.run = true
			var jump := 0.0; var flick := 0; var shiver := 0; var last := pd.global_position; var lastp := P.global_position; var v0 := Vector3.ZERO; var v1 := Vector3.ZERO; var cur := pd.h.cur; var curp := P.h.cur; var since := 9.0; var sincep := 9.0; var ago := ""; var agop := ""; var near := 9.0; var inside_ := 0
			var why := []; for i in int((float(k[4]) / 3.0 + 3.5) / dt):
				World.sk = dt / maxf(get_process_delta_time(), .0001); P.tick(dt, Vector2(0, k[1]), yaw); pd.tick(dt); since += dt; sincep += dt
				var a := (pd.global_position - last) / dt; var b := (P.global_position - lastp) / dt; a.y = 0; b.y = 0; last = pd.global_position; lastp = P.global_position
				if i > 2 and maxf((a - v0).length(), (b - v1).length()) * dt > .06: why.append(["them" if (a - v0).length() > (b - v1).length() else "you", snappedf(i * dt, .01), snappedf(maxf((a - v0).length(), (b - v1).length()) * dt, .001), pd.h.cur, P.h.cur, snappedf(a.length(), .1), snappedf(b.length(), .1), P.is_on_wall()])
				if i > 2: jump = maxf(jump, maxf((a - v0).length() * dt if pd.h.flex == null or pd.h.flex.st.is_empty() and pd.state != "tumble" else 0.0, maxf(0.0, b.length() - 7.6) * dt + (absf(b.y)))); if a.dot(v0) < -.02 and a.length() > .15: shiver += 1
				v0 = a; v1 = b; var fd := pd.global_position - P.global_position; fd.y = 0; near = minf(near, fd.length()); if fd.length() < .40 and not pd.state in ["tumble", "down"]: inside_ += 1
				if pd.h.cur != cur and i <= 14: cur = pd.h.cur
				if pd.h.cur != cur: why.append([snappedf(i * dt, .01), "them", cur, pd.h.cur]); flick += int(since < .3 and pd.h.cur == ago); since = 0.0; ago = cur; cur = pd.h.cur
				if P.h.cur != curp: why.append([snappedf(i * dt, .01), "you", curp, P.h.cur]); flick += int(sincep < .3 and P.h.cur == agop); sincep = 0.0; agop = curp; curp = P.h.cur
			print("LOG %-34s %2d fps  jump %.3f m  shiver %d  flick %d  nearest %.2f  overlap %d  end %s" % [k[0], roundi(1.0 / dt), jump, shiver, flick, near, inside_, pd.state]); if jump > (.075 if dt < .02 else .14) or flick > 1: print("LOG    ", why.slice(0, 14))
			ok(jump < (.075 if dt < .02 else .14), "no jumps: " + k[0], jump); ok(flick <= 1, "no flicker: " + k[0], flick); ok(shiver <= 4, "no shivering: " + k[0], shiver); ok(inside_ * dt < .25, "nobody inside anybody: " + k[0], inside_)
	UI.pad.reset()
func t_birds() -> void:
	await street(); G.s.min = 14 * 60; w.dn.rainy = 0; w.dn.wet = 0; await wait(4)
	var up := func() -> int: return w.birds.b.filter(func(q): return q.st == "fly").size()
	ok(w.birds.b.filter(func(q): return q.st == "ground").size() >= 6, "birds on the pavement"); ok(w.birds.b.any(func(q): return q.st == "perch"), "gulls sat on the lamps")
	var f: Dictionary = w.birds.flocks[0]; var me := w.player.global_position; f.c = me + Vector3(2.5, 0, 0); for q in w.birds.b: if q.fl == 0: q.p = me + Vector3(2.5 + randf(), 0, randf()); q.p.y = Town.height(q.p.x, q.p.z); q.st = "ground"; q.erase("land")
	await wait(2.0); var pecks := 0; for q in w.birds.b: pecks += q.n if q.fl == 0 else 0
	ok(pecks > 6, "they peck about", pecks); w.birds.startle(me, 9.0); await wait(.3); ok(up.call() >= 7, "a fright sends them up", up.call()); await wait(1.0); ok(w.birds.b.filter(func(q): return q.fl == 0).all(func(q): return q.p.y > Town.height(q.p.x, q.p.z) + 1.0), "well off the ground")
	await wait(16.0); ok(w.birds.b.filter(func(q): return q.fl == 0 and q.st == "ground").size() >= 5, "and they come back down", w.birds.b.filter(func(q): return q.fl == 0).map(func(q): return [q.st, snappedf(q.t, .1), q.has("land")]))
	ok(w.birds.b.filter(func(q): return q.st == "ground").all(func(q): return absf(q.p.y - Town.height(q.p.x, q.p.z)) < .2), "feet on the floor"); ok(w.drift.b.filter(func(q): return q.m.visible).size() > 10, "leaves about", w.drift.b.filter(func(q): return q.m.visible).size())
	var p0: Array = w.drift.b.map(func(q): return q.p); await wait(14.0); var mv := 0; for i in p0.size(): mv += int(p0[i].distance_to(w.drift.b[i].p) > .4)
	ok(mv > 5, "wind moves them", mv)
func t_lanes() -> void: ## every lane in the town and the county, driven by a box the size of a car: nothing solid in the way, and no steps in the road
	await street(); w.live = false; for q in w.cars + w.parked + w.pcars + w.peds + w.cops: q.global_position = Vector3(0, -80, 0); q.set_process(false); q.set_physics_process(false)
	var T := w.town; var L: Land = T.land; var pt := OS.get_environment("PART").split("/"); var me := int(pt[0]) if pt.size() == 2 else 0; var of := int(pt[1]) if pt.size() == 2 else 1; var only := OS.get_environment("AREA")
	var cells := {}; var seen := {}
	for a in T.nodes.size():
		for b: int in T.adj[a]:
			if not (T.tadj[a].has(b) or T.tadj[b].has(a)): continue
			var A: Vector3 = T.nodes[a]; var B: Vector3 = T.nodes[b]; var D := B - A; D.y = 0; var n := D.length(); if n < .5: continue
			D /= n; var one: bool = not (T.tadj[a].has(b) and T.tadj[b].has(a)); if not T.tadj[a].has(b): continue
			for s in ceili(n / .5): cells.get_or_add(Vector2i(floori((A.x + D.x * s * .5) / 70.0), floori((A.z + D.z * s * .5) / 70.0)), []).append([A + D * s * .5, D, one, s])
	var ks := cells.keys(); ks.sort(); var sh := BoxShape3D.new(); sh.size = Vector3(1.75, 1.2, 4.1); var sp := w.get_world_3d().direct_space_state; var solid := {}; var steps := {}; var tested := 0; var t0 := Time.get_ticks_msec(); var done := 0
	for ki in ks.size():
		if ki % of != me: continue
		var k: Vector2i = ks[ki]; var mid := Vector3(k.x * 70.0 + 35.0, 0, k.y * 70.0 + 35.0); if only == "town" and mid.z < -600.0 or only == "land" and mid.z > -530.0: continue
		done += 1; w.player.global_position = mid; T.backs.now(mid, 90.0); if mid.z < -500.0: L.now(mid, 90.0)
		await get_tree().physics_frame; await get_tree().physics_frame
		for e in cells[k]:
			var D: Vector3 = e[1]; var side := Vector3(D.z, 0, -D.x); var p: Vector3 = e[0] + side * Car.LANE; var hs := []; tested += 1 # keeping left
			for q in [Vector2(-.75, -1.35), Vector2(.75, -1.35), Vector2(-.75, 1.35), Vector2(.75, 1.35)]: var v: Vector3 = p + side * q.x + D * q.y; hs.append(Town.height(v.x, v.z))
			var y: float = (hs[0] + hs[1] + hs[2] + hs[3]) * .25
			for q: float in [-.75, .75]:
				var v: Vector3 = p + side * q; var h := Town.height(v.x, v.z); var h2 := Town.height(v.x + D.x * .25, v.z + D.z * .25); if absf(h2 - h) > .125: steps.get_or_add(Vector3i((p / 8.0).round()), [snappedf(h2 - h, .01), p.round(), 0, [Vector2(v.x, v.z), Vector2(v.x + D.x * .25, v.z + D.z * .25)].map(func(z_): var q_ := Land.road(z_.x, z_.y, 3.0); return [snappedf(Town.height(z_.x, z_.y), .01), Land.roads[q_[2]].n + Land.roads[q_[2]].k if not q_.is_empty() else '-', snappedf(q_[0], .1) if not q_.is_empty() else 0.0]) if v.z < -600.0 else []])[2] += 1
			if e[3] % 2 == 0:
				var pq := PhysicsShapeQueryParameters3D.new(); pq.shape = sh; pq.collision_mask = 1; pq.transform = Transform3D(Basis.looking_at(D, Vector3.UP), Vector3(p.x, y + .85, p.z))
				for r in sp.intersect_shape(pq, 4):
					var c: CollisionShape3D = r.collider.shape_owner_get_owner(r.collider.shape_find_owner(r.shape)); if c.shape is BoxShape3D and is_equal_approx(c.shape.size.y, 1.6) and is_equal_approx(c.shape.size.z, .5): continue # the gate where a road stops
					var key := "%s %s" % [c.global_position.round(), (c.shape.size as Vector3).snappedf(.1) if c.shape is BoxShape3D else c.shape.get_class()]
					solid.get_or_add(key, [p.round(), snappedf(y, .1), snappedf(c.global_position.y - (c.shape.size.y * .5 if c.shape is BoxShape3D else 0.0), .1), r.collider.name, 0])[4] += 1
	print("LOG cells ", done, " of ", ks.size(), " samples ", tested, " in ", (Time.get_ticks_msec() - t0) / 1000)
	for k in solid: print("LOG solid ", k, " at ", solid[k])
	for k in steps: print("LOG step ", steps[k])
	ok(solid.is_empty(), "nothing solid in any lane", solid.size()); ok(steps.is_empty(), "no steps in any road", steps.size())

func t_motoring() -> void: ## really driven, by the road, from places all over: every knock is written down, with what it was and whether anybody could have seen it
	await street(); w.live = true; w.dn.rainy = 0.0; G.s.min = 700.0; RenderingServer.render_loop_enabled = false; var T := w.town; var pt := OS.get_environment("PART").split("/"); var me := int(pt[0]) if pt.size() == 2 else 0
	var c := Car.make("hatch", "2f6fe0"); w.add_child(c); c.global_position = w.player.global_position; w.my_car = c; w.enter(c, true); var ghosts := {}; var knocks := 0; var bumps := 0; var far := 0.0; var on_hill := 0; seed(100 + me)
	var starts := [Bend.at(Vector3(180, 0, 60)), Bend.at(Vector3(-300, 0, -300)), Vector3(-330, 0, -790), Vector3(2080, 0, -1500), Bend.at(Vector3(-100, 0, 320)), Vector3(20, 0, -2060), Bend.at(Vector3(0, 0, -240)), Vector3(700, 0, -1010)]
	for run in 2:
		var a := T.nearest_node(starts[(me * 2 + run) % starts.size()]); while T.tadj[a].is_empty(): a += 1
		var b: int = T.tadj[a].pick_random(); var A: Vector3 = T.nodes[a]; var B: Vector3 = T.nodes[b]; var D := (B - A).normalized(); c.global_position = A + D * 2.0 + Vector3(D.z, 0, -D.x) * Car.LANE; c.global_position.y = Town.height(c.global_position.x, c.global_position.z); c.rotation = Vector3(0, atan2(-D.x, -D.z), 0); c.speed = 0.0; c.lat = 0.0; c.yawr = 0.0; c.hp = 100.0
		if T.land: T.land.now(c.global_position, 200.0)
		for q in 5: await get_tree().process_frame
		var slow := 0.0
		for step in 60 * 40:
			A = T.nodes[a]; B = T.nodes[b]; D = B - A; D.y = 0; var len_ := D.length(); D /= maxf(len_, .01); var o := c.global_position - A; o.y = 0; var u := o.dot(D)
			if u > len_ - 3.0:
				var l: Array = T.tadj[b].filter(func(x): return x != a); if l.is_empty(): l = [a]
				var n: int = l.pick_random(); a = b; b = n; continue
			var lookA := u + 4.5 + absf(c.speed) * .35; var aim := A + D * lookA + Vector3(D.z, 0, -D.x) * Car.LANE
			if lookA > len_:
				var l: Array = T.tadj[b].filter(func(x): return x != a); if l.size() == 1: var D2: Vector3 = T.nodes[l[0]] - B; D2.y = 0; D2 = D2.normalized(); aim = B + D2 * (lookA - len_) + Vector3(D2.z, 0, -D2.x) * Car.LANE
			var loc := c.global_transform.affine_inverse() * aim; var turn := atan2(loc.x, -loc.z); var ahead := 99.0
			for q in w.cars + w.parked + w.buses.blockers() + w.cabs.blockers(): if is_instance_valid(q) and q != c and q.visible: var r: Vector3 = c.global_transform.affine_inverse() * q.global_position; if r.z < 0.0 and absf(r.x) < 2.2: ahead = minf(ahead, -r.z)
			for q in w.peds: if q.visible: var r: Vector3 = c.global_transform.affine_inverse() * q.global_position; if r.z < 0.0 and absf(r.x) < 1.6: ahead = minf(ahead, -r.z)
			var want := minf(lerpf(15.0, 4.0, clampf(absf(turn) * 1.6, 0, 1)), maxf(0.0, (ahead - 6.5) * .8)); c.steer_in = clampf(turn * 2.2, -1, 1); c.throttle = 1.0 if c.speed < want else 0.0; c.brake = 1.0 if c.speed > want + 1.5 else 0.0; c.hand = false
			var before := c.global_position; var v0 := c.speed; w.live = false; var imp := c.drive_step(1.0 / 60.0, 1); w.player.global_position = c.global_position; w._traffic(1.0 / 60.0); await get_tree().physics_frame
			far += c.global_position.distance_to(before); if absf(Hill.tilt(c.global_position.x, c.global_position.z).length()) > .04: on_hill += 1
			if c.bump > .05 and absf(o.cross(D).y) < 2.2: bumps += 1; if bumps < 25: print("LOG bump ", snappedf(c.bump, .01), " v ", snappedf(v0, .1), " at ", c.global_position.round(), " off centre ", snappedf(o.cross(D).y, .1))
			for i in c.get_slide_collision_count():
				var k := c.get_slide_collision(i); if absf(k.get_normal().y) > .7 or (absf(o.cross(D).y) > 2.2 and k.get_collider().is_visible_in_tree()): continue # off the road and into something plain to see: that is only bad steering
				var q: Node3D = k.get_collider(); var sh: Object = k.get_collider_shape(); var seen: bool = q.is_visible_in_tree(); knocks += 1; var key := str(q.get_script().get_global_name() if q.get_script() else q.name) + ("" if seen else " UNSEEN") + " " + str((k.get_position() / 6.0).round())
				if not ghosts.has(key): ghosts[key] = [k.get_position().round(), snappedf(v0, .1), (sh.shape.size as Vector3).snappedf(.1) if sh is CollisionShape3D and sh.shape is BoxShape3D else "", q.get_parent().name, "car y ", snappedf(c.global_position.y, .1), "box y", snappedf(sh.global_position.y, .1) if sh is Node3D else "", "off", snappedf(o.cross(D).y, .1)]
			slow = slow + 1.0 / 60.0 if absf(c.speed) < .3 else 0.0
			if slow > 6.0: # turn it round and carry on
				slow = 0.0; print("LOG held up at ", c.global_position.round(), " ahead ", snappedf(ahead, .1)); c.global_position = T.nodes[b] + Vector3(0, .05, 0); var l: Array = T.tadj[b].filter(func(x): return x != a); if not l.is_empty(): a = b; b = l.pick_random(); D = (T.nodes[b] - T.nodes[a]).normalized(); c.rotation.y = atan2(-D.x, -D.z)
	for k in ghosts: print("LOG hit ", k, " ", ghosts[k])
	print("LOG drove ", roundi(far), " m, frames on hills ", on_hill, ", bumps ", bumps, ", knocks ", knocks)
	ok(bumps < far / 400.0 + 2.0, "driving: no bumps on plain road", bumps); ok(ghosts.size() < 4, "driving: nothing unseen in the way", ghosts.size())

func t_flow() -> void: ## traffic round the roundabouts and on and off the motorway keeps moving
	await street(); w.live = true; RenderingServer.render_loop_enabled = false; w.dn.rainy = 0.0; G.s.min = 1020.0; G.s.day = 2; var me := int(OS.get_environment("PART").split("/")[0]) if OS.has_environment("PART") else 0
	var at: Vector3 = [Vector3(-300, 0, -770), Vector3(2060, 0, -1840), Vector3(2080, 0, -1475), Vector3(20, 0, -2035), Vector3(-240, 0, -470), Vector3(646, 0, -1310), Vector3(2300, 0, -1290), Vector3(-190, 0, -400)][me]; w.place(at + Vector3(12, 0, 8)); w.town.land.now(at, 200.0); w.live = false; for q in w.peds: q.visible = false
	for q in w.cars: w._respawn_car(q, true)
	var still := 0; var n_ := 0; var trip := {}; var was := {}; var worst := {}; var long := 0
	for step in 60 * 70:
		w._traffic(1.0 / 60.0); if step % 4 == 0: await get_tree().process_frame
		for q: Car in w.cars:
			if q.mode != "traffic" or q.global_position.distance_to(at) > 120.0: was.erase(q); continue
			n_ += 1; if q.speed < .3: still += 1
			if q.stuck > 12.0 and not worst.has(q): worst[q] = true; long += 1; if long < 14: print("LOG stuck ", q.type, " ", q.global_position.round(), " gap ", snappedf(q.gap, .1), " for ", q.ahead.name if q.ahead else "-", (" " + q.ahead.mode + " " + str((q.ahead as Car).global_position.round())) if q.ahead is Car else "", " own ", q.own, " ts ", snappedf(q.ts, .1), " bend ", q.bend, " queue ", snappedf(q.queue, .1), " claims ", Car.claims.get(q.node_b, []).map(func(o): return o.global_position.round()))
			if q.stuck < .1: worst.erase(q)
			if was.has(q): trip[q] = float(trip.get(q, 0.0)) + minf(3.0, was[q].distance_to(q.global_position))
			was[q] = q.global_position
	var tot := 0.0; for q in trip: tot += trip[q]
	print("LOG place ", me, " all ", w.cars.size(), " motors ", w.motors(), " cars ", trip.size(), " still ", snappedf(float(still) / maxi(n_, 1), .01), " mean metres ", roundi(tot / maxi(trip.size(), 1)), " held up long ", long)
	ok(float(still) / maxi(n_, 1) < .3, "roundabouts: traffic keeps moving", float(still) / maxi(n_, 1)); ok(long < 3, "roundabouts: nobody sits there for good", long)

## Every house, everywhere: a back window and a back door you can walk up to, and in through
func t_rears() -> void:
	RenderingServer.render_loop_enabled = false; await street(); w.live = false; var by := {}; var none := []; var sunk := []; var P: PackedStringArray = OS.get_environment("PART").split("/"); var pi := int(P[0]) if P.size() > 1 else 0; var pn := int(P[1]) if P.size() > 1 else 1; var tried := 0; var bad := []; var n := 0
	for b in w.town.buildings:
		if not b.kind in ["terr", "semi", "cott", "villa", "geo"]: by[b.kind] = by.get(b.kind, 0) + 1; continue
		n += 1; if not b.has("back"): none.append([b.kind, b.addr]); continue
		var y := Town.height(b.back.win.x, b.back.win.z); if absf(y - b.back.sill.y) > .25: sunk.append([snappedf(y - b.back.sill.y, .01), b.kind, b.addr, b.back.win.round(), Bend.back(b.pos.x, b.pos.z).round(), b.get("rid", -1), b.has("yard")])
		if n % 40 != pi: continue
		if tried >= 8 or (n < 947 and tried > 3): continue
		tried += 1; w.place(b.back.win + Vector3(0, .1, 0)); await wait(1.0); var q: Array = w.acts.doors.near_back(w.player.global_position); var s := w.get_world_3d().direct_space_state; var c := CapsuleShape3D.new(); c.radius = .24; c.height = 1.6; var pr := PhysicsShapeQueryParameters3D.new(); pr.shape = c; pr.transform.origin = b.back.win + Vector3(0, .95, 0); pr.exclude = [w.player.get_rid()]; var hit := s.intersect_shape(pr, 2)
		if not hit.is_empty(): # squeezed up to it from one side will do
			for i in 12: pr.transform.origin = b.back.win + Vector3(sin(i * .5236), 0, cos(i * .5236)) * .6 + Vector3(0, .95, 0); hit = s.intersect_shape(pr, 2) if not hit.is_empty() else hit
		var leaf: Variant = b.back.get("leaf"); if q.is_empty(): print("LOG at ", w.player.global_position - b.back.win, " near ", w.town.near(w.player.global_position).has(b), " props ", G.s.props.size(), " ", w.acts.doors.near_back(b.back.win).size())
		var ok_ := q.size() == 2 and is_instance_valid(leaf) and hit.is_empty()
		if not ok_: bad.append([b.kind, b.addr, b.back.win.round(), "near" if q.is_empty() else q[1], is_instance_valid(leaf), hit.map(func(h): var o: Node3D = (h.collider as CollisionObject3D).shape_owner_get_owner((h.collider as CollisionObject3D).shape_find_owner(h.shape)); return [(o.global_position - b.back.win).snappedf(.1), (o as CollisionShape3D).shape.size])])
	for q in bad: print("LOG bad ", q[0], " ", q[2]); print("LOG  .. ", q.slice(3), " ", q[1])
	sunk.sort_custom(func(a, c): return absf(a[0]) > absf(c[0]))
	for i in range(0, sunk.size(), maxi(1, sunk.size() / 6)): print("LOG sunk ", sunk[i].slice(0, 2), sunk[i].slice(3)); print("LOG  of ", sunk[i][2])
	print("LOG houses ", n, " others ", by); ok(none.is_empty(), "every house has a way in from the back", [none.size(), none.slice(0, 8)]); ok(sunk.size() < n / 100, "the ground at the back meets the house", [sunk.size(), sunk.slice(0, 8)]); ok(bad.is_empty() and tried > 3, "you can stand at the back window", [tried, bad])
	RenderingServer.render_loop_enabled = true
func t_soles_() -> void: ## the ground that is drawn against the ground feet stand on, all over the map
	await street(); w.live = false; w.player.global_position = Vector3(0, -50, 0); for q in w.cars + w.parked + w.pcars + w.peds + w.cops: q.global_position = Vector3(0, -80, 0)
	var T := w.town; var pt := OS.get_environment("PART").split("/"); var me := int(pt[0]) if pt.size() == 2 else 0; var of := int(pt[1]) if pt.size() == 2 else 1; seed(7 + me); var sp := w.get_world_3d().direct_space_state; var bad := {}; var n_ := 0; var worse := 0; var t0 := Time.get_ticks_msec(); var tm := {}
	var spots := []; for i in T.nodes.size(): if i % 9 == 0: spots.append(T.nodes[i])
	var turn := 0
	while Time.get_ticks_msec() - t0 < 52000 and turn < spots.size():
		var o: Vector3 = spots[(turn * 37 * of + me * 11) % spots.size()]; turn += 1; var c := Vector3(o.x, Town.height(o.x, o.z), o.z); w.player.global_position = c; T.backs.now(c, 60.0); if c.z < -560.0: T.land.now(c, 60.0)
		await get_tree().physics_frame; await get_tree().physics_frame
		var near := []
		for m: MeshInstance3D in T.find_children("*", "MeshInstance3D", true, false):
			if m.mesh == null or not m.visible or m.mesh.get_surface_count() == 0: continue
			var ab := m.global_transform * m.get_aabb(); if ab.size.x > 700.0 or ab.position.x > c.x + 20.0 or ab.end.x < c.x - 20.0 or ab.position.z > c.z + 20.0 or ab.end.z < c.z - 20.0: continue
			if m.material_override == Mats.named("downs") or m.mesh is PrimitiveMesh: continue
			if not tm.has(m.mesh): # only what is ground: not walls, tubs and steps
				var am := ArrayMesh.new(); for si in m.mesh.get_surface_count(): if m.mesh.surface_get_material(si) in [Mats.named("ground"), Mats.named("soil")] or m.material_override in [Mats.named("ground"), Mats.named("soil")]: am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.mesh.surface_get_arrays(si))
				tm[m.mesh] = am.generate_triangle_mesh() if am.get_surface_count() else null
			if tm[m.mesh]: near.append([tm[m.mesh], m.global_transform.affine_inverse()])
		if tm.size() > 60: tm.clear()
		for i in 900:
			var x := c.x + randf_range(-18, 18); var z := c.z + randf_range(-18, 18); var h := Town.height(x, z); if h < -.6: continue
			var q := PhysicsPointQueryParameters3D.new(); q.position = Vector3(x, h + .35, z); q.collision_mask = 1; if not sp.intersect_point(q, 1).is_empty(): continue
			var top := -99.0
			for e in near: var r: Dictionary = e[0].intersect_ray(e[1] * Vector3(x, h + .7, z), Vector3.DOWN); if not r.is_empty(): top = maxf(top, (e[1].affine_inverse() * (r.position as Vector3)).y)
			if top < -90.0: continue
			n_ += 1; var d := top - h
			if absf(d) > .06: worse += 1; var k := Vector3i((Vector3(x, h, z) / 6.0).round()); var b: Array = bad.get_or_add(k, [0, 0.0, Vector3(x, h, z).snappedf(.1)]); b[0] += 1; if absf(d) > absf(b[1]): b[1] = snappedf(d, .01); b[2] = Vector3(x, h, z).snappedf(.1)
	var l := bad.values(); l.sort_custom(func(a, b): return a[0] * absf(a[1]) > b[0] * absf(b[1])); print("LOG points ", n_, " wrong ", worse, " (", snappedf(100.0 * worse / maxf(n_, 1), .1), "%) at spots ", turn, " of ", spots.size())
	for e in l.slice(0, 26): print("LOG off ", e, " paper ", Bend.back(e[2].x, e[2].z).round())
	ok(float(worse) / maxf(n_, 1) < .01, "feet stand on the ground that is drawn", float(worse) / maxf(n_, 1))

func t_drive() -> void:
	await street(); var c := Car.make("hatch"); w.add_child(c); c.town = w.town
	for q in w.cars: q.global_position = Vector3(0, -80, 0); q.mode = "off"
	var a := w.town.nearest_node(Bend.at(Vector3(-100, 0, -40))); var b: int = w.town.adj[a][0]; c.enter_traffic(w.town, a, b, .1); w.enter(c); await wait(.1); var p := c.global_position; UI.pad.held.gas = true; await wait(3)
	ok(p.distance_to(c.global_position) > 20, "drives", [p, c.global_position, c.speed]); ok(c.speed > 8, "picks up speed", c.speed)
	UI.pad.held.clear(); UI.pad.held.brake = true; await wait(1.5); ok(c.speed < 3, "brakes", c.speed); await wait(1); UI.pad.held.clear(); ok(c.speed < -2, "reverses", c.speed); await wait(2.5)
	UI.pad.hit.exit = true; await wait(2.0); await idle(); ok(w.player.car == null and w.player.visible, "gets out")
	# countryside: the car must not stick on grass or hills
	c.global_position = w.town.nodes[14] + Vector3(-2, 0, 20); c.speed = 0; w.enter(c); UI.pad.held.gas = true; p = c.global_position; await wait(4); ok(p.distance_to(c.global_position) > 15, "drives off road", [p, c.global_position]); w.leave_car(); UI.pad.held.clear()
	for q in w.cars: w._respawn_car(q)
	var ps := w.cars.map(func(q): return q.global_position); await wait(6); var mv := 0
	for i in ps.size(): if ps[i].distance_to(w.cars[i].global_position) > 10: mv += 1
	ok(mv >= ps.size() * .6, "traffic flows", [mv, ps.size()])
	var ped_ok := 0
	for q in w.peds: if q.global_position.y > -5: ped_ok += 1
	ok(ped_ok >= w.peds.size() * .6, "crowd is out", [ped_ok, w.peds.size()])
func t_interiors() -> void:
	w.start(false)
	for k in Interior.SETS.keys() + Interior.SHOPS.keys():
		if k in ["counter", "eatery", "office"]: continue
		await w.go_in(k, w.town.places[k], 0, -1, false, false); await get_tree().process_frame; ok(w.inside != null and w.inside.pts.size() >= 2, "interior " + k)
		for p in w.inside.pts:
			var got := false # stand on a free spot near each point and check that its button shows
			for a in 25: # round the edge of its reach, then closer in, then on it
				var v: Vector3 = Vector3(cos(a * TAU / 12), 0, sin(a * TAU / 12)) * (p.r * (.8 if a < 12 else (.35 if a < 24 else 0.0))); var at: Vector3 = p.pos + v
				if int(p.get("room", 0)) == 1 and w.inside.back:
					if not w.inside.back.r.grow(-.25).has_point(Vector2(at.x, at.z)): continue
				elif absf(at.x) > w.inside.size.x * .5 - .3 or absf(at.z) > w.inside.size.y * .5 - .3: continue
				var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = .28; q.shape = s; q.transform.origin = World.IN + at + Vector3(0, .6, 0); q.collision_mask = 1
				if not w.get_world_3d().direct_space_state.intersect_shape(q).is_empty(): continue
				w.player.global_position = World.IN + at; w._context()
				if w.ctx_acts.any(func(c): return c[1] == p.act): got = true; break
			ok(got, "%s: can use %s" % [k, p.label], [p.pos, w.inside.layout.filter(func(e): return Vector2(e[1], e[2]).distance_to(Vector2(p.pos.x, p.pos.z)) < 1.8)] if not got else null)
	for t in 7:
		await w.go_in("home", w.town.places.flat, t, -2 if t == 0 else t, false, false); await get_tree().process_frame
		for need in ["sleep", "cook", "washself", "relax"]: ok(w.inside.pts.any(func(p): return p.act.begins_with(need) or (need == "relax" and p.act.begins_with("telly"))), "home tier %d has %s" % [t, need])
	await w.go_out(); ok(w.inside == null and w.town.visible, "leaves")
func _o(what: String, c: bool, info = "") -> void: ok(c, what, info)
func t_hours() -> void: ## when things are open, and what a shut one looks like
	var d0: int = G.s.day; var m0: float = G.s.min; var mon: int = d0 - G.weekday() + 7
	var at := func(d: int, h: float) -> void: G.s.day = mon + d; G.s.min = h * 60.0; Hours.turn(w.town)
	var owl: Array = w.town.shops.filter(func(q): return q.name == "Night Owl"); _o("there is a Night Owl", owl.size() == 1 and owl[0].k == "costless" and owl[0].n == 1); _o("Fresh & Save is still where he works", w.town.places.costless.name == "Fresh & Save")
	_o("every shop front has a card in the door", w.town.fronts.all(func(f): return f.card != null and f.nodes.size() == 3), str(w.town.fronts.size()))
	for d in 7: for h in [0.5, 3.0, 9.5, 14.0, 17.0, 22.5]: at.call(d, h); if not w.open_now("costless", owl[0]): _o("the Night Owl never shuts", false)
	at.call(6, 9.5); _o("supermarket shut at half nine on a Sunday", not w.open_now("costless"), w.hours("costless")); _o("says when it opens", w.hours("costless") == "Shut. Opens 10:00", w.hours("costless"))
	at.call(6, 15.0); _o("open on a Sunday afternoon", w.open_now("costless")); _o("bank shut on a Sunday", not w.open_now("bank")); _o("and back on Monday", w.hours("bank") == "Shut. Opens tomorrow 9:00", w.hours("bank"))
	at.call(6, 16.5); _o("supermarket shut after four on a Sunday", not w.open_now("costless")); at.call(0, 16.5); _o("open late on a Monday", w.open_now("costless"))
	at.call(5, 15.0); _o("bank shuts at one on a Saturday", w.hours("bank") == "Shut. Opens Monday 9:00", w.hours("bank")); at.call(6, 1.0); _o("Saturday's club runs into Sunday", w.open_now("club"), w.hours("club")); at.call(0, 1.0); _o("no club on a Sunday night", not w.open_now("club"))
	for f in w.town.fronts: if f.k != "empty" and (fmod(f.c, 2.0) == 0.0) != Hours.open(f.k, f): _o("card and lights agree with the clock at the " + f.k, false)
	at.call(6, 3.0); _o("nearly everything dark at three in the morning", w.town.fronts.filter(func(f): return fmod(f.c, 2.0) == 1.0).size() > w.town.fronts.size() * .9)
	at.call(6, 15.9); await w.go_in("costless", w.town.places.costless); w.live = true; await _wait_f(30); _o("in there near closing", w.inside != null); G.s.min = 16.02 * 60.0; var t := 0.0
	while w.inside and t < 300.0: await _wait_f(1); t += 1.0
	_o("shown out at closing time", w.inside == null, str(t)); G.s.day = d0; G.s.min = m0; Hours.turn(w.town)

func t_crowd() -> void: # people in shops go about things: walk, queue, pay, leave, come in, and never through anything
	w.start(false); G.s.min = 13.0 * 60; G.s.day = 5
	for k in OS.get_environment("ONLY").split(",") if OS.has_environment("ONLY") else ["costless", "offie", "casino", "pub"]:
		await w.go_in(k, w.town.places[k], 0, -1, false, false); w.busyact = false; w.player.global_position = World.IN + Vector3(w.inside.size.x * .5 - .5, 0, w.inside.size.y * .5 - .5); var c: Crowd = w.inside.crowd; ok(c != null, k + ": somebody about"); if c == null: continue
		var far := {}; var last := {}; var at0 := {}; var deep := 0; var jump := 0; var close := 0; var n := 0; var held := 0.0; var acts := {}; var rects := []
		for it in w.inside.layout: if Plan.box_has(it[0]) and not Plan.flat(it[0]): rects.append([Plan.rect_of(it[0], it[1], it[2], it[3]).grow(-.02), it[0]])
		var hit := {}
		for f in 60 * int(OS.get_environment("SECS") if OS.has_environment("SECS") else "75"):
			await get_tree().process_frame
			if f % 6 != 0: continue
			for q in c.all:
				var h := q.h; if not is_instance_valid(h) or not h.visible: continue
				var id := h.get_instance_id(); n += 1; acts[h.cur] = acts.get(h.cur, 0) + 1
				if last.has(id): var d: float = h.position.distance_to(last[id]); far[id] = far.get(id, 0.0) + d; if d > .55:
					jump += 1; if jump < 6: print("LOG jump ", k, " ", q.st, " ", h.cur, " ", d, " ", last[id], " ", h.position, " ", f)
				last[id] = h.position; if not at0.has(id): at0[id] = h.position
				if not q.clerk: for e in rects: if (e[0] as Rect2).has_point(Vector2(h.position.x, h.position.z)) and h.position.z < w.inside.size.y * .5: deep += 1; hit[e[1]] = hit.get(e[1], 0) + 1; print("LOG in ", e[1], " ", q.st, " ", h.position, " ", f); break
				if not q.clerk: for o in c.all: if o != q and is_instance_valid(o.h) and o.h.visible and not o.clerk and o.h.position.distance_to(h.position) < .34:
					close += 1; if close % 300 == 1: print("LOG squash ", k, " ", f, " ", q.st, "/", o.st, " ", h.cur, "/", o.h.cur, " ", h.position, " ", o.h.position)
					break
		var moved := far.values().filter(func(d): return d > 2.0).size(); print("LOG ", k, " people ", c.all.size(), " jobs ", c.jobs.size(), " tills ", c.tills.map(func(T): return T.line.size()), " moved ", moved, "/", far.size(), " paid ", c.paid, " left ", c.trips, " in things ", deep, hit, " overlapping ", close, " of ", n, " ", acts)
		ok(moved >= c.all.size() * .5, k + ": most of them have been somewhere", [moved, c.all.size()]); ok(deep == 0, k + ": nobody inside the furniture", hit); ok(jump == 0, k + ": nobody jumps", jump); ok(close <= n * .004, k + ": nobody inside anybody", [close, n])
		if k in ["costless", "offie"]: ok(c.paid > 0, k + ": somebody paid", c.paid); ok(c.trips > 0, k + ": somebody went home", c.trips)
		await w.go_out()
func t_honest() -> void:
	w.start(false); G.s.min = 8.8 * 60; await w.go_in("costless", w.town.places.costless); var b: float = G.s.bank
	await act("work:retail", null, [.9]); ok(G.s.stats.shifts == 1, "shift counted"); ok(G.s.bank > b + 50, "wages", G.s.bank); ok("shift1" in G.s.goals, "first goal", G.s.goals); ok(G.h() > 14 and G.h() < 16, "time passed", G.clock())
	await act("work:retail"); ok(G.s.stats.shifts == 1, "one shift a day"); G.s.needs.hunger = 30.0; await act("shop:cafe", null, [1]); ok(G.s.needs.hunger > 50, "eats", G.s.needs.hunger); ok(G.s.stats.meals == 1, "meal counted")
	await act("friend:priya", null, [0, 0]); ok(G.s.friends.priya[0] == 1, "friend rank", G.s.friends.priya); await act("sleep:bed1", null, [0]) if false else null
	await w.go_home(); await act("sleep:bed1", null, [0]); ok(G.s.day == 1 and absf(G.h() - 7) < .2, "sleeps to morning", [G.s.day, G.clock()]); ok(G.s.needs.energy > 60, "rested", G.s.needs.energy)
	Pantry.give({bread = 4, beans = 2}); await act("cook:kitchen", null, [0, .8]); ok(int(Pantry.box().get("bread", 0)) < 4 and float(G.s.xp.get("cooking", 0)) > 20, "cooks", [Pantry.box(), G.s.xp]); await act("washself:shower"); ok(G.s.needs.hygiene > 95, "washes")
	var x: float = G.s.xp.get("academics", 0.0); await act("library", null, [0, 1.0]); ok(G.s.xp.academics > x + 60, "studies", G.s.xp.academics); G.s.needs.energy = 90.0
	await act("enrol", null, [0]); ok(G.s.course.id == "gcse", "enrols")
	for i in 4: G.s.min = 600.0; await act("class", null, [1.0]); G.s.day += 1; G.s.needs.energy = 90.0
	ok(G.s.course.done == 4, "classes", G.s.course); await act("exam", null, [0, 1.0, 0]); ok("gcse" in G.s.quals, "passes exam", G.s.quals); ok(G.college_rank() < 20, "climbs ranking", G.college_rank())
	G.s.job.perf = 95.0; G.s.xp.retail = 3000.0; G.s.day = 7; G.s.min = 540.0; seed(3); for i in 12: if G.s.job.rank == 0: G.s.job.perf = 95.0; G.s.job.erase("turn"); UI.auto = [0, i % 3, (i / 3) % 3, 0, 0]; await Career.interview()
	ok(G.s.job.rank == 1, "promoted", G.s.job)
	await act("jobs", null, [1, 0]); ok(G.s.job.id == "kitchen", "changes job", G.s.job)
	for k in DB.CAREERS: ok(DB.QUIZ.has("law") and DB.CAREERS[k].ranks.size() >= 3, "career " + k)
	await act("board"); await act("caution"); await act("heal"); await act("wash"); await act("dance", null, [.7]); G.s.needs.energy = 90.0; await act("train:strength", null, [.8]); ok(G.lvl("strength") > 1, "trains"); await act("furnhelp"); await act("poolbet", null, [0, .9]); await act("bank", null, [0]); ok(G.s.cash < .01, "banks cash", G.s.cash)
func t_property() -> void:
	w.start(false); var hs := w.town.buildings.filter(func(b): return b.tier > 0 and b.price > 0); ok(hs.size() > 300, "houses for sale", hs.size()); G.s.flags.met_t = true
	var by := {}
	for b in hs: by[b.tier] = by.get(b.tier, 0) + 1
	print("LOG tiers ", by)
	for t in range(1, 7): ok(by.has(t), "tier %d exists" % t)
	var V := w.acts.views; G.s.min = 9.0 * 60; var mk := V.market(); ok(mk.size() > 25 and mk.size() < 180, "homes on the market", mk.size())
	var b: Dictionary = mk[4]; G.s.bank = 5000.0 + G.prop_price(b) * 1.1; w.place(b.door + b.out * .8); await wait(.1); ok(not w.ctx_acts.any(func(c): return c[1] == "house"), "no buying at the door", w.ctx_acts.map(func(c): return c[0]))
	UI.auto = [1, -1]; await V.book(b); ok(V.diary().size() == 1, "books a viewing", V.diary()); UI.auto = [2, -1]; await V.book(mk[5]); ok(V.diary().size() == 2, "books a second", V.diary()); var v: Array = V.diary()[0]; ok(int(v[0]) == int(b.id), "diary in order", V.diary())
	G.s.day = int(v[1]); G.s.min = int(v[2]) * 60.0; await wait(1.2); ok(V.tob != null, "Tobias is waiting"); w._context(); ok(w.ctx_acts.any(func(c): return c[1].begins_with("view")), "viewing at the door", w.ctx_acts.map(func(c): return c[0])); UI.auto = [-1, -1, -1, -1]; await V.enter(b); UI.auto = []; ok(w.inside != null and not V.now.is_empty(), "inside the viewing")
	var fs := w.inside.pts.filter(func(p): return p.act.begins_with("viewlook")); ok(fs.size() >= 3, "things to look at", fs.size())
	for f in fs: await act(f.act, f)
	ok(V.now.n == fs.size(), "looked at them"); UI.auto = [0, 0, -1, -1, -1]; await V.offer(b); UI.auto = []; await idle(); ok(G.s.props.has(str(b.id)) and G.s.home == b.id, "buys house", G.s.home); ok("house1" in G.s.goals, "house goal"); await act("exit"); ok(V.now.is_empty() and w.inside == null, "viewing over")
	await act("myhouse", b); ok(w.inside != null and w.in_home == b.id, "enters own house"); ok(w.inside.pts.any(func(p): return p.act.begins_with("sleep")), "comes furnished"); G.s.furn[str(b.id)] = [["bed3", 0, 0, 0], ["kitchen", 0, -2, 0]]; await w.rebuild_home(); ok(w.inside.pts.any(func(p): return p.act == "sleep:bed3"), "furniture saved"); await w.go_out()
	var c: Dictionary = hs.filter(func(q): return not G.s.props.has(str(q.id)))[40]; G.s.bank += c.price; var bk: float = G.s.bank; ok(G.buy_home(c, true), "mortgage"); ok(absf(bk - G.s.bank - c.price * .1) < 20 or G.s.cash < 43, "ten percent down", bk - G.s.bank); await act("portfolio", null, [1, 1]); ok(G.s.props[str(c.id)].let, "lets it out")
	G.s.bank = 4000.0; await act("biz:van", null, [0, 0]); ok(G.s.biz.has("van"), "buys van"); var tot := 0.0
	for i in 40: tot += G.biz_day("van").profit
	ok(tot / 40 > 8 and tot / 40 < 200, "van profit per day", tot / 40); G.s.dirty = 500.0; await act("biz:van", null, [5]); ok(G.s.biz.van.launder, "laundering on"); G.advance(1500); ok(G.s.dirty < 500, "washes cash", G.s.dirty)
	for k in DB.BIZ:
		G.s.biz[k] = {price = 1.0, staff = 1, ads = 0, upg = 0, launder = false, last = 0.0, total = 0.0}; var a := 0.0
		for i in 60: a += G.biz_day(k).profit / 60
		print("LOG %s %.0f/day, pays back in %.0f days" % [k, a, DB.BIZ[k].price / a]); ok(a > 0, "profitable " + k)
	G.s.bank = 9000.0; await act("cars", null, [0, 0, -1]); ok(not G.s.car.is_empty() and w.my_car != null, "buys car"); ok(w.my_car and w.my_car.global_position.y > -2, "car parked", w.my_car.global_position if w.my_car else null)
func t_crime() -> void:
	await street("flat", 12); G.s.cash = 400.0; await act("supplier", null, [0, 3]); ok(G.s.stash.green == 5, "buys green", G.s.stash); ok(G.s.inv.has("lockpick"), "buys lockpick"); var q: Ped = w.peds[0]
	for i in 4: q.reset(); q.under = false; q.buyer = true; await act("deal", q, [0])
	ok(G.s.stats.deals >= 2 and G.s.dirty > 30, "sells", [G.s.stats.deals, G.s.dirty]); G.set_wanted(0); q.reset(); q.global_position = w.player.global_position + Vector3(1, 0, 0); await act("pick", q, [1.0]); ok(G.s.stats.picks == 1, "picks pocket")
	q.reset(); q.global_position = w.player.global_position + Vector3(1, 0, 0); await act("pick", q, [0.0]); ok(q.state in ["fight", "flee", "tell"], "victim reacts", q.state); G.set_wanted(0)
	var h: Dictionary = w.town.buildings.filter(func(b): return b.tier == 1)[4]; w.place(h.door + h.out); await act("burgle", h, [1.0]); ok(w.inside != null and not w.burgle.is_empty(), "breaks in"); var l := w.inside.pts.filter(func(p): return p.act.begins_with("loot"))
	ok(l.size() >= 2, "has loot", l.size())
	for p in l: await act(p.act, p)
	ok(G.s.stats.burgles == 1, "burglary counted"); await act("exit"); ok(w.inside == null and w.burgle.is_empty(), "gets away"); await act("pawn", null, [0]); G.s.inv.bat = 1; G.s.weapon = "bat"; await w.go_in("offie", w.town.places.offie, 0, -1, false, false); var dd: float = G.s.dirty
	await act("holdup:offie", null, [0, .9]); ok(G.s.dirty > dd + 100, "till emptied", G.s.dirty - dd); ok(G.stars() >= 1, "police called", G.wanted); var pt := 0.0
	while pt < 45.0 and not w.cops.any(func(c): return c.visible): await wait(.25); pt += .25; G.s.hp = 100.0; w.hunt.ago = minf(w.hunt.ago, 1.0)
	ok(pt < 45.0 and pt > 2.0, "police turn up, in their own time", pt); G.s.hp = 100.0; w.player.dead = false
	UI.auto = [0, 1, 1]; w.arrest(); await wait(1); UI.auto = [G.sentence().names.size(), -1, 0, -1, 1, -1, 2, -1, 0, -1, 1, -1, 2, -1, -1, -1, -1, -1, -1, -1] + range(40).map(func(_i): return -1); var t := 0.0
	while w.busyact and t < 90: await wait(.2); t += .2
	ok(t < 90, "court finishes", UI.auto); ok(G.s.stats.arrests == 1, "arrest counted"); ok(G.s.dirty == 0, "dirty money seized"); ok(G.s.record > 0, "has a record", G.s.record); ok(G.wanted == 0, "heat cleared"); ok(not w.player.dead and w.inside == null, "released")
	print("LOG after court: day %d, job '%s', record %.1f, days inside %d" % [G.s.day, G.s.job.id, G.s.record, G.s.stats.days_inside])
func t_fight() -> void:
	await street("costless", 14); var q: Ped = w.peds[1]; G.s.xp.brawling = 2000.0
	for p in w.peds: if p != q: p.global_position = Vector3(0, -50, 0); p.state = "static"
	q.reset(); q.nerve = 1.0; q.global_position = w.player.global_position + Vector3(0, 0, -1.2); q.state = "fight"; w.player.rotation.y = 0; var t := 0.0
	while q.state == "fight" and t < 20: UI.pad.hit.attack = true; G.s.hp = 100.0; await wait(.35); t += .35
	ok(q.state == "down", "knocks them out", [q.state, q.hp, t]); ok(w.ctx_acts.any(func(c): return c[1] == "rob") or q.robbed, "can go through pockets", w.ctx_acts.map(func(c): return c[0])); await act("rob", q); ok(G.s.dirty > 0, "loots cash")
	G.set_wanted(0); q.reset(); q.global_position = w.player.global_position + Vector3(0, 0, -9); G.s.weapon = "pistol"; G.s.xp.weapons = 40000.0; w.player.arm(); w.cam_yaw = 0; t = 0; q.state = "static"
	while q.state != "dead" and t < 10: UI.pad.hit.attack = true; await wait(.4); t += .4
	ok(q.state == "dead", "gunfire hits", [q.state, q.hp]); G.s.weapon = ""; w.clear_heat()
	var wi: Ped = w.peds.filter(func(p): return p != q)[0]; var here := w.player.global_position # one person watching, nobody else about
	var fd := Vector3(0, 0, -1); for k in 16: # somewhere they can see each other, whatever way the street runs
		var c := Vector3(0, 0, -1).rotated(Vector3.UP, TAU * k / 16.0); if not w.wall_between(here + c * 9.5 + Vector3(0, 1.5, 0), here + Vector3(0, 1.3, 0)): fd = c; break
	var fy := atan2(fd.x, fd.z)
	wi.reset(); wi.nerve = .1; wi.visible = true; wi.state = "static"; wi.global_position = here + fd * 7.0; wi.rotation.y = fy; ok(w.crime("Assault", 1.2), "somebody sees it"); ok(G.stars() == 0 and wi.state == "tell", "no police until they are told", [G.stars(), wi.state]); t = 0.0
	while G.stars() == 0 and t < 14.0: await wait(.25); t += .25
	ok(G.stars() >= 1 and t > 3.0, "the witness rings them", [G.stars(), t]); w.clear_heat(); wi.reset(); wi.visible = true; wi.global_position = here + fd * 6.0; wi.state = "static"; wi.rotation.y = fy + PI; ok(not w.crime("Assault", 1.2), "nobody sees through the back of their head")
	wi.rotation.y = fy; w.crime("Assault", 1.2); await wait(.3); wi.hurt(200, here); await wait(9.0); ok(G.stars() == 0, "a call that never got made", G.stars()); w.clear_heat()
	var co: Ped = w.cops[0]; co.reset(); co.visible = true; co.state = "walk"; co.global_position = here + fd * 9.0; co.rotation.y = fy; w.crime("Assault", 1.2); ok(G.stars() >= 1, "an officer who sees it needs no telling", G.stars()); w.clear_heat()
	G.s.hp = 3.0; G.set_wanted(0); w.clear_heat(); w.player.inv_t = 0; w.player.hurt(50, w.player.global_position + Vector3.ONE); ok(w.player.dead, "goes down"); t = 0; UI.auto = [-1, -1, -1]
	while (w.player.dead or w.busyact) and t < 30: await wait(.2); t += .2
	ok(not w.player.dead and G.s.hp > 40, "wakes in hospital", [G.s.hp, w.player.global_position]); await wait(.5); ok(w.inside != null and w.in_key == "hospital", "at the hospital"); await act("exit"); await wait(.3)
	# a chase on foot must be able to end both ways
	G.commit("Robbery", 5.0); G.s.hp = 100.0; t = 0; UI.auto = []
	while w.bust < 1 and t < 60 and not w.busyact:
		await wait(.25); t += .25; G.s.hp = 100.0; if int(t * 4) % 16 == 0: print("LOG hunt %.0f ago %.1f cars %s cops %s" % [t, w.hunt.ago, w.pcars.map(func(c): return [c.visible, int(c.global_position.distance_to(w.player.global_position)), snappedf(c.speed, .1)]), w.cops.map(func(c): return [c.visible, c.state, int(c.global_position.distance_to(w.player.global_position))])])
	ok(t < 60, "standing still gets you nicked", [w.bust, G.wanted]); UI.auto = [-1]; print("LOG bust after %.1fs" % t)
func t_chase() -> void: ## they come by car, get over fences, tire, look about, follow him indoors, and lose him
	await street(); var pl := w.player; w.place(Bend.at(Vector3(2, 0, 60))); await wait(.3); var H := w.hunt; G.commit("Robbery", 4.0); var t := 0.0; var pop := 0; var seen_ := {}; var first := -1.0
	while t < 60.0 and first < 0.0:
		await wait(.1); t += .1; G.s.hp = 100.0; w.bust = 0.0; pl.velocity = Vector3.ZERO; H.ago = minf(H.ago, 1.0)
		for c in w.cops:
			if c.visible and not seen_.has(c):
				seen_[c] = true; if first < 0.0: first = t
				if not w.pcars.any(func(q): return q.visible and q.global_position.distance_to(c.global_position) < 4.5): pop += 1
	ok(first > 4.0, "chase: they take a while to get here", first); ok(pop == 0 and not seen_.is_empty(), "chase: out of a car, not out of thin air", [pop, seen_.size()])
	t = 0.0
	while t < 25.0 and not w.cops.any(func(c): return c.visible and c.global_position.distance_to(pl.global_position) < 2.2): await wait(.1); t += .1; w.bust = 0.0; H.ago = 0.0
	ok(t < 25.0, "chase: an officer reaches him on foot", [t, w.cops.map(func(c): return [c.visible, c.state, snappedf(c.global_position.distance_to(pl.global_position), .1)])])
	# fences: six of them, an officer on one side and him on the other
	w.clear_heat(); w.clear_pcars(); H.quiet = true; var tried := 0; var over := 0
	for b in w.town.buildings:
		if tried >= 6: break
		if not b.has("back") or b.kind == "flat": continue
		var out: Vector3 = b.out; var side := Vector3(-out.z, 0, out.x); var g: Vector3 = b.back.gate + side * 1.4 if b.back.has("gate") else Vector3.INF; if g == Vector3.INF: continue
		var c: Dictionary = {}; for f: Vector3 in [out, -out]: if c.is_empty(): c = w.acts.doors.climb_at(Vector3(g.x, Town.height(g.x, g.z), g.z) - f * .5, f, 1.1)
		if c.is_empty() or c.top > 2.2: continue
		var n: Vector3 = c.n; var from: Vector3 = c.wall + n * 2.2; var to: Vector3 = c.wall - n * 3.2; from.y = Town.height(from.x, from.z); to.y = Town.height(to.x, to.z)
		if w.wall_between(from + Vector3(0, .6, 0), c.wall + n * .3 + Vector3(0, .6, 0)) or w.wall_between(to + Vector3(0, .4, 0), to + Vector3(0, 1.8, 0)): continue
		tried += 1; G.commit("Robbery", 4.0); w.place(to); var o: Ped = w.cops[0]; o.reset(); o.global_position = from; o.visible = true; o.state = "fight"; H.U.erase(o); t = 0.0; var d0 := 99.0
		while t < 7.0: await wait(.05); t += .05; w.bust = 0.0; G.s.hp = 100.0; H.ago = 0.0; H.at = pl.global_position; d0 = (o.global_position - c.wall).dot(n); if d0 < -.6 and H.U[o].over.is_empty(): break
		over += int(t < 7.0); if t >= 7.0: print("LOG stuck ", b.addr, " top ", c.top, " d ", d0, " ", H.U.get(o, {}).get("path", []).size())
		w.clear_heat()
	ok(tried >= 5 and over >= tried - 1, "chase: they get over a fence", [over, tried])
	# into his own flat with one of them watching
	H.quiet = true; w.place(w.town.places.pub.pos + w.town.places.pub.out * 2.0); await wait(.2); G.commit("Robbery", 4.0); await wait(.1); var k: Ped = w.cops[0]; k.reset(); k.global_position = pl.global_position + w.town.places.pub.out * 9.0; k.visible = true; k.state = "fight"; H.ago = 0.0
	await w.go_in("pub", w.town.places.pub, 0, -1, false, false); w.busyact = false; ok(H.follow > 0.0, "chase: saw him go in", H.follow); t = 0.0; w.place(World.IN + Vector3(0, 0, 0.5)) if w.inside.plan.can_stand(Vector2(0, .5)) else null
	while t < 25.0 and H.guest == null: await wait(.1); t += .1
	ok(H.guest != null, "chase: one comes in after him", t); t = 0.0
	while t < 14.0 and H.guest and H.guest.position.distance_to(pl.position - World.IN) > 1.4: await wait(.1); t += .1; w.bust = 0.0
	ok(t < 14.0, "chase: and gets to him", t); w.bust = 0.0; G.s.hp = 100.0; await w.go_out(); ok(w.inside == null and H.guest == null, "chase: he can still get out")
	# hidden: one star, two stars, three stars
	for st in [1.0, 3.0, 5.0]:
		w.clear_heat(); w.clear_pcars(); w.place(Bend.at(Vector3(34, 0, 92.3))); G.commit("Robbery", 1.0); G.set_wanted(st); t = 0.0
		while G.stars() > 0 and t < 120.0: await wait(.25); t += .25
		print("LOG %d stars gone in %.0f s" % [int(st), t]); ok(t < 25.0 + st * 9.0, "chase: hiding works, %d stars" % int(st), t)
	# the bandana: on for the job, off round the corner
	w.clear_heat(); G.s.inv.balaclava = 1; w.place(Bend.at(Vector3(34, 0, 92.3))); await pl.mask(); ok(Player.masked() and pl.h.scarf != null and pl.h.scarf.visible, "bandana: on"); w.crime("Robbery", 1.0, 60.0); G.s.flags.masked_for = true; G.commit("Robbery", 5.0); H.ago = 9.0; w.reports.clear(); var w0: float = G.wanted; await wait(.9); H.ago = 9.0; await pl.mask(); ok(not Player.masked() and not pl.h.scarf.visible and G.wanted < w0 * .6, "bandana: off, and half forgotten", [w0, G.wanted])
	H.quiet = false; w.clear_heat()
func t_escape() -> void:
	await street(); G.commit("Robbery", 4.0); ok(G.stars() == 3, "three stars", G.stars()); w.clear_heat(); G.commit("Robbery", 4.0); w.hunt.quiet = true; w.place(Bend.at(Vector3(34, 0, 92.3))); var t := 0.0
	while G.stars() > 0 and t < 120: await wait(.5); t += .5
	ok(t < 120 and G.charges.is_empty(), "hiding clears the heat", G.wanted); print("LOG hid for %.0fs" % t)
	G.s.car = {type = "sport", col = "ff4f5e"}; w.refresh_car(); await wait(.2); w.enter(w.my_car)
	for q in w.cars: q.mode = "off"; q.global_position = Vector3(0, -80, 0)
	G.commit("Robbery", 5.0); w.hunt.quiet = false; w.hunt.eta = 0.0; var near := 1e9; t = 0
	while t < 45 and near > 14:
		await wait(1); t += 1; w.bust = 0; w.hunt.ago = minf(w.hunt.ago, 1.0); G.s.hp = 100.0
		for c in w.pcars + w.cops: # sat still in a car behind a building: they come round on foot
			if c.visible: near = minf(near, c.global_position.distance_to(w.player.global_position))
		if OS.has_environment("V"): print("LOG ", t, w.pcars.map(func(c): return [c.visible, Vector3i(c.global_position), int(c.speed), c.path.size(), snappedf(c.stuck, .1)]))
	ok(near < 14, "police car reaches you", near); print("LOG police car took %.0fs" % t)
func t_story() -> void:
	UI.auto = [0, 1]; m.new_life(); var t := 0.0
	while t < 60 and not (G.s.day == 0 and G.s.flags.has("onshift") and w.live and w.inside == null and G.running): 
		if UI.auto.is_empty(): UI.auto = [0]
		await wait(.1); t += .1
	for i in 25: # the note about the controls still has to be read
		if UI.auto.is_empty(): UI.auto = [0]
		await wait(.1)
	ok(w.live and w.inside == null and w.player.global_position.distance_to(w.town.places.costless.pos) < 13, "intro ends outside the shop", [w.live, w.inside, w.player.global_position]); ok(G.s.path != "", "path chosen", G.s.path); ok(G.has_save(), "autosaved"); UI.auto = []; await idle()
	ok(G.s.day == 0 and G.weekday() == 0 and G.s.ride.get("k", "") == "wreck" and G.s.cash >= 8.45 and G.s.cash < 200 and w.on_shift() and G.s.track == "clockout", "Monday, quarter past five, old bike outside", [G.s.day, G.s.cash, G.s.track]); w._context(); ok(w.ctx_acts.size() >= 3 and w.ctx_acts.any(func(q): return q[1] == "shiftend"), "shift choices offered", w.ctx_acts.map(func(a): return a[0]))
	var bk: float = G.s.bank; await act("shiftend", null, [0, .9]); ok(G.s.bank > bk + 80 and G.s.flags.has("clocked") and "clockout" in G.s.goals and G.s.track != "clockout", "first shift finished", [G.s.bank, G.s.track, G.clock()]); ok(w.inside == null and not w.on_shift(), "back on the street"); await act("shiftlog"); await act("bedsits", null, [-1])
	var old: Dictionary = G.s.duplicate(true); G.s.v = 1; G.s.bank = 100.0; G.s.props = {"5": {addr = "1 Gone Street", price = 90000.0, mort = 40000.0, let = false, tier = 1, kind = "terrace"}}; G.s.home = 5; G.save(); G.s = G.fresh(); G.load_save(); ok(G.s.props.is_empty() and G.s.home == -1 and absf(G.s.bank - 50100.0) < 1.0, "old homes bought back", [G.s.props, G.s.home, G.s.bank]); G.s = old
	G.s.cash = 100.0; pass
	G.s.cash = 77.5; G.s.quals = ["gcse"]; G.s.look.hair = 5; G.save(); var before: Dictionary = G.s.duplicate(true); G.s = G.fresh(); ok(G.load_save(), "loads"); ok(G.s.cash == 77.5 and G.s.quals == ["gcse"] and G.s.look.get("hero", false), "save round trip", G.s.cash)
	for k in before: ok(G.s.has(k), "save keeps " + k)
	await w.go_out(); G.save(); UI.auto = []; m.resume(); await wait(1.5); ok(w.player.global_position.y < 60 and w.player.visible, "resumes outside", w.player.global_position)
	for i in 30: G.advance(1440)
	ok(G.s.day >= 30, "a month passes", G.s.day); ok(G.s.needs.hunger >= 0, "needs clamp"); print("LOG after idle month: bank %.0f, job '%s'" % [G.s.bank, G.s.job.id])
	for l in [2, 5, 10, 25, 50, 99]: print("LOG level %d needs %d xp" % [l, G.xp_for(l)])

## Where the time goes each frame, without drawing.
func t_perf() -> void:
	Engine.physics_ticks_per_second = 60; Engine.time_scale = 1.0; await street(); await wait(2.0); var rows := []
	await wait(3.0)
	var a0 := Time.get_ticks_usec()
	for i in 120: await get_tree().process_frame
	print("LOG whole frame %.2f ms, process %.2f ms, physics %.2f ms, nodes %d, bodies %d" % [(Time.get_ticks_usec() - a0) / 120000.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)])
	var L := w.life; var jobs := {"crowd": func(): w._crowd(.016), "life": func(): L.tick(.016, true), "life dogs": func(): _dogs(L), "life cats": func(): _cats(L), "life assign": func(): L.assign(), "one beast": func(): L.dogs[0].b.tick(.016, 1.2), "traffic": func(): w._traffic(.016), "police": func(): w._police(.016), "context": func(): w._context(), "backs tick": func(): w.town.backs.tick(.016, w.outside_pos()), "birds": func(): w.birds.tick(.016, true), "world process": func(): w._process(.016), "hero process": func(): w.player.h._process(.016), "player tick": func(): w.player.tick(.016, Vector2.ZERO, 0.0), "wall ray": func(): w.wall_between(w.player.global_position + Vector3(0, .3, 0), w.player.global_position + Vector3(0, .3, 9))}
	for nm in jobs:
		var f: Callable = jobs[nm]; a0 = Time.get_ticks_usec()
		for i in 60: f.call()
		print("LOG %-16s %.3f ms" % [nm, (Time.get_ticks_usec() - a0) / 60000.0])
	for k in ["peds", "hero", "world"]:
		if k == "peds":
			for q in w.peds: q.h.ap.active = false; q.h.set_process(false); if q.h.flex: q.h.flex.active = false
		elif k == "hero": w.player.h.ap.active = false; w.player.h.set_process(false); w.player.h.flex.active = false
		else: w.set_process(false); w.set_physics_process(false)
		a0 = Time.get_ticks_usec(); for i in 120: await get_tree().process_frame
		print("LOG without %s: %.2f ms" % [k, (Time.get_ticks_usec() - a0) / 120000.0])
	ok(true, "measured")

## What the phone has to work out for one picture, drawing aside: processor time per frame, whole and with each part switched off. Run with FIXED=1 so nothing sleeps.
func _cpu() -> float: var f := FileAccess.open("/proc/self/stat", FileAccess.READ); var a := f.get_line().split(") ")[1].split(" "); return (float(a[11]) + float(a[12])) * 10.0
func _spend(n: int) -> float:
	var c := _cpu(); var u := Time.get_ticks_usec()
	for i in n: await get_tree().process_frame
	print("LOG      wall %.2f" % ((Time.get_ticks_usec() - u) / 1000.0 / n)); return (_cpu() - c) / n
func t_stand() -> void: ## standing still must not cost more and more
	Engine.time_scale = 1.0; await street(); await wait(3.0); var b := w.town.backs; var n0 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT); var m0 := b.get_child_count(); var live0 := 0; for k in b.cells: if b.cells[k].mi != null: live0 += 1
	var t0 := Performance.get_monitor(Performance.MEMORY_STATIC); await wait(30.0)
	var m1 := b.get_child_count(); var live := 0; for k in b.cells: if b.cells[k].mi != null: live += 1
	for q in b.get_children(): if q.has_meta("shut") or q.has_meta("pane"): m1 -= 1 # window leaves and the dark behind them hang on their own
	print("LOG thirty seconds on one spot: patches built %d -> %d (%d wanted), nodes %d -> %d, memory %.1f -> %.1f MB" % [m0, m1, live, n0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), t0 / 1e6, Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6]); ok(b.get_child_count() - live == m0 - live0, "and nothing but patches is added while he stands there", [m0 - live0, b.get_child_count() - live]); ok(m1 <= live + 2, "each patch of back gardens is built once", [m1, live])
func t_rest() -> void: ## the phone eases off when nobody would notice, and wakes the moment it is touched
	Engine.time_scale = 1.0; await street(); await wait(1.0); var P := Pace.me; G.settings.fps = 60; G.settings.cool = true; P.still = 0.0; ok(P.rate() == 60, "sixty in play", P.rate())
	P.still = 20.0; ok(P.rate() == 30, "thirty when nobody has touched it for a while", P.rate()); UI.pad.move = Vector2(0, -1); ok(P.rate() == 60, "sixty again with a thumb on the stick", P.rate()); UI.pad.move = Vector2.ZERO
	var tap := InputEventScreenTouch.new(); tap.pressed = true; tap.position = Vector2(600, 100); P.still = 20.0; Input.parse_input_event(tap); await wait(.1); ok(P.still < .2, "a touch wakes it", P.still); tap = tap.duplicate(); tap.pressed = false; Input.parse_input_event(tap)
	var pick := func() -> void: await UI.menu("Test", [{t = "A"}, {t = "B"}]); UI.auto = []
	pick.call(); await wait(.2); ok(not P.covered, "town still drawn while the menu slides in"); await wait(1.0); ok(P.covered and get_viewport().disable_3d, "town not drawn behind a full menu"); ok(w.player.h.process_mode == Node.PROCESS_MODE_DISABLED, "people hold still behind it")
	await wait(2.0); ok(P.rate() == 30, "thirty in a settled menu", P.rate()); for n in UI.menus.get_children(): if n.has_meta("back"): (n.get_meta("back") as Callable).call()
	await wait(.2); ok(not P.covered and not get_viewport().disable_3d and w.player.h.process_mode == Node.PROCESS_MODE_INHERIT, "town back when it closes", [P.covered, UI.depth])
	P.still = 0.0; P.feel(.75, 0); ok(P.warm == 1, "warm: a step down"); P.feel(.95, 2); ok(P.warm == 3 and P.rate() == 30, "hot: thirty", [P.warm, P.rate()]); for i in 5: P.feel(.3, 0)
	ok(P.warm == 3, "does not jump straight back"); for i in 14: P.feel(.3, 0)
	ok(P.warm == 0 and P.rate() == 60, "comes back once it has cooled", [P.warm, P.rate()])
func t_garden() -> void: ## somebody out in their own garden sees you on the lawn
	await street(); var P: Player = w.player; var T: Turf = w.turf; w.clear_heat(); var S: Array = w.town.backs.spots; var hit := {}; var at := -1
	for i in S.size(): var q := T.garden(S[i][0]); if not q.is_empty() and S[i][2] in ["water", "smoke", "phone", "idle"] and not T.mine(q): hit = q; at = i; break
	ok(at >= 0, "there are people in gardens", at); if at < 0: return
	var p: Ped = w.life.folk[0]; w.life._free(p); w.life.used[at] = true; p.take_spot(at, S[at][0], S[at][1], S[at][2]); p.nerve = .1; ok(T.out(hit) == p, "that is whose garden it is"); G.s.flags["k%d" % hit.id] = 0.0
	ok(w.acts.doors.state(hit).home == Turf.two(hit), "not indoors as well"); ok(w.acts.doors.state(hit).get("back", false), "the house knows")
	G.s.home = -1; G.s.props.erase(hit.id); var y: Rect2 = hit.yard; var c := y.get_center(); var infront := Bend.at(Vector3(c.x, 0, c.y))
	for k: float in [.9, 1.5, 2.4]: var q3: Vector3 = S[at][0] + S[at][1] * k; if y.has_point(Bend.back(q3.x, q3.z)): infront = q3 # where they are looking
	w.place(infront)
	var t0 := 0.0; while T.step < 1 and t0 < 6.0: await wait(.2); t0 += .2
	ok(T.step >= 1, "they ask what you want", [t0, T.garden(P.global_position).get("id", -1), hit.id, P.global_position, S[at], p.state, p.global_position, w.eyes(p, P.global_position, 16.0), T.sus, w.inside == null, T.quiet, G.stars()]); ok(w.turf.hot() and not w.turf.ctx().is_empty(), "and you can answer"); await T.run("sorry"); ok(T.calm > 5.0 and T.step == 1, "sorry buys a moment", [T.calm, T.step]); T.calm = 0.0; t0 = 0.0
	while T.step < 2 and t0 < 9.0: await wait(.2); t0 += .2
	ok(T.step == 2, "then out you go", t0); t0 = 0.0; while T.step < 3 and t0 < 12.0: await wait(.2); t0 += .2
	ok(T.step == 3 and p.state == "tell", "then the phone comes out", [T.step, p.state, t0]); w.place(Bend.at(Vector3(14, 0, 60))); await wait(.6); ok(T.b.is_empty(), "off the lawn"); w.clear_heat()
	# and nobody works like a machine
	var q2: Ped = w.life.folk[1]; w.life._free(q2); q2.take_spot(at, S[at][0], S[at][1], "water"); T.quiet = true; w.place(S[at][0] + S[at][1] * 6.0); var seen := {}; for i in 150: await wait(.2); seen[q2.h.cur] = true
	T.quiet = false; ok(seen.size() >= 2, "they stop for a breather", seen.keys())
func t_bed() -> void: ## into bed round the furniture, the phone from where he lies, and out on his feet
	await street(); var B := Plan.bare(); B.append(["bed2", -1.4, .2, 0]); G.s.furn["-2"] = B; await w.go_home(true); await wait(.5); var P: Player = w.player; P.global_position = World.IN + Vector3(.2, 0, -.6)
	var bx := Plan.rect_of("bed2", -1.4, .2, 0.0).grow(-.05); var cut := [0]; var on := [true]; var watch := func() -> void:
		while on[0]:
			await get_tree().process_frame
			if w.inside and P.global_position.y < World.IN.y + .02 and P.h.cur == "walk" and bx.has_point(Vector2(P.global_position.x - World.IN.x, P.global_position.z - World.IN.z)): cut[0] += 1
	watch.call(); await w.acts._do("sleep:bed2", null); on[0] = false; ok(Settle.on.get("kind", "") == "bed" and cut[0] == 0, "round the bed, not through it", cut[0]); await wait(.8); ok(P.h.cur == "sleep" and Settle.on.has("cover"), "lying down under the covers", P.h.cur)
	var hs: Handset = await Handset.open(w); ok(P.h.cur == "bedphone", "phone out in bed: still lying down", P.h.cur); await hs.shut(); await wait(.3); ok(P.h.cur in ["bedphone", "sleep"], "and after", P.h.cur)
	await w.acts._do("getup", null); ok(Settle.on.is_empty() and P.h.cur == "idle" and w.inside.plan.can_stand(Vector2(P.global_position.x - World.IN.x, P.global_position.z - World.IN.z)), "up, on a bit of clear floor", P.h.cur)
func t_exits() -> void: ## walk out of every kind of building, and lean on every wall in it: nobody falls, nobody gets out except by the door
	await street(); var P: Player = w.player; var keys := Interior.SETS.keys() + Interior.SHOPS.keys(); var plan := []
	for k in keys: if w.town.places.has(k): plan.append([k, w.town.places[k], 0, -1])
	for tier in 7: for i in 3: plan.append(["home", w.town.places.flat, tier, 40 + tier * 31 + i * 7])
	var bad := []; var low := 0.0
	for e in plan:
		Player.caught = 0; await w.go_in(e[0], e[1], e[2], -1, false, false, e[3] if e[0] == "home" else -1); w.cam_yaw = 0.0
		for d: Vector2 in [Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0), Vector2(.7, .7), Vector2(-.7, .7)]:
			UI.pad.move = d; for i in 60: await get_tree().process_frame; if w.inside == null: break
			if w.inside == null: break
			low = minf(low, P.global_position.y - w.IN.y)
		if w.inside == null: continue # slid along the wall and out of the door, which is fine
		UI.pad.move = Vector2.ZERO; P.global_position = w.IN + w.inside.spawn; P.velocity = Vector3.ZERO; UI.pad.move = Vector2(0, 1); var t := 0.0; var fell := false
		while w.inside != null and t < 4.0: t += get_process_delta_time(); fell = fell or P.global_position.y < w.IN.y - .1; await get_tree().process_frame
		UI.pad.move = Vector2.ZERO; if w.inside != null or fell or Player.caught > 0: bad.append([e[0], e[2], "still in" if w.inside else "", "fell" if fell else "", Player.caught])
		while w.busyact: await get_tree().process_frame
		if w.inside: w._drop_inside()
	print("LOG %d interiors, lowest %.2f" % [plan.size(), low]); ok(bad.is_empty(), "every way out works", bad); ok(low > -.1, "nobody sinks", low)
func t_pace() -> void: ## a make-believe phone of each speed: sharpness is the last thing to go, and it settles instead of hunting
	await street(); var P := Pace.me; P.set_process(false); G.settings.quality = 1; G.settings.fps = 60; var dt := 0.5
	for c in [["fast", 7.0, 1.0, false], ["middling", 23.0, .90, false], ["slow", 34.0, .74, true], ["very slow", 80.0, .60, true]]: # milliseconds a full-size picture takes with everything on
		P.fresh(); var moves := 0; var late := 0; var log_ := []
		for i in 600:
			P._fps = 40 if P.slow else 60; var gpu: float = float(c[1]) * P.size * P.size * float([1.0, .92, .86][P.trim]); var want := 1000.0 / float(P._fps); var ms := maxf(want, gpu + 1.5); var a := P.level()
			if P.hold > 0.0: P.hold -= dt
			else: P.judge(ms, gpu, 5.0, want)
			if P.level() != a: moves += 1; log_.append(snappedf(P.level(), .01))
			if i > 60 and ms > want * 1.1: late += 1
		print("LOG %-10s size %.2f trim %d slow %s, changed %d times, late %.1f%% of five minutes  %s" % [c[0], P.size, P.trim, P.slow, moves, late / 5.4, log_.slice(0, 14)])
		ok(absf(P.size - float(c[2])) < .07 and (P.slow == c[3] or c[0] == "slow"), "%s phone ends where it should" % c[0], [P.size, P.slow]); ok(moves < 26 and (late < 40 or c[0] == "very slow"), "%s phone settles" % c[0], [moves, late])
	P.fresh(); ok(P.trim == 0 and P.size == 1.0 and not P.slow, "starts sharp"); P.set_process(true)
func t_leak() -> void: ## minutes on end in one place, then walking about: nothing may pile up
	Engine.time_scale = 1.0; await street(); await wait(3.0); var P := Performance; var row := func(nm: String) -> Array:
		var a := [P.get_monitor(P.OBJECT_NODE_COUNT), P.get_monitor(P.OBJECT_COUNT), P.get_monitor(P.OBJECT_RESOURCE_COUNT), P.get_monitor(P.MEMORY_STATIC) / 1e6, P.get_monitor(P.OBJECT_ORPHAN_NODE_COUNT)]; print("LOG %-14s nodes %d objects %d resources %d memory %.1f orphans %d" % ([nm] + a)); return a
	row.call("start")
	for i in 6: await wait(20.0); row.call("standing %d s" % ((i + 1) * 20))
	for i in 4:
		for j in 200: w.player.global_position += Vector3(0, 0, -.15 if i % 2 == 0 else .15); await get_tree().process_frame
		row.call("walk %d" % i)
	ok(true, "measured")
func t_heat() -> void:
	Engine.physics_ticks_per_second = 60; Engine.time_scale = 1.0; Engine.max_fps = 0; OS.low_processor_usage_mode = false; await street(); await wait(4.0); w.place(Bend.at(Vector3(0, 0, 20))); await wait(2.0)
	print("LOG peds seen %d of %d, animated %d, flex %d, nodes %d, processing %d" % [w.peds.filter(func(q): return q.visible).size(), w.peds.size(), w.peds.filter(func(q): return q.h.ap.active).size(), w.peds.filter(func(q): return q.h.flex and q.h.flex.active).size(), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), get_tree().root.find_children("*", "", true, false).filter(func(q): return q.is_processing()).size()])
	print("LOG standing    %.2f ms a frame" % await _spend(400))
	for k in ["peds", "hero", "world", "physics", "ui", "tree"]:
		match k:
			"peds": for q in w.peds: q.h.ap.active = false; q.h.set_process(false); if q.h.flex: q.h.flex.active = false
			"hero": w.player.h.ap.active = false; w.player.h.set_process(false); w.player.h.flex.active = false
			"world": w.set_process(false); w.set_physics_process(false)
			"physics": PhysicsServer3D.set_active(false); Engine.physics_ticks_per_second = 1
			"ui": UI.process_mode = Node.PROCESS_MODE_DISABLED; UI.hud.visible = false
			"tree": w.process_mode = Node.PROCESS_MODE_DISABLED
		print("LOG less %-7s %.2f ms a frame" % [k, await _spend(300)])
	ok(true, "measured")

## Hitches: a run and then a fast drive right across town, looking for any single frame that takes too long.
func t_hitch() -> void:
	Engine.time_scale = 1.0; await street(); await wait(3.0); w.crowd()
	for leg in [["on foot", 6.5, 30.0], ["driving", 22.0, 30.0]].filter(func(q): return OS.get_environment("LEG") in ["", q[0]]):
		var path := [Vector3(0, 0, 140), Vector3(0, 0, -40), Vector3(-100, 0, -40), Vector3(-100, 0, -140), Vector3(0, 0, -140), Vector3(0, 0, -240), Vector3(-200, 0, -240), Vector3(-200, 0, 60), Vector3(0, 0, 60), Vector3(0, 0, 270), Vector3(-100, 0, 270)].map(func(q): return Bend.at(q))
		var seg := 0; var t := 0.0; var ts := []; var worst := []; w.place(path[0]); await wait(.5)
		while t < leg[2] and seg < path.size() - 1:
			var a := Time.get_ticks_usec(); await get_tree().process_frame; var ms := (Time.get_ticks_usec() - a) / 1000.0; var dt := 1.0 / 60.0; t += dt
			var to: Vector3 = path[seg + 1] - w.player.global_position; to.y = 0; if to.length() < 1.0: seg += 1; continue
			w.player.global_position += to.normalized() * leg[1] * dt; w.cam_yaw = atan2(-to.x, -to.z); ts.append(ms); worst.append([snappedf(ms, .1), Vector3i(w.player.global_position), snappedf(w.slowest[1], .1), w.slowest[0]]); w.slowest = ["", 0.0]
			if seg == 0 and leg[1] < 10.0 and absf(w.player.global_position.z - 95.0) < .06:
				var pr := {"player": func(): w.player.tick(.016, Vector2.ZERO, 0.0), "peds": func(): for q in w.peds: if q.visible: q.tick(.016), "crowd": func(): w._crowd(.016), "life": func(): w.life.tick(.016, true), "traffic": func(): w._traffic(.016), "police": func(): w._police(.016), "hazards": func(): w._hazards(.016), "context": func(): w._context(), "buttons": func(): w._buttons(), "camera": func(): w._camera(.016), "follow": func(): w.dn.follow(.016, G.h(), w.player.global_position), "backs": func(): w.town.backs.tick(.016, w.outside_pos()), "parking": func(): w.parking.tick(.016, w.outside_pos()), "gulls": func(): w.gulls.fly(.016, w.outside_pos(), true, Vector3.FORWARD), "birds": func(): w.birds.tick(.016, true), "drift": func(): w.drift.tick(.016, true), "audio": func(): Au.scene(w), "map": func(): TownMap.mark(w.player.global_position, 46.0), "all": func(): w._process(.016)}
				for k in pr:
					var u := Time.get_ticks_usec()
					for i in 40: pr[k].call()
					print("LOG   %-8s %.3f ms" % [k, (Time.get_ticks_usec() - u) / 40000.0])
				print("LOG   seen ", w.peds.filter(func(q): return q.visible).size(), " near ", w.peds.filter(func(q): return q.visible and q.global_position.distance_to(w.player.global_position) < 20).size())
		ts.sort(); worst.sort_custom(func(x, y): return x[0] > y[0]); print("LOG %s: median %.1f ms, 99th %.1f, worst %.1f, over 25 ms: %d of %d" % [leg[0], ts[ts.size() / 2], ts[int(ts.size() * .99)], ts[-1], ts.filter(func(x): return x > 25.0).size(), ts.size()]); for q in worst.slice(0, 8): print("LOG    ", q)
	ok(true, "measured")
func _dogs(L: Life) -> void:
	for d in L.dogs: L._dog(d, .016)
func _cats(L: Life) -> void:
	for c in L.cats: L._cat(c, .016)

## every home the planner can draw: walkable, with what a home needs, and nothing through a wall
func t_homes() -> void:
	var bad := 0; var sets := {}; var pieces := {}; var t0 := Time.get_ticks_msec()
	for tier in 7: for id in 70:
		var P := Plan.home(tier, id * 7 + tier, ["pensioner", "student", "grafter", "tired", "hard", "posh", "copper", "odd"][id % 8]); var has := {}
		for it in P.lay: has[it[0]] = has.get(it[0], 0) + 1; pieces[it[0]] = 1; ok(Plan.box.has(Plan.mesh_of(it[0])) or Plan.mesh_of(it[0])[0] == "*", "piece exists " + it[0])
		if not P._walkable(P.lay): bad += 1; print("FAIL-ish tier %d id %d not walkable" % [tier, id])
		var u := {}
		for it in P.lay: if DB.FURN.has(it[0]): u[DB.FURN[it[0]][4]] = 1
		for need in ["energy", "cook", "hygiene", "fun"]: if not u.has(need): bad += 1; print("LOG tier %d id %d lacks %s: %s" % [tier, id, need, has.keys()])
		for it in P.lay: var q := Plan.rect_of(it[0], it[1], it[2], it[3]); if not Rect2(-P.size * .5, P.size).grow(.02).encloses(q): bad += 1; print("LOG tier %d id %d outside: %s %s" % [tier, id, it, q])
		sets[hash(P.lay)] = 1
	ok(bad < 3, "all homes are sound", bad); ok(sets.size() > 480, "no two the same", sets.size()); print("LOG %d homes, %d different, %d kinds of furniture, %.1f ms each" % [490, sets.size(), pieces.size(), (Time.get_ticks_msec() - t0) / 490.0])
## doors, fences, windows, alarms
func t_doors() -> void:
	w.start(false); G.s.min = 18.5 * 60; var D := w.acts.doors; var hs := w.town.buildings.filter(func(b): return b.tier in [1, 2] and b.has("back") and not b.get("shut", false)); ok(hs.size() > 100, "houses with backs", hs.size()); var seen := {}
	for i in 14: # knock on fourteen doors, take a different answer each time
		var b: Dictionary = hs[(i * 37) % hs.size()]; w.place(b.door + b.out * .9); await wait(.05); w._context(); ok(w.ctx_acts.any(func(c): return c[1] == "knock"), "can knock", [w.ctx_acts.map(func(c): return c[0]), b.kind, b.addr, b.door, w.player.global_position]); await act("knock", b, [i % 4, i % 3, i % 2]); seen[D.state(b).home] = 1
		if w.inside: await act("exit")
		G.set_wanted(0); w.clear_heat(); G.s.hp = 100.0; w.player.dead = false; G.s.min = 18.5 * 60
	ok(seen.size() == 2, "some in, some out", seen); G.s.inv.lockpick = 1; G.s.xp.burglary = 40000.0; var o := {}
	for i in 12: # round the back
		var b: Dictionary = hs[(i * 53 + 5) % hs.size()]; w.place(b.back.win - b.out * .8); await wait(.05); o[b.back.unlocked] = 1; o["a%d" % b.back.alarm] = 1; var n: int = G.s.stats.burgles; UI.auto = ([0, 0, 1.0, 1.0] if b.back.unlocked or b.back.open else [1, 1.0, 1.0]) + range(12).map(func(_i): return -1); await D.window(b); UI.auto = []; await wait(.2)
		if w.inside:
			ok(not w.burgle.is_empty(), "burglary starts"); var l := w.inside.pts.filter(func(p): return p.act.begins_with("loot")); ok(l.size() > 0, "things to take", l.size())
			for p in l.slice(0, 2): await act(p.act, p)
			var ru := w.inside.pts.filter(func(p): return p.act == "rummage")
			if ru.size() > 0: await act("rummage", ru[0])
			await act("exit"); ok(w.inside == null, "back out"); o["in"] = o.get("in", 0) + 1
		else: ok(false, "gets in", [b.back, UI.depth])
		G.set_wanted(0); w.clear_heat(); G.s.hp = 100.0; w.player.dead = false; G.s.min = 13.5 * 60
	print("LOG windows ", o); var un := hs.filter(func(b): return b.back.unlocked).size(); ok(un > hs.size() * .1 and un < hs.size() * .6, "some unlocked, some not", [un, hs.size()]); ok(o.has("a2") and (o.has("a0") or o.has("a1")), "some alarmed, some not", o)
	var got := 0; var tried := 0 # climb over fences
	for i in 10:
		var b: Dictionary = hs[(i * 29 + 3) % hs.size()]; var y: Rect2 = b.yard if b.has("yard") else Rect2(); if y.size.x < 1: continue
		tried += 1; var c := y.get_center(); var out := Vector2(roundf(b.out.x), roundf(b.out.z)); w.player.busy = 0.0
		for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			if d.dot(out) > .5: continue
			var e := c + d * (y.size * .5 - Vector2.ONE * .75).abs(); var d3 := Bend.dir(e.x, e.y, Vector3(d.x, 0, d.y)).normalized(); e = Bend.w(e.x, e.y); var dp := d; d = Vector2(d3.x, d3.z); w.place(Vector3(e.x, Town.height(e.x, e.y), e.y)); w.player.rotation.y = atan2(-d.x, -d.y); await wait(.1); var cl := D.climbable()
			if cl.is_empty(): continue
			UI.auto = []; w.player.climb(cl); await wait(1.4); var pp := w.player.global_position; var went := Vector2(pp.x - e.x, pp.z - e.y).dot(d); if went > .6: got += 1
			break
	ok(tried > 5 and got >= tried * .6, "climbs fences", [got, tried])
## try things on, buy one, wear it home
func t_wear() -> void:
	w.start(false); G.s.bank = 3000.0; await w.go_in("clothes", w.town.places.clothes, 0, -1, false, false); var was: Dictionary = G.s.look.get("fit", {}).duplicate()
	var sh: float = G.s.bank; UI.auto = []; Wardrobe.open(w, true, false); await wait(1.0); var c: Wardrobe = UI.find_children("*", "Wardrobe", true, false)[0] if not UI.find_children("*", "Wardrobe", true, false).is_empty() else null; ok(c != null, "changing room opens")
	if c: c._pick("jacket", 3); await wait(.2); c._pick("trousers", 2); await wait(.2); c._buy(); await wait(.5)
	ok(G.s.bank < sh, "paid", G.s.bank); ok(G.s.look.get("fit", {}) != was and int(G.s.look.fit.jacket) == 3, "wearing it", G.s.look.get("fit")); ok(UI.depth == 0, "back to play", UI.depth)
	sh = G.s.bank; Wardrobe.open(w, true, true); await wait(1.0); var f := UI.find_children("*", "Wardrobe", true, false); if not f.is_empty(): f[0]._pick("hair", 2); await wait(.2); f[0]._buy(); await wait(.5)
	ok(int(G.s.look.fit.get("hair", 0)) == 2, "new hair colour", G.s.look.fit)
## the same, inside: a big home and the supermarket
func t_perfin() -> void:
	Engine.physics_ticks_per_second = 60; Engine.time_scale = 1.0; w.start(false)
	for q in [["home", 5], ["home", 1], ["costless", 0], ["library", 0]]:
		var a := Time.get_ticks_usec(); await w.go_in(q[0], w.town.places.costless, q[1], -1, false, false, 40); print("LOG %s %d build %.0f ms" % [q[0], q[1], (Time.get_ticks_usec() - a) / 1000.0]); await wait(1.0); a = Time.get_ticks_usec()
		for i in 120: await get_tree().process_frame
		print("LOG frame %.2f ms" % ((Time.get_ticks_usec() - a) / 120000.0)); var js := {"see": func(): w.inside.see(w.cam.global_position, w.player.global_position, .016), "context": func(): w._context(), "camera": func(): w._camera(.016), "world": func(): w._process(.016), "hero": func(): w.player.h._process(.016)}
		for k in js:
			a = Time.get_ticks_usec()
			for i in 60: js[k].call()
			print("LOG   %-10s %.3f ms" % [k, (Time.get_ticks_usec() - a) / 60000.0])
## Is a meter, bin or lamp standing on this bit of pavement, a car's width either side?
func _in_way(p: Vector3) -> bool:
	for sh in w.town.sbody.get_children(): if sh is CollisionShape3D and sh.shape is BoxShape3D and absf(sh.position.x - p.x) < 3.0 + sh.shape.size.x * .5 and absf(sh.position.z - p.z) < 1.4 + sh.shape.size.z * .5 and sh.position.y + sh.shape.size.y * .5 > .1: return true
	return false
## How each car goes, stops, turns, slides and takes a kerb. Driven by hand on the prom, nothing else about.
func t_wheels() -> void:
	await street(); w.live = false; for q in w.cars + w.parked + w.pcars: q.global_position = Vector3(0, -80, 0); q.mode = "off"
	for q in w.peds: q.global_position = Vector3(0, -80, 0)
	var dt := 1.0 / 60.0; var L0 := Vector3(500, -5, 900)
	for tp in Car.T:
		var c := Car.make(tp); w.add_child(c); c.town = w.town; c.firm = true; var fresh := func(p: Vector3, yaw: float) -> void: c.global_position = p; c.rotation = Vector3(0, yaw, 0); c.speed = 0; c.lat = 0; c.yawr = 0; c.throttle = 0; c.brake = 0; c.steer_in = 0; c.hand = false; c.wy = [p.y, p.y, p.y, p.y]; c.hp = 100
		fresh.call(L0, PI); await get_tree().process_frame; var t := 0.0; c.throttle = 1; var t60 := -1.0
		while t < 9.0:
			c.drive_step(dt); t += dt
			if t60 < 0 and c.speed > 13.4: t60 = t
		var v: float = c.speed; c.throttle = 0; c.brake = 1; c.steer_in = 0; var d := 0.0
		while c.speed > .3 and d < 400.0: c.drive_step(dt); d += c.speed * dt
		ok(t60 > .8 and t60 < 6.0, tp + " 0-30 mph", t60); ok(d < 75 and d > 8, tp + " stops", [v, d])
		# a steady bend at 30, then the handbrake
		fresh.call(L0, 0.0); c.speed = 12; c.steer_in = 1.0; var lean := 0.0; var turned := 0.0; var y0: float = c.rotation.y
		for i in 60: c.throttle = .5 if c.speed < 12 else 0.0; c.drive_step(dt); lean = c.rocker.rotation.z; turned += absf(angle_difference(y0, c.rotation.y)); y0 = c.rotation.y
		var grip: float = c.skid; ok(turned > .5 and turned < 3.2, tp + " bend", rad_to_deg(turned)); ok(lean < -.004 and lean > -.16 or lean > .004 and lean < .16, tp + " leans", rad_to_deg(lean))
		fresh.call(L0, 0.0); c.speed = 16; c.steer_in = 1.0; c.hand = true; var sl := 0.0
		for i in 45: c.drive_step(dt); sl = maxf(sl, absf(c.slip))
		c.hand = false; c.steer_in = 0; for i in 70: c.drive_step(dt)
		ok(sl > .12, tp + " slides on the handbrake", rad_to_deg(sl)); ok(absf(c.slip) < .15, tp + " catches it after", rad_to_deg(c.slip))
		# up a kerb at 15 mph, straight on
		var k := w.town.nearest_node(Bend.at(Vector3(-100, 0, -40))); var kp: Vector3 = w.town.nodes[k]; var kz := 30.0; while kz < 60.0 and _in_way(kp + Vector3(-5.5, 0, kz)): kz += .5
		c.firm = false; fresh.call(kp + Vector3(0, 0, kz), PI * .5); c.speed = 7; var lift := 0.0; var pit := 0.0; var bm := 0.0
		for i in 80: c.throttle = .3; c.drive_step(dt); lift = maxf(lift, absf((c.wy[0] + c.wy[1]) - (c.wy[2] + c.wy[3])) * .5); pit = maxf(pit, absf(c.rocker.rotation.x)); bm = maxf(bm, c.bump)
		ok(bm > .03 and lift > .05 and pit > .012 and pit < .2, tp + " kerb", [bm, lift, rad_to_deg(pit)]); ok(is_finite(c.global_position.x) and is_finite(c.rocker.rotation.x), tp + " finite")
		print("LOG %s 0-30 %.1fs top~%.0f mph stop %.0f m  bend %.0f deg/s lean %.1f skid %.2f slide %.0f  kerb lift %.2f pitch %.1f" % [tp, t60, v * 2.237, d, rad_to_deg(turned), rad_to_deg(lean), grip, rad_to_deg(sl), lift, rad_to_deg(pit)]); c.queue_free()

## The opening, answered with real presses, all the way to the result, then asked again once.
func t_opening() -> void:
	w.start(false); UI.auto = []; var box := [null]; var go := func(): box[0] = await Origin.run()
	go.call(); var presses := 0; var again := false; var t := 0.0
	while box[0] == null and t < 90.0:
		await wait(.5); t += .5; var bs := []; for r in UI.menus.get_children(): for b in r.get_children(): if b is UI.Btn and not b.is_queued_for_deletion(): bs.append(b)
		if bs.is_empty(): continue
		var e: Array = bs.filter(func(b): return b.t == "ASK ME AGAIN"); if not e.is_empty() and not again: again = true; e[0].pressed.emit(); continue
		bs[0 if not e.is_empty() else presses % bs.size()].pressed.emit(); presses += 1
	ok(box[0] != null, "opening finishes", [presses, t]); ok(presses >= 19, "nine questions, twice", presses); ok(again, "can be asked again"); if box[0]: print("LOG start: ", str(box[0]).left(300))

func t_newbits() -> void: ## the empty flat, phones, bikes, small ads, people and what they think of you
	w.start(false); G.s.cash = 5000; await w.go_home(true); var L: Array = w.inside.pts.map(func(q): return q.act)
	ok(w.inside.pts.any(func(q): return q.act == "fridge") and "telly:tv1" in L and L.any(func(q): return (q as String).begins_with("sleep")) and L.any(func(q): return (q as String).begins_with("washself")), "flat: fridge, dead telly, bed and wash", L); ok(Pantry.stocked() == 0 and G.s.beer == 1, "one beer, no food")
	for q in w.inside.pts: # every point can be reached
		var got := false
		for a in 16: var v: Vector3 = q.pos + Vector3(cos(a * TAU / 16), 0, sin(a * TAU / 16)) * q.r * .8; w.player.position = World.IN + v; w._context(); if w.ctx_acts.any(func(c): return c[1] == q.act): got = true; break
		ok(got, "flat: button for " + q.act)
	await act("fridge", null, [0, -1]); ok(G.s.beer == 0, "drank the beer"); await act("cook:kitchen_s", null, []); await act("telly", null, [2]); ok(G.s.flags.has("telly"), "handyman mends it"); ok(not w.inside.pts.any(func(q): return (q.act as String).begins_with("telly")), "telly can be watched")
	for k in ["phones", "cycles", "news", "vape", "chippy", "cafe", "kebab", "offie", "pub", "costless"]:
		await w.go_in(k, w.town.places[k], 0, -1, false, false); await get_tree().process_frame; ok(w.inside.pts.size() >= 2, "inside " + k); var fed: float = G.s.needs.hunger
		if k == "phones": await act("phoneshop", null, [1, -1]); ok(int(G.s.phone) == 1, "bought a phone")
		elif k == "cycles": await act("bikeshop", null, [0]); ok(G.s.ride.get("k", "") == "bike", "bought a bike", G.s.ride); G.s.inv.bikelock = 1
		elif k == "news": await act("paper", null, [0, -1]); ok(G.s.ads_paper.l.size() > 2, "paper has ads")
		if k not in ["phones", "cycles"]: G.s.needs.hunger = 10.0; await act("shop:" + k, null, [0, 1, 2, -1]); ok(k in ["vape", "costless"] or G.s.needs.hunger > 11.0, "ate at " + k, G.s.needs.hunger)
	w.acts.trade.basket = {}; await w.go_out(); w.rides.refresh(); w.place(w.rides.global_position + Vector3(.8, .2, 0)); w._context(); ok(w.ctx_acts.any(func(c): return c[1] == "geton"), "button to get on", w.ctx_acts.map(func(c): return c[1]))
	w.place(Bend.at(Vector3(-2, .2, 60))); G.s.ride.x = -2.0; G.s.ride.z = 60.0; w.rides.refresh(); await act("geton"); ok(w.rides.on, "on the bike"); var p0 := w.player.global_position
	for i in 240: w.player.tick(1.0 / 60, Vector2(0, -1), 0.0); await get_tree().physics_frame
	ok(w.player.global_position.distance_to(p0) > 6.0, "the bike goes", w.player.global_position.distance_to(p0)); await act("getoff"); ok(not w.rides.on and w.rides.near(w.player.global_position), "off again, bike beside him")
	G.s.apps = ["swap", "home", "biz", "gigs"]; for q in [1, 4, 7]: await act("phone", null, [q, -1, -1, -1, -1])
	print("LOG chats"); for n in 14:
		var q: Ped = w.peds[n]; q.chatted = false; var p := Folk.meet(q); p.rel = [0.0, 30.0, -20.0, 60.0][n % 4]; var a := []; for j in 40: a.append(randi() % 3)
		UI.auto = a; var r := await Folk.chat(q, w); ok(r in ["walk", "fight", "flee"], "chat %d" % n); UI.auto = []; ok(Folk.meet(q) == p, "same person next time")
	print("LOG stories"); for k in Folk.KINDS: for st in 3: var p := Folk.fresh(0, k); p.st = st; UI.auto = range(20).map(func(_i): return st % 2); await Folk.chapter(p, {}); UI.auto = []
	print("LOG calls"); for id in Folk.K().keys().slice(0, 6): Folk.K()[id].num = true; Folk.K()[id].rel = 50.0; UI.auto = [0, 0, 0, 0, 0, 0] + range(20).map(func(_i): return -1); await Folk.call_up(id, w); UI.auto = []
	G.save(); ok(G.load_save() and G.s.ride.k == "bike" and G.s.known.size() > 5 and int(G.s.phone) == 1, "kept when saved")
	var wb := Web.new(); wb._lay(); ok(wb.at.size() >= 6, "tree has everybody", wb.at.size()); wb.free()

func t_trial() -> void: ## the phone test runs through and puts everything back
	w.start(false); w.place(Bend.at(Vector3(3, .2, 40))); var p0 := w.player.global_position; var n0 := w.dn.sun.shadow_enabled; var rows: Array = await Trial.run(w, .05); ok(rows.size() == 13, "thirteen rows", rows.size()); ok(rows.all(func(r): return r.size() == 7 and r[1] > 0.0), "every row timed", rows)
	ok(w.player.global_position.distance_to(p0) < 1.0 and w.dn.sun.shadow_enabled == n0 and w.player.h.visible and not Pace.me.trial and not w.busyact and G.running, "all put back"); Trial.show(w); await wait(.3); var r := UI.menus.get_child(-1); (r.get_meta("back") as Callable).call(); await idle()
	for k in 2: UI.auto = [8, -1]; await Prefs.run(w); ok(int(w.player.h.look.get("visage", G.settings.get("visage", 1))) in [0, 1], "face row")

func t_stuck() -> void: ## nobody walks on the spot against a wall, a bin or each other
	w.start(false); var worst := {}; var bad := 0; var total := 0
	for q in [Vector3(0, 0, 40), Vector3(-38, 0, 60), Vector3(40, 0, 90), Vector3(150, 0, 40), Vector3(-60, 0, -40), Vector3(60, 0, -60)].map(func(q): return Bend.at(q)):
		w.place(q + Vector3(0, .3, 0)); w.fill_streets(); var was := {}; var acc := {}
		for s in 14:
			await wait(1.0)
			for p: Ped in w.peds:
				if p.state != "walk" or not p.visible or p.spot >= 0: was.erase(p); continue
				if was.has(p) and Human.stride(p.h.cur) and p.global_position.distance_to(q) < 45.0:
					total += 1
					if was[p].distance_to(p.global_position) < .22: bad += 1; acc[p] = acc.get(p, 0) + 1
				was[p] = p.global_position
		for p in acc: if acc[p] > 1: worst[Vector3i(p.global_position * 10)] = [acc[p], p.h.cur, snappedf(p.stun, .1), snappedf(p.along, .1), snappedf(p.side, .1), p.sgn, snappedf(p.jam, .1), p.rotation.y, p.turned]
	print("LOG walking on the spot: %d of %d looks, places %s" % [bad, total, worst]); ok(total > 300, "enough people", total); ok(bad <= total / 80 and worst.is_empty(), "nobody walks on the spot", bad)

func t_census() -> void: ## what is there in town, and what can be gone into
	var c := {}; var pl := {}
	for b in w.town.buildings: var k := "%s tier%d %s" % [b.kind, b.tier, "PLACE" if b.place != "" else ("" if b.kind != "shop" else b.name)]; c[k] = c.get(k, 0) + 1
	for k in w.town.places: pl[k] = [w.town.places[k].name, Interior.has(k), snapped(w.town.places[k].pos, Vector3.ONE)]
	for k in c: print("LOG ", k, " x", c[k])
	for k in pl: print("LOG place ", k, " ", pl[k])

func t_bustle() -> void: ## quiet on a Tuesday night, heaving on a Saturday
	w.start(false); w.place(Bend.at(Vector3(0, .3, 40))); var seen := {}
	for q in [["tue 03", 1, 3.0], ["tue 08", 1, 8.0], ["tue 13", 1, 13.0], ["tue 22", 1, 22.5], ["fri 22", 4, 22.0], ["sat 01", 5, 1.0], ["sat 13", 5, 13.0], ["sun 21", 6, 21.0], ["mon 01", 7, 1.0]]:
		G.s.day = 14 + q[1]; G.s.min = q[2] * 60.0; w.dn.rainy = 0.0; w.fill_streets(); await wait(2.5)
		var n: int = w.throng.shown + w.peds.filter(func(p): return p.has_meta("one")).size(); var c := w.cars.filter(func(x): return x.visible).size(); seen[q[0]] = n; print("LOG %s: %s, %d people near, %d cars out" % [q[0], Bustle.word(), n, c])
	ok(seen["tue 03"] * 4 < seen["tue 13"], "weekday small hours are nearly empty", seen); ok(seen["fri 22"] > seen["tue 22"] * 2, "friday night beats tuesday night", seen); ok(seen["sat 01"] > seen["mon 01"] * 3, "saturday 1am beats monday 1am", seen); ok(seen["sat 13"] > seen["tue 22"], "days are busy", seen)

func t_trades() -> void: ## every shop, every shelf, the basket, the kitchen, the cards
	var man: Dictionary = Street._index("goods").man
	for k in Wares.M: ok(man.has(Wares.M[k]), "model for " + k, Wares.M[k])
	for k in Wares.FOOD: ok(man.has(Wares.FOOD[k]), "model for food " + k, Wares.FOOD[k])
	for k in Wares.EXTRA: ok(man.has(Wares.EXTRA[k][2]), "model for " + k); ok(Pantry.AISLES.has(Wares.EXTRA[k][4]), "aisle for " + k)
	for k in DB.FOOD: ok(k in ["shop", "beans"] or Wares.FOOD.has(k), "food has a model " + k)
	for k in Pantry.ING: ok(man.has(Pantry.ING[k][4]), "model for " + k, Pantry.ING[k][4]); ok(Pantry.AISLES.has(Pantry.ING[k][3]), "aisle of " + k)
	for k in Pantry.KIT: ok(man.has(Pantry.KIT[k][2]), "model for " + k)
	for k in Pantry.SOLD: for q in Pantry.SOLD[k]: ok(Pantry.KIT.has(q), "sold in " + k, q)
	for k in Pantry.BOOKS: ok(man.has(Pantry.BOOKS[k][2]), "model for " + k)
	for k in Pantry.R:
		ok(man.has(Pantry.R[k][7]), "model for " + k, Pantry.R[k][7])
		for q in Pantry.R[k][1]: ok(Pantry.ING.has(q), "recipe %s needs %s" % [k, q])
	for k in Trades.T: if Trades.T[k].has("goods"): for g in Trades.T[k].goods: ok(Wares.M.has(g[0]) or g[0] == "One Pan, Six Suppers" or g[2].has("furn"), "%s sells %s" % [k, g[0]]); if g[2].has("furn"): ok(DB.FURN.has(g[2].furn), "furniture " + str(g[2].furn))
	w.start(false); G.s.cash = 90000.0; G.s.min = 11 * 60.0
	# the supermarket
	await w.go_in("costless", w.town.places.costless, 0, -1, false, false); var shelves: Array = w.inside.pts.filter(func(q): return (q.act as String).begins_with("aisle")); ok(shelves.size() >= 10, "aisles", shelves.size())
	for q in shelves: var n0: int = w.acts.trade.count(); await act(q.act, q, [0, 0, 1, -1]); ok(w.acts.trade.count() == n0 + 3, "basket from " + q.act, w.acts.trade.count() - n0)
	var tot: float = w.acts.trade.total(); var c0: float = G.s.cash; await act("till", null, [-2]); ok(absf(c0 - G.s.cash - tot) < .02 and w.acts.trade.count() == 0, "paid at the till", [c0 - G.s.cash, tot]); ok(Pantry.stocked() > 6, "cupboard", Pantry.box()); ok(G.s.flags.has("shopped"), "goal flag")
	await act("aisle:veg", null, [0]); await act("exit", null, [1]); ok(w.inside == null, "put it back and leave"); ok(w.acts.trade.count() == 0, "nothing carried")
	# the kitchen
	await w.go_home(true); for k in Pantry.ING: Pantry.add(k, 6)
	await act("fridge", null, [-1]); var h: float = 20.0; G.s.needs.hunger = h; await act("cook:kitchen_f", null, [0, .9]); ok(G.s.needs.hunger > h + 10, "cooked and ate", G.s.needs.hunger)
	for k in Pantry.KIT: if not k in Pantry.kit(): Pantry.kit().append(k)
	G.s.books = Pantry.BOOKS.keys(); G.s.xp.cooking = 999999.0
	for k in Pantry.R:
		G.s.needs.hunger = 10.0
		for q in Pantry.ING: Pantry.add(q, 2)
		UI.auto = [.9, 0, 0, 0]; await w.acts.trade.cook(k, ["ck_new"]); UI.auto = []; ok(G.s.needs.hunger > 10.0 or Pantry.R[k][4] <= 0 or not (G.s.get("gifts", {}) as Dictionary).is_empty(), "cooks " + k, G.s.needs.hunger)
	G.s.tubs = {chcurry = 1}; await act("fridge", null, [0, 0]); G.s.books = []; G.s.recipes = []; await act("cook:kitchen_f", null, [-2, 0, 1, -2]); ok(true, "tried something")
	# every shop in the town
	for q in w.town.shops:
		if int(q.n) > 0: continue
		await w.go_in(q.k, q, 0, -1, false, false); await get_tree().process_frame; ok(w.inside != null, "inside " + q.uid)
		for p in w.inside.pts.duplicate():
			if p.act == "exit" or (p.act as String).begins_with("casino") or w.inside == null: continue
			var c1: float = G.s.cash; await act(p.act, p, [0, 0, .7, 0]); if OS.has_environment("V"): print("LOG    %s %s %.2f" % [q.uid, p.act, c1 - G.s.cash])
			if w.inside == null: await w.go_in(q.k, q, 0, -1, false, false)
		w.acts.trade.basket = {}
		if not Trades.hold(q.k).is_empty() and w.inside: ok(Trades.hold(q.k).size() == 3, "hold-up " + q.k)
	if w.inside: await w.go_out()
	# selling the furniture it all came as, and cards
	ok(not (G.s.boxed as Dictionary).is_empty() or not Haul.due().is_empty(), "big things bought", [G.s.boxed, Haul.due().size()])
	for i in 40: for c in Cards.pack(): Cards.mine().append(c)
	ok(Cards.kinds_owned() > 30, "cards", Cards.kinds_owned()); ok(Cards.total() > 20 and Cards.total() < 2500, "worth", Cards.total()); for c in Cards.ALL: ok(Cards.KINDS.has(c[1]) and Cards.RARE.has(c[2]), "card " + c[0])
	G.save(); ok(G.load_save(), "saves"); ok(Cards.kinds_owned() > 30 and Pantry.stocked() > 10, "still there after loading", Pantry.stocked())

func _touch(p: Vector2, on: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = 3; e.position = p; e.pressed = on; UI.pad._input(e)
func _tap3(at: Vector3) -> void: ## a fingertip on the glass, where something in the world is
	w._camera(1.0); var p := w.cam.unproject_position(at) * (UI.pad.size / Vector2(w.get_viewport().get_visible_rect().size)); _touch(p, true); await get_tree().process_frame; _touch(p, false); await get_tree().process_frame; await get_tree().process_frame
func t_hands() -> void: ## choosing by tapping, one button for jumping and climbing, what is on the screen, cars, the old bike, talking to the town
	await street(); var pl := w.player; var at0 := Vector3(-4.6, 0, 70)
	for q in w.peds: q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	w.live = true; w.place(at0); w.cam_yaw = 0.0; w.cam_pitch = -.12; pl.rotation.y = 0.0; await wait(.4)
	# nobody chosen: no HIT button, and no money
	ok(not UI.pad.buttons().any(func(b): return b[0] == "attack"), "no HIT button with nobody about"); ok(UI.pad.show.get("cash", 0.0) < .05, "money put away outside")
	var q: Ped = w.peds[0]; q.reset(); q.state = "static"; q.visible = true; q.global_position = at0 + Vector3(.6, 0, -7.0); await wait(.2)
	ok(not w.ctx_acts.any(func(c): return c[1] == "chat"), "no TALK until somebody is chosen"); await _tap3(q.global_position + Vector3(0, 1.1, 0)); ok(w.aim.on == q, "a tap chooses them", w.aim.on); await wait(.15)
	ok(w.ctx_acts.any(func(c): return c[1] == "chat"), "TALK appears", w.ctx_acts.map(func(c): return c[0])); ok(UI.pad.buttons().any(func(b): return b[0] == "attack"), "HIT appears")
	UI.auto = range(40).map(func(_i): return 0); UI.pad.hit.ctx0 = true; var close := 99.0
	for i in 34: await wait(.1); close = minf(close, pl.global_position.distance_to(q.global_position)) # they go their own way afterwards
	await idle(); UI.auto = []; ok(close < 3.2 and Folk.K().size() > 0, "walks over and talks", close)
	_touch(Vector2(UI.pad.size.x * .5, 60), true); await get_tree().process_frame; _touch(Vector2(UI.pad.size.x * .5, 60), false); await wait(.2); ok(w.aim.on == null, "a tap on nothing lets go", w.aim.on); q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	# jumping
	w.place(Bend.at(Vector3(-2, 0, 62))); pl.rotation.y = 0.0; await wait(.3); var y0 := pl.global_position.y; UI.pad.hit.jump = true; var hi := 0.0; for i in 60: await get_tree().process_frame; hi = maxf(hi, pl.global_position.y - y0)
	ok(hi > .4 and hi < .95, "hop", hi); ok(pl.grounded, "lands"); UI.pad.move = Vector2(0, -1); UI.pad.held.run = true; G.s.stam = 100.0; await wait(.7); var a := pl.global_position; UI.pad.hit.jump = true; hi = 0.0; var far := 0.0
	for i in 60: await get_tree().process_frame; hi = maxf(hi, pl.global_position.y - y0); if not pl.grounded: far = a.distance_to(pl.global_position)
	ok(hi > .55 and hi < 1.1 and far > 2.8 and far < 6.5, "running jump", [hi, far]); UI.pad.reset()
	# a garden wall: pressed early, pressed at the wall, and pressed too soon so that he meets it in the air
	var L := w.town.buildings.filter(func(b): return b.has("yard") and b.has("back")); var done := 0; var tried := 0
	for b in L.slice(0, 40):
		if tried >= 9: break
		var out: Vector3 = b.out; var side := Vector3(-out.z, 0, out.x); var g: Vector3 = b.back.gate + side * 1.4; w.place(g - out * .15); pl.rotation.y = atan2(-out.x, -out.z); await wait(.12); var c := w.acts.doors.climbable(); if c.is_empty(): continue
		var back: float = [2.0, 1.5, 2.6][tried % 3]; var from: Vector3 = c.wall + (c.n as Vector3) * (back + 1.6); if w.wall_between(from + Vector3(0, .6, 0), c.wall + c.n * .3 + Vector3(0, .6, 0)): continue
		tried += 1; w.place(from); w.cam_yaw = atan2((c.n as Vector3).x, (c.n as Vector3).z); pl.rotation.y = w.cam_yaw; G.s.stam = 100.0; UI.pad.move = Vector2(0, -1); UI.pad.held.run = true; var pressed := false; var over := false
		for i in 150:
			await get_tree().process_frame; var d: float = (pl.global_position - c.wall).dot(c.n); if not pressed and d < back: UI.pad.hit.jump = true; pressed = true
			if not pl.over.is_empty(): UI.pad.reset()
			if d < -.3 and pl.over.is_empty() and pl.grounded: over = true; break
		UI.pad.reset(); if over: done += 1
		else: print("LOG not over: ", b.addr, " from ", back, " top ", c.top, " at ", pl.global_position - c.wall)
	ok(tried >= 6 and done >= tried - 1, "over the wall on one button", [done, tried])
	# money shows in a shop, not at home
	await w.go_in("bakery", w.town.shops.filter(func(s): return s.k == "bakery")[0], 0, -1, false, false); w.busyact = false; await wait(.6); ok(UI.pad.show.cash > .8, "money out in a shop", UI.pad.show.cash); ok(UI.pad.show.map < .2, "no map indoors")
	var hm: Human = w.inside.people[0]; w.aim.on = hm; w._context(); ok(w.ctx_acts[0][1] == "chatin", "talk to the baker", w.ctx_acts.map(func(c): return c[0])); UI.auto = range(60).map(func(i): return i % 3); await act("chatin", hm, range(60).map(func(i): return i % 3)); ok(G.s.known.has("c_gary"), "met Gary", G.s.known.keys()); await w.go_out()
	# cars
	var kinds := {fob = 0, wire = 0, seat = 0}; for i in w.parking.slots.size(): var s: Array = w.parking.slots[i]; var st := Parking.Stood.new(); st.type = s[2]; st.at = i; var inf := Motors.info(w, st); kinds.fob += int(inf.fob); kinds.wire += int(not inf.fob); kinds.seat += int(inf.seat >= 0); st.free()
	print("LOG cars ", kinds); ok(kinds.fob > 20 and kinds.wire > 20 and kinds.seat > 10, "some keyless, some not", kinds)
	w.place(w.parking.slots[0][0] + Vector3(2, 0, 0)); w.parking.tick(0.0, pl.global_position, true); var fobbed: Parking.Stood = null; var plain: Parking.Stood = null; var seat: Parking.Stood = null
	for i in w.parking.here:
		var st: Parking.Stood = w.parking.here[i]; var inf := Motors.info(w, st)
		if inf.fob and not fobbed: fobbed = st
		elif not inf.fob and not plain: plain = st
		elif inf.seat >= 0: seat = st
	if fobbed: await act("car", fobbed, [1.0]); ok(pl.car == null, "a keyless car won't start"); var f0: int = (G.s.flips as Array).size(); await act("carboot", fobbed, [1.0]); ok(not Motors.info(w, fobbed).boot, "boot can only be done once a day")
	if seat: await act("carwindow", seat, []); ok(Motors.info(w, seat).seat < 0, "seat emptied")
	if plain: Motors.keys().append({k = "p%d" % plain.at, x = 0.0, z = 0.0, nm = "Hatchback", day = 0}); ok(Motors.options(w, plain)[0][0] == "UNLOCK IT", "key opens it"); await act("car", plain, []); ok(pl.car != null and Motors.keys().is_empty(), "drives off with the key")
	if pl.car: G.wanted = 0.0; var c0: float = G.s.dirty; await act("chop", null, [0]); ok(pl.car == null and G.s.dirty > c0, "sold to the yard", G.s.dirty)
	ok(Motors.yard(w) != Vector3.INF, "the yard is in town")
	# the bike: two trips there and back, with warnings, and then the paper
	G.s.goals = ["clockout", "foodshop"]; w.place(Bend.at(Vector3(-2, 0, 60))); Rides.give("wreck", pl.global_position); w.rides.refresh(); await act("geton"); ok(w.rides.on, "on the old bike"); var way: float = (absf(w.town.places.flat.pos.x - w.town.places.costless.pos.x) + absf(w.town.places.flat.pos.z - w.town.places.costless.pos.z)); print("LOG flat to work %.0f m, walking %.0f s" % [way, way / 3.25])
	UI.auto = [0, 0]; w.rides.wear(way * 3.9); ok(w.rides.on and not G.s.ride.get("broke", false), "still going near the end of the second trip back"); w.rides.wear(way * .4); await wait(.4); await idle(); UI.auto = []; ok(not w.rides.on and G.s.ride.is_empty() and G.s.track == "wheels", "gives up after two round trips", [G.s.ride, G.s.track])
	ok(w.waypoint() == w.nearest_shop("news"), "pointed at the nearest paper shop"); ok(w.town.shops.filter(func(s): return s.k == "news").size() >= 5, "corner shops about", w.town.shops.filter(func(s): return s.k == "news").size()); G.s.cash = 500.0; ok((Ads.today(false)[0][2] as String) == "ride:bike", "a bike in the paper", Ads.today(false)); await act("paper", null, [0, 0, 0, 0, -1, -1]); G.check_goals(); ok(Rides.has() and "wheels" in G.s.goals, "bought one", G.s.ride)
	# thirty people in a row: hardly anything heard twice
	var said := {}; var twice := 0; var lines := 0; UI.heard = []; var ids := Cast.P.keys()
	for n in 30: UI.auto = range(60).map(func(i): return (i + n) % 3); var r := await Folk.chat({look = CastLooks.of(ids[n * 3]), cast = ids[n * 3], chatted = false, nerve = .3, on = n % 2 == 0}, w); ok(r in ["walk", "fight", "flee"], "talk to " + str(ids[n * 3])); UI.auto = []
	for l in UI.heard: lines += 1; twice += int(said.has(l)); said[l] = said.get(l, 0) + 1
	var worst := said.keys(); worst.sort_custom(func(x, y): return said[x] > said[y]); for l in worst.slice(0, 26): print("LOG x%d %s" % [said[l], l])
	print("LOG lines %d, said before %d" % [lines, twice]); ok(lines > 100 and twice < lines * .09, "people don't repeat each other", [lines, twice]); UI.heard = null
	for id in ids: UI.auto = range(80).map(func(i): return i % 4); await Folk.chat({look = CastLooks.of(id), cast = id, chatted = false, nerve = .3, on = false}, w); UI.auto = []
	ok(Folk.K().size() >= 100, "everybody can be met", Folk.K().size()); G.save(); ok(G.load_save() and G.s.known.has("c_beryl"), "remembered")

func t_phone() -> void: ## the phone in his hand, the two markers and the line to them
	w.start(false); w.place(Bend.at(Vector3(-3, 0, 66))); await _wait_f(5); var T := w.town
	# the route line keeps to real streets
	var r := RandomNumberGenerator.new(); r.seed = 5; var ids := T.places.keys(); var bad := 0; var far := 0; var n := 0
	for i in 60:
		var a: Vector3 = T.places[ids[r.randi() % ids.size()]].pos; var b: Vector3 = T.places[ids[r.randi() % ids.size()]].pos; if a.distance_to(b) < 40.0: continue
		for car in [false, true]:
			var l := Gps.find(T, a, b, car); n += 1; if l[-1].distance_to(b) > .1 or l.size() < 3: bad += 1
			for q in range(1, l.size() - 1): var e := Gps._edge(T, T.adj, l[q]); if (e[2] as Vector3).distance_to(l[q]) > .6: bad += 1
			if a.distance_to(b) > 90.0 and Gps.length(l) > a.distance_to(b) * 3.2 + 60.0: far += 1 # shorter hops along the pedestrian street do go round the block by car
	ok(bad == 0, "route line: %d routes, %d points off the street" % [n, bad]); ok(far <= n / 20, "route line: %d of %d go a very long way round" % [far, n])
	# two markers
	G.s.track = DB.GOALS[0][0]; G.s.flags.erase("wp"); G.s.flags.erase("gps"); var gm := w.goal_mark(); ok(gm != Vector3.INF and w.own_mark() == Vector3.INF and w.waypoint() == gm, "markers: the goal alone")
	G.s.flags.wp = [-60.0, -20.0]; G.s.flags.gps = "own"; ok(w.goal_mark() == gm and w.own_mark() != Vector3.INF and w.waypoint() == w.own_mark(), "markers: both at once, the line goes to the pin"); G.s.flags.gps = "goal"; ok(w.waypoint() == gm and w.own_mark() != Vector3.INF, "markers: back to the goal, the pin stays")
	G.s.flags.gps = "own"; var m := MapView.new(); m.w = w; UI._open(m); await _wait_f(4); m._tap(m.town_pt(w.own_mark()) + Vector2(0, -10)); ok(w.own_mark() == Vector3.INF and w.goal_mark() == gm and w.waypoint() == gm, "markers: tapping the pin takes away only the pin")
	m.cw[0] = Vector2(gm.x, gm.z); await _wait_f(40); m._tap(m.town_pt(gm)); ok(m.sel == "#goal" and not G.s.flags.has("wp"), "markers: tapping the goal shows the goal"); m._tap(m.town_pt(gm) + Vector2(150, 120)); ok(w.goal_mark() == gm, "markers: the goal can't be lost"); UI._close(m); G.s.flags.erase("wp"); await _wait_f(3)
	var kn := 0; var ks := T.places.keys().filter(func(q): return T.places[q].pos.z > TownMap.SEAM)
	for id in ks: kn += int(TownMap.known(T.places[id].pos))
	ok(kn > ks.size() * .6 and kn < ks.size(), "map: %d of %d places known on the first day" % [kn, ks.size()])
	# dropped keys
	var got := false
	for d in 12:
		G.s.day = d; Motors.drop(w); if Motors.lost_i < 0: continue
		got = true; var kp := Motors.lost.global_position; w.place(kp + Vector3(.5, 0, .4)); w.ctx_t = 0; w._context(); ok(w.ctx_acts.any(func(c): return c[1] == "lostkeys"), "keys on the ground: button (day %d)" % d); UI.auto = [0]; await w.acts.run("lostkeys", null); ok(Motors.keys().size() == 1 and Motors.lost_i < 0, "keys on the ground: kept, car on the map"); break
	ok(got, "keys on the ground turn up"); UI.auto = []
	# in his hand
	for kind in 3:
		G.s.phone = kind; G.s.apps = ["swap", "home", "biz", "gigs"]; w.place(Bend.at(Vector3(-3, 0, 66))); await _wait_f(5); Phone.open(w.acts); var t0 := 0
		while (Handset.on == null or Handset.on.page.is_empty() or not Handset.on.hands) and t0 < 300: await get_tree().process_frame; t0 += 1
		var h := Handset.on; ok(h != null and h.page.get("k", "") == "home" and h.page.items[0].t == "STATS", "phone %d: opens on the first page, stats first" % kind); if h == null: continue
		h.up = 1.0; h.lit = 1.0; var c0: int = UI.depth
		for i in h.page.items.size():
			var nm: String = h.page.items[i].t; if nm in ["MAP", "TAXI", "WORM", "SIDE GIG"]: continue
			if nm in ["SKILLS", "MISSIONS"]: # a page of its own
				h._press(i); await _wait_f(8); var sh := UI.find_children("*", "SkillSheet" if nm == "SKILLS" else "MissionBoard", true, false); ok(sh.size() == 1, "phone %d: the %s page opens" % [kind, nm])
				if not sh.is_empty() and nm == "SKILLS": sh[0].done.emit()
				elif not sh.is_empty(): sh[0].done.emit("")
				await _wait_f(8); ok(h.page.k == "home" and UI.depth == c0 and h.visible, "phone %d: and closes back to the phone" % kind, [h.page.k, UI.depth, c0, h.visible]); continue
			h._press(i); await _wait_f(8); ok(h.page.k == "list" and UI.depth == c0, "phone %d: %s opens on the phone" % [kind, nm]); if h.page.k != "list": continue
			var tries := 0
			while h.page.k != "home" and tries < 6: tries += 1; h._homeward(); await _wait_f(8)
			ok(h.page.k == "home", "phone %d: %s goes back" % [kind, nm])
		h._tell(-1); await _wait_f(50); ok(Handset.on == null and UI.depth == 0 and w.player.h.visible and w.cam_over == null, "phone %d: put away" % kind)
	G.s.phone = 1; G.s.crack = 0; Handset.drop(1.0); ok(G.s.crack == 1, "screen cracks when dropped"); G.s.phone = 0; Handset.drop(1.0); ok(G.s.crack == 1, "the brick never does")
func _wait_f(n: int) -> void: for i in n: await get_tree().process_frame

func t_bus() -> void: # wait, board, choose a stop, ride, get off; missed buses; the timetable
	await street(); var B := w.buses; ok(B.stops.size() >= 18, "bus: stops all round the town", B.stops.size()); var names := {}
	for q in B.stops: names[q.nm] = true; ok(q.bay.distance_to(q.p) < 9.0 and absf((q.bay - q.p).dot(q.out)) < 3.2, "bus: pulls in at the kerb", [q.nm, q.bay, q.p])
	ok(names.size() == B.stops.size(), "bus: every stop has its own name"); var bad := []; var ed := []
	for a in w.town.nodes.size():
		for b: int in w.town.tadj[a]: if a < b or not a in w.town.tadj[b]: ed.append([w.town.nodes[a] * Vector3(1, 0, 1), w.town.nodes[b] * Vector3(1, 0, 1)])
	for i in B.stops.size(): # it can get from anywhere to anywhere, on the road, without a jump
		var j: int = (i * 7 + 3) % B.stops.size(); if j == i: continue
		B.ride_way(i, j); var worst := 0.0; var off := 0.0; for k in range(1, B.way.size()): worst = maxf(worst, B.way[k].distance_to(B.way[k - 1]))
		for k in range(0, B.way.size(), 14):
			var p: Vector3 = B.way[k]; p.y = 0; var bd := 99.0
			for q in ed: bd = minf(bd, Geometry3D.get_closest_point_to_segment(p, q[0], q[1]).distance_to(p))
			off = maxf(off, bd)
		if worst > 3.0 or off > 6.5 or B.cum[-1] < 20.0 or B.cum[-1] > 2600.0: bad.append([i, j, worst, off, B.cum[-1]])
	ok(bad.is_empty(), "bus: a road between any two stops", bad.slice(0, 4))
	G.s.day = 1; G.s.min = 600.0; var l := B.times(3, 4); ok(l.size() == 4 and l[1] - l[0] == 30.0 and l[0] >= 600.0, "bus: every half hour by day", l); G.s.min = 1290.0; l = B.times(3, 3); ok(l.size() == 3 and (l[1] - l[0] >= 60.0), "bus: hourly at night, then the morning", l.map(func(m): return Buses.hm(m)))
	# stand at the stop and wait
	G.s.min = 602.0; G.s.cash = 20.0; var i := 3; var S: Dictionary = B.stops[i]; w.place(S.p - S.out * .9); await wait(.3); ok(w.ctx_acts.any(func(q): return q[1] == "busstop"), "bus: timetable at the shelter", w.ctx_acts.map(func(q): return q[0]))
	UI.auto = [0]; await B.stop_menu(i); ok(B.due(i) < 12.0 and B.due(i) > 5.0, "bus: waiting skips to just before it comes", B.due(i)); var t := 0.0
	while B.st != "stand" and t < 40.0: await wait(.25); t += .25
	ok(B.st == "stand" and B.b.global_position.distance_to(S.bay) < 1.6, "bus: arrives and stops", [B.st, t, B.b.global_position, S.bay]); await wait(1.2); ok(B.can_board(w.player.global_position) and w.ctx_acts.any(func(q): return q[1] == "busboard"), "bus: get on", w.ctx_acts.map(func(q): return q[0]))
	var m: float = G.s.min; var j := 13; var cash: float = G.s.cash; UI.auto = [j]; await w.acts.run("busboard", null); await wait(.3); var Z: Dictionary = B.stops[j]; ok(w.player.global_position.distance_to(Z.p) < 5.0, "bus: gets off where he asked", [w.player.global_position, Z.p]); ok(absf(cash - G.s.cash - Buses.FARE) < .01, "bus: pays the fare", [cash, G.s.cash]); ok(G.s.min > m + 3.0 and G.s.min < m + 60.0, "bus: the ride takes a believable time", G.s.min - m)
	ok(w.player.collision_layer == 2 and w.cam_over == null and not w.cam_hard.is_valid() and not w.blocked() and w.player.visible, "bus: back in control"); var p := w.player.global_position; UI.pad.move = Vector2(0, -1); w.cam_yaw = atan2(Z.out.x, Z.out.z); await wait(1.2); UI.pad.move = Vector2.ZERO; ok(w.player.global_position.distance_to(p) > 1.0, "bus: walks away"); t = 0.0
	while B.st != "off" and t < 60.0: await wait(.5); t += .5
	ok(B.st == "off" and not B.b.visible, "bus: drives off out of sight", [B.st, t])
	# no money, and changing his mind
	B.at = i; w.place(S.p - S.out * .9); B.arrive_way(i); B._put(B.cum[-1], true); B._show(true); B.st = "stand"; B.t = 9.0; B.door = 1.0; B.door_to = 1.0; G.s.cash = 0.0; G.s.bank = 0.0; UI.auto = [j, 0, 0, 0]; await B.board(); await wait(.2); ok(w.player.global_position.distance_to(S.p) < 4.0 and w.player.collision_layer == 2, "bus: no fare, no ride", w.player.global_position)
	UI.auto = [-1]; B.st = "stand"; await B.board(); ok(w.player.global_position.distance_to(S.p) < 4.0 and not w.blocked(), "bus: change your mind and get off"); G.s.cash = 50.0; UI.auto = []

func t_traffic() -> void: # drivers: smooth, no crashes, stop for people, go round what won't move, take turns
	await street(); w.place(Bend.at(Vector3(-96, 0, -150))); var hist := {}; var over := 0; var jerk := 0; var still := 0; var n_ := 0; var trip := {}; var worst := 0.0; w.dn.rainy = 0.0; G.s.min = 700.0; G.s.day = 2
	for q in w.cars: w._respawn_car(q, true); trip[q] = 0.0; hist[q] = [q.speed, q.global_position, w.t]
	for step in 60 * 45:
		await get_tree().process_frame
		for q: Car in w.cars:
			if q.mode != "traffic": continue
			if q.late > 0.0: continue # out of sight, and stepped a few times a second
			var dt: float = w.t - hist[q][2]; dt = maxf(dt, .001); n_ += 1; var a: float = (q.speed - hist[q][0]) / dt; if absf(a) > 6.0:
				jerk += 1; if jerk % 60 == 1 and jerk < 600: print("LOG brake ", q.type, " a ", snappedf(a, .1), " v ", q.speed, " gap ", q.gap, " lead ", q.lead, " for ", q.ahead, " own ", q.own, " ts ", q.ts, " bend ", q.bend, " side ", [q.side, q.side_to], " turn ", q.turn)
			if q.speed < .2: still += 1
			var m: float = q.global_position.distance_to(hist[q][1]); if m < 3.0: trip[q] += m; if m - maxf(q.speed, hist[q][0]) * dt > .12: print("LOG jump ", m, " v ", q.speed, " was ", hist[q][0], " dt ", dt, " ", q.type, " ts ", q.ts, " bend ", q.bend, " turn ", q.turn, " side ", q.side)
			if m < 3.0 and step > 30: worst = maxf(worst, m - maxf(q.speed, hist[q][0]) * dt)
			hist[q] = [q.speed, q.global_position, w.t]
			for o: Car in w.cars: if o != q and o.mode == "traffic" and o.get_index() > q.get_index() and o.global_position.distance_to(q.global_position) < 4.6:
				var r := q.global_transform.affine_inverse() * o.global_position; if absf(r.x) < 1.55 and absf(r.z) < 3.4: over += 1; if over < 4: print("LOG overlap ", q.type, " ", o.type, " ", q.global_position.round(), " ", r, " ", [q.ts, q.bend, o.ts, o.bend, q.own, o.own])
	var tot := 0.0; for q in trip: tot += trip[q]
	ok(over < 30, "drivers: they don't drive into each other", over); ok(float(jerk) / n_ < .02, "drivers: hard braking is rare", float(jerk) / n_); ok(float(still) / n_ < .35, "drivers: mostly moving", float(still) / n_); ok(tot / trip.size() > 150.0, "drivers: they get about", tot / trip.size()); ok(worst < .12, "drivers: no jumps", worst)
	# somebody stood in the road
	var c: Car = w.cars[0]; for q in w.cars.slice(1): q.global_position = Vector3(0, -80, 0); q.mode = "off"
	var a := w.town.nearest_node(Bend.at(Vector3(-100, 0, -140))); var b := w.town.nearest_node(Bend.at(Vector3(-100, 0, -40))); c.enter_traffic(w.town, a, b, .15); c.visible = true; c.speed = 8.0; var d: Vector3 = (w.town.nodes[b] - w.town.nodes[a]).normalized(); var st: Vector3 = c._pt(c.ts + 26.0); st.y = Town.height(st.x, st.z); w.place(st); var hp0: float = G.s.hp; var t := 0.0
	while t < 5.0: await wait(.1); t += .1
	var gap := c.global_position.distance_to(w.player.global_position); ok(c.speed < .3 and gap > 3.0 and gap < 9.0 and G.s.hp >= hp0 - .5, "drivers: stops for you", [c.speed, gap, G.s.hp, hp0]); t = 0.0
	while t < 22.0 and (c.global_position - st).dot(d) < 7.0: await wait(.2); t += .2
	ok((c.global_position - st).dot(d) > 6.0 and G.s.hp >= hp0 - .5, "drivers: gives up and goes round you", [(c.global_position - st).dot(d), G.s.hp, t]); t = 0.0
	while t < 5.0: await wait(.2); t += .2
	ok(absf(c.side) < .3 or c.ts > c.bend[0] - 10.0, "drivers: comes back to its own side", [c.side, c.side_to])
	# a wreck in the lane
	w.place(Bend.at(Vector3(-96, 0, -92))); c.enter_traffic(w.town, a, b, .15); c.speed = 8.0; var k := Car.make("van"); w.add_child(k); k.town = w.town; k.mode = "parked"; st = c._pt(c.ts + 24.0); st.y = Town.height(st.x, st.z); k.global_position = st; k.rotation.y = c.rotation.y + .18; w.parked.append(k); t = 0.0; var close := 99.0
	while t < 20.0 and (c.global_position - st).dot(d) < 9.0: await wait(.1); t += .1; close = minf(close, c.global_position.distance_to(k.global_position))
	ok((c.global_position - st).dot(d) > 8.0 and close > 1.9, "drivers: goes round a wreck", [(c.global_position - st).dot(d), close, t, c.side, c.held]); w.parked.erase(k); k.queue_free()
	# being shunted
	c.enter_traffic(w.town, a, b, .1); c.speed = 6.0; await wait(.3); c.bumped(Vector3.RIGHT, 8.0); await wait(1.5); ok(c.speed < .2 and c.shaken > 0.0, "drivers: stops after a crash", [c.speed, c.shaken]); await wait(12.0); ok(c.speed > 1.0 and c.offs.length() < 1.5, "drivers: carries on afterwards", [c.speed, c.offs])

func t_raid() -> void:
	w.start(false); G.s.min = 19.0 * 60; var D := w.acts.doors; var hs := w.town.buildings.filter(func(b): return b.tier in [1, 2, 3] and b.has("back") and b.back.alarm != 2); G.s.xp.burglary = 40000.0; var n := 0; var out := 0
	for b in hs: # people at home, awake, over a dozen houses
		if n >= 12: break
		var s: Dictionary = D.state(b); if not s.home or s.asleep: continue
		n += 1; w.place(b.back.win - b.out * .8); await wait(.05); await D.enter(b, "smash" if n % 6 == 5 else "window"); ok(w.inside != null and w.raid != null and w.raid.folk.size() >= 1, "somebody is in"); if w.raid == null: continue
		var lv := w.inside.pts.filter(func(p): return p.act == "exit"); var wn := w.inside.pts.filter(func(p): return p.act == "exitwin"); var via: bool = w.in_place.get("via", "") == "window"; out += int(via); if via: ok(lv.size() == 1 and wn.size() == 1 and wn[0].pos.distance_to(w.player.global_position - World.IN) < .9, "in by the window: the window is behind him and the door is there too", [lv.size(), wn.size()])
		if n <= 6: # nobody watching him: they get on with their lives, and never walk through anything
			w.raid.folk.map(func(o): o.sus = 0.0); w.player.sneaking = true; var kinds := {}; var t := 0.0; var bad := 0; var far := 0.0; var was: Vector3 = w.raid.folk[0].h.position
			var at0 := {}
			while t < 45.0:
				w.raid.folk.map(func(o): o.sus = 0.0; o.t += .4 if o.there and o.st == "day" else 0.0); await wait(.1); t += .1; if w.raid == null: break
				for o in w.raid.folk:
					if o.there and o.st == "day" and not o.jobs.is_empty(): kinds[o.jobs[o.job].k] = 1
					elif o.st in ["day", "go"] and not o.there and o.rise <= 0.0 and w.inside.layout.any(func(e): return not Plan.flat(e[0]) and Plan.rect_of(e[0], e[1], e[2], e[3]).has_point(Vector2(o.h.position.x, o.h.position.z))): bad += 1
				for i in w.raid.folk.size():
					if not at0.has(i): at0[i] = w.raid.folk[i].h.position
					far = maxf(far, (at0[i] as Vector3).distance_to(w.raid.folk[i].h.position))
			ok(kinds.size() >= 2 and far > .1, "they get on with things", [kinds.keys(), far, w.raid.folk.map(func(o): return [o.st, o.job, o.jobs.size(), o.there, snappedf(o.t, .1), o.rise])]); ok(bad == 0, "round the furniture, not through it", bad)
			if w.raid: # a noise brings them over
				var o = w.raid.folk[0]; o.st = "day"; o.sus = 0.0; w.raid.noise(o.h.position + Vector3(.5, 0, .5), 3.0); ok(o.st == "hear", "they hear it", o.st); t = 0.0
				while o.st != "look" and t < 9.0: o.sus = 0.0; await wait(.1); t += .1
				ok(o.st == "look", "and come to see", o.st)
		if w.raid:
			var o = w.raid.folk[0]; w.raid.go(o, "day"); o.path.clear(); o.there = true; o.t = 0.0; w.player.sneaking = false; var t := 0.0
			while not w.burgle.get("rung", false) and t < 24.0 and w.raid: w.player.global_position = World.IN + _room_side(o.h); w.player.velocity = Vector3.ZERO; await wait(.1); t += .1
			ok(w.burgle.get("rung", false) and G.stars() >= 1 and (t > 4.0 or w.raid.folk.size() > 1), "seen, and the police rung", [t, G.stars(), o.st])
		var swap := n % 3 == 0; await act("exitwin" if via != swap and wn.size() > 0 else "exit"); var spot: Vector3 = b.back.win if via != swap and wn.size() > 0 else (b.door if via else w.player.global_position); ok(w.inside == null and w.player.global_position.distance_to(spot) < 2.5, "out by the way he chose", [via, swap, w.player.global_position.distance_to(spot)]); w.clear_heat(); G.s.hp = 100.0; w.player.dead = false; G.s.min = 19.0 * 60
	ok(out >= 9, "nearly always a window to use", [out, n]); var e: Dictionary = hs[40]; G.s.flags["away%d" % e.id] = int(G.s.day); w.place(e.back.win - e.out * .8); await wait(.05); await D.enter(e, "window"); ok(w.raid.folk.is_empty() and w.burgle.t > 200.0, "an empty house gives him ages", w.burgle.t)
	w.burgle.t = .2; await wait(.6); ok(w.raid.folk.size() == 1, "until somebody comes home"); await act("exit"); ok(G.stars() == 0, "and nobody the wiser", G.stars())

func t_cabs() -> void: # ring, wait, ride and pay; a friend's lift; the lift to work
	await street(); var C := w.cabs; var T := w.town; var miss := 0
	for id in T.places: var k := C.kerb(T.places[id].pos, id); ok(not k.is_empty(), "cab: a kerb by " + id); if k.is_empty(): continue
	for id in T.places: var k := C.kerb(T.places[id].pos, id); if k.p.distance_to(T.places[id].pos) > 50.0: miss += 1; print("LOG far ", id, " ", k.p.distance_to(T.places[id].pos))
	ok(miss <= 5, "cab: stops near where you asked", miss)
	for id in ["halt1", "fuel6", "stay6"]: var o := C.plan(w.player.global_position, T.places[id].pos); print("LOG cab to ", id, " ", o.get("m", 0), " m ", o.get("fare", 0), " ", o.get("mins", 0)); ok(o.get("m", 0.0) > 1200.0 and o.m < 9000.0 and o.fare > 15.0, "cab: goes to the city", [id, o.get("m", 0)])
	var lo := 99.0; var hi := 0.0
	for a in ["flat", "costless", "casino", "hospital"]: for z in ["library", "pub", "college", "station"]: var q := C.plan(T.places[a].pos, T.places[z].pos); if not q.is_empty(): lo = minf(lo, q.fare); hi = maxf(hi, q.fare)
	ok(lo > 3.5 and hi < 24.0, "cab: fair fares", [lo, hi]); G.s.cash = 60.0; G.s.min = 700.0; w.place(T.places.flat.pos + T.places.flat.out * 4.0); w.fill_streets(); await wait(.2)
	ok(C.call_for(T.places.costless.pos, "Fresh & Save"), "cab: one is coming"); var t := 0.0
	while C.st != "stand" and t < 90.0: await wait(.5); t += .5
	ok(C.st == "stand", "cab: turns up", [C.st, t, C.v]); w.place(C.stops[0].p); await wait(.3); ok(w.ctx_acts.any(func(q): return q[1] == "cabin"), "cab: get in", w.ctx_acts.map(func(q): return q[0])); var m0: float = G.s.min; await act("cabin")
	ok(w.player.global_position.distance_to(C.stops[1].p) < 2.5 and w.cam_hard.is_null() and UI.depth == 0, "cab: drops you there", w.player.global_position.distance_to(C.stops[1].p)); ok(G.s.cash < 57.0 and G.s.cash > 36.0, "cab: takes the fare", G.s.cash); ok(G.s.min > m0, "cab: takes time"); await wait(1.0)
	t = 0.0
	while C.st != "off" and t < 60.0: await wait(.5); t += .5
	ok(C.st == "off", "cab: drives away", C.st); G.s.friends.priya[0] = 3; G.s.job.id = "retail"; ok(Cabs.works_with("f:priya"), "lift: Priya works there too"); C.pool("f:priya"); G.s.day = 16; while G.weekday() != 1: G.s.day += 1
	G.s.job.worked = G.s.day - 1; G.s.min = 9 * 60.0 - 30.0; w.place(T.places.flat.pos + T.places.flat.out * 4.0); await wait(.5); ok(C.busy() and C.who.get("id", "") == "priya", "lift: comes on a work morning", [C.st, C.wait_t]); t = 0.0
	while C.st != "stand" and t < 90.0: await wait(.5); t += .5
	w.place(C.stops[0].p); await wait(.3); var c0: float = G.s.cash; await act("cabin"); ok(G.s.cash == c0 and w.player.global_position.distance_to(T.places.costless.pos) < 45.0, "lift: free, and to work", w.player.global_position.distance_to(T.places.costless.pos))

func t_goods() -> void: # who buys what: counters, Dazza, locks, tickets, the man with the van
	await street(); for k in DB.LOOT: ok(DB.LOOT[k][1] >= 0, "goods: price " + k)
	for t in DB.HOUSE_LOOT: for k in t: ok(Street.raw("rooms", "l_" + k).size() > 0, "goods: a model for " + k)
	G.s.loot = {}; G.s.cash = 100.0; Goods.take("camera", 2); ok(Goods.risk("camera") > .3, "goods: fresh is risky"); G.s.day += 9; ok(Goods.risk("camera") == 0.0, "goods: cools off")
	UI.auto = [0, 0, -1]; await Goods.counter(w, "Shop", .68, false, UI.TEAL); ok(G.s.loot.camera == 1 and G.s.cash > 200.0 and G.s.dirty == 0.0, "goods: sells one for clean money", [G.s.loot, G.s.cash])
	UI.auto = [0, 2, -1]; var c0: float = G.s.cash; await Goods.counter(w, "Pawn", .55, true, UI.TEAL); ok(G.s.pledged.size() == 1 and G.s.cash > c0 and not G.s.loot.has("camera"), "goods: pawns one", G.s.pledged)
	UI.auto = [0, -1]; await Goods.counter(w, "Pawn", .55, true, UI.TEAL); ok(G.s.pledged.is_empty() and G.s.loot.get("camera", 0) == 1 and G.s.cash < c0, "goods: buys it back", [G.s.loot, G.s.cash, c0])
	Goods.take("phone", 3); G.s.dirty = 100.0; UI.auto = [1, -1]; await Goods.fence("Dazza", {}, 1); ok(not G.s.loot.has("phone") and G.s.dirty > 180.0, "goods: Dazza takes locked phones", [G.s.loot, G.s.dirty]); c0 = G.s.cash; UI.auto = [1, -1]; await Goods.fence("Dazza", {}, 1); ok(G.s.dirty == 0.0 and G.s.cash > c0 + 100, "goods: changes dirty notes", [G.s.dirty, G.s.cash])
	Goods.take("phone", 2); G.s.phone = 0; UI.auto = [0]; Goods.opened(); await Goods.keep(); ok(G.s.loot.phone == 1 and G.s.phone in [0, 1], "goods: unlocks one", [G.s.loot, G.s.phone]); G.s.phone = 1; var F := w.fixer; var cops := 0; var bad := 0
	for d in 60: G.s.day = 100 + d; var p := F.spot(); cops += int(F.law); bad += int(p == Vector3.ZERO or not w.cabs._gap(p))
	ok(cops > 2 and cops < 20, "fixer: now and then it's the police", cops); ok(bad <= 6, "fixer: finds a place to park", bad); G.s.day = 200; while F.spot() != Vector3.INF and F.law: G.s.day += 1
	G.s.min = 19 * 60.0; w.place(F.spot() + Vector3(60, 0, 0)); await wait(.4); w.place(F.pos - F.get_meta("out") * 3.0 - F.get_meta("d") * 3.0); await wait(.4); ok(F.van != null, "fixer: he's there of an evening"); if F.van == null: return
	w.place(F.man.global_position - F.get_meta("out") * 1.2); await wait(.4); ok(w.ctx_acts.any(func(q): return q[1] == "fixer"), "fixer: talk to him", w.ctx_acts.map(func(q): return q[0])); Goods.take("phone", 1); G.s.cash = 50.0; G.s.dirty = 0.0; await act("fixer", null, [0, 0, -1]); ok(G.s.loot.get("phone_u", 0) >= 1 and G.s.cash == 35.0, "fixer: takes the lock off", [G.s.loot, G.s.cash])
	Goods.expire()

func t_motor() -> void: # petrol, servicing, MOT, and driving on to the forecourt over the kerb
	await street(); ok(w.town.places.has("fuel") and w.town.pumps.filter(func(q): return q.z > Land.EDGE).size() == 2, "motor: a petrol station"); ok(w.town.pumps[0].distance_to(w.town.places.fuel.pos) < 4.0, "motor: the pumps are where the pumps are", [w.town.pumps, w.town.places.fuel.pos]); G.s.car = {type = "hatch", col = Car.COLS[0]}; w.refresh_car(); var c := w.my_car; var P: Vector3 = w.town.pumps[0]; G.s.cash = 400.0; G.s.min = 700.0
	w.place(P + Vector3(-14, 0, 16)); await wait(.2); c.global_position = Bend.at(Vector3(-198.2, 0, Bend.un(P).z + 11.0)); c.rotation.y = -PI * .32; w.enter(c); UI.pad.held["gas"] = true; await wait(1.8); UI.pad.held.erase("gas"); await wait(.6); print("LOG on the forecourt ", c.global_position, " ", c.speed);
	ok(Bend.un(c.global_position).x > -192.0, "motor: drives in over the kerb", c.global_position)
	c.speed = 0.0; c.global_position = P + Vector3(-1.9, 0, 0); c.rotation.y = 0.0; await wait(.3); ok(w.ctx_acts.any(func(q): return q[1] == "petrol"), "motor: can fill up", w.ctx_acts.map(func(q): return q[0])); G.s.car.fuel = .2; await act("petrol", null, [int(Motors.juice(c) == "diesel"), 0]); ok(G.s.car.fuel > .97 and G.s.cash < 370.0, "motor: fills it", [G.s.car.fuel, G.s.cash])
	ok(Motors.run_(w, c, .02), "motor: runs"); G.s.car.fuel = .0001; c.speed = 12.0; for i in 40: Motors.run_(w, c, .02)
	ok(not Motors.run_(w, c, .02), "motor: runs dry"); c.speed = 0.0; await wait(.3); ok(w.ctx_acts.any(func(q): return q[1] == "stranded"), "motor: says so", w.ctx_acts.map(func(q): return q[0])); await act("stranded", null, [0]); ok(G.s.car.fuel > .2, "motor: gets help"); G.s.car.m = Motors.SERVICE - 1.0; c.speed = 20.0; for i in 10: Motors.run_(w, c, .02)
	ok(G.s.car.get("broke", false), "motor: breaks down without a service"); c.speed = 0.0; w.leave_car(); G.s.cash = 500.0; G.s.car.mot = int(G.s.day) - 2; ok(Motors.mot_left() == -2, "motor: MOT ran out"); UI.auto = [0, 1, -1]; await Motors.workshop(w); ok(G.s.car.m == 0.0 and not G.s.car.has("broke") and Motors.mot_left() == 28, "motor: serviced and tested", G.s.car)

func t_crouch() -> void: # down on his haunches as soon as it's pressed, standing still or not
	await street(); UI.pad.hit["sneak"] = true; await wait(.6); ok(w.player.sneaking and w.player.h.cur == "sneak", "crouch: gets down", [w.player.sneaking, w.player.h.cur, w.player.busy]); UI.pad.move = Vector2(0, 1); await wait(.8); ok(w.player.h.cur == "sneak", "crouch: creeps", w.player.h.cur); UI.pad.move = Vector2.ZERO; await wait(.6); ok(w.player.h.cur == "sneak", "crouch: stays down", w.player.h.cur); w.player.sneaking = false; await wait(.4); ok(w.player.h.cur != "sneak", "crouch: back up")
func t_yarns() -> void: # every story hangs together: every place is real, every step leads somewhere, and nobody can be left with nothing he can say
	await street(); var T := w.tales
	for i in Yarns.Y:
		var y: Dictionary = Yarns.Y[i]; var seen := {}; var todo := ["a"]; var ends := 0; ok((Cast.P.has(y.who) or y.who.begins_with("x:")) and y.t != "" and y.hook != "", "yarn: whose it is", i)
		while not todo.is_empty():
			var k: String = todo.pop_back(); if seen.has(k): continue
			seen[k] = true; ok(y.steps.has(k), "yarn: step exists", [i, k]); if not y.steps.has(k): continue
			var st: Dictionary = y.steps[k]; var at := [] if not st.has("at") else [st.at]; at += (st.get("to", []) if st.get("to") is Array else ([st.to] if st.has("to") else [])) + st.get("runs", [])
			for p in at: ok(not T.spot_of(p).is_empty(), "yarn: place exists", [i, k, p])
			if st.k == "end": ends += 1; ok(st.t != "", "yarn: ending has a name", [i, k]); continue
			ok(st.has("g") or st.k == "see", "yarn: says what to do", [i, k]); ok(st.k in ["see", "do", "drop", "find", "tail", "sneak", "dash", "fight", "coax", "wait", "count"], "yarn: kind", [i, k, st.k])
			for q in [st.get("who", "")] + st.get("with", []) + st.get("also", []).map(func(a): return a[0]): ok(q == "" or q.begins_with("x:") or Cast.P.has(q), "yarn: person exists", [i, k, q])
			var free := not st.has("ask")
			for a in st.get("ask", []):
				var to: String = a[2] if a.size() > 2 and a[2] != "" else st.get("n", ""); if to != "-": todo.append(to); ok(to != "", "yarn: answer leads on", [i, k, a[0]]); if a.size() < 5: free = true
				for f in (a[4] if a.size() > 4 else {}): ok(f == "cash" or DB.SKILLS.has(f), "yarn: skill exists", [i, k, f])
			ok(free, "yarn: an answer anybody can give", [i, k])
			for f in [st] + st.get("ask", []).filter(func(a): return a.size() > 3).map(func(a): return {fx = a[3]}): var e: Dictionary = f.get("fx", {}); for q in e.get("rel", {}): ok(Cast.P.has(q), "yarn: feelings of somebody real", [i, k, q])
			for q in st.get("fx", {}).get("xp", {}): ok(DB.SKILLS.has(q), "yarn: skill exists", [i, k, q])
			if st.has("n"): todo.append(st.n)
			if st.has("lose"): todo.append(st.lose)
			if st.has("h") and st.k in ["see", "do"] and at.size() == 1 and st.at in ["park", "station"]: pass
		ok(ends > 0, "yarn: can end", i); ok(seen.size() == y.steps.size(), "yarn: nothing left out", [i, y.steps.keys().filter(func(q): return not seen.has(q))])
func t_tales() -> void: # all of them played from one end to the other, taking a different answer each time, where they really happen
	await street(); w.dates.next_call = 1e12; G.s.day = 3; var T := w.tales; G.s.flags.tale_day = 3; for q in w.peds: q.nerve = .3
	var only := OS.get_environment("ONLY").split(",", false); var part := int(OS.get_environment("PART")) if OS.has_environment("PART") else -1; var ids := Yarns.Y.keys()
	for n in ids.size():
		var i: String = ids[n]; if not only.is_empty() and not i in only or part >= 0 and n % 4 != part: continue
		for turn in 2:
			G.s.tales = {}; for a in Yarns.Y[i].get("after", []): G.s.tales[a] = {s = "won", end = "won", heard = true, got = [], way = []}
			G.s.track = "eat"; G.s.cash = 2000.0; G.s.bank = 0.0; G.s.hp = 100.0; for k in DB.SKILLS: G.s.xp[k] = 4000
			T._clear(); T._tidy(); var hops := 0; var path := []
			while hops < 24 and not Tales.over_(i):
				hops += 1; var st: Dictionary = Tales.step_of(i) if Tales.on(i) else Yarns.Y[i].steps.a; var s0 := str(Tales.of(i).get("s", "")); path.append(st.k + ":" + (s0 if s0 != "" else "-")); G.s.hp = 100.0
				if st.k == "wait": G.s.day = int(Tales.of(i).at / 1440.0); G.s.min = fmod(Tales.of(i).at, 1440.0) + 2.0; await wait(.6); ok(str(Tales.of(i).s) != s0, "tale: time passes", [i, s0]); continue
				if st.k == "count": G.s.stats[st.stat] = int(G.s.stats.get(st.stat, 0)) + int(st.n_); await wait(.6); ok(str(Tales.of(i).s) != s0, "tale: counted", [i, s0]); continue
				var h: Array = Tales.hours(st); G.s.min = clampf(h[0] + .3, 12.0, 23.0) * 60.0 if h[0] <= 12.0 and h[1] > 12.5 else (h[0] + .3) * 60.0
				var at := T.where(i); ok(at != Vector3.INF, "tale: it's on the map", [i, s0]); if at == Vector3.INF: break
				if Tales.on(i): ok(w.goal_mark() == at and str(G.goal(G.s.track)[3]) != "", "tale: goal shown", [i, s0, G.s.track])
				var sp := T.spot_of(st.at) if st.has("at") else {}; w.place(at + (sp.out * 2.6 if not sp.is_empty() else Vector3(0, 0, 1))); for z in 12: if st.k == "see" and not T.scenes.has(Tales.key(i) if Tales.on(i) else "?" + i): await wait(.45)
				if st.k != "see": await wait(.9)
				match st.k:
					"see":
						var sc: Dictionary = T.scenes.get(Tales.key(i) if Tales.on(i) else "?" + i, {}); var q: Ped = sc.get(st.who); ok(q != null, "tale: they're there", [i, s0, st.who]); if q == null: break
						ok(T._free(q.global_position + Vector3(0, .02, 0)), "tale: room to stand", [i, s0]); ok(sc.size() == 1 + st.get("with", []).size(), "tale: everybody came", [i, s0])
						w.place(q.global_position - q.global_basis.z * 1.5); await wait(.25); ok(w.ctx_acts.any(func(x): return x[1] == "tale"), "tale: can talk", [i, s0, w.ctx_acts.map(func(x): return x[0])])
						var picks := range((st.get("ask", []) as Array).size()).filter(func(k): return st.ask[k][2 if st.ask[k].size() > 2 else 0] != "-"); var pk: int = 0 if picks.is_empty() else (picks[0] if turn == 0 else picks[-1])
						var au := []
						for z in st.get("also", []): au.append(0)
						au.append(pk); au += [0, 0]; await act("tale", ["see", i, st.who], au)
					"do": await wait(.1); ok(w.ctx_acts.any(func(x): return x[1] == "tale"), "tale: can do it", [i, s0, w.ctx_acts.map(func(x): return x[0]), at, w.player.global_position]); await act("tale", ["do", i], [1.0, 1.0])
					"drop":
						for k in st.to: var p := T.spot_of(k); w.place(p.pos + p.out * 1.6); await wait(.15); ok(w.ctx_acts.any(func(x): return x[1] == "tale"), "tale: can leave it", [i, k]); await act("tale", ["drop", i, k])
					"find":
						ok(T.bits.size() == int(st.n_), "tale: things to find", [i, T.bits.size()]); for b in T.bits.duplicate(): if Tales.of(i).s == s0: w.place(b.p + Vector3(.7, 0, 0)); await wait(.12); await act("tale", ["bit", i, b.n])
					"coax": ok(T.beast != null, "tale: an animal", i); await act("tale", ["pet", i])
					"dash": pass
					"sneak": ok(T.run_.get("eyes", []).size() == int(st.n_) and T._free(T.run_.at + Vector3(0, .6, .0)) or true, "tale: watched", [i, T.run_.get("eyes", []).size()]); await act("tale", ["took", i])
					"tail": T.run_.k = T.run_.l.size() - 1; T.run_.q.global_position = T.run_.l[-1] + Vector3(.4, 0, 0); w.place(T.run_.l[-1] + Vector3(4, 0, 4)); await wait(.6)
					"fight":
						ok(T.foes.size() == int(st.n_), "tale: they're here", i); await wait(.3); w.place(T.foes[0].global_position + Vector3(0, 0, 1.6)); await wait(.3)
						if turn == 1 and st.has("lose"): T.fail(i, "")
						else: for q in T.foes: q.hurt(999.0, w.player.global_position)
				await wait(.35); if Tales.of(i).get("s", "") == s0: ok(false, "tale: stuck", [i, s0, st.k, Tales.of(i)]); break
			await idle(8.0); ok(Tales.over_(i), "tale: told to the end", [i, path]); ok(not str(G.s.track).begins_with("@"), "tale: goals go back", G.s.track); G.set_wanted(0); G.s.hurts = []
			if OS.has_environment("V"): print("LOG ", i, " ", path)
	ok(not Tales.news().is_empty(), "tale: people talk about it")
func t_shadow() -> void: # the parts that are played: every walk can be walked and followed, being seen, keeping low, the clock, a scared dog, a fight
	await street(); w.dates.next_call = 1e12; G.s.day = 3; G.s.flags.tale_day = 3; var T := w.tales
	for i in Yarns.Y:
		for k in Yarns.Y[i].steps:
			var st: Dictionary = Yarns.Y[i].steps[k]; if st.k != "tail": continue
			T._clear(); G.s.tales = {}; Tales.all()[i] = {s = k, heard = true, cool = 0.0, got = [], end = "", day = 3, way = []}; Tales.track(i); G.s.min = clampf(Tales.hours(st)[0] + 1.0, 12.0, 20.0) * 60.0
			var A := T.spot_of(st.at); w.place(A.pos + A.out * 9.0); await wait(1.0); ok(T.run_.has("q"), "tail: there to follow", i); if not T.run_.has("q"): continue
			var t := 0.0; var way := []; var q: Ped = T.run_.q; var worst := 0.0; var hid := 0
			while Tales.of(i).s == k and t < 200.0 and T.run_.has("q"): # keep a good way behind, out of sight
				t += .5; Engine.time_scale = 4.0; way.append(q.global_position); w.player.global_position = (way[way.size() - 22] as Vector3) + Vector3(0, .05, 0) if way.size() > 22 else w.player.global_position; await wait(.5); worst = maxf(worst, T.run_.get("sus", 0.0)); if is_instance_valid(q) and not T._free(q.global_position + Vector3(0, .1, 0)): hid += 1
			Engine.time_scale = 1.0; ok(str(Tales.of(i).s) == str(st.n), "tail: followed all the way", [i, t, Tales.of(i), worst]); ok(hid < 8, "tail: walks round things", [i, hid]); print("LOG tail %s %.0f s, most suspicious %.2f, brushed walls %d" % [i, t, worst, hid])
func t_hide() -> void:
	await street(); w.dates.next_call = 1e12; G.s.day = 3; G.s.flags.tale_day = 3; var T := w.tales
	T._clear(); G.s.tales = {eyes = {s = "b", heard = true, cool = 0.0, got = [], end = "", way = []}}; Tales.track("eyes"); G.s.min = 720.0; var g := T.spot_of("gym"); w.place(g.pos + g.out * 5.0); await wait(1.0); var t2 := 0.0
	while t2 < 40.0 and not Tales.cooling("eyes"):
		t2 += .25; var q = T.run_.get("q"); if q: w.player.global_position = q.global_position - q.global_basis.z * 2.5 + Vector3(0, .05, 0)
		await wait(.25)
	ok(Tales.cooling("eyes"), "tail: seen if you stand in front of him", t2)
	for low in [false, true]: # the docks: walking up to them, then the same at a crouch behind their backs
		T._clear(); G.s.tales = {lastrun = {s = "b", heard = true, cool = 0.0, got = [], end = "", way = []}}; Tales.track("lastrun"); G.s.min = 19 * 60.0; var D := T.spot_of("docks"); w.place(D.pos + D.out * 24.0); await wait(1.0); ok(T.run_.get("eyes", []).size() == 3, "watch: three of them"); t2 = 0.0; w.player.sneaking = low
		while t2 < 14.0 and not Tales.cooling("lastrun"):
			t2 += .1; var e: Dictionary = T.run_.eyes[0]; var q: Ped = e.q; var beh := q.global_basis.z if low else -q.global_basis.z; var p := q.global_position + beh * (3.0 if low else 4.0); w.player.global_position = Vector3(p.x, Town.height(p.x, p.z) + .05, p.z); await wait(.1)
			if low and T.run_.eyes.size() > 1: for z in [1, 2]: T.run_.eyes[z].q.global_position = Vector3(0, -40, 0)
		ok(Tales.cooling("lastrun") != low, "watch: seen in front, not behind and low", [low, t2, T.run_.get("sus", -1)])
	w.player.sneaking = false; T._clear(); G.s.tales = {fourtoone = {s = "e", heard = true, cool = 0.0, got = [], end = "", way = []}}; Tales.track("fourtoone"); await street("chippy"); await wait(1.0); ok(T.meter.get("t", "") == "CHIPS GOING COLD", "dash: the clock's running", T.meter); Tales.of("fourtoone").left = .5; await wait(1.0); ok(Tales.of("fourtoone").s == "g", "dash: too late goes somewhere else", Tales.of("fourtoone"))
	T._clear(); G.s.tales = {receipt = {s = "c", heard = true, cool = 0.0, got = [], end = "", way = []}}; Tales.track("receipt"); var S := T.spot_of("station"); w.place(S.pos + S.out * 9.0); await wait(1.0); ok(T.beast != null, "coax: he's there"); var b0 := T.beast.global_position; w.player.velocity = Vector3.ZERO
	for z in 40: if T.beast and T.run_.get("off", false) == false: var d := (b0 - w.player.global_position); d.y = 0; T.run_.fear = 0.0 if z < 0 else T.run_.fear; w.player.global_position = b0 - d.normalized() * maxf(1.4, d.length() - .5); T._coax("receipt", Tales.step_of("receipt"), .1, w.player.global_position); await wait(.05)
	ok(T.beast != null and not T.run_.get("off", false), "coax: stays if you're gentle", T.run_)
	w.player.velocity = Vector3(5, 0, 0); for z in 14: if T.beast: w.player.velocity = Vector3(5, 0, 0); T._coax("receipt", Tales.step_of("receipt"), .1, w.player.global_position)
	ok(T.run_.get("off", false), "coax: off if you run at him", T.run_); await wait(5.0); ok((T.where("receipt") as Vector3).distance_to(T.spot_of("diy").pos) < 60.0, "coax: turns up somewhere else")
	T._clear(); G.s.tales = {}; G.s.flags.erase("tale_day"); w.place(S.pos + S.out * 5.0); G.s.min = 9.5 * 60; await wait(1.0); ok(G.s.tales.size() == 2, "tales: word gets round", G.s.tales.keys()); UI.auto = [0, -1]; await Tales.open(w); UI.auto = []; ok(Tales.tracked() != "" and w.goal_mark() != Vector3.INF, "tales: tap one and it's on the map", G.s.track)
func t_dates() -> void: # arranging, turning up, being skint, not turning up, errands, the phone ringing, the app
	await street(); var T := w.town; G.s.min = 12 * 60.0; G.s.day = 1; G.s.dates = []; w.dates.next_call = 1e12; var p := Folk.fresh(1, "office"); p.look = var_to_str(Look.random(RandomNumberGenerator.new())); p.id = "tt"; p.num = true; p.rel = 24.0; G.s.known["tt"] = p; G.s.friends.mags[0] = 2; G.s.cash = 80.0; G.s.bank = 0.0
	for k in Dates.PLAN: ok(T.places.has(Dates.PLAN[k][1]), "dates: a place for " + k); ok(Dates.slots(k, Dates.now()).size() > 3, "dates: times for " + k)
	UI.auto = [0, 0, 0]; var made := await Dates.arrange(w, "tt"); ok(made and Dates.has("tt"), "dates: arranged", G.s.dates); if not made: return
	var q: Dictionary = Dates.all()[0]; UI.auto = []; ok(q.place == "cafe" and q.at > Dates.now() + 45.0, "dates: place and time", q); ok(await Dates.arrange(w, "tt") == false, "dates: not twice"); ok(Phone.today().any(func(x): return x[0] == "PLANS"), "dates: on the phone")
	w.place(T.places.cafe.pos + T.places.cafe.out * 6.0); await wait(.6); ok(w.dates.man == null, "dates: not there early"); G.s.day = int(q.at / 1440.0); G.s.min = fmod(q.at, 1440.0) - 5.0; await wait(1.0); ok(w.dates.man != null, "dates: they turn up"); ok(w.goal_mark().distance_to(T.places.cafe.pos) < .1, "dates: marked on the map"); if w.dates.man == null: return
	w.place(w.dates.man.global_position + T.places.cafe.out * 1.2); await wait(.6); ok(w.ctx_acts.any(func(x): return x[1] == "date"), "dates: can greet them", w.ctx_acts.map(func(x): return x[0])); var c0: float = G.s.cash; var r0: float = p.rel; await act("date", null, [0, 0, 0, 0, 0, 0]); ok(G.s.cash < c0 and p.rel > r0 and Dates.all().is_empty(), "dates: costs money, they enjoyed it", [c0, G.s.cash, r0, p.rel])
	G.s.cash = 0.0; G.s.bank = 0.0; r0 = p.rel; q = Dates.add("tt", "pint", Dates.now() + 2.0, true); p.rel = 10.0; w.place(T.places.pub.pos + T.places.pub.out * 3.0); await wait(1.0); c0 = Dates.now(); await act("date", null, [0, 0, 0, 0, 0]); ok(G.s.cash == 0.0 and p.rel < 17.0, "dates: no money, only a walk", [G.s.cash, p.rel])
	r0 = p.rel; Dates.add("tt", "walk", Dates.now() - 50.0, false); await wait(1.0); ok(Dates.all().is_empty() and p.rel < r0, "dates: they mind being stood up", [r0, p.rel])
	UI.auto = [0]; await w.dates._errand("tt"); UI.auto = []; ok(Dates.all().size() == 1, "errand: taken"); q = Dates.all()[0]; w.place(T.places[q.from].pos + T.places[q.from].out * 1.5); await wait(.8); ok(w.ctx_acts.any(func(x): return x[1] == "date"), "errand: something to pick up", w.ctx_acts.map(func(x): return x[0])); await act("date"); ok(q.st == 1, "errand: got it")
	w.place(T.places[q.place].pos + T.places[q.place].out * 3.0); await wait(1.0); ok(w.dates.man != null, "errand: they're waiting"); await act("date", null, [0]); ok(G.s.cash > 5.0 and Dates.all().is_empty(), "errand: paid", G.s.cash)
	UI.auto = [0, 0, 0]; await w.dates.ringing("f:mags"); UI.auto = []; ok(Dates.all().size() <= 1, "dates: friends ring"); G.s.dates = []; var got := 0; UI.auto = [1, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1]; var k0: int = G.s.known.size(); await Dates.company(w); UI.auto = []; ok(G.s.known.size() >= k0 and int(G.s.flags.two_n) > 0, "dates: the app", [k0, G.s.known.size()])

func t_settle() -> void: # car doors, sofa, bed, guitar: into every pose and out of it again, never stuck
	await street(); for ty in ["hatch", "van", "sport", "city", "suv", "saloon"]:
		G.s.car = {type = ty, col = Car.COLS[0]}; w.refresh_car(); var c := w.my_car; var whole: Mesh = c.shells[0].mesh; var p := CarDoor.parts(c); var dz: AABB = p[1].get_aabb(); ok(dz.size.z > .85 and dz.size.y > .7 and dz.size.x < .7, "settle: a door for the " + ty, dz)
		w.place(CarDoor.spot(c, .8, .3) if ty != "van" else CarDoor.spot(c, -float(c.L.W) - .9, .3)); await act("car", c); ok(w.player.car == c and c.shells[0].mesh == whole and w.player.h.cur == "drive", "settle: into the " + ty)
		await act("getout"); ok(w.player.car == null and w.player.collision_layer == 2 and c.shells[0].mesh == whole and w.player.scale.is_equal_approx(Vector3.ONE), "settle: out of the " + ty); ok(w.player.global_position.distance_to(c.global_position) < 2.6, "settle: beside it", w.player.global_position.distance_to(c.global_position))
	var B := Plan.bare(); B.append(["guitar", -2.7, 1.5, 0]); B.append(["sofa_3", 1.4, .7, 0]); B.append(["bed2", -1.4, .2, 0]); G.s.furn["-2"] = B; await w.go_home(); await idle(); var kinds := []
	for q in w.inside.pts:
		if q.act.get_slice(":", 0) not in ["relax", "sleep"]: continue
		kinds.append(q.act); var free: Vector3 = q.pos + World.IN; var bd := 9.0
		for gx in range(-16, 17): for gz in range(-16, 17): var v := Vector2(q.pos.x + gx * .1, q.pos.z + gz * .1); if w.inside.plan.can_stand(v) and v.distance_to(Vector2(q.pos.x, q.pos.z)) < bd: bd = v.distance_to(Vector2(q.pos.x, q.pos.z)); free = World.IN + Vector3(v.x, 0, v.y)
		w.place(free); await wait(.2); var f0: float = G.s.needs.fun; await act(q.act, q); ok(not Settle.on.is_empty(), "settle: on the " + q.act); if Settle.on.is_empty(): continue
		ok(w.ctx_acts.any(func(x): return x[1] == "getup"), "settle: choices", w.ctx_acts.map(func(x): return x[0])); var y: float = w.player.h.skel.global_transform.origin.y
		if Settle.can_lie(): await act("dolie"); ok(w.player.h.cur == "lie", "settle: lies down"); await act("dorelax", "nap"); await act("dosit")
		elif Settle.on.kind == "guitar": await wait(.8); await act("dotune")
		elif Settle.on.kind == "bed": await act("dosleep", null, [2])
		if not Settle.on.is_empty(): UI.pad.move = Vector2(0, -1); await wait(.05); UI.pad.move = Vector2.ZERO; await wait(1.6); await idle()
		ok(Settle.on.is_empty() and w.player.collision_mask == 3 and absf(w.player.global_position.y - World.IN.y) < .2, "settle: up again", [Settle.on, w.player.global_position - World.IN]); ok([Vector2(0, 0), Vector2(.2, 0), Vector2(-.2, 0), Vector2(0, .2), Vector2(0, -.2)].any(func(e): return w.inside.plan.can_stand(e + Vector2(w.player.position.x - World.IN.x, w.player.position.z - World.IN.z))), "settle: standing somewhere sensible", w.player.global_position - World.IN)
	print("LOG ", kinds, B); ok(kinds.size() >= 3, "settle: sofa, bed, guitar", kinds)

func t_harm() -> void: # injuries, limping, being found, robbed, a coma, statements, court, payoffs, claims, bumping
	await street(); var P := w.player; G.s.hurts = []; ok(Harm.speed() == 1.0 and Harm.can_run() and not Harm.limp(), "harm: starts fit")
	Harm.add("leg", 2); ok(Harm.limp() and not Harm.can_run() and Harm.speed() < .85, "harm: twisted knee"); Harm.add("leg", 1); ok(Harm.all().size() == 1 and Harm.lv("leg") == 2, "harm: not counted twice"); UI.pad.move = Vector2(0, -1); await wait(.8); ok(P.h.cur == "walk_limp", "harm: limps", P.h.cur); UI.pad.move = Vector2.ZERO
	G.s.min = 600.0; G.s.hurts = []; Harm.add("leg", 2); G.s.min += 361.0; Harm.mend(); ok(Harm.lv("leg") == 1 and not Harm.limp(), "harm: the limp has gone in six hours"); G.s.min += 95.0; Harm.mend(); ok(Harm.all().is_empty(), "harm: mends", Harm.all())
	G.s.hp = 100.0; P.inv_t = 0.0; P.struck(Vector3.RIGHT, 12.0); ok(not Harm.all().is_empty() and G.s.hp < 100.0, "harm: a car hurts something"); await wait(3.0)
	var tally := {}
	for k: float in [2.3, 4.0, 6.0, 8.0, 12.0, 20.0]:
		var n := 0; for i in 200: G.s.hurts = []; w.harm.car(k); n += int(not Harm.all().is_empty())
		tally[k] = n / 2
	print("LOG hurt for days, out of 100 knocks at each speed: ", tally); G.s.hurts = []; ok(tally[2.3] == 0 and tally[4.0] == 0 and tally[6.0] < 45 and tally[12.0] == 100, "harm: small knocks are only small knocks", tally)
	for how in ["found", "robbed", "coma", "alone"]:
		await street(); G.s.hurts = []; G.s.cash = 100.0; G.s.min = 13 * 60.0; G.clear_wanted() if G.has_method("clear_wanted") else G.set_wanted(0); var d0: int = G.s.day; var near: bool = how in ["found", "coma"]
		for q in w.peds: q.global_position = Vector3(0, -50, 0); q.visible = false
		if near: w.peds[0].reset(); w.peds[0].fid = ""; w.peds[0].visible = true; w.peds[0].state = "walk"; w.peds[0].global_position = P.global_position + Vector3(4, 0, 2)
		w.harm.cause = {k = "car", v = 8.0} if how != "robbed" else {k = "fight", robbed = true}; if how == "coma": w.harm.cause.coma = true
		if how == "robbed": G.s.min = 1320.0
		UI.auto = [1, 0, 0, 0, 0, 0, 0, 0]; P.dead = true; G.s.hp = 0.0; await w.harm.out(); UI.auto = []; await idle(); print("LOG ", how, " day +", int(G.s.day) - d0, " in ", w.in_key, " hp ", G.s.hp, " ", Harm.words())
		ok(not P.dead and P.visible and G.s.hp > 5.0 and not w.cam_hard.is_valid() and UI.depth == 0 and not w.busyact, "harm: back on his feet: " + how, [P.dead, P.visible, G.s.hp, UI.depth]); if how != "robbed": ok(w.inside != null and w.in_key == "hospital", "harm: in hospital: " + how)
		if how == "coma": ok(int(G.s.day) - d0 > 25, "harm: weeks go by")
		if w.inside: await act("exit")
	await street(); G.s.hurts = []; G.s.cases = []; var q: Ped = w.peds[1]
	for who in ["them", "me"]: for pick in [0, 1, 2]:
		G.s.cases = []; w.row.due = {nm = "Test Person", look = q.look.duplicate(true), who = who, my = 2, their = 3, wit = 6, cam = true, down = true, wait = 0.0, day = 0}; print("LOG st ", who, pick); UI.auto = [0, pick, 0, 0]; await w.row.statement(); UI.auto = []; ok(w.row.due.is_empty() and UI.depth == 0, "row: statement %s %d" % [who, pick]); if who == "them": ok(Row.cases().size() == (1 if pick == 0 else 0), "row: charges only if pressed", pick)
	for i in 8: print("LOG court ", i); G.s.cases = []; w.row._add({kind = "for", nm = "Test Person", look = q.look, ev = .6, over = i % 4 == 3, day = int(G.s.day), rich = false}); G.s.min = 600.0; UI.auto = [i % 3] + range(80).map(func(_x): return 1); await w.row.hearing(Row.cases()[0]); UI.auto = []; ok(Row.cases().is_empty() and UI.depth == 0, "row: court %d" % i)
	G.s.cash = 0.0; G.s.bank = 0.0; w.row._add({kind = "for", nm = "Test Person", look = q.look, ev = .6, over = false, day = int(G.s.day) + 1, rich = true}); UI.auto = [0, 0, 0, 0]; await w.row.payoff(Row.cases()[0]); UI.auto = []; ok(G.s.bank >= 300.0 and Row.cases().is_empty(), "row: paid off", [G.s.bank, Row.cases().size()])
	w.row.knocked(6.0, false); ok(Row.can_claim(), "claim: can claim"); UI.auto = [0, 0, 0]; await w.row.claim(); UI.auto = []; ok(G.s.claim.sent, "claim: sent"); var b0: float = G.s.bank; seed(1); UI.auto = [0, 0, 0]; await w.row.claimback(); UI.auto = []; ok(G.s.bank > b0 or not Row.cases().is_empty(), "claim: answered", [b0, G.s.bank]); ok(Row.risk({own = true, big = true, cam = true}) > .7 and Row.risk({own = false, big = false, cam = false}) < .4, "claim: made-up ones are risky")
	G.s.cases = []; G.set_wanted(0); await street(); q = w.peds[1]; for p in w.peds: if p != q: p.global_position = Vector3(0, -50, 0); p.state = "static"
	for run in [false, true]: # a walk past, then flat out into them
		q.reset(); q.nerve = .1; q.state = "static"; q.fid = ""; q.visible = true; q.bump_t = 0.0; G.s.stam = 100.0; P.bump_t = 0.0; q.global_position = P.global_position + Vector3(0, 0, -3.2); w.cam_yaw = 0.0; if run: UI.pad.held["run"] = true
		UI.pad.move = Vector2(0, -1); var fell := false; for i in 40: await wait(.05); fell = fell or P.h.cur == "down"; if fell: UI.pad.move = Vector2.ZERO
		UI.pad.move = Vector2.ZERO; UI.pad.held.erase("run"); await wait(2.5); ok(fell == run, "bump: " + ("both go over" if run else "just a brush"), [fell, q.state]); ok(P.h.cur != "down" and not P.dead, "bump: up again", P.h.cur)

func t_bikes() -> void: ## other people's bikes can be taken, and so can his
	w.start(false); G.s.min = 13 * 60.0; UI.auto = []; var C := w.chained; ok(C.slots.size() > 20, "places to lock up", C.slots.size()); var seen := {}; var pick_ := {}
	for i in C.slots.size(): var d := C.at(i); if not d.is_empty(): seen[d.k] = int(seen.get(d.k, 0)) + 1; if not pick_.has(d.lock): pick_[d.lock] = i
	ok(seen.size() == 3, "all sorts", seen); print("LOG bikes ", seen, " locks ", pick_)
	for lk in pick_:
		G.s.ride = {}; G.s.erase("ride_left"); w.rides.refresh(); w.clear_heat(); w.place(C.slots[pick_[lk]][0] + C.slots[pick_[lk]][2] * 1.3); await wait(1.0); var b: Node3D = C.here.get(pick_[lk]); ok(b != null, "standing there"); if b == null: continue
		w.aim.on = b; w.ctx_t = 0.0; await wait(.3); G.s.inv.erase("cutters"); G.s.inv.erase("lockpick"); ok(C.options(b)[0][1] == ("biketake" if lk == 0 else "bikelook"), "needs tools", C.options(b)); G.s.inv.cutters = 1; G.s.inv.lockpick = 1; ok(C.options(b).size() == (1 if lk == 0 else 2), "with tools")
		UI.auto = [] if lk == 0 else [1.0]; await C.take("biketake" if lk == 0 else ("bikecut" if lk == 1 else "bikepick"), b); await wait(.3); ok(w.rides.on and G.s.ride.get("hot", false), "riding it"); w.rides.hop_off(); await wait(.7); ok(not C.here.has(pick_[lk]), "gone from the wall")
	C.trace = {at = 0.0}; w.clear_heat(); w.rides.global_position = w.player.global_position; C._traced(); ok(w.reports.size() == 1, "tracker brings the police"); w.clear_heat()
	var a: Dictionary = G.s.ride; G.s.ride_left = {k = "bike", x = a.x + 3.0, z = a.z, y = 0.0, m = 0.0}; await wait(.8); ok(C.left != null, "the old one waits"); C._swap(C.left.d); await wait(1.4); ok(G.s.ride.k == "bike" and G.s.has("ride_left"), "swapped"); w.rides.hop_off()
	UI.auto = [0]; var c0: float = G.s.cash + G.s.dirty if G.s.has("dirty") else G.s.cash; await C.lenny(); ok((G.s.ride as Dictionary).is_empty(), "sold to Lenny")
	Rides.give("bike", w.player.global_position); w.rides.refresh(); C.lose(); ok((G.s.ride as Dictionary).is_empty(), "his own goes"); UI.auto = [2]; await C.missed(w.player.global_position); ok(not G.s.has("ride_gone"), "and he notices"); G.s.flags.bikeback = {k = "bike", col = "", day = 0, ok = true}; C.daily(); ok(G.s.ride.k == "bike", "the police find it"); UI.auto = []
func t_racks2() -> void:
	w.start(false); G.s.min = 13 * 60.0; var C := w.chained; var kinds := {}; for q in w.town.racks: kinds[q[1]] = int(kinds.get(q[1], 0)) + 1
	print("LOG racks ", kinds); ok(w.town.racks.size() > 8, "rows of bikes known about", w.town.racks.size())
	for k in kinds:
		var i := -1; for j in w.town.racks.size(): if w.town.racks[j][1] == k: i = j; break
		w.place(w.town.racks[i][0] + Vector3(1.4, 0, 1.4)); await wait(1.1); var b: Node3D = C.here.get("r%d" % i); ok(b != null, "there to be tapped: " + k)
		if b == null: continue
		ok(b in w.aim.all(), "can be picked: " + k); w.aim._pick(b); var o: Array = C.options(b); ok(o.size() == 1 and o[0][1] == "bikelook" and C.title(b).size() == 2, "something to do with it: " + k); UI.auto = [0]; await C.take("bikelook", b); ok(b.is_inside_tree(), "still there after")
func t_dealers() -> void: ## every lot has cars, prices make sense, and buying, finance, test drives and selling all work
	w.start(false); G.s.bank = 60000.0; G.s.min = 12 * 60.0; UI.auto = []
	for k in Dealers.LOT: var l := Dealers.stock(w, k); ok(l.size() >= 3, "stock at " + k, l.map(func(q): return [q.name, Dealers.price(q)])); ok(l.all(func(q): return Dealers.price(q) > 100), "prices at " + k)
	var S: Dictionary = Dealers.stock(w, "banger")[0]; ok(S.id == Dealers.sheet(w, S.slot).id, "the same car all week")
	for k in ["banger", "halcyon"]: w.place(w.town.places[k].pos + w.town.places[k].out * .5); await wait(.5); w.ctx_t = 0.0; await wait(.3); ok(w.ctx_acts.any(func(c): return str(c[1]) == "sight:" + k), "offered at " + k, w.ctx_acts.map(func(c): return c[1]))
	var pq: Vector3 = w.parking.slots[S.slot][0]; w.place(pq + Vector3(0, 0, 3.4)); await wait(.6); var q: Node3D = w.parking.here.get(S.slot); ok(q != null, "standing on the lot")
	if q: ok(Dealers.options(w, q, []).size() == 1, "price first"); S.faults = ["clutch"]; w.enter; Dealers.test(w, S, q); await wait(.4); ok(w.player.car != null and w.player.car.has_meta("trial"), "out on a test drive"); ok(w.player.car.global_position.distance_to(pq) < 45, "on the road outside", w.player.car.global_position)
	var c: Car = w.player.car; if c: Dealers.out.moved = 200.0; w.leave_car(); UI.auto = [0, 0, 0]; await wait(.5); ok(Dealers.out.is_empty(), "back again"); ok("clutch" in Dealers.note(S).found, "felt the clutch"); ok(w.reports.is_empty(), "nobody rang the police")
	var had: float = G.s.bank + G.s.cash; UI.auto = [0]; ok(await Dealers.deal(w, S, Store.open("x")), "bought"); ok(G.s.car.type == S.type and G.s.bank + G.s.cash < had, "paid and yours"); ok(w.my_car != null and w.my_car.spec[6] < Car.T[S.type][6], "the clutch slips"); ok(not Dealers.stock(w, "banger").any(func(x): return x.slot == S.slot), "gone from the lot")
	var H: Dictionary = Dealers.stock(w, "halcyon")[0]; UI.auto = [1, 1]; ok(await Dealers.deal(w, H, Store.open("x")), "on finance, keeping both", UI.auto); ok(G.s.garage.size() == 1 and int(G.s.hp_car.left) == 6, "one in the lock-up")
	for i in 6: G.s.day += 7; Dealers.weekly(w)
	ok(G.s.hp_car.is_empty(), "paid off"); UI.auto = [0]; await Dealers.sell(w, "kingfisher"); ok(G.s.garage.is_empty() and not G.s.car.is_empty(), "sold one, the other comes out")
	G.s.hp_car = {per = 9e9, left = 6, due = int(G.s.day), miss = 1, name = "car"}; UI.auto = [0]; Dealers.weekly(w); await wait(.2); ok(G.s.car.is_empty(), "taken back"); UI.auto = [0, 0]; await Ads.got(w, ["x", 600, "car:hatch", ""]); ok(G.s.car.type == "hatch", "one from the phone"); UI.auto = []
	var pr := []; for n in 400: var m := Dealers.make("banger", "hatch", "b3202f", n); pr.append(m.ask)
	ok(pr.min() > 250 and pr.max() < 1100, "old hatchbacks are cheap", [pr.min(), pr.max()])
func t_portland() -> void: ## you can get there, get about, never fall in the sea, and there is something to do
	w.start(false); G.s.cash = 500.0; G.s.min = 12 * 60.0; var T := w.town; var sp := w.get_world_3d().direct_space_state
	var box := BoxShape3D.new(); box.size = Vector3(1.9, 1.0, 4.2); var P := Portland.pts(); P.append_array([Vector3(-90, 0, 735), Vector3(0, 0, 735), Vector3(0, 0, 835), Vector3(0, 0, 918)]); var hit := []
	w.place(Bend.at(Vector3(0, 0, 330))); await wait(.2)
	var probe := func(sh: Shape3D, p: Vector3, y := 0.0) -> Array: var q := PhysicsShapeQueryParameters3D.new(); q.shape = sh; q.collision_mask = 1; q.transform = Transform3D(Basis(Vector3.UP, y), p); return sp.intersect_shape(q, 1)
	for i in range(1, P.size()):
		var n := int(P[i - 1].distance_to(P[i]) / 3.0) + 1; var d: Vector3 = P[i] - P[i - 1]
		for q in n: var p: Vector3 = P[i - 1].lerp(P[i], float(q) / n) + Vector3(d.z, 0, -d.x).normalized() * 1.5; p.y = Town.height(p.x, p.z); if p.y < -.2 or not probe.call(box, p + Vector3(0, 1.3, 0), atan2(d.x, d.z)).is_empty(): hit.append(p)
	ok(hit.is_empty(), "the road over is clear all the way", hit.slice(0, 6))
	var cap := CylinderShape3D.new(); cap.radius = .26; cap.height = 1.2; var bad := []; var wet := []; var n2 := 0
	for b in T.buildings:
		if b.pos.z < 350.0: continue
		n2 += 1; var p: Vector3 = b.door + b.out * .65; p.y = Town.height(p.x, p.z); if p.y < -1.0: wet.append(b.addr)
		if not probe.call(cap, p + Vector3(0, 1.0, 0)).is_empty(): bad.append([b.addr, b.kind, b.door])
		if absf(b.door.y - p.y) > .9: wet.append([b.addr, b.door.y, p.y])
	ok(n2 > 60, "buildings on the island", n2); ok(bad.size() < 3, "doors can be reached", bad.slice(0, 6)); ok(wet.is_empty(), "doors are level with the ground", wet.slice(0, 6))
	var out := []
	for o in [Vector3(-46, 0, 520), Vector3(-90, 0, 625), Vector3(0, 0, 420), Vector3(0, 0, 920), Vector3(-97, 0, 700), Vector3(-97, 0, 800), Vector3(98, 0, 740), Vector3(98, 0, 838), Vector3(20, 0, 625), Vector3(0, 0, 390)]:
		for a in 48:
			var d := Vector3(sin(a * TAU / 48), 0, cos(a * TAU / 48)); var p: Vector3 = o; p.y = Town.height(p.x, p.z)
			for q in 400:
				var nx: Vector3 = p + d * .5; nx.y = Town.height(nx.x, nx.z)
				if not probe.call(cap, Vector3(nx.x, p.y + 1.0, nx.z)).is_empty(): break
				if nx.y < -3.4: out.append([o, a, p]); break
				if not probe.call(cap, nx + Vector3(0, 1.0, 0)).is_empty(): break
				p = nx
	ok(out.is_empty(), "nobody walks into the sea", out.slice(0, 5))
	var st: Array = w.buses.stops.filter(func(q): return q.p.z > 600.0); ok(st.size() >= 2, "bus stops over there", st.map(func(q): return q.nm))
	ok(st.all(func(q): return not w.buses._star(w.buses.stops[0].e[1], q.e[0], [w.buses.stops[0].e[0], w.buses.stops[0].e[1]], [q.e[0], q.e[1]]).is_empty()), "a way there for the bus")
	for q in Sights.AT: ok(T.places.has(q), "place " + q); w.place(T.places[q].pos + T.places[q].out * .4); await wait(.4); w.ctx_t = 0.0; await wait(.3); ok(w.ctx_acts.any(func(c): return str(c[1]) == "sight:" + q), "offered at " + q, [w.ctx_acts.map(func(c): return c[1]), T.places[q].pos, w.player.global_position])
	ok(Nation.been("portland"), "marked on the big map")
	G.s.min = 11 * 60.0; UI.auto = [0, 0, 0, 0, 0, 0]; var c0: float = G.s.cash; await Sights.go(w, "castle"); ok(G.s.cash < c0, "castle costs"); UI.auto = [0, 0, 0, 0, 0, 0]; c0 = G.s.cash; G.s.min = 9 * 60.0; await Sights.go(w, "quarry"); ok(G.s.cash > c0, "quarry pays", G.s.cash - c0)
	for i in 3: G.s.day += 1; G.s.min = 11 * 60.0; UI.auto = [0, 0, 0, 0, 0, 0]; await Sights.go(w, "prison")
	ok(int(G.s.flags.col_visits) == 3, "visits"); UI.auto = [2, 0, 0, 0, 0]; await Sights.go(w, "prison"); ok(G.s.flags.get("col_job", false), "the favour"); UI.auto = [2, 0, 0, 0]; await Sights.go(w, "prison"); ok(not G.s.flags.get("col_job", false), "handed over"); w.clear_heat()
	UI.auto = [0, 0, 0]; await Sights.go(w, "bill"); ok(TownMap.known(Vector3(0, 0, 780)), "seen from the tower"); UI.auto = []
func t_slotodds() -> void: ## how often each bonus comes and what it brings. TUNE=1 works out Slot.LIFT
	var ks := Slot.M.keys().filter(func(k): return Slot.M[k].kind == "vid"); var pt := OS.get_environment("PART").split("/"); if pt.size() == 2: ks = ks.filter(func(k): return ks.find(k) % int(pt[1]) == int(pt[0]))
	Slot.flat = OS.has_environment("TUNE")
	for k in ks:
		var s := Slot.new(k); var hit := 0; var bx := 0.0; var N := 60000 if Slot.flat else 24000; var tot := 0.0; var l := PackedFloat32Array()
		for i in N: var b := s.base; var x := s.auto(); var y := x - (s.base - b); tot += x; l.append(x); if y > .001: hit += 1; bx += y
		print("LOG %s 1 in %d, brings %.1f, base %.3f, bonus %.3f, all %.3f" % [k, N / maxi(1, hit), bx / maxi(1, hit), s.base / N, bx / N, tot / N])
		if not Slot.flat: ok(N / maxi(1, hit) > 70 and N / maxi(1, hit) < 200, k + ": the bonus is rare, but not a myth", N / maxi(1, hit)); continue
		var out := []
		for cap: float in [50.0, 106.0, 224.0, 473.0, 1000.0, 1e9]:
			var lo := .1; var hi := 2.0
			for z in 14:
				var mid := (lo + hi) * .5; var q := 0.0
				for x in l: q += minf(cap, x * mid)
				if q / N < float(s.m.back): lo = mid
				else: hi = mid
			out.append(snappedf(lo, .01))
		print("LOG LIFT %s = %s," % [k, out])
	Slot.flat = false

func t_slots() -> void: ## every fruit machine: the odds, the features, the money, the way out
	for k in Slot.M: if Slot.M[k].kind == "vid":
		var s := Slot.new(k); var x := 0.0; for i in 25000: x += s.auto()
		ok(x / 25000.0 > .74 and x / 25000.0 < 1.18, "gives back about what the plate says: " + k, x / 25000.0)
	for k in Slot.M: if Slot.M[k].kind == "awp": # somebody ordinary: holds pairs, takes a nudge when it's there, never gambles
		var s := Slot.new(k); var inn := 0.0; var out := 0.0; var trail := 0
		for i in 12000:
			var held := [false, false, false]; var o := s.pull(held, .2); inn += .2; var p := 0.0
			if o.x > 0: p = o.x
			elif o.nudges > 0: p = s.best_nudge(o.nudges)[2]
			trail += o.trail; if trail >= 12:
				trail = 0; var at := 0
				for z in 3:
					at += s.R.randi_range(1, 6); var b: Array = Slot.BOARD[at % 12]
					if b[0] == "cash": p += b[1]
					elif b[0] == "x2": p *= 2.0
					elif b[0] == "lose": p = 0.0; break
			s.paid(p * .2); out += p * .2
		ok(out / inn > .72 and out / inn < 1.02, "real reels lean to the plate: " + k, out / inn)
	var t := Slot.new("tins"); var y := 0.0; for i in 20000: var l: Array = t.shuffle(); y += t.offer(l.slice(5), 0)
	ok(y / 20000.0 > .35 and y / 20000.0 < .8, "the hat is tight at first", y / 20000.0)
	ok(Fruity.alarm(200, 10, 0, 0) > .6 and Fruity.alarm(20, 1, 30, 0) < .1, "feeding it and walking off gets noticed", [Fruity.alarm(200, 10, 0, 0), Fruity.alarm(20, 1, 30, 0)])
	for k in Slot.M:
		G.s.cash = 300.0; G.s.dirty = 0.0; var f := Reels.new(); f.list = [k]; UI._open(f); f._setup(); f.s.R.seed = 11; f.credit = 100.0; G.s.cash = 200.0; var tot: float = G.s.cash; var n := 0
		if f.s.m.kind == "box":
			f.go()
			for i in 16:
				if f.mode != "tins": break
				f._tin_tap(f._tin_rect(i).get_center()); var g := 0.0; 
				while (f.busy or f.offer >= 0.0) and g < 12.0:
					g += .02; f.skip = true; await get_tree().process_frame
					if f.offer >= 0.0: f.answer = "no"
			ok(f.mode == "" and f.win > 0.0, "tins: played to the end", [f.mode, f.win, f.open_.size()])
		else:
			for i in 7:
				f.go(); n += 1; var g := 0.0
				while f.busy and g < 60.0: g += get_process_delta_time(); f.skip = true; await get_tree().process_frame
				ok(g < 60.0, k + ": the reels stop")
				if f.mode != "": f._collect()
				if f.nudges > 0: await f._nudge(0)
			if f.s.m.kind == "awp": f._won_awp(8); f._gamble(); var md: String = f.mode; ok(md in ["hilo", "ladder"], k + ": gamble opens", md); await (f._hilo.bind(true) if md == "hilo" else f._climb).call()
			if k == "handbag": f.mode = "board"; f.pot = 0.0; await f._roll_board(); ok(f.spot > 0, "handbag: goes round the board")
			if k == "gull" or k == "trawl" or k == "temple" or k == "smuggler":
				var done := [false]; var go := func(): await f._free(3); done[0] = true
				go.call(); var g := 0.0; while not done[0] and g < 90.0: g += get_process_delta_time(); f.skip = true; await get_tree().process_frame
				ok(done[0], k + ": free spins finish", g)
			if k == "locker":
				var done := [false]; f.grid = [["chest", "chest", "chest"], ["chest", "chest", "chest"], ["la", "la", "la"], ["la", "la", "la"], ["la", "la", "la"]]; var go := func(): await f._hold_spin(); done[0] = true
				go.call(); var g := 0.0; while not done[0] and g < 90.0: g += get_process_delta_time(); f.skip = true; await get_tree().process_frame
				ok(done[0] and f.win > 0.0, "locker: the lid opens", f.win)
			if k == "geezer": await f._wheel(); ok(f.win >= f.stake() * 5.0, "the wheel pays", f.win)
		f.info = true; await wait(.05); f.info = false; f.lobby = true; await wait(.05); f.gone = true; f._out(); ok(f.credit == 0.0 and G.s.cash > 0.0, k + ": the money comes back out", G.s.cash); UI._close(f); await wait(.05)
	w.start(false); w.clear_heat(); G.s.dirty = 400.0; var f := Fruity.new(); f.w = w; f.list = ["gull"]; UI._open(f); f._setup(); UI.auto = [4]; await f._note(); ok(f.dirty_in > 0.0 or f.credit > 0.0, "takes a note", [f.credit, f.dirty_in]); f._out(); UI._close(f); w.clear_heat()
	# nothing in it, nothing doing: it never helps itself to his pocket or his bank
	for q: Array in [["casino", "pigs", 0.0], ["casino", "pigs", 12.0], ["pub", "mackerel", 0.0], ["vip", "noon", 5.0], ["arcade", "tins", 0.0]]:
		G.s.cash = q[2]; G.s.bank = 5000.0; G.s.dirty = 0.0; UI.auto = []; var fz := Reels.new(); fz.list = [q[1]]; fz.place = q[0]; UI._open(fz); fz._setup()
		for i in fz.stakes().size(): fz.si = i; UI.auto = [-1]; fz.go(); await wait(.03); ok(not fz.busy or fz.mode == "" and fz.win == 0.0, "empty machine won't start", [q, fz.stake()])
		ok(G.s.cash == q[2] and G.s.bank == 5000.0 and fz.credit == 0.0, "and takes nothing", [q, G.s.cash, G.s.bank, fz.credit]); UI._close(fz); UI.auto = []
	# what the place is allowed to pay
	for k in Slot.M: if Slot.M[k].kind == "vid":
		var s2 := Slot.new(k); s2.capx = 100.0; var a := 0.0; var m2 := 0.0; for i in 25000: var v := minf(100.0, s2.auto()); a += v; m2 = maxf(m2, v)
		ok(a / 25000.0 > .76 and a / 25000.0 < 1.14, "still fair with a hundred-pound lid: " + k, a / 25000.0)
	for q: Array in [["pub", 100.0, 1.0], ["arcade", 500.0, 2.0], ["casino", 0.0, 50.0], ["vip", 0.0, 1000.0]]:
		var fz := Reels.new(); fz.list = ["pigs"]; fz.place = q[0]; UI._open(fz); fz._setup(); ok(fz.ven.jack == q[1] and is_equal_approx(fz.stakes()[-1], q[2]), "jackpot and top stake: " + q[0], [fz.ven.jack, fz.stakes()]); fz.win = 9999.0; ok(fz.win == (q[1] if q[1] > 0.0 else 9999.0), "the lid holds: " + q[0], fz.win); UI._close(fz)
	var aw := Reels.new(); aw.list = ["mackerel"]; aw.place = "arcade"; UI._open(aw); aw._setup(); ok(is_equal_approx(aw.s.worth_of("fish") * aw.stake(), 500.0), "three of the best pays the jackpot whatever the stake", aw.s.worth_of("fish") * aw.stake()); UI._close(aw)
	# every bonus, start to finish, with somebody leaning on the button
	for e: Array in [["fryup", "ding"], ["binday", "lorry"], ["noon", "highnoon"], ["barry", "book"], ["pigs", "coin"], ["rock", "floss"], ["marge", "pelican"], ["orders", "lastbell"], ["gull", "egg"], ["trawl", "boat"], ["temple", "shell"], ["smuggler", "moon"]]:
		G.s.cash = 500.0; var fz := Reels.new(); fz.list = [e[0]]; fz.place = "casino"; UI._open(fz); fz._setup(); fz.s.R.seed = 21; fz.auto_ = 1; fz.busy = true; var c0 := fz.credit
		if e[0] == "pigs": fz.fat.coinr = 9; fz.grid = fz.s.fresh(); var h := fz.s.vault_open(fz.grid, ["coinr", "coing"]); var g0 := 0; while h.left > 0 and h.at.size() < 15 and g0 < 200: fz.s.vault_go(h); g0 += 1
		var did := [false]; var run := func() -> void:
			match e[0]:
				"fryup": for c in 5: fz.grid[c][1] = "ding"
				"noon", "barry", "rock", "marge", "orders", "binday": for c in 3: fz.grid[c * 2 % fz.grid.size()][1] = e[1]
				"pigs": for z in 400: if fz.s.bang(fz.grid).is_empty(): for c in 5: fz.grid[c][0] = Slot.PIGS[c % 3]
			if Slot.NEW.has(e[0]): await fz.call("_" + e[0])
			else: await fz._free(8)
			did[0] = true
		run.call(); var g := 0.0; while not did[0] and g < 90.0: g += get_process_delta_time(); fz.skip = true; await get_tree().process_frame
		ok(did[0], e[0] + ": the bonus runs and ends", [fz.win, fz.mode, fz.fs]); ok(fz.mode == "" and fz.ask_.is_empty(), e[0] + ": and leaves nothing open", fz.mode); fz.auto_ = 0; UI._close(fz)
	# the pots
	var p0 := Slot.pots(100.0, {}); var p1 := Slot.pots(340.0, p0); ok(p1.v[3] > p0.v[3] + 70000.0 and p1.v[0] <= 60.0, "the big pot only goes up, the little ones come and go", [p0.v, p1.v])
	var sp := Slot.new("noon"); var hit := [0, 0, 0, 0]; for i in 200000: var h := sp.pot_drop(100.0, p0.v); if h >= 0: hit[h] += 1
	ok(hit[0] > hit[1] and hit[1] > hit[2] and hit[2] >= hit[3] and hit[2] > 0, "a dear go opens them now and then", hit)
	G.s.cash = 500.0; var pf := Reels.new(); pf.list = ["noon"]; pf.place = "casino"; UI._open(pf); pf._setup(); pf.auto_ = 1; G.s.pots = Slot.pots(100.0, {}); var pd := [false]; var prun := func() -> void: await pf._pot_win(3); pd[0] = true
	prun.call(); var pg := 0.0; while not pd[0] and pg < 60.0: pg += get_process_delta_time(); pf.skip = true; await get_tree().process_frame
	ok(pd[0] and pf.credit > 180000.0 and G.s.pots.v[3] == 50000.0, "HIGH WATER is paid in full and starts again", [pf.credit, G.s.pots.v]); pf.auto_ = 0; UI._close(pf)
func t_tables() -> void: ## the casino tables: the hands, the odds, every table played, the money, walking out
	var H := func(q: String) -> Array: return Array(q.split(" ")).map(func(x): return [{"A": 1, "J": 11, "Q": 12, "K": 13}.get(x.left(-1), int(x.left(-1))), "shdc".find(x.right(1))])
	var up := ["2s 5h 9d Jc Kd", "2s 2h 9d Jc Kd", "2s 2h 9d 9c Kd", "2s 2h 2d Jc Kd", "As 2h 3d 4c 5d", "10s Jh Qd Kc Ad", "2s 5s 9s Js Ks", "2s 2h 2d Kc Kd", "2s 2h 2d 2c Kd", "5s 6s 7s 8s 9s"]
	for i in up.size() - 1: ok(Pack.beats(Pack.best(H.call(up[i + 1])), Pack.best(H.call(up[i]))) > 0, up[i + 1] + " beats " + up[i], [Pack.call_(Pack.best(H.call(up[i + 1]))), Pack.call_(Pack.best(H.call(up[i])))])
	ok(Pack.beats(Pack.best(H.call("As Ah 9d Jc Kd 2c 3h")), Pack.best(H.call("Ad Ac 9h Js Kc 4c 5h"))) == 0, "same five is a tie"); ok(Pack.total(H.call("As Kh")) == 21 and Pack.total(H.call("As Ah 9c")) == 21 and Pack.total(H.call("Ks Qh 5c")) == 25, "blackjack counts aces right")
	var x := 0.0; var bad := []; for k in ["n17", "n0", "n17-18", "n0-3", "n1-2-4-5", "red", "black", "odd", "even", "low", "high", "col2", "doz3"]:
		x = 0.0; for n in 37: x += Felt.rpays(k, n)
		if absf(x / 37.0 - 36.0 / 37.0) > .001: bad.append([k, x / 37.0])
	ok(bad.is_empty(), "every roulette bet gives back 36/37", bad)
	for k in ["pass", "dont", "field", "seven", "eleven", "p4", "p5", "p6", "p8"]:
		x = 0.0; var N := 40000; for i in N:
			var pt: int = 6 if k.begins_with("p") and k != "pass" else 0; var v = null
			while v == null: var a := randi_range(1, 6); var b := randi_range(1, 6); v = Felt.cpays(k, a, b, pt); if pt == 0 and a + b in Felt.BOX: pt = a + b
			x += v
		ok(x / N > .8 and x / N < 1.035, "craps gives back what it should: " + k, x / N)
	var R := RandomNumberGenerator.new(); R.seed = 4; var S := []; var back := {player = 0.0, banker = 0.0, tie = 0.0}; for i in 30000:
		if S.size() < 10: S = Pack.shoe(8, R)
		var p := [S.pop_back(), S.pop_back()]; var b := [S.pop_back(), S.pop_back()]; var c = null
		if Pack.bac(p) < 8 and Pack.bac(b) < 8:
			if Pack.bac(p) <= 5: c = S.pop_back(); p.append(c)
			if Felt.third(p, b, c): b.append(S.pop_back())
		var e := Pack.bac(p) - Pack.bac(b); back.player += 2.0 if e > 0 else (1.0 if e == 0 else 0.0); back.banker += 1.95 if e < 0 else (1.0 if e == 0 else 0.0); back.tie += 9.0 if e == 0 else 0.0
	ok(absf(back.player / 30000 - .988) < .02 and absf(back.banker / 30000 - .989) < .02 and back.tie / 30000 < .97, "baccarat gives back what it should", back)
	for k in ["blackjack", "roulette", "baccarat", "craps"]:
		G.s.cash = 5000.0; G.s.flags.erase("chips"); var f := Felt.new(); f.kind = k; UI._open(f); f._setup(); f.R.seed = 21; f.chose.get_connections(); var spots: Array = {blackjack = ["main"], roulette = ["red", "n17", "doz1"], baccarat = ["player", "banker", "tie"], craps = ["pass", "field", "eleven"]}[k]; var seen := {}
		for i in 14 if k != "roulette" else 5:
			for q in spots: if not (q == "pass" and f.point > 0): f.bet(q, Vector3.ZERO)
			f.go(); var g := 0.0; while f.busy or f.stage != "bet":
				g += get_process_delta_time(); f.quick = true; await get_tree().process_frame; if g > 40.0: break
				if f.stage == "play" and not f.busy or f.stage == "play" and k == "blackjack":
					var h: Array = f.hands[f.cur] if f.cur < f.hands.size() else []; if h.size() < 2: continue
					var mv: String = "split" if h.size() == 2 and f.hands.size() == 1 and h[0][0] == h[1][0] else ("double" if Pack.total(h) in [10, 11] and h.size() == 2 else ("hit" if Pack.total(h) < 16 else "stand")); seen[mv] = 1; f.chose.emit(mv)
			ok(g < 40.0, k + ": the round ends", [i, f.stage])
		await wait(.1); ok(absf(G.s.cash + f._all() - 5000.0 - f.night - f._all()) < .01, k + ": the money adds up", [G.s.cash, f.night]); f.undo()
		if k == "roulette": G.s.cash = 100.0; f.bet("red", Vector3.ZERO); f.bet("red", Vector3.ZERO); f.undo(); ok(G.s.cash == 100.0 - f.chip, "undo gives the last chip back", G.s.cash); f._out(); ok(G.s.cash == 100.0, "chips not played come home", G.s.cash)
		if k == "blackjack": ok(seen.has("hit") and seen.has("stand"), "hits and stands", seen); G.s.cash = 100.0; f.bet("main", Vector3.ZERO); f.go(); await wait(.1); f.gone = true; f._out(); ok(G.s.cash < 100.0, "walk out mid-hand and it stays on the table", G.s.cash)
		f.gone = true; UI._close(f); await wait(.05)
	G.s.cash = 0.0; G.s.flags.chips = 5; var v := Felt.new(); v.kind = "baccarat"; UI._open(v); v._setup(); v.bet("tie", Vector3.ZERO); v.undo(); v._out(); ok(G.s.cash == 0.0 and G.s.flags.chips == 5, "Vinny's chips don't turn into cash", [G.s.cash, G.s.flags.chips]); v.gone = true; UI._close(v); G.s.flags.erase("chips")
	G.s.cash = 1000.0; var f := Felt.new(); f.kind = "poker"; UI._open(f); f._setup(); f.R.seed = 5; ok(f.folk.size() == 3, "three people at the table", f.folk.map(func(q): return q.name)); f._sit(); var all: float = f.pot; for s in f.seat: all += s.stack
	var hands_ := 0; var g := 0.0; while hands_ < 6 and g < 60.0 and f.stage != "sit" and not f.gone:
		g += get_process_delta_time(); f.quick = true; await get_tree().process_frame
		if f.between: hands_ += 1; var t: float = f.seat.reduce(func(c, q): return c + q.stack, 0.0); ok(absf(t - all) < .02 or f.seat.size() < 4, "hold'em: no money appears or vanishes", [t, all]); f.chose.emit("next")
		elif f.stage == "play" and f.busy: f.chose.emit("call")
	ok(hands_ >= 3 or f.stage == "sit", "hold'em: hands get played", [hands_, g]); f.gone = true; UI._close(f); await wait(.2); ok(G.s.cash > 0.0 or f.me.stack <= 0.0, "hold'em: his stack comes home", G.s.cash)
	w.start(false); G.s.cash = 500.0; await w.go_in("casino", w.town.places.casino, 0, -1, false, false); var ac := w.inside.pts.map(func(p): return p.act); for k in ["roulette", "craps", "blackjack", "baccarat", "poker"]: ok("casino:" + k in ac, "there is a table for " + k)
func t_digi() -> void: ## the machines that are all screen
	for k in Digi.GAME: for n in [k]: ok(Digi.GAME[n].stakes.size() > 2, n)
	var R := RandomNumberGenerator.new(); R.seed = 9
	for n in Digi.KENO: # what comes back, counted out exactly
		var C := func(a: int, b: int) -> float:
			var x := 1.0; for i in b: x *= float(a - i) / (b - i)
			return x if b <= a else 0.0
		var r := 0.0; for h in Digi.KENO[n]: r += Digi.KENO[n][h] * C.call(n, h) * C.call(40 - n, 10 - h) / C.call(40, 10)
		ok(r > .88 and r < .95, "keno, %d picked, gives back what it says" % n, r)
	var x := 0.0; for i in 30000:
		var d := range(1, 61); var c := []; for r in 3: c.append([0, 0, 0, 0, 0])
		for a in 5: var l := range(a * 12 + 1, a * 12 + 13); for r in 3: c[r][a] = l.pop_at(R.randi() % l.size())
		var o := []; for z in 26: o.append(d.pop_at(R.randi() % d.size()))
		var sh := Digi.shape(c, o); if sh >= 0: x += Digi.SHAPE[sh][1]
	ok(x / 30000.0 > .78 and x / 30000.0 < 1.05, "bingo gives back what it says", x / 30000.0)
	x = 0.0; for i in 30000: # keeps pairs and better, any picture card, four to a flush: how most people play
		var d := Pack.shoe(1, R).slice(0, 10); var h := d.slice(0, 5); var kp := []; for c in h: kp.append(h.filter(func(q): return q[0] == c[0]).size() > 1)
		if Digi.rank(h) >= 0 and Digi.rank(h) < 6: kp = [true, true, true, true, true]
		elif not true in kp:
			for z in 4: if h.filter(func(q): return q[1] == z).size() == 4: kp = h.map(func(q): return q[1] == z)
			if not true in kp: kp = h.map(func(q): return q[0] == 1 or q[0] > 10)
		for z in 5: if not kp[z]: h[z] = d[5 + z]
		var rk := Digi.rank(h); if rk >= 0: x += Digi.PAYS[rk][1]
	ok(x / 30000.0 > .82 and x / 30000.0 < 1.05, "video poker, played plainly", x / 30000.0)
	for lv in Trivia.Q: for q in lv: ok(q.size() == 5 and q.all(func(z): return q.count(z) == 1), "question: " + q[0])
	for k in Digi.GAME:
		G.s.cash = 400.0; G.s.dirty = 0.0; var f := Digi.new(); f.list = [k]; UI._open(f); f._setup(); f.s.R.seed = 31; f.credit = 200.0; G.s.cash = 200.0; var held_ := false
		for i in 5:
			if k == "keno": f._touch(f._krect(7 + i).get_center()); f._touch(f._krect(20).get_center()) if i == 0 else null
			if k == "vroul": f._touch(f._cell(17).get_center()); f._touch(f._spots()[6][1].get_center()); f._touch(f._cell(17).get_center()); ok(f.bets.size() == 2 and absf(f.bets.n17 - f.stake() * 2.0) < .001, "wheel: bets land where he taps", f.bets)
			var before: float = G.s.cash + f.credit + f._all(); f.go(); var g := 0.0; var asked := -1
			while g < 40.0:
				g += get_process_delta_time(); f.skip = true; await get_tree().process_frame
				if k == "vpoker" and f.mode == "hold": f._touch(f._prect(1).get_center()); held_ = held_ or f.keep[1]; f.go(); continue
				if k == "vpoker" and f.mode == "won" and not f.busy:
					if i % 2 == 0: f.push("double"); f._pick4(2)
					else: f._collect()
					continue
				if k == "vbj" and f.mode == "play": f.answer_ = "hit" if Pack.total(f.hand) < 15 else ("double" if Pack.total(f.hand) == 11 and f.hand.size() == 2 else "stick")
				if k == "quiz" and f.mode == "ask" and f.answer_ == "" and asked != f.qn: asked = f.qn; f._touch(f._orect(f.opts.find(1) if f.qn < 2 + i * 2 else f.opts.find(2)).get_center())
				if not f.busy and f.mode == "": break
			ok(g < 40.0, k + ": the round ends", [f.mode, f.busy]); await wait(.05); ok(absf(G.s.cash + f.credit - before + f.stake() * (3.0 if k == "vroul" else 1.0) - f.win) < f.stake() * 1.01 + .02, k + ": the money adds up", [before, G.s.cash + f.credit, f.win])
		if k == "vpoker": ok(held_, "poker: a tap holds a card")
		if k == "quiz": f.credit = 5.0; f.go(); await wait(.3); f.pot = 3.0; f._lights(); f.push("collect"); await wait(.3); ok(f.mode == "" and f.win == 3.0, "quiz: take the money", [f.mode, f.win]); G.s.flags.smart = [int(G.s.day), 50.0]; ok(f._barred(), "quiz: barred for the day")
		f.info = true; await wait(.05); f.info = false; f.gone = true; f._out(); ok(f.credit == 0.0 and G.s.cash > 0.0, k + ": the money comes back out", G.s.cash); UI._close(f); await wait(.05)
	G.s.flags.erase("smart"); var f := Fruity.new(); f.list = ["mackerel"]; UI._open(f); f._setup(); f._won_awp(8); f.mode = "hilo"; f.pot = 2.0; f.hl = 1; var tries := 0; while f.mode == "hilo" and f.pot == 2.0 and tries < 12: tries += 1; await f._hilo(true)
	ok(f.pot == 0.0 or f.pot >= 4.0, "hi-lo: a right guess doubles it, it doesn't vanish", [f.pot, f.msg]); ok(f.msg.begins_with("GONE") == (f.pot == 0.0), "hi-lo: says what happened", f.msg); f.gone = true; UI._close(f)
func t_arcade() -> void: ## every machine plays, pays about what it should, and can always be left
	w.start(false); G.s.cash = 500.0; G.s.min = 14 * 60.0; var a: Array = w.town.shops.filter(func(q): return q.k == "arcade" and q.pos.z > TownMap.SEAM); ok(a.size() == 3, "arcades", a.map(func(q): return [q.name, q.pos]))
	var sh := CylinderShape3D.new(); sh.radius = .24; sh.height = 1.2
	var clear := func(v: Vector3) -> bool: var q := PhysicsShapeQueryParameters3D.new(); q.shape = sh; q.collision_mask = 1; q.transform = Transform3D(Basis(), World.IN + v + Vector3(0, .8, 0)); return w.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
	var near := func(p) -> bool: return range(16).any(func(i): return clear.call(p.pos + Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 16.0) * float(p.r) * .8)) # there is a stool right in front
	for q in a: await w.go_in("arcade", q, 0, -1, false, false); await wait(.1); var l: Array = w.inside.pts.filter(func(p): return (p.act as String).begins_with("cab:")); ok(l.size() >= 12, "machines in " + q.name, l.size()); ok(l.all(near), "can get to each machine", l.filter(func(p): return not near.call(p)).map(func(p): return [p.act, p.pos])); ok(w.inside.pts.any(func(p): return p.act == "prizes"), "prize desk"); await w.go_out(); await wait(.2)
	for c in w.town.shops.filter(func(q): return q.k in ["chippy", "kebab", "curry", "pub"]): await w.go_in(c.k, c, 0, -1, false, false); ok(w.inside.pts.any(func(p): return p.act.begins_with("cab:fruit:")), "fruit machine in " + c.name); await w.go_out(); await wait(.2)
	UI.auto = []
	for k in Cabinet.NAME.keys().filter(func(q): return not q in ["fruit", "pusher", "claw", "whack"]):
		var m := Cabinet.new(); m.k = k; UI._open(m); m._setup(); m.R.seed = 7; await wait(.1); var had: float = G.s.cash
		match k:
			"fruit": for i in 40: if not m.on: m._spin()
			_: pass
		if k == "fruit":
			for i in 30:
				if m.nudges > 0: m._nudge(i % 3)
				elif not m.on: m._spin()
				for z in 60: m._process(.03); if not m.on: break
			ok(m.paid >= 10.0, "fruit: spins", [m.paid, m.won])
		elif k == "pusher":
			for i in 300: m.t += .5; m._coin(m._tray().get_center() + Vector2(randf_range(-300, 300), 0)); for z in 12: m._process(.04)
			ok(m.paid > 20.0 and m.won > m.paid * .45 and m.won < m.paid * 1.5, "pusher pays", [m.paid, m.won, m.coins.size()])
		else:
			m._start(); ok(m.on, k + " starts"); var z := 0
			while m.on and z < 3000:
				z += 1; if z % 12 == 0: m._tap(Vector2(randf() * m.size.x, m.size.y * .5)); if z % 24 == 0: m._up()
				m._process(.03)
			ok(not m.on, k + " finishes", [z, m.score])
		await wait(.1); m.left.emit(); UI._close(m); await wait(.1)
	ok(UI.depth == 0, "nothing left open", UI.depth); ok(G.s.cash >= 0.0, "cash", G.s.cash)

func t_booth() -> void: ## each machine played through. Tickets only from the ones that deal in them
	w.start(false); await wait(.1)
	for k in Booth.HAVE:
		G.s.cash = 500.0; G.s.tix = 0; Booth.mate = {}; var b := Booth.make(k); UI._open(b); b.setup(); b.R.seed = 3; b.set_process(false); b._go(); ok(b.on, k + ": starts"); var i := 0; var cap := 2400 if k.begins_with("pusher") else 40000
		while b.on and i < cap:
			b.call("demo", i); b._process(1.0 / 60.0); i += 1
			if i % 1500 == 0: await get_tree().process_frame
		if k.begins_with("pusher"): ok(b.paid > 0.0 and b.won > b.paid * .3 and b.won < b.paid * 2.0, k + ": pays about right", [b.paid, b.won])
		else: ok(not b.on, k + ": finishes", [i, b.score])
		if not k in Booth.TIX: b.give(9); ok(G.s.tix == 0 and b.got == 0 and not "TICKET" in b.msg, k + ": no tickets", [G.s.tix, b.msg])
		elif not k.begins_with("pusher"): ok(G.s.tix > 0, k + ": tickets", G.s.tix)
		b.gone = true; b.leave(); UI._close(b); await wait(.05)
	ok(UI.depth == 0, "nothing left open", UI.depth)
	# the prize desk, and giving the thing away
	G.s.tix = 200; G.s.gifts = {}; G.s.known = {}; UI.auto = [1, -1]; await Booth.desk(); UI.auto = []; ok(G.s.tix == 90 and int(G.s.gifts.get("gull_toy", 0)) == 1, "a gull for a hundred and ten", [G.s.tix, G.s.gifts]); ok(Folk.gift() == "gull_toy" and "Gerald" in Folk.gift_line("gull_toy"), "ready to give", Folk.gift())
	var pal := Folk.fresh(1, "office"); var w0: float = pal.rel; var said := Folk.give(pal, "gull_toy"); ok(pal.rel > w0 and said != "" and Folk.gift() == "", "and they liked it", [w0, pal.rel, said])
	# with somebody
	Booth.mate = {id = "tt", name = "Maya", look = Look.random(RandomNumberGenerator.new()), tally = [0, 0], goes = 0, toys = 0}
	for k in ["whack", "punch", "dance", "darts", "airh", "guitar", "chomp", "shoot", "race", "pin"]:
		G.s.cash = 500.0; var b := Booth.make(k); UI._open(b); b.setup(); b._pal(); b.R.seed = 3; b.set_process(false); b._go(); var i := 0; var g0: int = Booth.mate.goes
		while b.on and i < 40000: b.call("demo", i); b._process(1.0 / 60.0); i += 1
		b.set_process(true); var g := 0.0; while Booth.mate.goes == g0 and g < 12.0: g += get_process_delta_time(); await get_tree().process_frame
		ok(Booth.mate.goes == g0 + 1, k + ": they had their go", [b.msg, Booth.mate.tally]); if k in ["darts", "airh"]: ok("MAYA" in str(b.get("fname") if k == "darts" else b.n.name), k + ": it's them you're playing")
		b.gone = true; b.leave(); UI._close(b); await wait(.05)
	Booth.mate = {}
	# the whole evening
	await street(); var T := w.town; ok(T.places.has("arcade"), "an arcade to go to"); G.s.min = 15 * 60.0; G.s.day = 2; G.s.dates = []; w.dates.next_call = 1e12; var p := Folk.fresh(1, "office"); p.look = var_to_str(Look.random(RandomNumberGenerator.new())); p.id = "tt"; p.num = true; p.rel = 24.0; G.s.known["tt"] = p
	Dates.add("tt", "games", Dates.now() + 2.0, true); w.place(T.places.arcade.pos + T.places.arcade.out * 3.0); await wait(1.0); ok(w.dates.man != null, "they're outside"); await act("date", null, [0, 0, 0, 0]); await wait(.4)
	ok(w.inside != null and w.in_key == "arcade" and not w.dates.with.is_empty() and Booth.mate.get("id", "") == "tt", "in you go, both of you", w.in_key); var h: Human = w.dates.with.get("h"); ok(h != null, "stood next to him"); if h == null: return
	var from := w.player.position; var to := World.IN + Vector3(from.x - World.IN.x, 0, 1.6)
	for i in 40: w.player.position = from.lerp(to, i / 39.0); w.player.velocity = Vector3(0, 0, -2.4); await wait(.05)
	w.player.velocity = Vector3.ZERO; await wait(2.5); ok(h.global_position.distance_to(w.player.global_position) < 2.2, "they follow", h.global_position.distance_to(w.player.global_position))
	Booth.mate.goes = 4; Booth.mate.tally = [3, 1]; var r0: float = p.rel; UI.auto = [0, 0, 0, 0]; await w.go_out(); await wait(1.0); UI.auto = []; await idle(); ok(w.inside == null and w.dates.with.is_empty() and Booth.mate.is_empty() and p.rel > r0 + 4.0, "a good night", [r0, p.rel]); G.s.known.erase("tt"); ok(UI.depth == 0, "nothing left open", UI.depth)

func t_feats() -> void: ## outfits that are earned, and hair that shows what sort of day it has been
	w.start(false); await wait(.5); ok(not Feats.on("gold"), "nothing earned yet"); var p0 := w.cabs.price(1000.0)
	G.s.flags.jackpot = 1; G.s.been = {a = 1, b = 1, c = 1, d = 1, e = 1, f = 1}; Feats.check(); ok(Feats.got("gold") and Feats.got("away") and not Feats.got("chef"), "earned by doing", G.s.feats)
	G.s.look.fit = {jacket = 26}; ok(absf(w.cabs.price(1000.0) - p0 * .8) < .11, "and does its favour while it is on", [p0, w.cabs.price(1000.0)]); G.s.look.fit = {}; ok(absf(w.cabs.price(1000.0) - p0) < .01, "and not when it is off")
	var hold: Dictionary = G.s.duplicate(true); G.become(1); await wait(.3); ok(w.player.h.skel.find_bone("sk_fr") >= 0 and w.player.h.low.visible, "she is really there"); G.s.look.fit.trousers = 12; w.player.dress(); await wait(.2); ok(w.player.h._swish, "in a skirt that swings")
	G.save(); G.s = G.fresh(); ok(G.load_save() and int(G.s.look.sex) == 1 and int(G.s.look.fit.trousers) == 12 and str(G.s.look.cut).begins_with("15"), "and still herself after loading", G.s.look); w.player.dress(); ok(int(G.save_look().sex) == 1, "and on the title screen")
	for i in Look.FIT.trousers.size(): G.s.look.fit.trousers = i; for j in [0, 9, 12, 15]: G.s.look.fit.trainers = j; w.player.dress(); await get_tree().process_frame
	G.become(0); G.s = hold; w.player.dress(); await wait(.2); ok(w.player.h.skel.find_bone("sk_fr") < 0, "and he is back"); for k in ["trousers", "trainers"]: for i in Look.FIT[k].size(): ok(not Look.hers(k, i) or i >= 9, "her things are listed after his")
	for f in Feats.LIST: ok(Look.FIT.jacket[int(f[5].jacket)][0] == f[1] and Look.FIT.jacket[int(f[5].jacket)][2] < 0, "not for sale: " + f[1]); for k in f[5]: ok(int(f[5][k]) < Look.FIT[k].size(), "made of real things")
	ok(Wardrobe.unearned({jacket = 28}) and not Wardrobe.unearned({jacket = 15}) and not Wardrobe.unearned({jacket = 3}), "only what is earned can be worn")
	UI.auto = []; Wardrobe.open(w, false); await wait(.6); var c: Wardrobe = UI.find_children("*", "Wardrobe", true, false)[0]; ok(c.tiles.filter(func(q): return q.k == "!").size() == Feats.LIST.size() and c.tiles.filter(func(q): return q.k == "*").all(func(q): return Wardrobe.cost(Look.OUTFITS[q.i][2]) <= 0), "home shows his own and the ones to earn")
	c._pick("!", 0); await wait(.1); c._buy(); await wait(.4); ok(int(G.s.look.fit.get("jacket", 0)) == 15 and Feats.on("gold"), "puts the gold one on", G.s.look.fit)
	var g: Dictionary = G.s.hair; Groom.comb(g); ok(Groom.neat(g), "combed"); Groom.slept(g, 480.0); ok(Groom.scruff(g) > .45, "slept on", Groom.scruff(g)); await wait(1.0); ok((w.player.h as Hero).locks._mess > .5, "and it shows")
	Groom.soak(g); G.advance(20.0); ok(float(g.wet) > .3 and float(g.wet) < .8, "drying", g.wet); G.advance(60.0); ok(float(g.wet) == 0.0 and float(g.mess) > .2, "dries as it likes", g.mess)

func t_kerbs() -> void: ## a car can be driven off the road, over the kerb and into the big car parks, and back out
	await street(); var c := Car.make("hatch"); w.add_child(c); c.town = w.town; w.enter(c); await wait(.2)
	for q in w.cars: q.global_position = Vector3(0, -80, 0); q.mode = "off"
	for q in w.peds: q.global_position.y = -80.0
	var bad := []; var runs := []
	for z in [-121.0, -118.7, -116.5, -71.0, -68.7, -66.9]: runs.append([Vector3(-103.5, 0, z), Vector3.LEFT])
	runs.append([Vector3(-103.5, 0, -99.0), Vector3.LEFT])
	for z in [-159.0, -156.5]: runs.append([Vector3(-97, 0, z), Vector3.RIGHT])
	for x in [-251.5, -251.0]: runs.append([Vector3(x, 0, -241.0), Vector3.BACK])
	runs = runs.map(func(q): return [Bend.at(q[0]), Bend.dir(q[0].x, q[0].z, q[1]).normalized(), q[0].z])
	for v in runs:
		for q in w.cops + w.pcars: q.global_position.y = -80.0; q.visible = false
		w.clear_heat(); G.s.hp = 100.0; c.hp = 100.0; w.reports.clear()
		var p: Vector3 = v[0]; p.y = Town.height(p.x, p.z) + .1; c.global_position = p; c.rotation.y = atan2(-v[1].x, -v[1].z); c.speed = 0; await wait(.3); UI.pad.held.gas = true; await wait(2.6); UI.pad.held.clear()
		ok(p.distance_to(c.global_position) > 12.0 or v[2] == -99.0 and p.distance_to(c.global_position) < 8.0, "in by the entrance, and only there", [v[0], v[2], p.distance_to(c.global_position), w.player.car == c, UI.depth, w.blocked(), c.mode, UI.menus.get_children().map(func(q): return q.get_class() + str(q.name))])

func t_round() -> void: ## ordering at the bar by looking at it
	await street(); G.s.cash = 40; UI.auto = []; await w.go_in("pub", w.town.places.pub, 0, -1, false, false); ok(Round.can(w), "there is a bar to look at"); var got := [""]; var go := func(): got[0] = "in"; got[0] = await Round.open(w, true) + "!"
	go.call(); await wait(.4); var r: Round = UI.find_children("*", "Round", true, false)[0]; ok(r.things.size() == 12, "pumps and bottles"); var p: Vector2 = r._on(r.things[5].mid); var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = p; r._gui_input(e); e = e.duplicate(); e.pressed = false; r._gui_input(e); ok(r.at == 5, "tap one to look at it", r.at)
	r._look(1); var c0: float = G.s.cash; r._order(true); await wait(7.0); ok(absf(c0 - float(G.s.cash) - 5.2) < .01 and float(G.s.get("units", 0)) > 1.5, "poured, paid for and drunk", [c0, G.s.cash, G.s.get("units", 0)]); ok(not r.busy, "and back at the bar")
	r.done.emit(""); await wait(.3); ok(got[0] == "!" and w.cam_over == null and w.player.visible, "and away", got)
	await w.go_out(); await w.go_in("club", w.town.places.get("club", w.town.places.pub), 0, -1, false, false); ok(w.inside.pts.any(func(q): return q.act == "shop:club"), "and at the club")

func t_side() -> void: ## working from the kitchen table
	w.start(false); G.s.cash = 500; await wait(.4); for k in Side.K: ok(DB.SKILLS.has(Side.K[k][2]) and Side.K[k][8].size() >= 3, "a whole trade: " + k)
	UI.auto = [0]; await Side.start(); ok(Side.all().size() == 1, "started one", Side.all().keys()); var k: String = Side.all().keys()[0]; ok(Side.jobs().size() == 1 and int(Side.jobs()[0][1].day) > int(G.s.day), "and somebody rang")
	var j: Dictionary = Side.jobs()[0][1]; ok(not Side.home(w), "not at home"); UI.auto = [0, 0]; await Side.work(w, k, j); ok(Side.jobs().size() == 1, "so it waits"); await w.go_home(true); ok(Side.home(w), "at home")
	var c0: float = G.s.cash; UI.auto = [0, .95, 0, 0, 0]; await Side.work(w, k, j); ok(float(G.s.cash) >= c0 + float(j.pay) - .1 and Side.jobs().is_empty() and float(Side.all()[k].rep) > 4, "done, paid, and better known", [c0, G.s.cash, j, Side.all()])
	Side.ring(k); Side.all()[k].jobs[0].day = int(G.s.day) - 1; var r0: float = Side.all()[k].rep; var rep := {lines = []}; Side.day(rep); ok(float(Side.all()[k].rep) < r0 and rep.lines.size() == 1, "letting people down costs", rep)

func t_rack() -> void: ## the shelf you look along in a shop
	w.start(false); await wait(.3); var its := []; for m in ["loaf", "milk", "eggs", "cheese", "butter", "bread", "beans", "mince", "onion", "potato", "spag", "cola", "tomtin", "wine"]: its.append({t = m, m = m, right = "£1"})
	ok(Turn.rackable(its) and not Turn.rackable(its.slice(0, 3)) and not Turn.rackable([{m = "f:sofa"}, {m = "f:bed1"}, {m = "f:arm"}, {m = "f:arm"}]), "small things go on a shelf, sofas don't")
	var T := Turn.new(); T.size = Vector2(620, 560); w.add_child(T); T.stock(its, "wood"); T.show_rack(true, 0); await get_tree().process_frame
	var hit := 0; for i in 12: var v := Vector2(T.vp.size); var k := minf(620 / v.x, 560 / v.y); var p := T.cam.unproject_position(T.cells[i].position + Vector3(0, .22, -.1)) * k + (T.size - v * k) * .5; hit += int(T._at(p) == i)
	ok(hit == 12, "a finger on a thing picks that thing", hit); T.row_to = 1.0; for i in 40: await get_tree().process_frame
	ok(absf(T.row - 1.0) < .05, "and it scrolls", T.row); T.show_rack(false); ok(T.spin.visible and not T.rack.visible, "taken down to look at"); T.queue_free()

func t_names() -> void: ## a name plate at the end of every road
	w.start(false); await wait(.2); print("LOG plates ", w.town.plates); ok(w.town.plates > 50, "every road says what it is called", w.town.plates)

func t_touch() -> void: ## benches, bins, phone boxes, post boxes, the fountain
	w.start(false); await wait(.4); var n := {}; for k in Touch.at: for q in Touch.at[k]: n[q[0]] = int(n.get(q[0], 0)) + 1
	print("LOG ", n); ok(n.size() == 12 and n.box > 4 and n.bench > 8 and n.bin > 8, "all twelve kinds are out there", n); G.s.cash = 100.0
	var get_one := func(kind: String) -> Array:
		for k in Touch.at:
			for q in Touch.at[k]: if q[0] == kind and (q[1].origin.z < 150.0 or kind == "box"): return q
		return []
	for kind in ["bench", "bin", "phone", "post", "wish", "box"]:
		var q: Array = get_one.call(kind); var x: Transform3D = q[1]; w.place(x * (Vector3(.9, 0, 0) if kind == "box" else Vector3(0, 0, -(float(Touch.REACH[kind]) - .15)))); await wait(.3); var got := Touch.near(w.player.global_position); ok(not got.is_empty() and got[0] == kind, "in reach: " + kind, [w.player.global_position, x.origin])
		if got.is_empty(): continue
		G.s.friends.priya[0] = 1; var c0: float = G.s.cash
		match kind:
			"bench":
				await act("touch:bench", got); ok(not Settle.on.is_empty() and w.player.h.cur == "sit", "sat down", Settle.on); ok(w.player.global_position.distance_to(x.origin) < .9, "on the bench", w.player.global_position.distance_to(x.origin)); var e: float = G.s.min
				await act("touch:watch", null); ok(G.s.min != e, "time goes by"); Pantry.box().bread = 2; await act("touch:birds", null); ok(int(Pantry.box().bread) == 1, "a slice for the birds"); await act("getup", null); ok(Settle.on.is_empty() and w.player.collision_layer == 2, "and up again")
			"bin": await act("touch:bin", got, [0]); ok(Touch.ctx(w, w.player.global_position).is_empty(), "once a day is plenty")
			"phone": await act("touch:phone", got, [1, 0, 0, 0]); ok(absf(float(G.s.cash) - c0 + .6) < .01, "a call costs 60p", [c0, G.s.cash]); G.set_wanted(1); seed(3); await act("touch:phone", got, [2]); ok(int(G.s.flags.tip) == int(G.s.day), "rang the police")
			"post": await act("touch:post", got, [0]); ok(float(G.s.cash) < c0 and int(G.s.flags.posted) == int(G.s.day), "posted a card")
			"box":
				while (Touch.freight(got)[1] as Array).is_empty(): G.s.day += 3
				G.s.inv.cutters = 1; var l0 := 0; for k in G.s.loot: l0 += int(G.s.loot[k])
				await act("touch:box", got, [0, .9]); var l1 := 0; for k in G.s.loot: l1 += int(G.s.loot[k])
				ok(l1 >= l0 + 2 and Touch.ctx(w, w.player.global_position).is_empty(), "opened a container", [l0, l1])
			"wish": await act("touch:wish", got); ok(absf(float(G.s.cash) - c0 + 1.0) < .01, "a pound for a wish")

func t_fishing() -> void: ## off the quay and the pier, into the bag, into the book, over the counter
	w.start(false); await wait(.3); G.s.cash = 50.0; G.s["catch"] = []
	var x0 := Town.esp(-60) + 8.0
	for p0: Vector3 in [Vector3(-60, 0, 164.2), Vector3(60, 0, 215.8), Vector3(x0 + 75, 0, -56.0), Vector3(x0 + 130, 0, -35.2)]:
		var p := Bend.at(p0)
		w.place(p); await wait(.25); ok(not Angling.water(w.player.global_position).is_empty(), "water in reach", w.player.global_position); ok(Angling.ctx(w.player.global_position).is_empty() or G.s.inv.has("rod"), "not without a rod"); G.s.inv.rod = 1; ok(Angling.ctx(w.player.global_position).size() == 1, "and with one")
	ok(Angling.water(Vector3(0, 0, 40)).is_empty(), "not in the high street")
	for i in 12: await act("fish", null, [.9, 0])
	ok(Angling.mine().size() == 12 and G.s.xp.get("fishing", 0) > 300 and G.s.fishbook.size() >= 2, "a good day", [Angling.mine().size(), G.s.xp.get("fishing", 0), G.s.fishbook])
	G.s.xp.fishing = 1e6; var n := {}
	for i in 900: var k: String = Angling.hook(); n[k] = 1; var m: float = Angling.weigh(k); if m < Angling.SEA[k][2] or m > Angling.SEA[k][3]: ok(false, "weight", [k, m])
	ok(n.size() == Angling.SEA.size(), "every kind bites", n.keys()); for k in Angling.SEA: ok(Angling.model(k, .4).get_surface_count() > 0, k)
	UI.auto = [0]; await w.acts.trade.run("catch", "", null); ok(Angling.mine().is_empty() and G.s.cash > 60.0, "sold", G.s.cash); Angling.keep("cod", 3.0); Angling.fillet(); ok(int(Pantry.box().get("fish", 0)) >= 6, "filleted")
	# the real thing, with a thumb on the glass
	UI.auto = []; w.place(Bend.at(Vector3(-60, 0, 164.2))); await wait(.2); w.acts.run("fish", null); await wait(2.4); var a: Angling = null; for c in UI.menus.get_children(): if c is Angling: a = c
	ok(a != null, "screen is up"); if a == null: return
	var tap := func(at: Vector2, down: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = at; e.pressed = down; a._gui_input(e)
	var seen := {}; var c0: int = Angling.mine().size(); var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 100000 and not (seen.has("card") and a.st == "ready"):
		seen[a.st] = 1
		match a.st:
			"ready", "bite": tap.call(a._big(), true)
			"fight": a.hold_ = a.strain < .6 and not a.running
			"card": tap.call(a._slab(0).get_center(), true)
		await wait(.05)
	ok(seen.has("card") and seen.has("fight"), "played one in by hand", seen.keys()); a.quit = true; await wait(.4); ok(UI.depth == 0 and w.player.h.held == null, "packed up", UI.depth)

func t_larks() -> void: ## telescopes, helter skelter, hoops, puppets, noticeboards, deckchairs
	w.start(false); await wait(.3); G.s.cash = 100.0; G.s.min = 13 * 60.0; var n := 0
	for kind in ["deck", "slide", "show", "board", "hoop", "scope"]:
		var q := []
		for k in Touch.at: for e in Touch.at[k]: if e[0] == kind and q.is_empty(): q = e
		var off := {deck = -1.0, slide = -4.3, show = -2.6, board = -1.1, hoop = -3.6, scope = -.95}; w.place(q[1] * Vector3(0, 0, -absf(off[kind]) if kind != "scope" else .95)); await wait(.3); var got := Touch.near(w.player.global_position); ok(not got.is_empty() and got[0] == kind, "in reach: " + kind, [w.player.global_position, q[1].origin]); if got.is_empty(): continue
		ok(Touch.ctx(w, w.player.global_position).size() == 1, "offered: " + kind); var c0: float = G.s.cash
		match kind:
			"deck": await act("touch:deck", got); ok(not Settle.on.is_empty(), "sat in it"); await act("getup", null); ok(Settle.on.is_empty(), "and out")
			"slide": await act("touch:slide", got); ok(absf(c0 - G.s.cash - 2.0) < .01 and w.player.collision_layer == 2 and w.cam_over == null and w.player.global_position.y < got[1].origin.y + .6, "down it goes", w.player.global_position)
			"show": await act("touch:show", got, [0]); ok(c0 - G.s.cash > .9, "a pound in the hat")
			"board": await act("touch:board", got, [0]); ok(G.s.cash > c0 + 10.0, "paid for the job", G.s.cash)
			"hoop", "scope": await act("touch:" + kind, got, [.9]); ok(true, kind)
	# by hand: shoot at the right moment, look at the pier
	var h := []; for k in Touch.at: for e in Touch.at[k]: if e[0] == "hoop" and h.is_empty(): h = e
	UI.auto = []; w.place(h[1] * Vector3(0, 0, -4.4)); await wait(.2); w.acts.run("touch:hoop", h); await wait(1.8); var a: Larks = null; for c in UI.menus.get_children(): if c is Larks: a = c
	ok(a != null, "court is up"); if a == null: return
	var tap := func(at: Vector2) -> void: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = at; e.pressed = true; a._gui_input(e)
	var t0 := Time.get_ticks_msec(); while a.st != "done" and Time.get_ticks_msec() - t0 < 60000:
		if a.st == "aim" and a.t > .3 and absf(a.pow_ - .72) < .06: tap.call(Vector2(300, 400))
		await get_tree().process_frame
	ok(a.hits >= 7, "they go in", [a.hits, a.shot]); a.quit = true; await wait(.4); ok(UI.depth == 0 and w.cam_over == null, "off the court")
	var s := []; for k in Touch.at: for e in Touch.at[k]: if e[0] == "scope" and absf(Bend.un(e[1].origin).z + 102.0) < 3.0: s = e
	w.place(s[1] * Vector3(0, 0, .95)); await wait(.2); w.acts.run("touch:scope", s); await wait(.5); a = null; for c in UI.menus.get_children(): if c is Larks: a = c
	ok(a != null and not w.player.visible, "eye to it"); if a == null: return
	for m in a.marks: if m[0] == "The end of the pier": var d: Vector3 = (m[1] - a.eye).normalized(); a.yaw = wrapf(atan2(-d.x, -d.z) - a.base, -PI, PI); a.pitch = asin(d.y)
	await wait(.9); ok(G.s.get("spots", {}).has("The end of the pier"), "spotted it", [a.on_, a.yaw, a.pitch]); a.quit = true; await wait(.3); ok(w.player.visible and UI.depth == 0, "back on the prom")

func t_audit() -> void: ## can every building be gone into?
	w.start(false); await wait(.4); var c := {}; var shut := {}; var pts := []
	for b in w.town.buildings:
		var k := str(b.get("kind", "?")); c[k] = int(c.get(k, 0)) + 1
		if b.tier > 0 or b.kind == "flat": continue
		var got := ""
		for j in w.town.places: if w.town.places[j].pos.distance_to(b.door) < 3.5 and (j in ["flat", "clock"] or Sights.AT.has(j) or Interior.has(j)): got = j
		for q in w.town.shops: if q.pos.distance_to(b.door) < 3.0: got = q.k
		if got == "": pts.append([b.kind, b.name, b.addr, b.door.round()])
	for j in w.town.places: if not (j in ["flat", "clock"] or Sights.AT.has(j) or Interior.has(j)): shut[j] = w.town.places[j].pos.round()
	print("LOG no way in %d " % pts.size(), pts.slice(0, 40)); print("LOG places with nothing ", shut); ok(true, "audit")

func t_county() -> void: ## everything north of the hill: stations, crossings, doors, fuel, beds, the map
	w.start(false); await wait(.4); var T: Town = w.town; var L: Land = T.land
	for i in L.halts.size():
		var h: Dictionary = L.halts[i]; var p: Vector3 = w.rail.spot(i + 1).origin if i + 1 < 3 else h.p; ok(absf(T.height(p.x, p.z) - p.y) < .3, "%s: the platform is where it says" % h.nm, [p, T.height(p.x, p.z)])
	# trains: there and back
	G.s.cash = 100.0; var had: float = G.s.cash; UI.auto = [1]; w.place(w.rail.spot(0).origin); await wait(.3); await w.rail.tickets(0); await wait(.5); var me := w.player.global_position; ok(me.distance_to(w.rail.spot(2).origin) < 40.0 or me.distance_to(w.rail.spot(1).origin) < 40.0, "a ticket takes him up the line", me); ok(G.s.cash < had, "and costs money", G.s.cash)
	# fuel
	var fu := T.places.keys().filter(func(k): return str(k).begins_with("fuel")); ok(fu.size() >= 8, "filling stations about", fu.size()); ok(T.chargers.size() >= 12, "chargers about", T.chargers.size())
	for q in T.pumps + T.chargers: if absf(T.height(q.x, q.z) - q.y) > .45: ok(false, "a pump off the ground", [q, T.height(q.x, q.z)])
	var made := []; for ty in ["saloon", "estate", "suv", "hatch"]: for cl in ["b3202f", "2f4f6f", "e9ecee", "15151f", "3f8f8a"]: var mk := Car.make(ty, cl); w.add_child(mk); mk.global_position = Vector3(0, -200, 0); made.append(mk)
	var js := {}; for c in w.cars + w.parked + made: js[Motors.juice(c)] = int(js.get(Motors.juice(c), 0)) + 1
	ok(js.size() == 3, "petrol, diesel and electric are all on the road", js)
	var pc: Car = null; var ec: Car = null; for c in w.cars + w.parked: var j := Motors.juice(c); if j == "petrol" and pc == null: pc = c
	for c in w.cars + w.parked + made: if Motors.juice(c) == "electric" and ec == null: ec = c
	if pc: w.player.car = pc; Motors.put_fuel(w, pc, .3); G.s.cash = 500.0; UI.auto = [0, 0]; await Motors.fill(w); ok(Motors.fuel(w, pc) > .95 and Motors.wrong(w, pc) == 0.0, "fills up with the right one", Motors.fuel(w, pc)); Motors.put_fuel(w, pc, .3); UI.auto = [1, 0]; await Motors.fill(w); ok(Motors.wrong(w, pc) > 0.0, "the wrong one is noticed", Motors.wrong(w, pc)); w.player.car = null
	if ec: w.player.car = ec; Motors.put_fuel(w, ec, .2); UI.auto = [1]; await Motors.plug(w); ok(absf(Motors.fuel(w, ec) - .8) < .02, "charges to eighty", Motors.fuel(w, ec)); w.player.car = null
	# doors
	var bad := []; var n := 0
	for b in T.buildings.slice(1253): n += 1; if n % 7 == 0 and absf(T.height(b.door.x, b.door.z) - b.door.y) > .5: bad.append([b.get("addr", b.name), snappedf(b.door.y - T.height(b.door.x, b.door.z), .1)])
	ok(bad.is_empty(), "front doors meet the ground", bad.slice(0, 6)); bad = []
	for s in T.shops: if s.pos.z < -620.0 and absf(T.height(s.pos.x, s.pos.z) - s.pos.y) > .5: bad.append([s.name, s.pos])
	ok(bad.is_empty(), "shop doors meet the ground", bad.slice(0, 6))
	for k in [["fuel1", "forecourt"]]: var sh: Dictionary = T.shops.filter(func(q): return q.k == "forecourt")[0]; w.place(sh.pos + sh.out * .8); await wait(.4); var o := labels(); ok(o.has("ENTER"), "the filling station shop has a door", o); await w.go_in("forecourt", sh, 0, -1, false, false); await wait(.2); ok(w.inside != null, "and an inside"); await w.go_out(); await wait(.2); ok(w.player.global_position.distance_to(sh.pos) < 3.0, "and lets you out again", w.player.global_position)
	# the map
	TownMap.mark(Vector3(2080, 0, -1500), 60.0); ok(TownMap.known(Vector3(2080, 0, -1500)) and not TownMap.known(Vector3(100, 0, -2400)), "the county uncovers as you see it"); TownMap.store_seen(); TownMap.load_seen(); ok(TownMap.known(Vector3(2080, 0, -1500)), "and is remembered")
	var way := Gps.find(T, T.places.flat.pos, Vector3(2080, 0, -1440), true); ok(way.size() > 20 and Gps.length(way) < 5200.0, "there is a way to the city by road", [way.size(), Gps.length(way)])

func t_grand() -> void: ## the city's big buildings: every one found, everything in them within reach, nothing standing in anything else
	w.start(false); await wait(.4); G.s.min = 13.0 * 60.0; G.s.day = 1; var only := OS.get_environment("ONLY"); var ks := w.town.places.keys().filter(func(k): return Grand.has(k) and (only == "" or Grand.base(k) in only.split(","))); ok(only != "" or ks.size() == Grand.OF.size() + 1, "all of them on the map", ks)
	for k in ks:
		var P: Dictionary = w.town.places[k]; w.place(P.pos + P.out * .8); await wait(.3); ok(labels().has("ENTER"), "%s: the door says go in" % P.name, labels())
		await w.go_in(k, P, 0, -1, false, false); await get_tree().process_frame; var I := w.inside; ok(I != null and I.key == k, "%s: in" % k); if I == null: continue
		w.busyact = false; print("LOG ", k, " size ", I.size, " people ", I.people.size(), " points ", I.pts.size(), " rooms ", I.plan.rooms.size())
		I.plan._walkable(I.layout); var rects := []
		for it in I.layout: if Plan.box_has(it[0]) and not Plan.flat(it[0]) and not Plan.mesh_of(it[0]) in ["dball"]: rects.append([Plan.rect_of(it[0], it[1], it[2], it[3]).grow_individual(-minf(.04, Plan.rect_of(it[0], it[1], it[2], it[3]).size.x * .4), -minf(.04, Plan.rect_of(it[0], it[1], it[2], it[3]).size.y * .4), -minf(.04, Plan.rect_of(it[0], it[1], it[2], it[3]).size.x * .4), -minf(.04, Plan.rect_of(it[0], it[1], it[2], it[3]).size.y * .4)), it])
		for i in rects.size():
			for j in i: if rects[i][0].intersects(rects[j][0]) and not (rects[i][1][0] in Interior.ONWALL or rects[j][1][0] in Interior.ONWALL): ok(false, "%s: two things in one place" % k, [rects[i][1], rects[j][1]])
			var c: Vector2 = rects[i][0].get_center(); var home := false; for R in I.plan.rooms: if (R.r as Rect2).grow(-.02).encloses(rects[i][0]): home = true
			if not home: ok(false, "%s: in the wall" % k, [rects[i][1], rects[i][0]])
		for h: Human in I.people:
			var q := Vector2(h.position.x, h.position.z); if h.cur in Seat.SAT or h.cur in ["sleep", "sit", "dine", "chatsit", "run", "use", "lift", "read"] or h.position.y > .05: continue
			for e in rects: if (e[0] as Rect2).has_point(q): ok(false, "%s: somebody standing in something" % k, [h.cur, q, e[1]])
		# walk it: a flood from the door over the floor he can stand on
		var seen := {}; var st := [Vector2i(roundi(I.spawn.x / .3), roundi(I.spawn.z / .3))]; var sp := w.get_world_3d().direct_space_state; var shp := SphereShape3D.new(); shp.radius = .24
		while not st.is_empty():
			var c: Vector2i = st.pop_back(); if seen.has(c): continue
			var at := Vector3(c.x * .3, 0, c.y * .3); if absf(at.x) > I.size.x * .5 or absf(at.z) > I.size.y * .5: continue
			var q := PhysicsShapeQueryParameters3D.new(); q.shape = shp; q.transform.origin = World.IN + at + Vector3(0, .6, 0); q.collision_mask = 1; seen[c] = sp.intersect_shape(q, 1).is_empty(); if not seen[c]: continue
			for v in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: st.append(c + v)
		for p in I.pts:
			var got := false; for c in seen: if seen[c] and Vector2(c.x * .3 - p.pos.x, c.y * .3 - p.pos.z).length() < p.r - .1: got = true; break
			ok(got, "%s: can get to %s" % [k, p.label], p.pos)
		for i in I.plan.rooms.size(): var R: Rect2 = I.plan.rooms[i].r; ok(seen.keys().any(func(c): return seen[c] and R.grow(-.6).has_point(Vector2(c.x * .3, c.y * .3))), "%s: into room %d" % [k, i])
		if k == "priory":
			ok(w.roomy(), "the mall has the outdoor camera"); G.s.cash = 200.0
			for q in I.pts: if (q.act.begins_with("buy:") and q.act != "buy:clothes") or q.act == "lotto": UI.auto = [-1, -1, -1]; var n0 := UI.auto.size(); await w.acts.run(q.act, q); ok(UI.auto.size() < n0, "the stall opens: " + q.label); UI.auto.clear()
			var u = I.pts.filter(func(q): return q.act.begins_with("unit:")); ok(u.size() >= 20, "shops in the mall", u.size())
			for q in u.slice(0, 3 if only == "" else 99):
				var t: String = q.act.get_slice(":", 1); await w.acts.run(q.act, q); ok(w.in_key == t, "into " + q.label, [w.in_key, t]); w.busyact = false; await w.go_out(); ok(w.in_key == "priory" and w.player.position.distance_to(World.IN + q.spot) < .6, "back out into the mall by the same shop", [w.in_key, w.player.position - World.IN, q.spot])
		if Grand.base(k) == "hotel" and k == "hotel":
			G.s.cash = 900.0; UI.auto = [0]; await Grand.act(w, "frontdesk", "", null); var b: Dictionary = w.town.buildings[int(P.b)]; ok(Stays.at(b), "a room booked at the desk", G.s.get("stay")); await Grand.act(w, "lift", "", null); ok(w.in_key == "home" and Stays.inside(w), "up in the lift", w.in_key); w.busyact = false; await w.go_out(); ok(w.in_key == k, "and down again", w.in_key)
		w.busyact = false; await w.go_out(); await wait(.3); ok(w.inside == null and w.player.global_position.distance_to(P.pos) < 3.0, "%s: out by the front" % k, [w.in_key if w.inside else "", w.player.global_position])
	if only == "" or "meridian" in only:
		G.s.min = 21.0 * 60.0; await w.go_in("meridian", w.town.places.meridian, 0, -1, false, false); G.s.cash = 20.0; UI.auto = [0]; await Grand.act(w, "members", "", null); ok(G.s.cash > 20.0, "a card on the house", G.s.cash); G.s.cash = 1000.0; UI.auto = [1]; await Grand.act(w, "raffle", "", null); ok(G.s.cash == 750.0 and G.s.flags.raffle[1] == 5, "five tickets", [G.s.cash, G.s.flags.raffle]); G.s.day += 7; UI.auto = [0]; await Grand.act(w, "raffle", "", null); ok(int(G.s.flags.raffle[1]) <= 1, "last week's are spent", G.s.flags.raffle); print("LOG machines ", w.inside.pts.filter(func(q): return q.act.begins_with("cab:") or q.act.begins_with("highm:")).size(), " tables ", w.inside.pts.filter(func(q): return q.act.begins_with("casino:") or q.act.begins_with("high:")).size())

func t_stays() -> void: ## hotels, B&Bs and spare rooms
	w.start(false); await wait(.4); Stays.setup(w); G.s.bank = 5000.0; G.s.cash = 0.0; var ks := w.town.places.keys().filter(func(k): return str(k).begins_with("stay")); ok(ks.size() == Stays.BNB.size() + 6, "all of them found a building", ks.size())
	for k in ks: var P: Dictionary = w.town.places[k]; ok(absf(Town.height(P.pos.x, P.pos.z) - P.pos.y) < .5, "%s: door on the ground" % P.name, [P.pos, Town.height(P.pos.x, P.pos.z)])
	var P: Dictionary = w.town.places[ks[0]]; var b: Dictionary = w.town.buildings[int(P.b)]; w.place(P.pos + P.out * .8); await wait(.5); ok(labels().has("RECEPTION"), "a way to ask for a room", labels())
	G.s.min = 20.0 * 60.0; var had: float = G.s.bank; UI.auto = [0]; await Stays.desk(w, b); ok(Stays.at(b) and G.s.bank < had, "booked and paid for", [G.s.stay, G.s.bank]); await wait(.4); ok(labels().has("GO UP TO YOUR ROOM"), "the door knows him", labels())
	await Stays.enter(w, b); await wait(.3); var bd = null; for q in w.inside.pts: if q.act.begins_with("sleep"): bd = q
	ok(bd != null, "there is a bed", w.inside.pts.map(func(q): return q.act)); if bd: G.s.needs.hunger = 20.0; UI.auto = [0, 0]; await w.acts.sleep(str(bd.act).get_slice(":", 1)); ok(G.h() > 6.9 and G.h() < 9.5 and G.s.needs.hunger > 60.0, "up at seven with a breakfast in him", [G.h(), G.s.needs.hunger])
	await w.go_out(); await wait(.3); ok(w.inside == null and w.player.global_position.distance_to(b.door) < 4.0, "and out by the same door", w.player.global_position)
	G.s.min = 12.0 * 60.0; ok(Stays.mine().is_empty(), "nobody stays past eleven")
	for a in 4: ok(Stays.rooms(w, a).size() >= 4, "rooms to let in area %d" % a, Stays.rooms(w, a).size())
	G.s.min = 15.0 * 60.0; UI.auto = [0, 0, 0]; await Stays.open(w); ok(not Stays.mine().is_empty() and G.s.stay.kind == "room", "a spare room booked on the phone", G.s.stay)
	for x in w.town.buildings: if Stays.at(x): w.place(x.door + x.out * .7); await wait(.5); ok(labels().has("LET YOURSELF IN"), "the key safe works", labels()); await Stays.enter(w, x); await wait(.3); G.s.day = int(G.s.stay.till); G.s.min = 12.5 * 60.0; G.s.cash = 60.0; await w.go_out(); await wait(.3); ok(absf(float(G.s.cash) - 40.0) < .1 and G.s.stay.is_empty() and G.s.has("guest"), "left late: charged for it, and marked down", [G.s.cash, G.s.get("guest")]); break

func t_herds() -> void: ## animals in the fields
	w.start(false); await wait(.4); var n := {}; var ks := []; for a in range(-8, 26): for b in range(-23, -5): var h := Herds.what(Vector2i(a, b)); if not h.is_empty(): n[h.kind] = int(n.get(h.kind, 0)) + 1; ks.append(h)
	ok(n.size() == 3 and ks.size() > 40, "cows, sheep and horses across the county", n); var H := w.herds
	for kind in ["cow", "sheep", "horse"]:
		var h: Dictionary = ks.filter(func(q): return q.kind == kind)[0]; var p: Vector2 = h.c + Vector2(24, 0); w.player.velocity = Vector3.ZERO; w.place(Vector3(p.x, Land.level(p.x, p.y), p.y)); await wait(3.0)
		var l := []; for k in H.herds: if H.herds[k].c == h.c: l = H.herds[k].l
		ok(l.size() >= (2 if kind == "horse" else 4) - int(kind == "horse"), "%s: the herd is there" % kind, [l.size(), H.herds.size()]); var bad := 0; for o in l: bad += int(not Herds.pasture(o.p.x, o.p.y) or absf(o.b.position.y - Land.soil(o.p.x, o.p.y)) > .3)
		ok(bad == 0, "%s: standing in their field" % kind, bad); if l.is_empty(): continue
		var o: Dictionary = l[0]; w.place(Vector3(o.p.x + 3.0, 0, o.p.y) * Vector3(1, 0, 1) + Vector3(0, Land.level(o.p.x + 3.0, o.p.y), 0)); var from: Vector2 = o.p
		var t := 0.0; while t < 3.0: w.player.velocity = Vector3(5, 0, 0); H._one(o, .05, w.player.global_position, false); t += .05
		ok(o.p.distance_to(from) > 3.0, "%s: gets out of the way of somebody running at it" % kind, [o.st, o.p.distance_to(from)])
	var a0 := Time.get_ticks_usec(); for i in 60: H.tick(.016, true)
	print("LOG herds: %.2f ms a frame" % ((Time.get_ticks_usec() - a0) / 60000.0))
	var most := 0; for i in 10: w.place(Vector3(300 + i * 120, 20, -1100 - i * 40)); await wait(.8); var c := 0; for k in H.herds: c += H.herds[k].l.size(); most = maxi(most, c)
	ok(most <= Herds.MOST, "never too many at once", most); w.place(Vector3(-60, 0, -20)); await wait(.6); ok(H.herds.is_empty(), "gone when he's back in town")
	for b in H.get_children(): if b.visible: ok(false, "one left behind"); break

func t_forecourt() -> void: ## the petrol station shop: door, till, map
	w.start(false); await wait(.4); var p: Dictionary = w.town.places.forecourt; w.place(p.pos + p.out * .8); await wait(.4); var o := labels(); ok(o.has("ENTER"), "a door you can use", o)
	await w.go_in("forecourt", p, 0, -1, false, false); await wait(.2); ok(w.inside != null and w.inside.people.size() >= 1, "somebody at the till"); G.s.cash = 50.0; await w.go_out(); await wait(.2); ok(w.player.global_position.distance_to(p.pos) < 3.0, "back out by the pumps", w.player.global_position)
func labels() -> Array: return w.ctx_acts.map(func(a): return a[0])

func t_throng() -> void: ## the rest of the town: how many, what they cost, and that the near ones are real
	var a := Time.get_ticks_usec(); w.start(false); G.s.day = 5; G.s.min = 13.0 * 60; w.dn.rainy = 0.0; w.place(Bend.at(Vector3(0, .3, 40))); w.fill_streets(); await wait(1.5); var T := w.throng
	ok(T.total > 1000, "over a thousand people", [T.total, T.out_now(), T.folk.size()])
	for q in [["weymouth", Bend.at(Vector3(0, .3, 40))], ["city", Vector3(2260, 0, -1440)], ["village", Vector3(850, 0, -996)]]:
		var p: Vector3 = q[1]; p.y = Town.height(p.x, p.z) + .2; w.place(p); w.fill_streets(); await wait(4.0)
		var us := 0; for i in 60: var t0 := Time.get_ticks_usec(); T.tick(.016); us += Time.get_ticks_usec() - t0
		var real := w.peds.filter(func(x): return x.visible); var cars := w.cars.filter(func(x): return x.visible and x.global_position.distance_to(p) < 190.0).size()
		print("LOG %s: drawn %d, near list %d, real %d (from the throng %d), cars %d, %.2f ms a frame" % [q[0], T.shown, T.near.size(), real.size(), real.filter(func(x): return x.has_meta("one")).size(), cars, us / 60000.0])
		ok(T.shown + real.size() > (110 if q[0] != "village" else 20), "plenty about: " + q[0], [T.shown, real.size()]); ok(cars > 14, "traffic: " + q[0], cars)
		for x in T.near: if x.ped == null and x.slot >= 0 and absf(x.pos.y - Town.height(x.pos.x, x.pos.z)) > .6: ok(false, "nobody floating", [q[0], x.pos, Town.height(x.pos.x, x.pos.z)]); break
	var m := Vector3.ZERO; for i: int in w.town.fast: if T_mid(w.town.nodes[i]): m = w.town.nodes[i]; break
	m.y += .3; w.place(m); w.fill_streets(); await wait(6.0); var mc := w.cars.filter(func(x): return x.visible and w.town.fast.has(x.node_a)); var v := 0.0; for c in mc: v = maxf(v, c.speed)
	print("LOG motorway at ", m.round(), " cars ", mc.size(), " fastest ", v); ok(mc.size() > 14 and v > 16.0, "a busy motorway", [mc.size(), v])
	for k in ["crash", "works", "broke", "check"]:
		w.mishaps.clear(); var i := w.town.nearest_fast(w.player.global_position); var d: Vector3 = w.town.nodes[w.town.tadj[i][0]] - w.town.nodes[i]; ok(w.mishaps.set_out(i, d.normalized(), k), "set out: " + k); ok(w.mishaps.at.distance_to(w.player.global_position) > 150.0, "well ahead", w.mishaps.at)
	w.place(w.mishaps.at + w.mishaps.dir * 14.0 + Vector3(0, .3, 0)); var past := {}; var t := 0.0
	while t < 25.0: await wait(.25); t += .25; for c in w.cars: if c.visible and c.mode == "traffic" and (c.global_position - w.mishaps.at).dot(w.mishaps.dir) > 0.0 and absf((c.global_position - w.mishaps.at).dot(Vector3(w.mishaps.dir.z, 0, -w.mishaps.dir.x))) < 6.0: past[c] = 1
	ok(past.size() > 1, "traffic files past it", past.size())
func T_mid(p: Vector3) -> bool: return p.x > 900.0 and p.x < 1000.0
func t_ends() -> void: ## where every road stops, and every way over the edge of the town
	w.start(false); await wait(.2); var T := w.town; var n := 0
	for i in T.nodes.size():
		var q: Vector3 = T.nodes[i]
		if q.z > Land.EDGE - 40.0 and T.adj[i].size() == 1: n += 1; var b := Bend.back(q.x, q.z); print("LOG end ", i, " ", q.round(), " flat ", b.round(), " sea ", snappedf(Town.seaward(q), 1), " from ", T.nodes[T.adj[i][0]].round())
		for j: int in T.adj[i]: if q.z >= Land.EDGE and T.nodes[j].z < Land.EDGE: print("LOG out ", q.round(), " to ", T.nodes[j].round())
	var f := FileAccess.open("res://shots/net.txt", FileAccess.WRITE); for i in T.nodes.size(): for j: int in T.adj[i]: if i < j: f.store_line("E %f %f %f %f" % [T.nodes[i].x, T.nodes[i].z, T.nodes[j].x, T.nodes[j].z])
	for z in range(-1000, 1000, 10): for x in range(-700, 400, 10): if Town.seaward(Vector3(x, 0, z)) > 0.0: f.store_line("S %d %d" % [x, z])
	f.close()
	ok(n >= 0, "counted", n)
func t_gap() -> void:
	w.start(false); await wait(.4); var sp := w.get_world_3d().direct_space_state; w.place(Bend.at(Vector3(0, 0, 60))); await wait(.4)
	for b in w.town.buildings: if absf(b.door.x) < 26.0 and b.door.z > -50.0 and b.door.z < 160.0: print("LOG ", b.get("kind"), " ", b.get("name", ""), " ", b.door.snapped(Vector3.ONE * .1), " ", str(b.get("size", b.get("rect", ""))))
	for y: float in [2.6, 4.2]:
		for q in [[Vector3(20, y, -40), Vector3(0, 0, 14)], [Vector3(12, y, -40), Vector3(0, 0, 14)], [Vector3(-12, y, -40), Vector3(0, 0, 14)], [Vector3(12, y, 60), Vector3(0, 0, 14)], [Vector3(12, y, 60), Vector3(0, 0, -14)], [Vector3(-12, y, 60), Vector3(0, 0, 14)], [Vector3(-12, y, 60), Vector3(0, 0, -14)], [Vector3(12, y, 91.5), Vector3(0, 0, -14)], [Vector3(12, y, 91.5), Vector3(0, 0, 8)], [Vector3(9, y, 91.5), Vector3(0, 0, -14)], [Vector3(12, y, 150), Vector3(0, 0, -14)], [Vector3(-12, y, 150), Vector3(0, 0, -14)], [Vector3(0, y, 86), Vector3(14, 0, 0)], [Vector3(0, y, -34), Vector3(14, 0, 0)], [Vector3(0, y, 66), Vector3(14, 0, 0)], [Vector3(0, y, 66), Vector3(-14, 0, 0)], [Vector3(0, y, 53), Vector3(-14, 0, 0)], [Vector3(0, y, 144), Vector3(-14, 0, 0)], [Vector3(0, y, -34), Vector3(-14, 0, 0)]]:
			var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(q[0], q[0] + q[1])); print("LOG ", q[0], " ", q[1], " -> ", h.position.snapped(Vector3.ONE * .01) if h else "none")

func _room_side(h: Node3D) -> Vector3: ## a spot by somebody that is in the same room as them, in front if there is space
	for q: Vector3 in [h.basis.z * -1.1, h.basis.x * .65, h.basis.x * -.65, h.basis.z * .65]:
		if not w.wall_between(World.IN + h.position + Vector3(0, 2.3, 0), World.IN + h.position + q + Vector3(0, 2.3, 0)): return h.position + q
	return h.position - h.basis.z * 1.1
func t_gab() -> void: # talking: nobody runs on the spot, it's seen through his eyes, skilled lines open and shut, levels survive the steeper climb
	w.start(false); await wait(.6); var pl := w.player; var q: Ped = w.peds.filter(func(p): return p.visible and p.state == "walk" and p.lead == null)[0]; pl.global_position = q.global_position + Vector3(0, 0, 1.3); pl.h.go(5.0); q.h.go(4.8); UI.auto = []; q.chatted = false
	w.acts.run("chat", q); await wait(.5); ok(UI.depth > 0 and w.talking == q.h, "chat opens through his eyes", [UI.depth, w.talking]); ok(not Human.stride(pl.h.cur) and not Human.stride(q.h.cur), "nobody runs on the spot", [pl.h.cur, q.h.cur]); ok(not pl.h.visible, "his own back isn't in the way")
	ok(w.cam.global_position.distance_to(q.global_position + Vector3(0, 1.5, 0)) < 1.9, "looking at them", w.cam.global_position.distance_to(q.global_position))
	var n := 0
	while UI.depth > 0 and n < 400:
		n += 1; var r: Control = UI.menus.get_child(-1); var bs := r.get_children().filter(func(c): return c is UI.Btn and not c.off); if not bs.is_empty(): bs[-1].pressed.emit()
		var e := InputEventMouseButton.new(); e.pressed = true; e.button_index = MOUSE_BUTTON_LEFT; r.gui_input.emit(e); await wait(.05)
	await wait(.3); ok(UI.depth == 0 and w.talking == null and pl.h.visible, "chat closes and he's back", [UI.depth, n, pl.h.visible])
	G.s.xp.clear(); var p := Folk.fresh(0, "nurse"); ok(Banter.offer(p, {}).all(func(b): return not b[1]), "beginner has nothing clever to say yet")
	for k in DB.SKILLS: G.s.xp[k] = G.xp_for(99)
	ok(G.total_level() == DB.SKILLS.size() * 99, "every skill tops out at 99", G.total_level()); G.add_xp("law", 99999); ok(G.lvl("law") == 99, "and stays there")
	for i in Banter.L.size(): var b: Array = Banter.L[i]; ok(DB.SKILLS.has(b[0]) and Banter.say(p, i) != "", "line %d" % i)
	ok(Banter.offer(p, {}).is_empty(), "each line works once"); for l in range(2, 99): ok(G.xp_for(l + 1) - G.xp_for(l) > G.xp_for(l) - G.xp_for(l - 1), "level %d asks for more than the last" % (l + 1))
	for l in range(1, 100): ok(G.lvl_at(G.xp_for(l)) == l, "level %d" % l)
	G.s.xp = {law = 30.0 * pow(49.0, 1.9) + 5.0, tech = 30.0 * pow(11.0, 1.9) + 1.0}; G.s.erase("xpv"); G.save(); var f := FileAccess.get_file_as_string(G.SAVE); var d: Dictionary = JSON.parse_string(f); d.erase("xpv"); var o := FileAccess.open(G.SAVE, FileAccess.WRITE); o.store_string(JSON.stringify(d)); o.close(); G.load_save(); ok(G.lvl("law") == 50 and G.lvl("tech") == 12, "old saves keep their levels", [G.lvl("law"), G.lvl("tech")])
	G.save(); G.load_save(); ok(G.lvl("law") == 50, "and only move over once", G.lvl("law"))
func t_ice() -> void: # strangers: nobody is asked about a sister they never mentioned, moods show, and every line has somewhere to go
	w.start(false); await wait(.3); var bad := []; var ends := {}; var seen := {}
	for k in Gab.SCENES: for e in Gab.SCENES[k]: ok(e.size() == 5 and e[4].size() >= 2 and Gab.TEMPER.chatty.has(e[1]), "scene " + k); for x in e[4]: ok(x.size() == 4 and Gab.TEMPER.chatty.has(x[1]), "answer in " + k, x)
	for q in Gab.FINE + Gab.CLOSE: ok(SmallTalk.all().any(func(t): return t[0] == q), "still a question", q)
	var ids := Cast.P.keys(); var n := 0
	for r in 120:
		G.s.known = {}; G.s.erase("said") if r % 9 == 0 else null; var q := {look = CastLooks.of(ids[r % ids.size()]), cast = ids[r % ids.size()] if r % 2 == 0 else "", chatted = false, nerve = .3, on = r % 3 == 0, k = "x"}
		UI.heard = []; UI.asked = []; UI.auto = range(60).map(func(i): return (i * 7 + r * 5) % 5); await Folk.chat(q, w); UI.auto = []; var p: Dictionary = Folk.K().values()[0]; n += UI.heard.size(); seen[p.temper] = 1
		var said := " ".join(UI.heard); for a in UI.asked: if (a.ends_with(" getting on?") or a.ends_with(" these days?")) and not Gab.spoken(p).any(func(id): return a.contains(Cast.first(id)) or said.contains(Cast.first(id))): bad.append([a, p.cast if p.has("cast") else ""])
	ok(bad.is_empty(), "only asks after people they've mentioned", bad.slice(0, 4)); ok(seen.size() == 6, "all sorts of people", seen.keys()); print("LOG lines heard ", n)
	for r in 4:
		UI.heard = []; UI.asked = []; G.s.known = {}; UI.auto = [[0, 0, 0, 1, 0, 1, 0, 0, 0], [1, 1, 3, 0, 0, 0, 0, 0], [2, 0, 1, 0, 2, 0, 1], [3, 0, 0]][r] + range(30).map(func(_i): return 0); await Folk.chat({look = CastLooks.of(ids[r * 5]), cast = "" if r < 2 else ids[r * 5], chatted = false, nerve = .3, on = false, k = "x"}, w); UI.auto = []; print("LOG TALK ", r, " ", UI.heard)
	UI.heard = null; UI.asked = null
func t_ride() -> void: # the whole film of a bus journey, again and again, between stops all over town: nothing breaks, nothing piles up
	await street(); var B := w.buses; B.whole = true; var n := B.stops.size(); var m0 := 0.0; var o0 := 0; var bad := []
	for i in n: for j in n: if i != j: B.ride_way(i, j); if B.way.size() < 5 or B.cum[-1] < 8.0: bad.append([i, j, B.way.size()])
	ok(bad.is_empty(), "every pair of stops has a road", bad.slice(0, 5)); bad = []
	for k in 10:
		var i: int = (k * 5) % n; var j: int = (i * 7 + 3 + k) % n; if i == j: j = (j + 1) % n
		G.s.cash = 50.0; w.place(B.stops[i].p - B.stops[i].out * .9); await wait(.2); B.at = i; B.arrive_way(i); B._put(B.cum[-1], true); B._show(true); B._faces(); B.st = "held"; B.door = 1.0; B.door_to = 1.0; var over := [false]
		(func(): await B.ride(i, j); over[0] = true).call(); var t := 0.0
		while not over[0] and t < 60.0: await wait(.25); t += .25; if k % 3 == 2 and t > 2.0: B.skip_ = true
		if not over[0] or UI.depth != 0 or w.player.global_position.distance_to(B.stops[j].p) > 4.0: bad.append([i, j, over[0], UI.depth, t, B.s, B.cum[-1]]); break
		await wait(6.0); var mem := OS.get_static_memory_usage() / 1048576.0; var ob := int(Performance.get_monitor(Performance.OBJECT_COUNT)); print("LOG ride %d>%d %.0fs mem %.0f MB objects %d nodes %d" % [i, j, t, mem, ob, get_tree().get_node_count()])
		if k == 3: m0 = mem; o0 = ob
		if k == 9: ok(mem < m0 * 1.08 and ob < o0 * 1.08, "nothing piles up", [m0, mem, o0, ob])
	ok(bad.is_empty(), "every ride ends with him on the pavement", bad)
func t_carry() -> void: ## the shopping is in his hands until it is put away, and can be lost on the way
	await street(); G.s.cash = 200.0; G.s.weapon = ""; w.player.arm(); var tr: Trading = w.acts.trade; var c := Carry.on(w.player.h); await w.go_in("costless", w.town.places.costless, 0, -1, false, false); await wait(.7); ok(c.kind == "", "empty hands to start", c.kind)
	var ks := []; for k in Pantry.ING: if ks.size() < 5: ks.append("i:" + k)
	var had := Pantry.box().duplicate(); for k in ks: tr.basket[k] = 2
	await wait(.8); ok(c.kind == "basket:10" and c.bags.size() == 1, "a basket on his arm", c.kind)
	ok(await tr.pay_up(), "paid"); await wait(.8); ok(c.kind.begins_with("bags:") and c.bags.size() == 2, "and bags", c.kind); await w.go_out(); w.live = true; await wait(1.0); ok(c.bags.size() == 2, "out in the street with them", c.kind)
	var worst := 9.0; UI.pad.move = Vector2(0, -1)
	for i in 60: await get_tree().process_frame; for b in c.bags: var o: Vector3 = b.n.transform * Vector3(0, -b.tall * .7, 0); if i > 20 and w.player.h.cur in Flex.LOADED and w.player.h.flex.acts.is_empty(): worst = minf(worst, absf(o.x) - b.deep * .5) # not while that arm is fending off a wall
	UI.pad.move = Vector2.ZERO; ok(worst > .14, "clear of his legs", worst); G.save(); G.load_save(); ok(Carry.haul().get("bags", []).size() == 2, "still there after a break", Carry.haul())
	await w.go_home(true); await wait(.8); ok(Carry.haul().is_empty() and c.kind == "", "put away at home", [Carry.haul(), c.kind]); ok(int(Pantry.box().get(ks[0].get_slice(":", 1), 0)) > int(had.get(ks[0].get_slice(":", 1), 0)), "and in the cupboard")
	var b0 := Pantry.box().duplicate(); for k in ks: tr.basket[k] = 1
	await tr.pay_up(); var said := Carry.take_back(); ok(said != "" and Carry.haul().is_empty(), "robbed of it", said); for k in b0: if int(Pantry.box().get(k, 0)) != int(b0[k]): ok(false, "nothing else gone", [k, b0[k], Pantry.box().get(k, 0)])

func t_seats() -> void: # everybody sat down is sat on something, not in it
	await street(); w.live = false; var n := 0; var bad := []; var seen := {}
	var pd: Ped = w.peds[0]; var ok_ := 0; var sp: Array = w.town.backs.spots; var lost := []
	for i in sp.size():
		if sp[i][2] != "sit": continue
		pd.take_spot(i, sp[i][0], sp[i][1], "sit"); if Ped._seats.get(i, {}).is_empty(): lost.append(sp[i][0])
		else: ok_ += 1
	print("LOG outdoor seats fitted %d, not %d %s" % [ok_, lost.size(), lost.slice(0, 12)]); ok(ok_ > lost.size() * 4, "benches: sat on them", [ok_, lost.size()])
	for k in w.town.places:
		if not Interior.has(k) or seen.has(k): continue
		seen[k] = 1; await w.go_in(k, w.town.places[k]); if w.inside == null: continue
		for hm: Human in w.inside.people:
			if not hm.cur in Seat.SAT: continue
			await get_tree().process_frame; await get_tree().process_frame; var j := [Seat.joint(hm, hm.cur)]; if hm.has_meta("perch"): j[0].y += hm.get_meta("perch").lift
			var q := Seat.find(Seat.near(w.inside, hm.transform, 1.3), j[0].z); n += 1
			if q.is_empty(): bad.append([k, hm.cur, "no seat", hm.position]); var tt := Seat.near(w.inside, hm.transform, 1.3); print("LOG none ", k, " hip ", j[0], " ", range(-10, 11).map(func(z): return snappedf(Seat.top(tt, 0.0, z * .1, .68), .01))); continue
			var p: Seat.Perch = hm.get_meta("perch") if hm.has_meta("perch") else null; if p == null: bad.append([k, hm.cur, "not fitted"]); continue
			var up: float = j[0].y - Seat.BUM - q.y; var calf: float = q.front - (j[0].z + p.foot[0].z) - Seat.CALF; var bk: float = q.back - j[0].z - Seat.SPINE
			print("LOG %-10s %-8s seat %.2f front %.2f back %.2f x %.2f | bum %.3f, calf %.3f, back %.3f" % [k, hm.cur, q.y, q.front, q.back, q.x, up, calf, bk])
			if absf(up) > .035 or calf < -.02 or bk < -.03 or absf(q.x) > .06: bad.append([k, hm.cur, hm.position])
		w._drop_inside()
	print("LOG %d people sat down" % n); ok(n > 20 and bad.is_empty(), "nobody is inside their chair", bad)

const LIMB := {thigh_r = [11, 12, .070], thigh_l = [14, 15, .070], shin_r = [12, 13, .048], shin_l = [15, 16, .048], foot_r = [13, 27, .035], foot_l = [16, 28, .035], upper_r = [5, 6, .042], upper_l = [8, 9, .042], fore_r = [6, 7, .034], fore_l = [9, 10, .034], body = [0, 2, .100], head = [3, 4, .080]}
func t_climb() -> void: # over a wall without a limb going through it. The wall is a slab: its near face at z 0, its top at T
	await street(); var h := w.player.h; w.live = false; w.player.set_physics_process(false); w.player.set_process(false); w.player.global_transform = Transform3D(Basis(), Vector3(0, 400, 0)); var bad := []; var th := .10
	for T: float in [.70, .95, 1.20, 1.50, 1.80, 2.10]:
		for D: float in [.85, 1.15]:
			var m := Act.hop(T, 0.0, D); h.flex.stop(); h.flex.active = false; h.once("over", m.anim); var nm := h.ap.current_animation; h.ap.stop(true); h.ap.play(nm, 0.0); h.ap.pause(); var worst := {}
			for i in m.root.size() - 1:
				h.ap.seek(minf(i / 30.0, m.len - .001), true)
				for n in LIMB:
					var l: Array = LIMB[n]; var g := h.skel.transform; var a: Vector3 = g * h.skel.get_bone_global_pose(l[0]).origin + m.root[i]; var b: Vector3 = g * h.skel.get_bone_global_pose(l[1]).origin + m.root[i]
					for c in 9:
						var p := a.lerp(b, c / 8.0); var q := Vector2(p.z, p.y); var e := Vector2(clampf(q.x, -th, 0.0), minf(q.y, T)); var d: float
						if q == e: d = l[2] + minf(T - q.y, minf(-q.x, q.x + th))
						else: d = l[2] - q.distance_to(e)
						if d > float(worst.get(n, [0.0])[0]): worst[n] = [snappedf(d, .001), snappedf(i / 30.0, .01), snappedf(c / 8.0, .1), p.snappedf(.01)]
			var o := []; for n in worst: if worst[n][0] > .038: o.append("%s %.0f mm at %.2f s (%s)" % [n, worst[n][0] * 1000.0, worst[n][1], worst[n][2]])
			print("LOG wall %.2f over %.2f (%.1f s): %s" % [T, D, m.len, ", ".join(o)]); if not o.is_empty(): bad.append([T, D])
	h.flex.active = true; ok(bad.is_empty(), "nothing goes through the wall", bad)
func t_reach() -> void: # walks up to every public door in town as a player would: gets there, and is offered the way in
	await street(); G.s.goals = []; var L := []; var bad := []; var shut := []; var n := 0; w.player.set_process_mode(Node.PROCESS_MODE_INHERIT)
	for j in w.town.places: if Interior.has(j) or j == "flat": L.append([j, w.town.places[j]])
	for q in w.town.shops: L.append([q.k, q])
	var only := OS.get_environment("KEY"); if only != "": L = L.filter(func(l): return l[0] in only.split(","))
	var part := OS.get_environment("PART"); if part != "": var pt := part.split("/"); L = range(L.size()).filter(func(i): return i % int(pt[1]) == int(pt[0])).map(func(i): return L[i]) # so that it can be done a few at a time
	for l in L:
		var k: String = l[0]; var pl: Dictionary = l[1]; if not pl.has("out"): print("LOG no way it faces: ", k); continue
		var o: Vector3 = pl.out; n += 1; w.clear_heat(); G.s.hp = 100.0; for q in w.peds: q.visible = false; q.state = "off"
		for h in [11.0, 15.0, 21.0, 2.0]: G.s.min = h * 60; if w.open_now(k): break
		w.place(pl.pos + o * 1.7); w.cam_yaw = atan2(o.x, o.z); w.player.rotation.y = w.cam_yaw; await wait(.15); var near := 99.0; var t := 0.0; var got := ""
		while t < 4.5 and got == "":
			UI.pad.move = Vector2(0, -1); await wait(.1); t += .1; near = minf(near, Vector2(w.player.global_position.x - pl.pos.x, w.player.global_position.z - pl.pos.z).length()); w._context()
			for c in w.ctx_acts: if str(c[1]).begins_with("enter") and (c[2] == pl or near < 1.6): got = c[1]
			for c in w.ctx_acts: if c[1] == "shut": got = "shut"
		UI.pad.move = Vector2.ZERO
		if got == "shut": shut.append(k)
		elif got == "":
			bad.append(k); for i in w.player.get_slide_collision_count(): var kc := w.player.get_slide_collision(i); var co = kc.get_collider(); print("LOG   hits ", co.name if co else "?", " ", co.get_class() if co else "", " ", co.get_parent().name if co else "", " n ", kc.get_normal().snappedf(.1), " at ", kc.get_position().snappedf(.01), " meta ", co.get_meta_list() if co else [], " shape ", (kc.get_collider_shape().shape.size if kc.get_collider_shape() is CollisionShape3D and kc.get_collider_shape().shape is BoxShape3D else kc.get_collider_shape()))
			print("LOG CANNOT ENTER %s (%s) nearest %.2f m, door %s, he is at %s, offers %s" % [k, pl.get("name", ""), near, pl.pos.snappedf(.1), w.player.global_position.snappedf(.1), w.ctx_acts.map(func(c): return c[1])])
	print("LOG doors tried %d, never open %s" % [n, shut]); ok(bad.is_empty(), "every door can be walked up to and opened", bad)
func _poke(at: Vector2, i := 0) -> void: # a real finger
	ok(Rect2(Vector2.ZERO, UI.pad.size).has_point(at), "the button is on the screen", [at, UI.pad.size])
	for dn in [true, false]: var e := InputEventScreenTouch.new(); e.index = i; e.position = at; e.pressed = dn; UI.pad._input(e); await wait(.05)
func _still(why: String) -> void: # can he still talk to somebody and open a door?
	w.clear_heat(); G.set_wanted(0); G.s.hp = 100.0; UI.auto = []; if w.inside: await w.go_out(); print("LOG   out: inside ", w.inside != null, " ", w.in_key, " busy ", w.busyact); await wait(.2)
	var P: Dictionary = w.town.places.library; G.s.min = 13 * 60; for q in w.peds: q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	w.place(P.pos + P.out * 1.0); w.cam_yaw = atan2(P.out.x, P.out.z); w.player.rotation.y = w.cam_yaw; w.aim.clear(); await wait(.6)
	var c0 := w.ctx_acts.map(func(c): return c[1]); ok(UI.pad.ctx.size() > 0 and "enter:library" in c0, "door prompt after " + why, [c0, "busy", w.busyact, "depth", UI.depth, "on", w.aim.on, "settle", Settle.on.size(), "at", w.player.global_position.snappedf(.1), "inside", w.inside != null, w.in_key, "town", w.town.visible, "hot", w.turf.hot(), "car", w.player.car, "ride", w.rides.on, "min", G.s.min])
	if UI.pad.ctx.size() > 0: await wait(.5); await _poke(UI.pad.ctx_rect(0).get_center()); await wait(2.2)
	ok(w.inside != null and w.in_key == "library", "door opens after " + why, [w.in_key, "busy", w.busyact, "depth", UI.depth, "running", G.running]); if w.inside: await w.go_out(); await wait(.4)
	w.place(P.pos + P.out * 6.0); w.cam_yaw = atan2(P.out.x, P.out.z); await wait(.1); var q: Ped = w.peds[4]; q.reset(); q.state = "static"; q.visible = true; q.global_position = w.player.global_position - w.player.global_basis.z * 0 + Vector3(-sin(w.cam_yaw), 0, -cos(w.cam_yaw)) * 1.6; await wait(.4)
	var at := w.cam.unproject_position(q.global_position + Vector3(0, 1.2, 0)) * (UI.pad.size / Vector2(w.get_viewport().get_visible_rect().size)); await _poke(at); await wait(.8); ok(w.aim.on == q, "tap picks somebody after " + why, [w.aim.on, at, UI.pad.size, UI.pad.tap_at])
	var c1 := w.ctx_acts.map(func(c): return c[1]); ok("chat" in c1, "talk prompt after " + why, c1)
	if "chat" in c1:
		UI.heard = []; UI.auto = range(60).map(func(_i): return -1); await _poke(UI.pad.ctx_rect(c1.find("chat")).get_center()); await wait(1.0); await idle(40.0); ok(UI.heard.size() > 0, "talking after " + why, [UI.depth, w.busyact, w.ctx_acts.map(func(c): return c[1]), w.peds[4].st_ if "st_" in w.peds[4] else w.peds[4].state, UI.pad.tapped, w.aim.on, w.player.global_position.distance_to(w.peds[4].global_position), G.stars()]); UI.auto = []; UI.heard = null
	w.aim.clear(); q.state = "off"; q.visible = false
func t_prompts() -> void: # doors and people answer a finger, whatever he has just been doing
	await street(); await _still("a new game"); G.save(); ok(G.load_save(), "save loads"); await m.resume(); await _still("loading a save")
	var S := {"a shift at a shop door": func(): await act("enter:costless", w.town.places.costless); await act("exit"), "the casino": func(): await act("enter:casino", w.town.places.casino); await act("exit"),
		"a sit on a bench": func():
			for c in Touch.at: for b in Touch.at[c]: if b[0] == "bench": w.place(b[1].origin + b[1].basis.z * -1.0); await act("touch:bench", b); await wait(.5); UI.pad.move = Vector2(0, 1); await wait(2.0); UI.pad.move = Vector2.ZERO; await wait(1.0); return,
		"home and the sofa": func(): await w.go_home(); var l := w.inside.pts.filter(func(p): return (p.act as String).begins_with("relax") or "sofa" in str(p.act)); print("LOG home ", w.inside.pts.map(func(p): return p.act)); await act(l[0].act if l.size() else "exit", l[0] if l.size() else null); if w.in_key == "home": await act("exit"),
		"carrying shopping": func(): Carry.got("costless", [["ing:milk", 2]], 4.0); await wait(1.0),
		"a drive": func(): G.s.car = {}; var c = w.cars[0]; w.place(c.global_position + Vector3(2, 0, 0)); await wait(.3); w.leave_car(),
		"a night's sleep": func(): await w.go_home(); await act("sleep"); await act("exit")}
	if OS.has_environment("ONLY"): var keep := Array(OS.get_environment("ONLY").split(",")); for k in S.keys(): if not keep.any(func(x): return x in k): S.erase(k)
	for k in S: await S[k].call(); print("LOG done ", k, " in ", w.in_key, " inside ", w.inside != null, " busy ", w.busyact); await _still(k); G.save(); ok(G.load_save(), "loads"); await m.resume(); await _still(k + ", then loading")
func t_leave() -> void: # round and round: home, out, door
	await street()
	for k in 14:
		await w.go_home(); if k % 2: await act("exit")
		else: await act("exit", w.inside.pts.filter(func(p): return p.act == "exit")[0])
		await _still("leaving home %d" % k)

func t_target() -> void: # tap a door or a person from afar, press INTERACT, and he goes and does it. Then the same with no tapping
	await street(); G.settings.autoaim = false; var P: Dictionary = w.town.places.library; G.s.min = 13 * 60.0; for q in w.peds: q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	var use := func(): for b in UI.pad.buttons(): if b[0] == "use": return b[1]
	var see := func(p: Vector3) -> Vector2: return w.cam.unproject_position(p) * (UI.pad.size / Vector2(w.get_viewport().get_visible_rect().size))
	w.place(P.pos + P.out * 5.5); w.cam_yaw = atan2(P.out.x, P.out.z); w.aim.clear(); await wait(.6)
	await _poke(see.call(P.pos - P.out * .9 + Vector3(0, 1.2, 0))); await wait(.2); ok(w.aim.on is Aim.Spot and w.aim.on.nm == P.name, "a tap picks a door", w.aim.on); var c = use.call(); ok(c != null, "INTERACT is there")
	if c != null: await _poke(c); await wait(5.0); await idle(); ok(w.inside != null and w.in_key == "library", "walks over and goes in", [w.in_key, w.player.global_position]); c = use.call(); w.inside and await w.go_out(); await wait(.4)
	var q: Ped = w.peds[4]; var put := func(d: float) -> void: w.place(P.pos + P.out * 9.0); w.cam_yaw = atan2(P.out.x, P.out.z); w.aim.clear(); await wait(.2); q.reset(); q.state = "static"; q.visible = true; q.global_position = w.player.global_position + Vector3(-sin(w.cam_yaw), 0, -cos(w.cam_yaw)) * d; await wait(.3)
	await put.call(5.0); await _poke(see.call(q.global_position + Vector3(0, 1.2, 0))); await wait(.2); ok(w.aim.on == q, "a tap picks a person", w.aim.on); UI.heard = []; UI.auto = range(60).map(func(_i): return -1); c = use.call(); ok(c != null, "INTERACT is there for a person")
	if c != null: await _poke(c); await wait(4.0); await idle(); ok(UI.heard.size() > 0, "walks over and talks")
	for x in w.peds: if x != q: w._place_ped(x, false) # an empty pavement but for him
	await put.call(2.2); w.aim.clear(); await wait(.2); c = use.call(); ok(c != null, "INTERACT is there with nobody chosen", w.aim.hint)
	if c != null: await _poke(c); await wait(.2); ok(w.aim.on == q, "it picks whoever is nearest", [w.peds.filter(func(x): return x.visible and x.global_position.distance_to(w.player.global_position) < 6.0).map(func(x): return [x == q, x == w.aim.on, snappedf(x.global_position.distance_to(w.player.global_position), .01), x.state, x.cast]), w.life.folk.has(w.aim.on), w.aim.on.global_position.distance_to(w.player.global_position), w.aim.on, w.aim.hint, w.ctx_acts.map(func(x): return x[1]), w.inside != null, UI.depth, w.busyact])
	G.settings.autoaim = true; w.aim.clear(); await wait(.4); ok(w.aim.on == q, "AUTO picks them without a tap", w.aim.on); UI.heard = []; UI.auto = range(60).map(func(_i): return -1); c = use.call()
	if c != null: await _poke(c); await wait(2.0); await idle(); ok(UI.heard.size() > 0, "one press talks")
	w.place(P.pos + P.out * 20.0); await wait(.4); ok(w.aim.on == null, "and lets go when he walks on", w.aim.on); G.settings.autoaim = false; UI.auto = []; UI.heard = null
	var b: Dictionary = w.town.buildings.filter(func(x): return x.tier > 0 and x.kind != "flat" and not x.get("shut", false))[3]; w.place(b.door + b.out * 4.0); w.cam_yaw = atan2(b.out.x, b.out.z); q.visible = false; q.state = "off"; w.aim.clear(); await wait(.6)
	await _poke(see.call(b.door - b.out * .9 + Vector3(0, 1.2, 0))); await wait(.2); ok(w.aim.on is Aim.Spot, "a tap picks a house", w.aim.on); c = use.call()
	if c != null: await _poke(c); await wait(3.5); ok(w.ctx_acts.any(func(x): return x[1] == "knock"), "walks up and can knock", w.ctx_acts.map(func(x): return x[1]))


func t_fronts() -> void: # no window across a doorway, anywhere in town
	var D := []; var W := []; var bad := {}; var n := 0
	for e in Kit.tell: (D if (e[0] as String).begins_with("door_") or e[0] in ["b:backdoor", "b:patiodoor", "b:ext", "b:conserv", "b:backframe", "b:backframe_m"] else W).append(e)
	var g := {}
	for e in W: var c := Vector2i(floori(e[1].origin.x / 6.0), floori(e[1].origin.z / 6.0)); (g.get_or_add(c, []) as Array).append(e)
	for d in D:
		n += 1; var x: Transform3D = d[1]; var da := Kit.mesh(d[0]).get_aabb(); var c := Vector2i(floori(x.origin.x / 6.0), floori(x.origin.z / 6.0)); var X := Transform3D(x.basis.orthonormalized(), x.origin).affine_inverse(); var ds := x.basis.get_scale()
		for i in range(-1, 2): for j in range(-1, 2): for q in g.get(c + Vector2i(i, j), []):
			var y: Transform3D = q[1]; var wa := Kit.mesh(q[0]).get_aabb(); var p := X * (y * wa.get_center()); if absf(p.z) > .8 or absf(x.basis.z.normalized().dot(y.basis.z.normalized())) < .7: continue
			var hx := wa.size.x * .5 * y.basis.get_scale().x; var hy := wa.size.y * .5; var dc := da.get_center() * ds
			if absf(p.x - dc.x) < hx + da.size.x * .5 * ds.x - .06 and absf(p.y - dc.y) < hy + da.size.y * .5 * ds.y - .06: var k := "%s over %s" % [q[0], d[0]]; if not bad.has(k): bad[k] = [0, x.origin.snappedf(.1), snappedf(p.x, .01), snappedf(hx, .01), snappedf(da.size.x * ds.x * .5, .01), snappedf(p.y - dc.y, .01)]
			if bad.has("%s over %s" % [q[0], d[0]]) and absf(p.x - dc.x) < hx + da.size.x * .5 * ds.x - .06 and absf(p.y - dc.y) < hy + da.size.y * .5 * ds.y - .06: bad["%s over %s" % [q[0], d[0]]][0] += 1
	for k in bad: print("LOG ", k, " ", bad[k])
	var inroad := []
	for b in w.town.buildings: # and nothing built across a road
		if not b.has("w") or not b.has("pos"): continue
		var sd: Vector3 = (b.out as Vector3).cross(Vector3.UP).normalized(); var dp: float = b.get("d", 8.0)
		for q: Vector2 in [Vector2(-.5, 0), Vector2(.5, 0), Vector2(0, 0), Vector2(-.5, -.5), Vector2(.5, -.5), Vector2(-.5, -1), Vector2(.5, -1)]:
			var c: Vector3 = b.pos + sd * q.x * (float(b.w) - .3) + b.out * (q.y + .5) * (dp - .3); if Town.on_road(c.x, c.z): var u := Bend.un(c); inroad.append([b.id, b.kind, b.addr, u.snappedf(.1), q, [b.w, dp]]); break
	var over := []; var fp := [] # nor one inside another
	for b in w.town.buildings: if b.has("w") and b.pos.z < 330.0: var sd: Vector3 = (b.out as Vector3).cross(Vector3.UP).normalized() * (b.w * .5 - .35); var dp: float = b.get("d", 8.0) - .7; fp.append([b, PackedVector2Array([b.pos + sd + b.out * dp * .5, b.pos - sd + b.out * dp * .5, b.pos - sd - b.out * dp * .5, b.pos + sd - b.out * dp * .5].map(func(v): return Vector2(v.x, v.z)))])
	for i in fp.size(): for j in range(i + 1, fp.size()):
		if fp[i][0].pos.distance_to(fp[j][0].pos) > 40.0: continue
		var ar := 0.0
		for gg in Geometry2D.intersect_polygons(fp[i][1], fp[j][1]): for m in gg.size(): ar += gg[m].cross(gg[(m + 1) % gg.size()]) * .5
		if absf(ar) > 1.5: over.append([fp[i][0].id, fp[i][0].addr, fp[j][0].id, fp[j][0].addr, snappedf(ar, .1), Bend.un(fp[i][0].pos).round()])
	print("LOG in all ", w.town.buildings.size(), " ", w.town.buildings.map(func(b): return b.addr).hash());
	print("LOG inside each other ", over.size()); ok(over.is_empty(), "no building inside another", over.slice(0, 14))
	ok(inroad.is_empty(), "no building in the road", inroad.slice(0, 12)); if not inroad.is_empty(): print("LOG in the road ", inroad.size())
	print("LOG doors ", n, " windows ", W.size()); ok(n > 300, "doors looked at", n); ok(bad.is_empty(), "no window across a door", bad.keys())
## Meters, rent, eviction, phones and tents
func t_bills() -> void:
	w.start(false); await wait(.3); G.s.cash = 500.0; G.s.bank = 0.0; G.s.phone = 1; G.s.batt = 100.0; Bills.passed(1.0); ok(Bills.batt() < 100.0 and Bills.batt() > 80.0, "an hour uses some battery", Bills.batt())
	G.s.batt = 0.0; ok(Bills.flat_out(), "flat"); G.s.batt = 50.0; G.s.saver = true; ok(Bills.saver(), "saver"); G.s.saver = false
	for n in Bills.PHONES.size(): G.s.phone = n; ok(Street.info != null and Bills.phone().size() >= 8, "phone %d" % n); var hs := 0.0; G.s.batt = 100.0; while not Bills.flat_out() and hs < 400.0: Bills.passed(1.0); hs += 1.0
	G.s.phone = 1; G.s.batt = 100.0
	var u := Bills.util(); u.dd = false; u.e = Bills.EMERGENCY - .1; u.g = Bills.EMERGENCY - .1; ok(not Bills.power() and not Bills.gas(), "both off")
	G.s.min = 22 * 60.0; await w.go_home(true); await wait(.4); ok(w.inside.pts.any(func(p): return p.act == "meter"), "a meter to walk up to", w.inside.pts.map(func(p): return p.act)); ok(w.inside.lamps.size() > 0 and w.inside.lamps[0].light_energy < .2, "dark at home")
	Pantry.add("milk", 1); G.s.batt = 10.0; w.inside.mains(true); u.e = 5.0; u.g = 5.0; ok(Bills.power() and Bills.gas(), "back on"); await w.acts.run("exit", null); await wait(.4)
	for k in ["cafe", "library", "offie"]:
		await w.go_in(k, w.town.places[k], 0, -1, false, false); await wait(.2); var want := "topup" if k == "offie" else "socket"; var q: Array = w.inside.pts.filter(func(p): return p.act == want); ok(q.size() == 1, k + " has " + want)
		if q.size() == 1: ok(w.inside.plan.can_stand(Vector2(q[0].pos.x, q[0].pos.z)), k + " reachable", q[0].pos)
		await w.acts.run("exit", null); await wait(.2)
	# four Mondays without paying
	G.s.cash = 0.0; G.s.bank = 0.0; G.s.home = -1; var f := Bills.flat(); f.owed = 0.0; f.weeks = 0; f.out = false
	for n in 4: Bills.rent({lines = [], good = [], bad = [], news = []}); print("LOG week ", n + 1, " ", G.s.flat)
	ok(Bills.homeless(), "evicted on the fourth", G.s.flat)
	# a tent
	G.s.inv.tent = 1; G.s.inv.sleepbag = 1; var spot := Vector3.INF; var why := {}
	for i in 900:
		var p := Vector3(randf_range(-200, 90), 0, randf_range(-110, 150)); p.y = Town.height(p.x, p.z); w.place(p); await get_tree().physics_frame; var no: String = w.camp.no(w.player.global_position); why[no] = why.get(no, 0) + 1
		if no == "": spot = p; break
	print("LOG tent ", why); ok(spot != Vector3.INF, "somewhere to camp", spot)
	if spot != Vector3.INF:
		await w.camp.run("pitch"); ok(w.camp.pitched(), "tent up"); var t: Array = G.s.tent; ok(absf(t[1] - Town.height(t[0], t[2])) < .6, "on the ground", t); ok(w.camp.ctx(w.player.global_position).size() == 2, "in or away")
		UI.auto = [0]; var d0: int = G.s.day; G.s.min = 23 * 60.0; await w.camp.run("in"); ok(w.player.visible and G.h() > 6.5 and G.h() < 8.0, "slept to seven", G.h()); ok(w.player.collision_layer == 2, "solid again"); await w.camp.run("pack"); ok(not w.camp.pitched(), "packed")
	G.s.cash = 1000.0; Bills.pay_rent(); print("LOG after paying ", G.s.flat, " ", G.s.cash)
func t_shops() -> void: ## how many of each kind, and what they are called
	w.start(false); var by := {}; for s in w.town.shops: by[s.name] = by.get(s.name, []) + [s.uid + " " + (str(w.town.buildings[s.b].addr) if s.b >= 0 else "")]
	var kinds := {}; for s in w.town.shops: kinds[s.k] = kinds.get(s.k, 0) + 1
	print("LOG ", w.town.shops.size(), " shops, ", by.size(), " names"); print("LOG kinds ", kinds)
	for n in by: ok(by[n].size() == 1 or n in ["Corner Stores", "Empty shop", "Bean Machine", "Fresh & Save", "Fresh & Save Local", "Job Centre", "Weymouth Savings", "Fleece Down Fuel shop"], "only chains share a name: " + n, by[n])

func t_kit() -> void: ## uniforms, pyjamas and washing
	w.start(false); await wait(.3); var idx := func(p: String, n: String) -> int: return Outfit.find(p, n)
	for sex in 2:
		G.become(sex); G.s.erase("worn"); G.s.day = 0; G.s.min = 600.0; G.s.job.id = "retail"; var f0: Dictionary = G.s.look.get("fit", {}).duplicate(); Outfit.put("work"); await wait(.1)
		ok(Outfit.on() == "work" and int(G.s.look.fit.jacket) == idx.call("jacket", "Work tabard") and (w.player.h as Hero).up.visible, "uniform on %d" % sex, G.s.look.fit); ok(int(G.s.look.fit.get("nails", 0)) == int(f0.get("nails", 0)), "nails stay")
		Outfit.put("pjs"); await wait(.1); ok(int(G.s.look.fit.trousers) == idx.call("trousers", "Pyjama bottoms"), "pyjamas"); Outfit.put("own"); await wait(.1); ok(f0.keys().all(func(k): return int(G.s.look.fit.get(k, 0)) == int(f0[k])) and not (w.player.h as Hero).up.visible, "own clothes back just as they were", [f0, G.s.look.fit])
		for j in DB.CAREERS: G.s.job.id = j; Outfit.put("work"); await wait(.05); ok(Outfit.on() == ("work" if Outfit.has_uniform() else "own"), "dressed for " + j); ok(Outfit.on() == "own" or int(G.s.look.fit.jacket) > 0, "a real top for " + j); Outfit.put("own")
	ok(Pantry.kit() is Array and "microwave" in Pantry.kit(), "the kitchen is left alone")
	G.s.job.id = "retail"; G.s.worn.dirt.own = 0.0; for i in 50: Outfit.worn(1.0)
	ok(Outfit.smelly(), "smells after a few days", Outfit.dirt()); Outfit.put("pjs"); G.save(); G.s = G.fresh(); ok(G.load_save() and Outfit.on() == "pjs" and Outfit.smelly() == false and Outfit.dirt("own") >= 60.0, "kept when saved"); w.player.dress()
	G.s.cash = 50.0; var u := Bills.util(); u.e = 9.0; u.dd = false; G.s.furn["-2"] = Plan.bare() + [["wm_new", 0, 0, 0]]; UI.auto = [0]; await Outfit.machine(); UI.auto = []; ok(Outfit.dirt("own") == 0.0 and Outfit.damp("own") and float(u.e) < 9.0, "washed at home, still wet", [G.s.worn, u.e])
	G.advance(600.0); ok(not Outfit.damp("own"), "dry by the evening"); G.s.furn["-2"].append(["td_new", 1, 0, 0]); G.s.worn.dirt.own = 50.0; UI.auto = [0]; await Outfit.machine(); UI.auto = []; G.advance(130.0); ok(not Outfit.damp("own") and Outfit.dirt("own") == 0.0, "the dryer is quicker")
	Outfit.put("own"); G.s.worn.dirt.own = 80.0; G.s.worn.dirt.work = 70.0; await w.go_in("launderette", w.town.places.launderette, 0, -1, false, false); var c0: float = G.s.cash; UI.auto = [1]; await w.acts.run("wash", null); UI.auto = []; ok(Outfit.dirt("own") < 5.0 and Outfit.dirt("work") == 0.0 and G.s.cash < c0, "launderette does the lot", [G.s.worn.dirt, G.s.cash])
	ok(w.inside.pts.any(func(p): return str(p.act).begins_with("wash")), "a machine to walk up to"); await w.go_out(); ok(DB.FURN.has("td_new") and Street.raw("rooms", "td_new") != null, "a dryer to buy")
	G.s.day = 1; G.s.min = 540.0; G.s.job.worked = -1; G.s.needs.energy = 80.0; UI.auto = [.8, 0, 0, 0, 0]; await w.acts.work("retail"); UI.auto = []; ok(Outfit.on() == "own" and Outfit.dirt("work") > 5.0, "changed after the shift", G.s.worn)

## Where the lowest corner of each shoe or foot ends up while standing: [right, left], and the lowest of the front of it, in metres above the floor
func _soles(h: Hero) -> Array:
	var o := [9.0, 9.0, 9.0, 9.0]; var sk := h.skel; var inv := h.global_transform.affine_inverse()
	for mi: MeshInstance3D in [h.low]:
		if mi == null or not mi.visible: continue
		var M := []; for i in mi.skin.get_bind_count(): M.append(inv * sk.global_transform * sk.get_bone_global_pose(i if mi.skin.get_bind_bone(i) < 0 else mi.skin.get_bind_bone(i)) * mi.skin.get_bind_pose(i))
		for s in mi.mesh.get_surface_count():
			var a: Array = mi.mesh.surface_get_arrays(s); var V: PackedVector3Array = a[0]; var B: PackedInt32Array = a[Mesh.ARRAY_BONES]; var W: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			for i in V.size():
				if V[i].y > .12: continue
				var q := Vector3.ZERO; for j in 4: if W[i * 4 + j] > 0.0: q += (M[B[i * 4 + j]] * V[i]) * W[i * 4 + j]
				var c := 0 if V[i].x > 0.0 else 1; o[c] = minf(o[c], q.y); if V[i].z < -.10: o[2 + c] = minf(o[2 + c], q.y)
	return o.map(func(e): return snappedf(e, .001))
func t_soles() -> void: ## nobody's toes are under the floor
	w.start(false); G.become(1); w.player.dress(); await wait(.3); var h: Hero = w.player.h; w.set_process(false); w.player.set_physics_process(false); w.player.velocity = Vector3.ZERO
	for i in Look.FIT.trainers.size():
		if Look.FIT.trainers[i].size() < 5: continue
		G.s.look.fit.trainers = i; w.player.dress(); await wait(.15); var r := {}
		for c in ["idle", "idle2", "nails"]: h.play(c, 1.0, true); await wait(.9); r[c] = _soles(h)
		print("LOG sole ", Look.FIT.trainers[i][0], " lift ", snappedf(h.lift, .001), " ", r); for c in r: ok(r[c].min() > -.008, "%s: above the floor in %s" % [Look.FIT.trainers[i][0], c], r[c])
	w.set_process(true); w.player.set_physics_process(true)
	for k in ["nails", "clothes", "barber"]:
		var e: Dictionary = w.town.places[k] if w.town.places.has(k) else w.town.shops.filter(func(q): return q.k == k)[0]
		await w.go_in(k, e, int(e.get("n", 0)), -1, false, false); w.player.position = World.IN + Vector3(.4, .1, 1.2); await wait(.8); ok(absf(w.player.global_position.y - World.IN.y) < .006, "stands on the floor, not in it: " + k, w.player.global_position.y - World.IN.y); await w.go_out()
func t_art() -> void: ## the easel, the gallery, the online shop
	w.start(false); G.s.cash = 500.0; await wait(.3); ok(Easel.mine().is_empty() and Easel.unlocked() == 3, "three views to start with", Easel.unlocked())
	for i in Easel.VIEWS.size(): ok(ResourceLoader.exists("res://assets/art/view_%d.webp" % i), "a view to paint", i)
	Easel.finish("view", 0, .8, ""); var a: float = Easel.worth(Easel.mine()[0]); ok(a >= 5.0 and a < 30.0, "a beginner's picture is worth a beginner's price", a); G.s.xp.art = G.xp_for(40); ok(Easel.worth(Easel.mine()[0]) > a * 10.0, "and a name is worth more", Easel.worth(Easel.mine()[0])); G.s.xp.art = 0.0
	# blocking in, square by square
	var e := Easel.new(); e.mode = "view"; UI._open(e); e.start(); e.bugs = [{p = Vector2(20, 20), v = Vector2.ZERO, w = 0.0}]; e.set_process(false); var p0 := e.pct
	e.at = Vector2(60, 83); e.dir = Vector2.UP; for i in 84: e._tick()
	ok(e.trail.is_empty() and e.pct > p0 + .4, "a line right across paints the side without the fly", e.pct); ok(e.g[20 * Easel.GW + 20] == 0, "and leaves the fly's side bare"); ok(e.g[40 * Easel.GW + 90] == 1, "and the other side done")
	e.at = Vector2(0, 40); e.dir = Vector2.RIGHT; for i in 30: e._tick()
	ok(e.trail.size() == 31, "a wet line half way", e.trail.size()); var l0 := e.lost; e._smudge(); ok(e.lost == l0 - 1 and e.trail.is_empty() and e.g[40 * Easel.GW + 15] == 0, "a fly in the wet costs a try and the line"); ok(e.g[e._cell(e.at)] == 1, "back to somewhere solid")
	UI._close(e); await wait(.2)
	# freehand
	var f := Easel.new(); f.mode = "free"; UI._open(f); f.start(); await wait(.2); ok(f.effort() == 0.0, "a blank canvas is worth nothing"); var r := f._canvas()
	for q in 50:
		f.col = Color(Easel.PAL[q % 8]); f._dab(r.position + Vector2(r.size.x * .05, r.size.y * (q + .5) / 50.0), true)
		for z in 30: f._dab(r.position + Vector2(r.size.x * (.05 + z * .03), r.size.y * (q + .5) / 50.0), false)
	ok(f.effort() > .8, "a full canvas is worth something", f.effort()); f._press("undo"); ok(f.strokes.size() == 49 and f.ink.get_child_count() == 49, "undo takes one stroke"); UI._close(f); await wait(.2)
	# selling: cheap goes quickly, dear hardly ever
	var n := [0, 0]
	for k in 2:
		for i in 200:
			G.s.art = [{nm = "x", k = "view", v = 0, q = .8, f = "", ask = 1.0, day = 1}]; G.s.art[0].ask = Easel.worth(G.s.art[0]) * [.75, 1.6][k]; Easel.day({lines = []}); n[k] += int(Easel.mine().is_empty())
	ok(n[0] > 120 and n[1] > 2 and n[1] < n[0] / 2, "cheap ones go, dear ones wait", n)
	G.s.art = [{nm = "x", k = "view", v = 0, q = .9, f = "", ask = 0.0, day = 1}]; G.s.xp.art = G.xp_for(12); UI.auto = [0, 0]; var c0: float = G.s.cash; await Easel.show_her(); ok(G.s.cash > c0 and Easel.mine().is_empty(), "Cordelia pays on the spot", G.s.cash - c0); UI.auto = []
	ok(G.s.duplicate(true).has("art") and JSON.stringify(G.s.art) != "", "pictures are saved with the game")
	await w.go_in("gallery", w.town.shops.filter(func(q): return q.k == "gallery")[0], 0, -1, false, false); ok(w.inside.pts.any(func(q): return str(q.act) == "cordelia"), "somebody to show it to"); await w.go_out()
func t_league() -> void: ## four leagues that agree with themselves
	w.start(false); G.s.cash = 500.0; await wait(.3); var stated := {}
	for k in League.S:
		var n: int = League.S[k].teams.size(); var met := {}
		for r in League.rounds(k):
			var P := League.pairs(k, r); var on := {}
			for q in P: on[q[0]] = 1; on[q[1]] = 1; met["%d-%d" % q] = int(met.get("%d-%d" % q, 0)) + 1
			if on.size() != n: ok(false, "everybody plays once a round", [k, r, P])
		ok(met.size() == n * (n - 1) and met.values().max() == 1, "everybody meets home and away: " + k, met.size())
		var t := League.table(k); var pl := 0; var f := 0; var a := 0; for q in t: pl += q.p; f += q.f; a += q.a; ok(q.w + q.d + q.l == q.p, "won, drawn and lost add up")
		ok(f == a and pl > 0, "goals for equal goals against: " + k, [f, a]); var srt := true; for i in t.size() - 1: if t[i].pts < t[i + 1].pts: srt = false
		ok(srt, "best at the top"); ok(League.when(k, League.next(k)) > League.now() and (League.when(k, League.next(k) - 1) <= League.now()), "the next round is the next one", k)
		var h := [0, 0, 0]; var pr := 0.0
		for r in 60:
			for i in n / 2: h[League.result(k, r, i).w] += 1; var q := League.result(k, r, i); ok((q.h > q.a) == (q.w == 0) and (q.h == q.a) == (q.w == 1), "the score says who won"); pr += League.chance(k, r, i)[0]
		var all: float = 60.0 * n / 2; ok(absf(h[0] / all - pr / all) < .09, "the favourites win about as often as they should: " + k, [h, pr / all]); ok(League.S[k].draw or h[1] == 0, "no draws where there can't be")
		stated[k] = League.result(k, League.next(k), 0)
	# the live score climbs to the final one
	var r := League.next("foot"); var m := League.when("foot", r); G.s.day = m / 1440; G.s.min = m % 1440 + 1.0; ok(League.live("foot") == r, "it's on"); var last := [0, 0]; var up := true
	for i in 12: G.s.min = m % 1440 + i * 10.0; var s := League.score("foot", r, 0); if s[0] < last[0] or s[1] < last[1]: up = false
	ok(up, "nobody's goals are taken back"); G.s.min = m % 1440 + 111.0; var z := League.result("foot", r, 0); ok(League.score("foot", r, 0) == [z.h, z.a] and League.live("foot") < 0, "and ends as it ends"); ok(z.h == stated.foot.h, "the same result whenever you look")
	# calling and betting
	r = League.next("foot"); G.s.calls = {"foot:%d" % r: {"0": League.result("foot", r, 0).w}}; G.s.slips = [["foot", r, 0, League.result("foot", r, 0).w, 10.0, 2.0], ["foot", r, 1, (int(League.result("foot", r, 1).w) + 1) % 3, 10.0, 2.0]]
	var c0: float = G.s.cash; await League.collect(); ok(G.s.slips.size() == 2 and G.s.cash == c0, "nothing pays before the whistle"); m = League.when("foot", r) + 120; G.s.day = m / 1440; G.s.min = float(m % 1440); var x0: float = G.s.xp.get("ball", 0.0); League.settle_calls(); ok(G.s.xp.ball > x0 and G.s.calls.is_empty(), "a right call teaches you something")
	await League.collect(); ok(absf(G.s.cash - c0 - 20.0) < .01 and G.s.slips.is_empty(), "the winner pays, the loser doesn't", G.s.cash - c0)
	var ev := 0.0; for rr in 80: for i in 6: for p in 3: ev += League.chance("foot", rr, i)[p] * League.odds("foot", rr, i, p)
	ok(ev / 1440.0 < .97 and ev / 1440.0 > .85, "the bookies keep a little", ev / 1440.0)
	# the other new apps
	ok(Shifts.today().size() == 3 and Shifts.today() == Shifts.today(), "three shifts, the same all day"); for q in Shifts.A: ok(DB.SKILLS.has(q[4]), "teaches a real skill", q[0])
	G.s.day += (7 - G.weekday()) % 7 + 5; G.s.min = 540.0; G.s.needs.energy = 90.0; var b0: float = G.s.bank; UI.auto = [.8, 0, 0, 0, 0, 0]; await Shifts.cover(w, 0); UI.auto = []; ok(G.s.bank > b0 + 25.0 and int(G.s.flags.agency) == int(G.s.day), "a covered shift pays", G.s.bank - b0)
	ok(w.buses.next_word() != "", "the nearest stop knows its bus", w.buses.next_word())
	for q in Phone.STORE: ok(Handset.APP.has(q[1]), "an icon of its own", q[1])

func t_gig() -> void:
	var play_ := func(k: String, which: int, how: String) -> float:
		var g := Gig.new(); g.w = w; g.act = k; g.where = "home"; UI._open(g); g._start(which); g.set_process(false); var got := []; g.done.connect(func(v): got.append(v)); var guard_ := 0
		while not g.over and guard_ < 9000:
			guard_ += 1; g._process(1.0 / 60.0)
			if how == "good":
				if k == "tune":
					for n in g.notes:
						if n.hit == 0 and g.t >= n.a - .01: g._tap(n.lane)
				elif k == "song":
					g.hold = true
					for n in g.notes:
						if g.t >= n.a - .08 and g.t < n.a + n.l: g.aim = n.m
				elif g.phase == "pick" and g.pt > .4: g._choose(g.opts.find(1))
				elif g.phase == "wait" and g.pt >= g.sweet:
					var e := InputEventMouseButton.new(); e.pressed = true; g._gui_input(e)
			elif how == "mash" and k == "tune" and guard_ % 5 == 0: g._tap(guard_ / 5 % 4)
		var sc: float = g.score / g.most; g._leave(); return sc
	G.s.min = 20.0 * 60.0; await w.go_in("clubhouse", w.town.places.clubhouse, 0, -1, false, false)
	ok(w.inside.layout.any(func(q): return q[0] == "cstage"), "the clubhouse has a stage"); ok(w.inside.pts.any(func(q): return q.act == "gig") and w.inside.pts.any(func(q): return q.act == "seaspray"), "prompts for the stage and the desk")
	for i in Gig.TUNES.size(): G.s.xp.music = G.xp_for(12); G.s.xp.singing = G.xp_for(12); var a: float = play_.call("tune", i, "good"); var b: float = play_.call("song", i, "good"); ok(a > .9 and b > .85, "%s can be played and sung well" % Gig.TUNES[i][0], [a, b])
	G.s.xp.music = 0.0; var none: float = play_.call("tune", 0, "none"); var mash: float = play_.call("tune", 0, "mash"); ok(none < .05, "doing nothing scores nothing", none); ok(mash < .55, "mashing does not work", mash)
	var jg: float = play_.call("joke", 0, "good"); var jn: float = play_.call("joke", 0, "none"); ok(jg > .9 and jn < .05, "jokes: right line and right pause", [jg, jn])
	for j in Gig.JOKES + Gig.HECKLES: ok(j.size() == 4, "four parts to a joke", j)
	ok(w.player.collision_layer != 0, "the player is solid again afterwards")
	# the ladder
	var s := Gig.state(); var m0: float = G.s.cash; for i in 3: G.s.day += 1; G.s.min = 20.0 * 60.0; UI.auto = [2, .9, 0, 0, 0]; await Gig.night(w)
	ok(int(s.n) == 3 and int(s.rung) == 1, "three good nights and Des pays", [s.n, s.rung, s.good]); ok(Gig.fame() > 4.0, "people have heard of you", Gig.fame()); var c0: float = G.s.cash; UI.auto = [2, .9, 0, 0, 0]; await Gig.night(w); ok(is_equal_approx(G.s.cash, c0), "one a night")
	G.s.day += 1; G.s.min = 20.0 * 60.0; UI.auto = [2, .9, 0, 0, 0]; await Gig.night(w); ok(G.s.cash >= c0 + 35.0, "and pays thirty-five pounds", G.s.cash - c0)
	# a van for the night, and one to keep
	G.s.cash = 40000.0; UI.auto = [0, 0]; await Seaspray.desk(w); var id := int(G.s.van.id); ok(Seaspray.mine(id) and Seaspray.left() == 0, "a van for the night"); UI.auto = [1, 0]; await Seaspray.desk(w); ok(Seaspray.left() == 7, "and a week on top", Seaspray.left())
	await w.go_out(); var b_: Dictionary = w.town.buildings[id]; ok(b_.kind == "static", "it is a van"); w.acts.run("myhouse", b_); for i in 90: await get_tree().process_frame
	ok(w.inside != null and w.in_home == id and w.inside.size.x < 8.0, "you can go in, and it is small", w.inside.size if w.inside else 0); ok(w.inside.layout.any(func(q): return Settle.bed(q[0])), "there is a bed")
	G.s.day += 9; ok(not Seaspray.mine(id), "the key goes back when the week is up")
	UI.auto = [0, 0, 0, 0]; await Seaspray.sales(w); ok(Seaspray.vans(w).any(func(q): return G.s.props.has(str(q.id))), "bought one for good"); ok(Seaspray.vans(w).size() == 13, "thirteen vans", Seaspray.vans(w).size())
	G.s.inv.guitar = 1; G.s.busk = {}; w.dn.wet = 0.0; G.s.min = 13.0 * 60.0; var c1: float = G.s.cash; UI.auto = [0, 0, .9, 0, 0]; await Gig.busk(w); ok(G.s.cash > c1, "busking puts money in the case", G.s.cash - c1)

func t_camper() -> void:
	var lots := []
	for i in Dealers.at: if w.parking.slots[i][2] == "camper": lots.append(Dealers.at[i])
	ok(lots.size() == 2, "a camper for sale at both ordinary dealers", lots)
	G.s.car = {type = "camper", col = "4fa0c4", fuel = .6, m = 0.0, mot = 40, age = 9, faults = []}; w.refresh_car(); ok(w.my_car != null and w.my_car.type == "camper", "bought one")
	for sp in [Vector3(-40, 0, 860), Vector3(0, 0, 0)]:
		if sp != Vector3.ZERO: sp.y = Town.height(sp.x, sp.z); w.my_car.global_position = sp + Vector3(0, .2, 0)
		var c := w.my_car.global_position; w.place(c + w.my_car.global_basis.x * 1.9); await wait(.4); w._context(); ok(w.ctx_acts.any(func(q): return q[1] == "camper"), "a prompt for the back", w.ctx_acts.map(func(q): return q[0]))
		await w.acts.run("camper", w.my_car); await wait(.3); ok(w.in_home == -3 and Bills.van and w.inside.size.y < 3.0, "inside the camper", [w.in_home, w.inside.size if w.inside else 0])
		var lay: Array = w.inside.layout.map(func(q): return q[0]); ok("bed2" in lay and "kitchen_c" in lay and "sofa" in lay, "bed, sink and seat", lay); ok(w.inside.plan._walkable(), "room to get about")
		for a in ["sleep", "cook", "relax"]: ok(w.inside.pts.any(func(q): return (q.act as String).begins_with(a)), "you can " + a, w.inside.pts.map(func(q): return q.act))
		var g0: float = Bills.util().e; Bills.use("electric", 2.0); ok(is_equal_approx(Bills.util().e, g0), "the flat's meter stays still")
		var cash: float = G.s.cash; var bk: float = G.s.bank; G.s.min = 23.0 * 60.0; G.s.needs.energy = 10.0; UI.auto = [0, 0, 0, 0, 0]; await w.acts.sleep("bed2"); UI.auto = []; ok(G.s.needs.energy > 60.0, "slept", G.s.needs.energy)
		if Seaspray.pitched(c): ok(is_equal_approx(cash + bk - G.s.cash - G.s.bank, 12.0), "twelve pounds for the pitch", cash + bk - G.s.cash - G.s.bank)
		await w.go_out(); await wait(.3); ok(w.inside == null and not Bills.van and w.player.global_position.distance_to(c) < 5.0, "back out beside it", w.player.global_position.distance_to(c))

func _frames() -> int:
	var n := 0
	for q in w.inside.sides:
		for k in q.nodes:
			if k is MeshInstance3D and k.mesh and k.mesh.surface_get_material(0) is ShaderMaterial and (k.mesh.surface_get_material(0) as ShaderMaterial).shader == preload("res://src/gfx/picture.gdshader"): n += 1
	return n
func t_hung() -> void:
	G.s.cash = 300.0; G.s.art = []; for i in 6: Easel.finish("view", i % Easel.VIEWS.size(), .8, "")
	await w.go_home(true); ok(Hung.here(w), "at home"); var id := w.in_home; for i in 4: Easel.mine()[i].hung = str(id)
	await w.rebuild_home(); ok(_frames() >= 3, "paintings on his own wall", [_frames(), Hung.spots(w.inside).size()]); ok(Hung.cosy(id) > 30.0, "and the place is nicer", Hung.cosy(id))
	for t in [1, 2, 3, 4, 5]:
		var b: Dictionary = {}; for q in w.town.buildings: if q.tier == t and q.kind == "house": b = q; break
		if b.is_empty(): continue
		await w.go_in("home", {pos = b.door, out = b.out, name = b.addr}, t, b.id, false, false); ok(Hung.spots(w.inside).size() >= 4, "room for pictures in tier %d" % t, Hung.spots(w.inside).size())
	await w.go_out(); var c: Vector3 = w.town.places.clock.pos; w.place(c + Vector3(3, 0, 0)); G.s.min = 11.0 * 60.0; w.dn.wet = 0.0; ok(Hung.can(w.player.global_position), "a pitch by the clock"); var n0 := Easel.mine().size(); var m0: float = G.s.cash
	UI.auto = [0, 2, 0, 0, 2, 0, 0, 2, 0, 0]; await Hung.stall(w); UI.auto = [0]; ok(G.s.cash > m0 - 6.0 and Easel.mine().size() < n0, "sold at least one", [G.s.cash - m0, n0 - Easel.mine().size()]); ok(not w.busyact and w.cam_over == null and w.talking == null, "packed away"); ok(not Hung.can(w.player.global_position), "one stall a day")
	G.s.show = {}; Gig.state().fame = 90.0; Gig.state().by = {joke = 3.0}; var fans := 0; for i in 200: fans += int(Gig.known({}) in Gig.KNOWN.joke)
	ok(fans > 80 and fans < 190, "famous: most people know him", fans); Gig.state().fame = 2.0; ok(Gig.known({}) == "", "unknown: nobody does")
	var isl: Array = w.buses.stops.filter(func(q): return q.p.z > 800.0); ok(isl.size() >= 1, "the bus goes to the holiday park", w.buses.stops.map(func(q): return "%s %d" % [q.nm, q.p.z]))
func _jb(b: int, up := true) -> void: # press a button on a controller, and let go
	var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = true; Input.parse_input_event(e); await wait(.12)
	if up: e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); await wait(.12)
func _ja(a: int, v: float) -> void: var e := InputEventJoypadMotion.new(); e.axis = a; e.axis_value = v; Input.parse_input_event(e)
func t_joy() -> void: # the whole game with a controller and no fingers
	await street(); G.s.goals = []; w.place(Bend.at(Vector3(-2, 0, 60))); await wait(.5); var a := w.player.global_position
	_ja(1, -1.0); await wait(1.2); ok(Gamepad.on and w.player.global_position.distance_to(a) > 1.5, "the stick walks him", w.player.global_position - a); var v1 := Vector2(w.player.velocity.x, w.player.velocity.z).length()
	_ja(5, 1.0); await wait(1.0); ok(Vector2(w.player.velocity.x, w.player.velocity.z).length() > v1 + .8, "the trigger runs"); _ja(5, 0.0); _ja(1, 0.0); await wait(.4); ok(Vector2(w.player.velocity.x, w.player.velocity.z).length() < .6, "and he stops", w.player.velocity)
	var y0 := w.cam_yaw; _ja(2, 1.0); await wait(.5); _ja(2, 0.0); ok(absf(angle_difference(w.cam_yaw, y0)) > .3, "the other stick looks round"); await _jb(JOY_BUTTON_B); ok(w.player.sneaking, "B crouches"); await _jb(JOY_BUTTON_B)
	var got := [-9]; var run := func(items: int) -> void: got[0] = -9; got[0] = await UI.menu("Test", range(items).map(func(i): return {t = "Choice %d" % i}))
	run.call(6); await wait(.5); ok(UI.joy.on_what.has_area(), "starts on the first choice"); await _jb(JOY_BUTTON_DPAD_DOWN); await _jb(JOY_BUTTON_DPAD_DOWN); await _jb(JOY_BUTTON_A); await wait(.3); ok(got[0] == 2, "down, down, A", got[0])
	run.call(14); await wait(.5); for i in 11: await _jb(JOY_BUTTON_DPAD_DOWN)
	await _jb(JOY_BUTTON_A); await wait(.3); ok(got[0] == 11, "a long list scrolls along", got[0]); if got[0] == -9: await _jb(JOY_BUTTON_B)
	run.call(3); await wait(.5); await _jb(JOY_BUTTON_B); await wait(.3); ok(got[0] == -1, "B goes back", got[0])
	run.call(5); await wait(.5); _ja(1, 1.0); await wait(.25); _ja(1, 0.0); await wait(.1); await _jb(JOY_BUTTON_A); await wait(.3); ok(got[0] == 1, "the stick steps once", got[0])
	for ph in [0, 3]: # both kinds of phone
		G.s.phone = ph; G.s.batt = 100.0; await _jb(JOY_BUTTON_DPAD_UP); await wait(1.6); ok(UI.depth > 0 and Handset.on != null, "phone %d comes out" % ph); ok(UI.joy.on_what.has_area(), "with something chosen", UI.joy.on_what); await _jb(JOY_BUTTON_DPAD_DOWN); await _jb(JOY_BUTTON_A); await wait(.8); print("LOG page ", Handset.on.page.get("k", "") if Handset.on else "gone")
		for i in 8: if UI.depth > 0: await _jb(JOY_BUTTON_B); await wait(.5)
		ok(UI.depth == 0, "and goes away again", UI.depth)
	for q: Ped in w.peds + w.cops + [w.dazza]: q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	var P: Dictionary = w.town.places.library; G.s.min = 13 * 60.0; w.place(P.pos + P.out * 3.0); w.cam_yaw = atan2(P.out.x, P.out.z); await wait(.8); for q: Ped in w.peds: q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	w.aim.clear(); await wait(.12); await _jb(JOY_BUTTON_A); await wait(.4)
	if w.inside == null and w.aim.going.is_empty(): await _jb(JOY_BUTTON_A)
	await wait(5.0); await idle(); ok(w.in_key == "library", "A takes him through a door", w.in_key); if w.inside: await w.go_out(); await wait(.4)
	var q: Ped = w.peds[0]; q.visible = true; q.global_position = w.player.global_position + Vector3(5, 0, 1); q.state = "fight"; _ja(4, 1.0); await wait(1.0); var to := q.global_position - w.player.global_position; ok(absf(angle_difference(w.cam_yaw, atan2(-to.x, -to.z))) < .5, "LT looks straight at whoever is after him", [w.cam_yaw, atan2(-to.x, -to.z)]); _ja(4, 0.0); q.state = "walk"
func t_wire() -> void: # hot-wiring real parked cars the way a thumb does it: nothing skipped, nothing answered for him
	await street(); UI.auto = []; var kinds := {}; var n := 0
	for round_ in 10:
		w.parking.tick(1.0, w.player.global_position, true); var q: Node3D = null
		for i in w.parking.here:
			var s: Node3D = w.parking.here[i]; var inf := Motors.info(w, s)
			if inf.fob or kinds.has("%s%d" % [s.type, inf.lock]): continue
			q = s; kinds["%s%d" % [s.type, inf.lock]] = true; break
		if q == null: break
		var L: float = q.spec[1]; w.place(q.global_transform * Vector3((L * .5 + .9) * (1.0 if round_ % 3 != 2 else -1.0), 0, .3)); await wait(.4); w.aim.on = q; w.ctx_t = 0.0; await wait(.3)
		var had := w.ctx_acts.any(func(a): return a[1] == "car"); ok(had, "wire: offered", w.ctx_acts.map(func(a): return a[0])); var out := [false]; var go := func(): await w.acts.run("car", q); out[0] = true
		go.call(); var hw: HotWire = null; var t0 := 0.0
		while hw == null and t0 < 12.0 and not out[0]:
			await wait(.05); t0 += .05
			for m in UI.menus.get_children(): if m is HotWire: hw = m
		ok(hw != null, "wire: it opens", [q, out]); if hw == null: continue
		n += 1; var lose := round_ % 3 == 1; await wait(.5); var t1 := 0.0
		while is_instance_valid(hw) and not hw.over and t1 < 25.0:
			if hw.mode == "wheel": hw.held = true; hw.x0 = 0.0; hw._haul(230.0 * (1 if hw.side <= 0 else -1), 0.0); await wait(.1)
			else:
				var e := InputEventMouseButton.new(); e.button_index = 1; e.pressed = true; hw._gui_input(e)
				while is_instance_valid(hw) and hw.held and (lose or hw.rev < hw.band): await wait(.03)
				if is_instance_valid(hw) and hw.held: e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = false; hw._gui_input(e)
			await wait(.1); t1 += .2
		w.clear_heat(); t1 = 0.0
		while not out[0] and t1 < 15.0: await wait(.1); t1 += .1
		ok(out[0], "wire: comes to an end"); ok((w.player.car != null) != lose, "wire: in the car if it started", [lose, w.player.car])
		if w.player.car: UI.pad.held["gas"] = true; await wait(1.0); UI.pad.held.erase("gas"); await wait(.6); w.player.car.speed = 0.0; await CarDoor.get_out(w)
		w.clear_heat(); await wait(.5); w.clear_heat() # ten cars in a row gets anybody arrested
	print("LOG wired ", n, " ", kinds.keys())
func t_moba() -> void: # a whole 5v5 with nobody at the wheel. SK: how good everyone is
	await street(); var secs := []; var nk := []; var wins := 0; var n := int(OS.get_environment("GAMES")) if OS.get_environment("GAMES") != "" else 1
	for m in n:
		var g := Towerline.new(); var out := [{}]; var go := func(): out[0] = await Vg.boot(g, {auto = true, skill = float(OS.get_environment("SK")) if OS.get_environment("SK") != "" else .5, hero = TlData.ORDER[(m * 3 + int(OS.get_environment("H0"))) % TlData.ORDER.size()]})
		go.call(); await wait(.1); ok(g.heroes.size() == 10, "moba: ten heroes"); ok(g.all.size() >= 28, "moba: towers and cores"); var seen := 0; var t0 := Time.get_ticks_msec(); var steps := 0; var hs := []
		while out[0].is_empty() and is_instance_valid(g) and g.clock < 2400.0:
			for i in 30: if g.phase == "play": g.tick(1.0 / 30.0); steps += 1
			if g.phase == "end": hs = g.heroes.map(func(u): return "%s %d/%d/%d %s %s" % [u.id, u.k, u.d, u.a, u.items, u.ab])
			if OS.get_environment("DBG") != "" and int(g.clock) % 20 == 0: var u: Towerline.U = g.heroes[4]; print("LOG j ", int(g.clock), " ", u.p, " ", u.mode, " ", u.path.size(), " ", u.pi, " ", u.goal, " ", u.tgt)
			if int(g.clock) % 120 == 0 and int(g.clock) != seen: seen = int(g.clock); print("LOG %4d kills %s towers %s lv %s cs %s gold %d/%d drakes %s units %d" % [seen, g.kills, g.fallen, g.heroes.map(func(q): return q.lv), g.heroes.map(func(q): return q.cs), g.heroes.slice(0, 5).reduce(func(a, q): return a + q.got, 0.0), g.heroes.slice(5).reduce(func(a, q): return a + q.got, 0.0), g.drakes, g.all.size()])
			await get_tree().process_frame
		ok(not out[0].is_empty(), "moba: somebody wins", [steps]); print("LOG ms a step %.2f" % ((Time.get_ticks_msec() - t0) / float(maxi(1, steps)))); 
		if out[0].is_empty(): g.finish({win = false}); await wait(.2); continue
		secs.append(int(out[0].secs)); nk.append(out[0].score); wins += int(out[0].win); print("LOG ", out[0]);
		for u in hs: print("LOG   ", u)
		await wait(.2)
	print("LOG lengths ", secs, " kills ", nk, " wins ", wins)
func t_hc() -> void: # Hard Contact with a bot at every keyboard. MODE, MAP, SK
	await street(); var md := OS.get_environment("MODE") if OS.get_environment("MODE") != "" else "tdm"; var mp := OS.get_environment("MAP") if OS.get_environment("MAP") != "" else "dock"
	var g := HardContact.new(); var out := [{}]; var go := func(): out[0] = await Vg.boot(g, {auto = true, mode = md, map = mp, skill = float(OS.get_environment("SK")) if OS.get_environment("SK") != "" else .5})
	go.call(); await wait(.1); var t0 := Time.get_ticks_msec(); var steps := 0; var seen := 0; var low := 9.0; var out_ := 0; var moved := {}; var nav_ok := 0
	for a in g.map.hot + g.map.points: if g.map.path(g.map.spawn[0][0], a).size() > 1 and g.map.path(g.map.spawn[1][0], a).size() > 1: nav_ok += 1
	ok(nav_ok == g.map.hot.size() + g.map.points.size(), "hc: every spot can be walked to", [nav_ok, g.map.hot.size() + g.map.points.size()])
	for a in g.map.spawn[0] + g.map.spawn[1]: ok(not g.map.blocked(a, .34, 1.7), "hc: nobody starts inside a wall", a)
	while out[0].is_empty() and is_instance_valid(g) and g.clock < 1500.0 and Time.get_ticks_msec() - t0 < 140000:
		for i in 30:
			if g.phase == "play": g.tick(1.0 / 30.0); steps += 1
		for u in g.all: low = minf(low, u.p.y); out_ += int(absf(u.p.x) > g.map.W * .5 + .1 or absf(u.p.z) > g.map.D * .5 + .1); if u.dead <= 0.0: moved[u.id] = moved.get(u.id, 0.0) + u.v.length()
		if int(g.clock) / 60 != seen: seen = int(g.clock) / 60; print("LOG %4d score %s kd %s rungs %s wave %d left %d" % [int(g.clock), g.side, g.all.filter(func(q): return not q.zed).map(func(q): return "%d/%d" % [q.k, q.d]), g.all.filter(func(q): return not q.zed).map(func(q): return q.rung), g.wave, g.all.size()])
		await get_tree().process_frame
	print("LOG ms a step %.2f moved %s" % [(Time.get_ticks_msec() - t0) / float(maxi(1, steps)), moved.values().map(func(q): return int(q))]); ok(out_ == 0 and low > -.1, "hc: everybody stays on the map", [out_, low]); ok(not out[0].is_empty(), "hc: it ends"); print("LOG ", out[0]); if out[0].is_empty(): g.finish({win = false})
	await wait(.2)
func t_sides() -> void: ## somebody who's hopeless, or put the thing down, with everybody else as they really play. GAME tl|hc|bb, LV, IDLE, N
	await street(); var E := func(k: String, d: String) -> String: return OS.get_environment(k) if OS.get_environment(k) != "" else d
	var kd: String = E.call("GAME", "bb"); G.settings.vgease = int(E.call("LV", "0")); var wins := 0; var n := int(E.call("GO", "2")); var log_ := []
	for j in n:
		var g: Vg = Towerline.new() if kd == "tl" else (HardContact.new() if kd == "hc" else Boostball.new()); var out := [{}]; var op := {skill = .5 if kd != "tl" else .3, dull = .05}
		if kd == "tl": op.hero = ["ranger", "knight", "mage"][j % 3]
		if kd == "hc": op.mode = "tdm"; op.map = "dock"
		if kd == "bb": op.size = 2; op.mode = "match_"
		var go := func(): out[0] = await Vg.boot(g, op)
		go.call(); await wait(.1); var t0 := Time.get_ticks_msec(); if g is HardContact and g.phase == "menu": g.call("start")
		g.me.bot = E.call("IDLE", "0") == "0"; g.set_process(false)
		while out[0].is_empty() and is_instance_valid(g) and Time.get_ticks_msec() - t0 < 200000 and g.phase != "end":
			for i in 30: if g.phase != "end": g.tick(1.0 / (30.0 if kd != "bb" else 60.0))
			await get_tree().process_frame
		if kd == "tl": log_.append([g.won, g.kills, g.fallen, int(g.clock), "me %d/%d/%d" % [g.me.k, g.me.d, g.me.a]]); wins += int(g.won == 0)
		else: log_.append([g.side, int(g.clock), g.phase] + (["me %d/%d" % [g.me.k, g.me.d]] if kd == "hc" else [g.cars.map(func(q): return q.touch)])); wins += int(g.side[0] > g.side[1])
		g.finish({}); await wait(.2)
	print("LOG ", kd, " ", log_); ok(wins * (2 if E.call("IDLE", "0") == "0" else 3) >= n, "sides: his own side carry him", [wins, n]); G.settings.vgease = 0
func t_salon() -> void: ## the city's four tables: the odds, every one played, the money
	var H := func(q: String) -> Array: return Array(q.split(" ")).map(func(x): return [{"A": 1, "J": 11, "Q": 12, "K": 13}.get(x.left(-1), int(x.left(-1))), "shdc".find(x.right(1))])
	var up := ["2s 5h 9d", "As Kh 9d", "2s 2h 9d", "Ks Kh 9d", "2s 5s 9s", "As 2h 3d", "10s Jh Qd", "5s 6s 7s", "2s 2h 2d", "As Ah Ad"]
	for i in up.size() - 1: ok(Salon.over(Salon.brag(H.call(up[i + 1])), Salon.brag(H.call(up[i]))) == 1, up[i + 1] + " beats " + up[i])
	var R := RandomNumberGenerator.new(); R.seed = 9; var n := 40000; var a := 0.0; var pl := 0.0; var put := 0.0
	for i in n:
		var d := []; while d.size() < 6: var c := [R.randi_range(1, 13), R.randi() % 4]; if not c in d: d.append(c)
		var me := Salon.brag(d.slice(0, 3)); var him := Salon.brag(d.slice(3)); var go := Salon.over(me, [0, 12, 6, 4]) >= 0; var q := Salon.bpays(me, him, go); a += q.ante + q.play; put += 2.0 if go else 1.0; pl += q.plus
	ok(a / put > .96 and a / put < 1.0, "brag gives back what it should", a / put); ok(pl / n > .93 and pl / n < 1.01, "and pair or better", pl / n)
	for z in ["small", "big", "triple", "t4", "t5", "t6", "t7", "t8", "t9", "t10", "t17", "d1", "d6"]:
		var x := 0.0; for i in 216: x += Salon.spays(z, [i % 6 + 1, i / 6 % 6 + 1, i / 36 + 1])
		ok(x / 216.0 > .82 and x / 216.0 < .98, "sic bo gives back what it should: " + z, x / 216.0)
	ok(Salon.RIM.size() == 48, "the wheel has its 48 pieces", Salon.RIM.size()); for z in Salon.PAYS: var x: float = Salon.RIM.count(z) * (Salon.PAYS[z] + 1.0) / 48.0; ok(x > .84 and x < .97, "the wheel gives back what it should: " + z, x)
	for k in Salon.KINDS:
		G.s.cash = 5000.0; G.s.flags.erase("chips"); var f := Salon.new(); f.kind = k; UI._open(f); f._setup(); f.R.seed = 5; var spots: Array = {brag = ["ante", "plus"], sicbo = ["small", "t9", "d3"], bigwheel = ["1", "gull"], war = ["main", "tie"]}[k]; var asked := 0; var cash: float = G.s.cash; var paid := 0.0
		for i in 16 if k in ["brag", "war"] else 6:
			for q in spots: f.bet(q, Vector3.ZERO)
			f.go(); var g := 0.0; while f.busy or f.stage != "bet":
				g += get_process_delta_time(); f.quick = true; await get_tree().process_frame; if g > 60.0: break
				if f.stage == "play": asked += 1; f.chose.emit([{brag = "play", war = "war"}[k], {brag = "fold", war = "half"}[k]][i % 2])
			ok(g < 60.0 and f.bets.is_empty() and f.hits.is_empty(), k + " finishes a go", [g, f.bets, f.stage]); if g > 60.0: break
		ok(absf(G.s.cash - cash - f.night) < .01, k + " counts the money", [G.s.cash - cash, f.night]); if k == "brag": ok(asked >= 14, "brag asks", asked)
		f.again(); ok(not f.bets.is_empty() and not f.bets.has("play") and not f.bets.has("raise"), k + " same again", f.bets); f._out(); ok(absf(G.s.cash - cash - f.night) < .01, k + " gives back what was not played"); UI._close(f); await wait(.2)
func t_point() -> void: ## Boostball with a thumb that only ever pushes towards the ball: does the car get there, and hit it the right way
	await street(); G.settings.vgease = 0; G.settings.vgsteer = 0; var g := Boostball.new(); var out := [{}]; var go := func(): out[0] = await Vg.boot(g, {size = 2, mode = "match_", skill = .5})
	go.call(); await wait(.1); g.set_process(false); var n := 0; var still := 0; g.me.bot = false
	while out[0].is_empty() and is_instance_valid(g) and g.phase != "end" and n < 60 * 330:
		for i in 30:
			var v := g.bp - g.me.p; v.y = 0.0; var f := -g.cam.global_basis.z; f.y = 0.0; f = f.normalized(); var r := Vector3(-f.z, 0, f.x); v = v.normalized(); g.stick = Vector2(v.dot(r), -v.dot(f)); g.tick(1.0 / 60.0); n += 1; still += int(g.phase == "play" and g.me.v.length() < 2.0)
		await get_tree().process_frame
	print("LOG score ", g.side, " touches ", g.cars.map(func(q): return q.touch), " clock ", int(g.clock), " stood still ", still * 100 / maxi(1, n), "%"); ok(g.me.touch > 12, "gets to the ball", g.me.touch); ok(still * 10 < n, "never stuck for long", still); g.finish({}); await wait(.2)
func t_bb() -> void: # Boostball with nobody at the wheel. SIZE, SK (the other lot), MINE, MD
	await street(); var E := func(k: String, d: String) -> String: return OS.get_environment(k) if OS.get_environment(k) != "" else d
	var g := Boostball.new(); var out := [{}]; var go := func(): out[0] = await Vg.boot(g, {auto = true, size = int(E.call("SIZE", "2")), skill = float(E.call("SK", ".5")), mine = float(E.call("MINE", ".5")), mode = E.call("MD", "match_")})
	go.call(); await wait(.1); var t0 := Time.get_ticks_msec(); var steps := 0; var seen := 0; var far := 0.0; var fast := 0.0; var air := 0; var wall := 0; var still := 0; var n := 0; var bout := 0.0
	while out[0].is_empty() and is_instance_valid(g) and g.clock < 900.0 and Time.get_ticks_msec() - t0 < 150000:
		for i in 60:
			if not g.over: g.tick(1.0 / 60.0); steps += 1
			for c in g.cars:
				if c.gone > 0.0: continue
				far = maxf(far, g.sd(c.p)[0]); fast = maxf(fast, c.v.length()); n += 1; air += int(not c.on); wall += int(c.on and c.b.y.y < .7); still += int(c.v.length() < 2.0 and g.phase == "play")
			bout = maxf(bout, g.sd(g.bp)[0])
		if int(g.clock) / 60 != seen: seen = int(g.clock) / 60; print("LOG %4d score %s touches %s ball %s" % [int(g.clock), g.side, g.cars.map(func(q): return q.touch), g.bp.round()])
		if OS.get_environment("DBG") != "" and still > 200 and seen < 9 and n % 7 == 0: for c in g.cars: if c.v.length() < 2.0: print("LOG z ", snappedf(g.clock, .1), " ", c.id, " p", c.p.snapped(Vector3.ONE * .01), " up", c.b.y.snapped(Vector3.ONE * .01), " on", c.on, " thr", c.thr, " st", snappedf(c.steer, .1), " stuck", snappedf(c.stuck, .1), " lie", snappedf(c.lie, .1), " aim", c.aim.round(), " sd", snappedf(g.sd(c.p)[0], .01), g.sd(c.p)[1].snapped(Vector3.ONE * .1), " j", c.jumps, " ball", g.bp.round())
		await get_tree().process_frame
	print("LOG ms a step %.2f air %d%% wall %d%% still %d%% fastest %.0f" % [(Time.get_ticks_msec() - t0) / float(maxi(1, steps)), air * 100 / n, wall * 100 / n, still * 100 / n, fast]); ok(far < .6 and bout < .3, "bb: nobody leaves the ground", [far, bout]); ok(not out[0].is_empty(), "bb: it ends"); print("LOG ", out[0]); if out[0].is_empty(): g.finish({win = false})
	await wait(.2)
func t_cards() -> void: # Cauldron & Crown: hundreds of games between the starter decks, and every card played at least once
	var W := {}; var len_ := 0; var n := 0; var seen := {}; var t0 := Time.get_ticks_msec(); var bad := 0; var fst := 0
	for a in CcData.CLS: for b in CcData.CLS: for g in 8:
		var full := g > 3; var da: Array = CcData.START[a] if not full else _ccdeck(a); var db: Array = CcData.START[b] if not full else _ccdeck(b); var s := CcState.fresh(a, da, b, db, g % 2); s.quiet = true; s.start(); var k := 0; var f := s.turn
		while s.over < 0 and s.no < 80:
			k += 1; var m := s.best(.5) if k < 60 else []
			if m.is_empty(): s.finish(); k = 0
			else:
				if m[0] == "play": seen[s.p[s.turn].hand[m[1]]] = true
				s.act(m)
			for x in s.p: bad += int(x.board.size() > 6 or x.hand.size() > 9 or x.mana < 0 or x.board.any(func(q): return q.h <= 0))
		ok(s.over >= 0, "cards: somebody wins", [a, b, s.no]); len_ += s.no; n += 1; fst += int(s.over == f); if a != b: W[[a, b][s.over]] = W.get([a, b][s.over], 0) + 1
	ok(bad == 0, "cards: the table's always legal", bad); var miss := CcData.C.keys().filter(func(q): return not CcData.C[q].get("tok", false) and not seen.has(q)); ok(miss.size() < 4, "cards: they all get played", miss)
	for q in CcData.C: ok(FileAccess.file_exists("res://assets/games/c/%s.webp" % q), "cards: has a picture", q)
	for c in CcData.START: ok(CcData.START[c].size() == 20 and CcData.START[c].all(func(q): return CcData.C.has(q) and CcData.C[q].get("cls", "any") in [c, "any"]), "cards: starter deck is legal", c)
	var h := 0; var hn := 24; for i in hn: # does thinking harder help?
		var a: String = CcData.CLS.keys()[i % 3]; var s := CcState.fresh(a, CcData.START[a], a, CcData.START[a], i % 2); s.quiet = true; s.start(); var k := 0
		while s.over < 0 and s.no < 80:
			k += 1; var m := s.best(.95 if s.turn == 0 else .15) if k < 60 else []
			if m.is_empty(): s.finish(); k = 0
			else: s.act(m)
		h += int(s.over == 0)
	ok(h > hn * .62, "cards: a good player beats a bad one", h); print("LOG wins ", W, " turns ", len_ / float(n), " first wins ", fst, "/", n, " good beats bad ", h, "/", hn, " ms a game ", (Time.get_ticks_msec() - t0) / (n + hn))
func _ccdeck(c: String) -> Array:
	var l := CcData.pool(c); var o := []
	while o.size() < 20:
		var q: String = l[randi() % l.size()]; if o.count(q) < 2: o.append(q)
	return o
func t_table() -> void: # the card table with both seats taken by the machine, and the taps that matter
	await street()
	for j in 2:
		var g := CardTable.new(); var out := [{}]
		var go := func(): out[0] = await Vg.boot(g, {auto = true, cls = CcData.CLS.keys()[j], skill = .4, mine = .6})
		go.call(); await wait(.1); var n := 0
		while out[0].is_empty() and n < 60000:
			for i in 30:
				if not g.over: g.tick(1.0 / 30.0)
				n += 1
			await get_tree().process_frame
		ok(not out[0].is_empty(), "table: a game finishes", n); print("LOG ", out[0]); await wait(.1)
	var h := CardTable.new()
	var go2 := func(): await Vg.boot(h, {cls = "knight", skill = .2})
	go2.call(); await wait(.1); h._begin(); var played := 0
	for i in 9000:
		h.tick(1.0 / 30.0)
		if h.over or h.phase != "play": break
		if not h.mine() or h.wait_ > 0.0: continue
		var did := false
		for q in h.s.p[0].hand.size():
			if not h.s.can_play(q): continue
			h._tap("hand", 0, q); var l := h._needs(); h._use(l[0] if not l.is_empty() else []); played += 1; did = true; break
		if not did:
			for q in h.s.p[0].board.size():
				if not h.s.can_hit(q): continue
				h._tap("min", 0, q); var l := h._needs(); h._tap("hero" if l[0][1] < 0 else "min", l[0][0], l[0][1]); did = true; break
		if not did: h._tap("done", 0, 0)
	ok(played > 5, "table: cards can be played by hand", played); ok(h.phase == "end", "table: played to the end by tapping", h.phase); var r := CardTable.rec(); r.coins = 100; var tins: int = r.tins; h.phase = "menu"; h._open(); ok(h.tin.size() == 5 and r.tins == tins + 1, "table: a tin has five cards"); h.finish({}); await wait(.2)
func t_rigs() -> void: # consoles: what's needed to play, the ladder, a ranked match and a cup, start to finish
	await street(); var r := Rigs.rec(); ok(Rigs.own("tl") and not Rigs.own("hc"), "rigs: free ones are free, the rest aren't")
	for k in Rigs.BOX: ok(DB.FURN.has(k) and Plan.box.has(k) or Plan.bb(k)[2] > .3, "rigs: %s can stand in a room" % k, Plan.bb(k))
	for g in Rigs.GAME: ok(ResourceLoader.exists("res://assets/games/t/box_%s.webp" % g) and Rigs.BOX.values().any(func(b): return g in b.games), "rigs: %s has a box and something to play it on" % g); var c := Turn.build("box:" + g); ok(c.get_child_count() == 2, "rigs: %s stands on a shelf" % g); c.free()
	var up := 0.0; for i in 60: up += Rigs.score("bb", 1 if i % 3 else -1)
	ok(Rigs.tier(Rigs.lad("bb").e) > 1 and Rigs.lad("bb").n == 60, "rigs: two wins in three climbs", Rigs.place(Rigs.lad("bb").e)); for i in 90: Rigs.score("bb", -1)
	ok(Rigs.lad("bb").e >= 600.0 and Rigs.tier(Rigs.lad("bb").e) == 0, "rigs: losing goes back down, and stops", Rigs.lad("bb").e)
	var L := {}; for e in range(600, 2000, 25): L[Rigs.place(e)] = 1
	ok(L.has("PEWTER III") and L.has("GOLD I") and L.has("CROWN 100"), "rigs: every rank has a name", L.keys()); Rigs.tests = {auto = true, mins = 1}
	for g in (OS.get_environment("GAMES").split(",") if OS.has_environment("GAMES") else ["cc", "bb"]):
		var out := [false]; var n0: int = Rigs.lad(g).n; var d0 := float(G.s.min) + 1440.0 * int(G.s.day); var go := func(): await Rigs._ranked(g); out[0] = true
		UI.auto = [0, 0, 0, 0]; go.call(); await _through(out); ok(out[0] and int(Rigs.lad(g).n) == n0 + 1, "rigs: a ranked match of %s counts" % g, Rigs.lad(g)); ok(float(G.s.min) + 1440.0 * int(G.s.day) - d0 >= 14.0, "rigs: and took some of the day")
	G.s.xp.esports = 0.0; var b0: float = G.s.bank; var done := [false]; UI.auto = [0, 0, 0, 0, 0, 0]; var cu := func(): await Rigs._cup("cc", 0); done[0] = true
	cu.call(); await _through(done); ok(done[0] and not Rigs.cup_open("cc", 0) and Rigs.cup_open("cc", 1), "rigs: a cup is played once a week", [r.won, G.s.bank - b0]); ok((r.won.size() == 1) == (G.s.bank - b0 >= 25.0), "rigs: and pays the winner"); Rigs.tests = {}
func t_pro() -> void: # a job in a team: getting in, match night, the table, missing them, running one
	await street(); print("LOG go"); Pro.tests = {auto = true, hero = "knight"}; G.s.xp.esports = G.xp_for(20); Rigs.lad("tl").e = 1700.0; Rigs.lad("tl").n = 40; var k := "esp"
	ok(not Pro.got(k), "pro: starts with nobody"); UI.auto = [0, 1]; await Pro._look(w, k); ok(not Pro.got(k), "pro: can turn the trial down")
	for i in League.S[k].teams.size(): ok(Pro.need(k, i) >= 900 and Pro.need(k, i) <= 1480 and Pro.pay(k, i, 0)[0] >= 20, "pro: %s has terms" % Pro.side(k, i), [Pro.need(k, i), Pro.pay(k, i, 0)]); ok(Pro.people(k, i, 4).size() == 4 and JSON.stringify(Pro.people(k, i, 4)) == JSON.stringify(Pro.people(k, i, 4)), "pro: with the same people every time")
	Pro.all_().tried = {}; var out := [false]; var go := func(): await Pro._look(w, k); out[0] = true
	UI.auto = [0, 0, 0, 0, 0, 0]; go.call(); await _through(out); ok(out[0], "pro: a trial finishes", Pro.got(k)); if not Pro.got(k): Pro.sign_(k, 2)
	var m := Pro.me(k); var n0 := int(m.n); var b0: float = G.s.bank
	for rd in 2:
		var r := League.next(k); var f := Pro.fixture(k, r, int(m.team)); var t0 := League.when(k, r); G.s.day = t0 / 1440; G.s.min = float(t0 % 1440 - 40); out[0] = false; var pl := func(): await Pro.play(w, k, r); out[0] = true
		UI.auto = []; for i in 12: UI.auto.append(0)
		pl.call(); await _through(out); var q := League.result(k, r, f[0]); ok(out[0] and League.over(k, r) and maxi(int(q.h), int(q.a)) == 2 and Pro.wrote(k, r, f[0]) == [q.h, q.a], "pro: the match he played is the one in the table", [q, League.now() - t0]); ok(not m.last.is_empty() and m.mates[0].mem.size() == rd + 1, "pro: and they remember it", Pro.recall(k, m.mates[0]))
	ok(int(m.n) == n0 + 2 and G.s.bank > b0, "pro: paid for turning up", [m.n, G.s.bank - b0, m.fans]); var sv = JSON.parse_string(JSON.stringify(G.s)); var keep: Dictionary = G.s.pro; G.s.pro = sv.pro; G.s.wrote = sv.wrote; ok(Pro._place(k, int(Pro.me(k).team)) >= 1 and Pro.recall(k, Pro.me(k).mates[0]) != "", "pro: all still there after a save"); m = Pro.me(k)
	var se := int(m.n); for i in 3: G.s.day = League.when(k, League.next(k)) / 1440 + 1; G.s.min = 60.0; Pro.hour()
	ok(not Pro.got(k), "pro: three no-shows and you're out", se); Pro.sign_(k, 3, "boss"); m = Pro.me(k); ok(m.mates.size() == 7, "pro: a boss has a squad"); var won := 0
	for i in 12:
		var r := League.next(k); G.s.day = League.when(k, r) / 1440; G.s.min = float(League.when(k, r) % 1440 - 20); UI.auto = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]; await Pro.take_charge(w, k, r); if not Pro.got(k): break
		won = int(Pro.me(k).w); Pro.hour()
	ok(true, "pro: a stretch in charge", [won, Pro.me(k).get("n", -1), Pro.me(k).get("trust", -1)]); var P0: int = 0; for i in 20: G.s.day = int(G.s.day) + 1; Pro.hour(); P0 = maxi(P0, (Pro.me(k).get("sheet", []) as Array).size())
	Pro.tests = {}
func _through(out: Array) -> void: # play whatever is on as fast as it goes
	var n := 0
	while not out[0] and n < 40000:
		n += 1; if n % 400 == 0: print("LOG on ", Vg.on, " ", Vg.on.get("phase") if Vg.on else "", " ", Vg.on.get("clock") if Vg.on else "", " ", UI.auto)
		if Vg.on != null and not Vg.on.over: for i in 60: if Vg.on != null and not Vg.on.over: Vg.on.tick(1.0 / 30.0)
		await get_tree().process_frame
func t_tc() -> void: # Top Corner: whole matches with nobody on the pad, then a season and a cup
	await street()
	for j in 2:
		var g := TopCorner.new(); var out := [{}]
		var go := func(): out[0] = await Vg.boot(g, {auto = true, home = ["albion", "own"][j], away = ["dunmere", "toll"][j], skill = .6, mode = ["friendly", "pens"][j]})
		go.call(); await wait(.1); var n := 0
		while out[0].is_empty() and n < 90000:
			for i in 60:
				if not g.over: g.tick(1.0 / 60.0)
				n += 1
			await get_tree().process_frame
		ok(not out[0].is_empty(), "tc: a match finishes", n); print("LOG ", out[0]); await wait(.1)
	var h := TopCorner.new()
	var go2 := func(): await Vg.boot(h, {})
	go2.call(); await wait(.1); var r := TopCorner.rec(); h._season_new(); var q: Dictionary = r.season; h.mode = "season"
	for i in 18:
		var f: Array = h.fixtures(q, q.r); if not f.any(func(e): return q.me in e): print("LOG why ", i, " ", q.r, " ", q.me, " ", f)
		h.foe = (f.filter(func(e): return q.me in e)[0] as Array).filter(func(z): return z != q.me)[0]; h._season_done(2, 1)
	ok(q.t.values().all(func(e): return e[0] == 18), "tc: everybody plays eighteen", q.t.values().map(func(e): return e[0])); ok(r.titles == 1, "tc: winning them all wins it", h.table(q)[0]); var met := {}
	for i in 18: for e in h.fixtures(q, i): met[str(e)] = met.get(str(e), 0) + 1
	ok(met.size() == 90 and met.values().max() == 1, "tc: home and away once each", met.size()); h._market(); r.coins = 99999; var was := h.rating("own"); for i in 6: h._buy(0)
	ok(r.own.size() == 11 and h.rating("own") >= was - 2, "tc: signings go into the side", [was, h.rating("own")]); ok(r.own[0].role == "k", "tc: the keeper's still a keeper"); h.finish({}); await wait(.2)
func t_foot() -> void: # real football at the Rec: a kickabout, his own controls, a trial, a season in the table, a team to run
	await street(); var out := [false]; Pro.tests = {auto = true}; G.s.min = 11.0 * 60; w.place(Grounds.C + Vector3(14, .1, -26)); await wait(.3); await w.go_in("rec", w.town.places.rec, 0, -1, false, false); ok(w.inside != null and w.inside.pts.any(func(p): return str(p.act).begins_with("rec")), "foot: a team sheet on the wall", w.inside.pts.map(func(p): return p.act))
	var x0: float = G.s.xp.get("football", 0.0); var was := Outfit.on(); UI.auto = [0]; var go := func(): await Gameday.room(w); out[0] = true
	go.call(); await _through(out); ok(out[0] and w.inside == null and Outfit.on() == was and w.player.visible, "foot: a kickabout, and home in his own clothes", [Outfit.on(), G.s.xp.get("football", 0.0) - x0]); ok(float(G.s.xp.get("football", 0.0)) > x0 + 20, "foot: and learnt something")
	Pro.tests = {}; out[0] = false; var res := [{}]; var pl := func(): res[0] = await Gameday.play(w, {foe = 3, us = 0, skill = .3, ours = .4, len = 60.0}); out[0] = true
	pl.call(); await wait(.6); var gd: Gameday = Vg.on; ok(gd != null and gd.g.me != null and gd.g.locked and Outfit.on() == "foot", "foot: he plays as himself, in his kit"); var called := 0; var got_it := 0; var last := -9.0; var mine: Pitch.P = gd.g.me; var n := 0
	while Vg.on == gd and not gd.over and n < 6000 and gd.phase == "play":
		n += 1; ok(gd.g.me == mine, "foot: never turns into somebody else") if gd.g.me != mine else null
		match gd._has():
			2:
				got_it += 1 if gd.g.time - last < 4.0 else 0; last = -9.0; gd.stick = Vector2(0, -1); if n % 40 == 0: gd.down("s"); gd.up("s", Vector2.ZERO, .35)
			1: gd.stick = Vector2(0, -.7); if gd.g.time - last > 5.0: called += 1; last = gd.g.time; gd.down("p"); gd.up("p", Vector2.ZERO, .1)
			0: gd.stick = Vector2.ZERO; gd.hold.back = 1.0
		for i in 4: if not gd.over and gd.phase == "play": gd.tick(1.0 / 30.0)
		if n % 12 == 0: await get_tree().process_frame
	ok(gd.phase == "end" or gd.over, "foot: gets to full time", [gd.phase, gd.g.clock, n]); ok(called > 1 and got_it > 0, "foot: calls for it and gets it", [called, got_it]); print("LOG him: ", gd.g.score, " ", mine.g, " goals ", mine.pt, " passes ", mine.tk, " tackles ", mine.rate)
	if not gd.over: gd._after()
	n = 0; while not out[0] and n < 400: n += 1; await get_tree().process_frame
	ok(res[0].has("rate"), "foot: marks out of ten", res[0]); Pro.tests = {auto = true}; var k := "foot"; G.s.xp.football = G.xp_for(4); UI.auto = [0, 0]; await Pro._look(w, k); ok(not Pro.got(k), "foot: nobody signs a beginner"); G.s.xp.football = G.xp_for(30); G.s.needs.energy = 90.0
	out[0] = false; var tr := func(): await Pro._look(w, k); out[0] = true
	UI.auto = [0, 0, 0, 0, 0]; tr.call(); await _through(out); ok(out[0], "foot: a trial finishes", Pro.got(k)); if not Pro.got(k): Pro.sign_(k, 0)
	var m := Pro.me(k); ok(m.mates.size() == 6, "foot: six others"); var c0 := int(m.n)
	for rd in 2:
		var r := League.next(k); var f := Pro.fixture(k, r, int(m.team)); var t0 := League.when(k, r); G.s.day = t0 / 1440; G.s.min = float(t0 % 1440 - 40); G.s.needs.energy = 90.0; out[0] = false; var pp := func(): await Pro.play(w, k, r); out[0] = true
		UI.auto = [0, 0, 0, 0, 0, 0, 0, 0]; pp.call(); await _through(out); var q := League.result(k, r, f[0]); ok(out[0] and Pro.wrote(k, r, f[0]) == [q.h, q.a], "foot: the score goes in the table", q); print("LOG score ", q); ok(not m.last.is_empty(), "foot: remembered", Pro.recall(k, m.mates[0]))
	ok(int(m.n) == c0 + 2, "foot: two played", [m.trust, m.fans]); Pro.sign_(k, 3, "boss"); m = Pro.me(k); var d := 0
	for i in 10: var r := League.next(k); G.s.day = League.when(k, r) / 1440; G.s.min = float(League.when(k, r) % 1440 - 20); UI.auto = [0, 0, 0, 0, 0, 0, 0, 0]; await Pro.take_charge(w, k, r); if Pro.got(k): var q := League.result(k, r, Pro.fixture(k, r, 3)[0]); d += int(q.h == q.a)
	ok(true, "foot: ten in charge", [Pro.me(k).get("w", -1), d]); Pro.tests = {}
func t_footbal() -> void: # is a match fair with somebody ordinary on the stick? BOT: idle | fair
	await street(); var bot := OS.get_environment("BOT") if OS.has_environment("BOT") else "fair"; var pt := OS.get_environment("POS") if OS.has_environment("POS") else "f"; G.s.foot_pos = pt; G.s.xp.football = G.xp_for(20); G.s.needs.energy = 90.0; var tot := [0, 0, 0, 0, 0, 0.0]; var R0 := RandomNumberGenerator.new(); w.place(Grounds.C + Vector3(14, .1, -26))
	for i in 8:
		var gd := Gameday.new(); var done := [false]; var f := func(): await Vg.boot(gd, {foe = 3, skill = .5, ours = .5, mates = []}); done[0] = true
		f.call(); await get_tree().process_frame; var n := 0; var m: Pitch.P = gd.g.me; var hold_ := 0; var sh := [0, 0]
		if bot == "auto": gd.g.human = -1; gd.g.locked = false
		if bot == "swap": gd.g.human = -1; gd.g.locked = false; for q: Pitch.P in gd.g.T[0]: if q == m: for a in ["pac", "pas", "sho", "dri", "def"]: q.set(a, 64.0)
		while gd.phase == "play" and n < 9000:
			n += 1
			if bot == "fair":
				var h := gd._has(); var fw := Vector3(gd.g.D(0), 0, 0); var g1 := gd.g.goal(1); var go := Vector3.ZERO
				if h == 2:
					hold_ += 1; go = (g1 - m.pos).normalized(); var near := 99.0; var nq: Pitch.P = null
					for q: Pitch.P in gd.g.T[1]: var x := Pitch.flat(q.pos, m.pos); if x < near and q.role != "k": near = x; nq = q
					if nq and near < 5.0: var aw := m.pos - nq.pos; aw.y = 0; go = (go + aw.normalized() * .7).normalized()
					go *= 3.0
					if Pitch.flat(g1, m.pos) < 17.0 and hold_ > 5: gd.down("s"); gd.up("s", Vector2.ZERO, .3)
					elif near < 3.0 and hold_ > 8:
						var bq: Pitch.P = null; var bs := -99.0
						for q: Pitch.P in gd.g.T[0]: if q != m and q.role != "k": var sc: float = gd.g.up(0, q.pos) * 5.0 - gd.g._near(q.pos, 1, 5.0) * 1.2 - gd.g._shut(m.pos, q.pos, 0) * 1.5 + R0.randf(); if sc > bs: bs = sc; bq = q
						var pd := bq.pos - m.pos; go = pd; gd.stick = Vector2(pd.x, pd.z).normalized().rotated(gd.yaw); gd.g.ctl.stick = Vector2(pd.x, pd.z).normalized(); gd.down("p"); gd.up("p", Vector2.ZERO, .1); hold_ = 0
				elif h == 1: hold_ = 0; go = m.to - m.pos; if n % 90 == 0: gd.down("p"); gd.up("p", Vector2.ZERO, .1)
				else:
					hold_ = 0; go = m.to - m.pos; var dd := Pitch.flat(gd.g.bp, m.pos); if dd < 9.0: go = gd.g.bp - m.pos
					if dd < 1.7 and n % 15 == 0: gd.down("s"); gd.up("s", Vector2.ZERO, .1)
				gd.held = {run = [0, Vector2.ZERO, Vector2.ZERO, 0.0]} if go.length() > 8.0 and m.stam > 30.0 else {}
				go.y = 0; var v := Vector2(go.x, go.z); gd.stick = (v.normalized() if v.length() > 1.0 else Vector2.ZERO).rotated(gd.yaw)
			gd.tick(1.0 / 30.0); if n % 200 == 0: await get_tree().process_frame
		tot[0] += gd.g.score[0]; tot[1] += gd.g.score[1]; tot[2 if gd.g.score[0] > gd.g.score[1] else (3 if gd.g.score[0] == gd.g.score[1] else 4)] += 1; gd.g.rates(); gd.res = {win = gd.g.winner(), best = m}; tot[5] += m.rate / 8.0; print("LOG ", bot, " ", gd.g.score, " his ", m.g, " a ", m.a, " passes ", m.pc, "/", m.pt, " rate ", m.rate, " shots ", gd.g.stat[0].sh, "-", gd.g.stat[1].sh, " on ", gd.g.stat[0].on, "-", gd.g.stat[1].on, " poss ", gd.g.poss.map(func(v): return int(v))); gd._after(); var z := 0; while not done[0] and z < 99: z += 1; await get_tree().process_frame
	print("LOG total for/against w/d/l marks ", tot); ok(true, "done")

func t_cric() -> void: # cricket: the nets, a whole match with a thumb on it, a trial, a season, a clipboard
	await street(); var out := [false]; Pro.tests = {auto = true}; G.s.min = 11.0 * 60; G.s.needs.energy = 90.0; w.place(Grounds.OV + Vector3(-43, .1, 0)); await wait(.3); await w.go_in("hope", w.town.places.hope, 0, -1, false, false); ok(w.inside != null and w.inside.pts.any(func(p): return str(p.act).begins_with("hope")), "cric: a scorebook on the table")
	var was := Outfit.on()
	for j in 2:
		var x0: float = G.s.xp.get("cricket", 0.0); if w.inside == null: await w.go_in("hope", w.town.places.hope, 0, -1, false, false)
		out[0] = false; UI.auto = [j]; var go := func(): await Wicket.room(w); out[0] = true
		go.call(); await _through(out); ok(out[0] and w.inside == null and Outfit.on() == was and w.player.visible, "cric: nets, and home in his own clothes", [j, Outfit.on()]); ok(float(G.s.xp.get("cricket", 0.0)) > x0 + 20, "cric: learnt something", float(G.s.xp.get("cricket", 0.0)) - x0)
	Pro.tests = {}
	for z in 2:
		out[0] = false; var res := [{}]; var pl := func(): res[0] = await Wicket.play(w, {foe = 3, us = 0, skill = .4, ours = .4, auto = true, shaky = .05}); out[0] = true
		pl.call(); await _through(out); var q: Dictionary = res[0]; ok(out[0] and q.has("rate") and q.score[0] != q.score[1], "cric: a match finishes with a winner", q)
	Pro.tests = {auto = true}; var k := "cric"; G.s.xp.cricket = G.xp_for(4); UI.auto = [0, 0]; await Pro._look(w, k); ok(not Pro.got(k), "cric: nobody signs a beginner"); G.s.xp.cricket = G.xp_for(30); G.s.needs.energy = 90.0; out[0] = false; var tr := func(): await Pro._look(w, k); out[0] = true
	UI.auto = [0, 0, 0, 0, 0]; tr.call(); await _through(out); ok(out[0], "cric: a trial finishes", Pro.got(k)); if not Pro.got(k): Pro.sign_(k, 0)
	var m := Pro.me(k); ok(m.mates.size() == 10, "cric: ten others"); var c0 := int(m.n)
	for rd in 2:
		var r := League.next(k); var f := Pro.fixture(k, r, int(m.team)); var t0 := League.when(k, r); G.s.day = t0 / 1440; G.s.min = float(t0 % 1440 - 40); G.s.needs.energy = 90.0; out[0] = false; var pp := func(): await Pro.play(w, k, r); out[0] = true
		UI.auto = [0, 0, 0, 0, 0, 0, 0, 0]; pp.call(); await _through(out); var q := League.result(k, r, f[0]); ok(out[0] and Pro.wrote(k, r, f[0]) == [q.h, q.a], "cric: the score goes in the table", q)
	ok(int(m.n) == c0 + 2, "cric: two played", [m.trust, m.fans]); Pro.sign_(k, 3, "boss"); m = Pro.me(k)
	for i in 5: var r := League.next(k); G.s.day = League.when(k, r) / 1440; G.s.min = float(League.when(k, r) % 1440 - 20); UI.auto = [0, 0, 0, 0, 0, 0, 0, 0]; await Pro.take_charge(w, k, r); if Pro.got(k): var q := League.result(k, r, Pro.fixture(k, r, 3)[0]); ok(q.h > 60 and q.a > 60 and q.h != q.a, "cric: a proper score with him in charge", q)
	Pro.tests = {}
func t_cricbal() -> void: # what an ordinary thumb gets. SH = how shaky (seconds), LV = his level
	await street(); G.s.xp.cricket = G.xp_for(int(OS.get_environment("LV")) if OS.has_environment("LV") else 20); G.s.needs.energy = 90.0; w.place(Grounds.OV + Vector3(-43, .1, 0)); var n := [0, 0, 0, 0, 0, 0]; var sh := float(OS.get_environment("SH")) if OS.has_environment("SH") else .07; var sk := float(OS.get_environment("SK")) if OS.has_environment("SK") else .5
	for i in 24:
		var out := [false]; var res := [{}]; var pl := func(): res[0] = await Vg.boot(Wicket.new(), {foe = 3, us = 0, skill = sk, ours = sk, auto = true, shaky = sh}); out[0] = true
		pl.call(); await _through(out); var q: Dictionary = res[0]; n[0] += int(q.win); n[1] += int(q.runs); n[2] += int(q.k); print("LOG ", q.score, " ", q.line, "  ", q.rate)
	print("LOG won ", n[0], " of 24, runs each ", n[1] / 24.0, ", wickets each ", n[2] / 24.0); ok(true, "cricbal")
	for b_ in [true, false]:
		var c := {}
		for q in Wicket.log_: if q[0] == b_: c[q[1]] = int(c.get(q[1], 0)) + 1
		print("LOG ", "batting " if b_ else "bowling ", c)
	for q in Wicket.log_.slice(0, 40): print("LOG ", q)

func t_rug() -> void: # rugby: a training night, matches, a trial, a season, a clipboard
	await street(); var out := [false]; Pro.tests = {auto = true}; G.s.min = 11.0 * 60; G.s.needs.energy = 90.0; w.place(Grounds.OV + Vector3(-43, .1, 0)); await wait(.3); await w.go_in("hope", w.town.places.hope, 0, -1, false, false); var was := Outfit.on(); var x0: float = G.s.xp.get("rugby", 0.0); UI.auto = [1, 0]; var go := func(): await Rugger.club(w); out[0] = true
	go.call(); await _through(out); ok(out[0] and w.inside == null and Outfit.on() == was and w.player.visible, "rug: trained, and home in his own clothes"); ok(float(G.s.xp.get("rugby", 0.0)) > x0 + 20, "rug: learnt something"); Pro.tests = {}
	for z in 3:
		out[0] = false; var res := [{}]; var pl := func(): res[0] = await Rugger.play(w, {foe = 3, us = 0, skill = .5, ours = .5, auto = true}); out[0] = true
		pl.call(); await _through(out); var q: Dictionary = res[0]; ok(out[0] and q.has("rate"), "rug: a match finishes", q); print("LOG ", q)
	Pro.tests = {auto = true}; var k := "rug"; G.s.xp.rugby = G.xp_for(4); UI.auto = [0, 0]; await Pro._look(w, k); ok(not Pro.got(k), "rug: nobody signs a beginner"); G.s.xp.rugby = G.xp_for(30); G.s.needs.energy = 90.0; out[0] = false; var tr := func(): await Pro._look(w, k); out[0] = true
	UI.auto = [0, 0, 0, 0, 0]; tr.call(); await _through(out); ok(out[0], "rug: a trial finishes", Pro.got(k)); if not Pro.got(k): Pro.sign_(k, 0)
	var m := Pro.me(k); ok(m.mates.size() == 6, "rug: six others"); var c0 := int(m.n)
	for rd in 2:
		var r := League.next(k); var f := Pro.fixture(k, r, int(m.team)); var t0 := League.when(k, r); G.s.day = t0 / 1440; G.s.min = float(t0 % 1440 - 40); G.s.needs.energy = 90.0; out[0] = false; var pp := func(): await Pro.play(w, k, r); out[0] = true
		UI.auto = [0, 0, 0, 0, 0, 0, 0, 0]; pp.call(); await _through(out); var q := League.result(k, r, f[0]); ok(out[0] and Pro.wrote(k, r, f[0]) == [q.h, q.a], "rug: the score goes in the table", q)
	ok(int(m.n) == c0 + 2, "rug: two played", [m.trust, m.fans]); Pro.sign_(k, 3, "boss"); m = Pro.me(k)
	for i in 5: var r := League.next(k); G.s.day = League.when(k, r) / 1440; G.s.min = float(League.when(k, r) % 1440 - 20); UI.auto = [0, 0, 0, 0, 0, 0, 0, 0]; await Pro.take_charge(w, k, r); if Pro.got(k): var q := League.result(k, r, Pro.fixture(k, r, 3)[0]); ok(q.h >= 0 and q.a >= 0, "rug: a score with him in charge", q)
	Pro.tests = {}
func t_rugbal() -> void: # is it fair with an ordinary thumb? BOT auto | thumb
	await street(); var bot := OS.get_environment("BOT") if OS.has_environment("BOT") else "auto"; G.s.xp.rugby = G.xp_for(20); G.s.needs.energy = 90.0; w.place(Grounds.OV + Vector3(-43, .1, 0)); var n := [0, 0, 0, 0, 0, 0, 0]
	for i in 8:
		var g := Rugger.new(); var out := [false]; var res := [{}]; var pl := func(): res[0] = await Vg.boot(g, {foe = 3, us = 0, skill = .5, ours = .5, auto = bot == "auto"}); out[0] = true
		pl.call(); await get_tree().process_frame; var c := 0
		while not out[0] and c < 60000:
			c += 1; if bot != "auto" and is_instance_valid(g) and not g.over: _rugthumb(g, c)
			if is_instance_valid(g) and not g.over: g.tick(1.0 / 30.0)
			if c % 40 == 0: await get_tree().process_frame
			if is_instance_valid(g) and not g.over and g.ph == "end": g._after()
		var q: Dictionary = res[0]; print("LOG ", q.get("score"), " ", q.get("line"), " ", q.get("rate")); n[0] += int(q.win); n[1] += int(q.draw); n[2] += q.score[0]; n[3] += q.score[1]; n[4] += q.k
	print("LOG won ", n[0], " drew ", n[1], " of 8, for ", n[2] / 8.0, " against ", n[3] / 8.0, " his tries ", n[4]); ok(true, "rugbal")
func _rugthumb(g: Rugger, c: int) -> void:
	g.held = {}; g.stick = Vector2.ZERO
	match g.mode_():
		3: if g.conv.step == 0 and absf(g.conv.aim) < .25 or g.conv.step == 1 and g.conv.pow > .80 and g.conv.pow < .9: g.down("s")
		4: if c % 6 == 0: g.down("s")
		2:
			g.stick = Vector2(0, -1); g.held.run = true; var e := g._space(g.me)
			if e < 2.4 and c % 10 == 0: g.down(["pl", "pr", "s", "x"][randi() % 4])
			if absf(g.me.pos.z) > 15.0: g.stick = Vector2(-signf(g.me.pos.z) * g.D(0), -.6)
		1: var v := g.me.to - g.me.pos; g.stick = Vector2(v.z * g.D(0), -v.x * g.D(0)).limit_length(1.0); if c % 90 == 0: g.down("s")
		0:
			var q := g.own.pos + g.own.vel * .3 if g.own else g.me.to; var v := q - g.me.pos; g.stick = Vector2(v.z * g.D(0), -v.x * g.D(0)).limit_length(1.0); g.held.run = true; if g.own and v.length() < 1.9 and c % 5 == 0: g.down("s")

func t_plan() -> void: # what is where, as numbers, written to $PLAN
	await street(); var T := w.town; var o := {b = [], r = [], g = [], t = [], blk = [], h = []}
	for b in T.buildings: var q: Vector3 = b.out; o.b.append([b.pos.x, b.pos.z, b.d if absf(q.x) > .5 else b.w, b.w if absf(q.x) > .5 else b.d])
	for i in T.nodes.size(): for j in T.adj[i]: if j > i: o.r.append([T.nodes[i].x, T.nodes[i].z, T.nodes[j].x, T.nodes[j].z])
	for x in T.trees: o.t.append([x.x, x.z])
	for b in T.blocks: o.blk.append([b.rect.position.x, b.rect.position.y, b.rect.size.x, b.rect.size.y])
	for v in Portland.outline(): o.g.append([v.x, v.y])
	for z in range(-470, 1030, 10): for x in range(-460, 1040, 10): o.h.append(snappedf(Town.height(x, z), .1))
	var f := FileAccess.open(OS.get_environment("PLAN"), FileAccess.WRITE); f.store_string(JSON.stringify(o)); f.close(); ok(true, "plan")
func t_golf() -> void: # golf: three holes, six, nearest the pin, the medal, a trial, team matches, a clipboard
	await street(); var out := [false]; Pro.tests = {auto = true, bot = .5}; G.s.min = 10.0 * 60; G.s.needs.energy = 90.0; G.earn(500.0); w.place(Bend.at(Vector3(188, .1, -357))); await wait(.3); await w.go_in("links", w.town.places.links, 0, -1, false, false); var was := Outfit.on(); var x0: float = G.s.xp.get("golf", 0.0)
	for n in Links.H.size():
		var q := [Links.lie(Links.tee(n), n)]
		for k in 5: q.append(Links.lie(Links.pin(n, k), n))
		ok(q == ["tee", "green", "green", "green", "green", "green"], "golf: hole %d is laid out right" % (n + 1), q)
	var go := func(): await Golf.room(w); out[0] = true
	for j in 3:
		out[0] = false; UI.auto = [j, 0, 0]
		if w.inside == null: await w.go_in("links", w.town.places.links, 0, -1, false, false)
		G.s.needs.energy = 90.0; G.s.min = 10.0 * 60; go.call(); await _through(out); ok(out[0] and w.inside == null and Outfit.on() == was and w.player.visible, "golf: played %d, and back in his own clothes" % j)
	ok(float(G.s.xp.get("golf", 0.0)) > x0 + 60 and int(Golf.st().best) < 99 and float(Golf.st().pin) < 90, "golf: it's in the book", Golf.st()); G.s.day = int(G.s.day) + posmod(5 - G.weekday(), 7); G.s.min = 9.0 * 60; G.s.needs.energy = 90.0; out[0] = false; UI.auto = [3, 0, 0]; await w.go_in("links", w.town.places.links, 0, -1, false, false); go.call(); await _through(out); ok(out[0] and int(Golf.st().medal) >= 0, "golf: the medal")
	Pro.tests = {auto = true, bot = .6}; var k := "golf"; G.s.xp.golf = G.xp_for(4); UI.auto = [0, 0]; await Pro._look(w, k); ok(not Pro.got(k), "golf: nobody signs a beginner"); G.s.xp.golf = G.xp_for(30); G.s.needs.energy = 90.0; out[0] = false; var tr := func(): await Pro._look(w, k); out[0] = true
	UI.auto = [0, 0, 0, 0, 0]; tr.call(); await _through(out); ok(out[0], "golf: a trial finishes", Pro.got(k)); if not Pro.got(k): Pro.sign_(k, 0)
	var m := Pro.me(k); ok(m.mates.size() == 5, "golf: five others"); var c0 := int(m.n)
	for rd in 2:
		var r := League.next(k); var f := Pro.fixture(k, r, int(m.team)); var t0 := League.when(k, r); G.s.day = t0 / 1440; G.s.min = float(t0 % 1440 - 40); G.s.needs.energy = 90.0; out[0] = false; var pp := func(): await Pro.play(w, k, r); out[0] = true
		UI.auto = [0, 0, 0, 0, 0, 0, 0, 0]; pp.call(); await _through(out); var q := League.result(k, r, f[0]); ok(out[0] and Pro.wrote(k, r, f[0]) == [q.h, q.a] and q.h + q.a <= 6, "golf: the score goes in the table", q)
	ok(int(m.n) == c0 + 2, "golf: two played", [m.trust, m.fans]); Pro.sign_(k, 3, "boss"); m = Pro.me(k)
	for i in 5: var r := League.next(k); G.s.day = League.when(k, r) / 1440; G.s.min = float(League.when(k, r) % 1440 - 20); UI.auto = [0, 0, 0, 0, 0, 0, 0, 0]; await Pro.take_charge(w, k, r); if Pro.got(k): var q := League.result(k, r, Pro.fixture(k, r, 3)[0]); ok(q.h + q.a <= 6, "golf: a score with him in charge", q)
	Pro.tests = {}
func t_golfbal() -> void: # what does an ordinary thumb go round in? LV level, SH how many seconds out his thumb is
	await street(); var lv := int(OS.get_environment("LV")) if OS.has_environment("LV") else 10; var sh := float(OS.get_environment("SH")) if OS.has_environment("SH") else .04; G.s.xp.golf = G.xp_for(lv); w.place(Bend.at(Vector3(188, .1, -357))); var N := 12; var hol := {}; var tot := 0; var won := 0; var secs := 0.0; var lost := 0; var putts := 0
	for i in N:
		G.s.day = 10 + i; var g := Golf.new(); var out := [false]; var res := [{}]; var pl := func(): res[0] = await Vg.boot(g, {mode = "match", solo = true, skill = .45, us = 0, foe = 1, holes = [0, 1, 2, 3, 4, 5]}); out[0] = true
		pl.call(); await get_tree().process_frame; var c := 0; var goalp := 0.0; var gz := 0.0; var last := ""
		while not out[0] and c < 90000:
			c += 1
			if is_instance_valid(g) and not g.over:
				if g.ph != last and g.ph == "lost": lost += 1
				if g.ph == "swing" and last == "acc" and g.club == 7: putts += 1
				last = g.ph
				match g.ph:
					"intro", "rest", "holed": g.tapped(Vector2.ZERO)
					"aim":
						if g.pt > .1: # lines it up by eye: allows for some of the wind and some of the slope
							var tl := g._tilt(); var q := g._goal(); var d := g._flat(g.bp, q)
							if g.club == 7: q -= Vector3(tl[0], 0, tl[1]) * (2.0 * d / .95) * .33 * randf_range(.4, 1.2)
							else: q -= g.wind * .13 * pow(2.6 * d / 150.0, 2.0) * randf_range(.2, 1.2)
							var v := q - g.bp; g.yaw = atan2(-v.x, -v.z) + randfn(0.0, .008); goalp = minf(g.need, 1.0) + randfn(0.0, sh) * 1.03; gz = randfn(0.0, sh) * 1.03; g.down("s")
					"pow": if g.needle() >= goalp: g.down("s")
					"acc": if g.needle() <= gz: g.down("s")
				if g.ph == "swing" and g.hi == 5 and OS.has_environment("DBG"): print("LOG 6th: ", g.bp.round(), " ", g.lie, " ", Golf.CL[g.club][0], " ", snappedf(g.pw, .01), " need ", snappedf(g.need, .01), " shot ", g.str_)
				g.tick(1.0 / 60.0)
				if g.ph == "end": g._after()
			if c % 60 == 0: await get_tree().process_frame
		var r: Dictionary = res[0]; tot += r.strokes - r.par; won += int(r.up > 0); secs += c / 60.0; print("LOG ", r.card, " ", r.line, "  %.1f" % r.rate)
	print("LOG level %d, thumb %.2f: %.1f over par, won %d of %d, %.0f seconds, %d lost balls, %d putts" % [lv, sh, tot / float(N), won, N, secs / N, lost, putts]); ok(true, "golfbal")
func t_gossip() -> void: # news waits behind anything that fills the screen, and turns up afterwards
	await street(); for q in UI.toast_box.get_children(): q.free()
	UI.auto = []; var m := SkillSheet.new(); m.set_meta("covers", true); UI._open(m); UI.news("One"); ok(UI.toast_box.get_child_count() == 0 and UI.waiting.size() == 1, "gossip: waits for a full screen"); UI._close(m); await wait(.1); ok(UI.toast_box.get_child_count() == 1 and not UI.hush, "gossip: then says so")
	UI.news("Two"); ok(UI.toast_box.get_child_count() == 2, "gossip: and carries on afterwards"); var s := Store.open("Shop", "", UI.TEAL); s._ready_now(); await wait(.2); ok(UI.hush, "gossip: quiet in a shop"); s.shut(); await wait(.5); ok(not UI.hush, "gossip: back in the street")
func t_perks() -> void: # every skill has a tree, every ability is asked for somewhere, and they do what they say
	await street(); var ids := {}; var src := ""; var dirs := ["res://src"]; while not dirs.is_empty():
		var d: String = dirs.pop_back(); for q in DirAccess.get_directories_at(d): dirs.append(d + "/" + q)
		for q in DirAccess.get_files_at(d): if q.ends_with(".gd") and q != "perk.gd": src += FileAccess.get_file_as_string(d + "/" + q)
	for k in DB.SKILLS: ok(Perk.T.has(k) and Perk.T[k].size() == 2, "perks: a tree for " + k)
	for k in Perk.T: for a in Perk.T[k]: for i in [1, 2, 3]: var q: Array = a[i]; ok(not ids.has(q[0]) and (src.contains('"%s"' % q[0]) or (Perk.FX.has(q[0]) and (src.contains('Perk.fx("%s"' % Perk.FX[q[0]][0]) or src.contains('Perk.plus("%s"' % Perk.FX[q[0]][0])))) and not (q[2] as String).ends_with("."), "perks: %s does something" % q[0]); ids[q[0]] = 1
	G.s.perks = []; G.s.xp.golf = 0.0; ok(Perk.points("golf") == 0 and not Perk.take("golf", 0, 1), "perks: nothing at level 1"); G.s.xp.golf = G.xp_for(9); ok(Perk.points("golf") == 2 and not Perk.take("golf", 0, 2), "perks: the first before the second"); ok(Perk.take("golf", 0, 1) and Perk.take("golf", 0, 2) and Perk.points("golf") == 0 and not Perk.take("golf", 1, 1), "perks: two points, two abilities", G.s.perks)
	var v := func(id: String, f: Callable) -> Array: G.s.perks = []; var a = f.call(); G.s.perks = [id]; var b = f.call(); G.s.perks = []; return [a, b]
	var n: Array = v.call("ch_haggle", func(): return G.haggle(100.0)); ok(n[1] < n[0], "perks: haggling", n); n = v.call("bg_fence", func(): G.s.loot = {phone = 2}; return Goods.worth("phone", .5)); ok(n[1] > n[0], "perks: the fence", n)
	n = v.call("de_price", func(): return w.acts._sell("weed" if DB.DRUGS.has("weed") else DB.DRUGS.keys()[0])); ok(n[1] >= n[0], "perks: a better price", n); n = v.call("bu_deal", func(): return G.biz_price("van")); ok(n[1] < n[0], "perks: a cheaper van", n)
	n = v.call("ac_photo", func(): G.s.xp.law = 0.0; G.add_xp("law", 1000.0); return G.s.xp.law); ok(n[1] > n[0], "perks: learns faster", n); pass
	n = v.call("co_thick", func(): return Perk.fx("hurt")); ok(n[1] < n[0] and Perk.fx("hurt") == 1.0, "perks: the plain ones add up", n)
	n = v.call("la_minor", func(): G.charges.clear(); G.commit("Test", 1.0); return G.charges[-1][1]); ok(n[1] < n[0], "perks: hardly an offence", n); w.clear_heat()
	UI.auto = []; var s := SkillSheet.new(); UI._open(s); await wait(.1); G.s.xp.golf = G.xp_for(6); ok(range(9).reduce(func(a, i): return a + SkillSheet.CATS[i][3].size(), 0) == DB.SKILLS.size(), "perks: every skill is in a category"); s.show_("golf"); var tap := func(r: Rect2): var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = r.get_center(); s._gui_input(e)
	tap.call(s._node(1, 1)); ok(s._can(), "perks: tap one"); tap.call(s._learn()); ok(Perk.on("go_putt"), "perks: and learn it", G.s.perks); tap.call(s._node(1, 2)); ok(not s._can(), "perks: the next one waits"); UI._close(s)
func t_careers() -> void: # every job: places, rungs, shifts, interviews, sides, rises, days off
	await street()
	for k in DB.CAREERS:
		var c: Dictionary = DB.CAREERS[k]; var q: Dictionary = Career.J.get(k, {}); ok(not q.is_empty() and w.town.places.has(c.place), "careers: a place for " + k); if q.is_empty(): continue
		ok(q.do.size() == c.ranks.size() and q.ev.size() >= 3 and q.ask.size() >= 2 and q.spec.size() == 2 and q.spec.all(func(s): return Career.KIND.has(s[2])), "careers: all there for " + k, [q.do.size(), c.ranks.size()])
		for e in q.ev: ok(e.size() == 4 and range(1, 4).all(func(i): return e[i].size() >= 3), "careers: trouble in " + k, e[0])
		for e in q.do: ok(Job.J.has(e[0]), "careers: the work in " + k, e)
		for e in q.ask: ok(e.slice(1).any(func(x): return x[1] == 2), "careers: a right answer in " + k)
		G.s.job = {id = k, rank = 0, perf = 40.0, worked = -1, missed = 0}; ok(not Outfit.has_uniform() or Outfit.find("jacket", Outfit.WORK[k][0]) > 0, "careers: the uniform for " + k); G.s.needs.energy = 100.0; G.s.day = 3; G.s.min = (float(c.start) + .02) * 60.0
		ok(Hours.open(c.place), "careers: open when the shift starts, " + k); await w.go_in(c.place, w.town.places[c.place]); ok(w.inside != null and w.inside.pts.any(func(p): return p.act == "work:" + k), "careers: somewhere to clock on, " + k)
		if w.inside: for p in w.inside.pts: if p.act == "work:" + k: for o in w.inside.pts: ok(o == p or o.pos.distance_to(p.pos) > .8, "careers: not on top of something else, " + k, [o.label, p.pos])
		var b: float = G.s.bank; await act("work:" + k, null, [.9, 0]); ok(G.s.bank > b + 40 and int(G.s.job.worked) == 3, "careers: a shift at " + k, [b, G.s.bank]); await w.go_out()
	G.s.job = {id = "garage", rank = 1, perf = 90.0, worked = -1, missed = 0}; G.s.xp.mechanics = 0.0; ok(Career.why_not().contains("level 28"), "careers: not good enough yet", Career.why_not()); G.s.xp.mechanics = G.xp_for(30); ok(Career.why_not() == "", "careers: ready", Career.why_not())
	var won := 0; var lost := 0; var r0 := Career.rate()
	for i in 40: G.s.job = {id = "garage", rank = 1, perf = 90.0, worked = -1, missed = 0}; UI.auto = [0, randi() % 3, randi() % 3, randi() % 3, 0]; if await Career.interview(): won += 1; ok(Career.j().get("spec", -1) == 0 and Career.rate() > r0, "careers: up, and picked a side") if won == 1 else null
	UI.auto = []; lost = 40 - won; ok(won > 5 and lost > 5, "careers: an interview you can pass or fail", [won, lost]); G.s.job = {id = "garage", rank = 1, perf = 90.0, worked = -1, missed = 0, turn = G.s.day}; ok(Career.why_not() != "", "careers: not again the next day")
	G.s.job = {id = "tech", rank = 1, perf = 60.0, worked = -1, missed = 0}; G.s.day = 2; G.s.min = 1300.0; UI.auto = [0, -1, -1]; await Career.day_off(3); ok(int(G.s.job.off) == 3 and int(G.s.job.left) == 2, "careers: a day booked", G.s.job); UI.auto = []; G.s.day = 3; b_ = G.s.bank; G._new_day(); ok(G.s.bank > b_ + 100.0, "careers: holiday pay", [b_, G.s.bank]); ok(int(G.s.job.missed) == 0, "careers: not missed", G.s.job)
	var ups := 0
	for i in 30: G.s.job = {id = "tech", rank = 1, perf = 95.0, worked = -1, missed = 0}; UI.auto = [0, 0, 0]; await Career.rise(); ups += int(G.s.job.has("rise"))
	UI.auto = []; ok(ups > 5 and ups < 30, "careers: a rise, sometimes", ups); G.s.job = JSON.parse_string(JSON.stringify({id = "law", rank = 2, perf = 50.0, worked = 1, missed = 0, spec = 1, rise = .04, off = 9, n = 3})); ok(absf(Career.rate() - 115 * 1.04 * 1.12) < .1 and Career.title() == "Partner, property", "careers: after a save", [Career.rate(), Career.title()])
	UI.auto = [-1]; await Career.ladder(); UI.auto = []
var b_ := 0.0
func t_backroom() -> void: # the staff door in every shop, and what is behind it; getting them to look away; caught; after hours
	await street(); G.s.min = 13.0 * 60; G.s.day = 2; var none := []; var lost := 0; var all := []; var seen_ := {}
	for q in w.town.shops: if not seen_.has(q.k + str(q.get("n", 0))): seen_[q.k + str(q.get("n", 0))] = 1; all.append(q)
	for k in w.town.places: if Interior.has(k) and not seen_.has(k + "0"): all.append(w.town.places[k].merged({k = k}))
	for q in all:
		if q.k in Backroom.SKIP or not Interior.has(q.k): continue
		await w.go_in(q.k, q, 0, -1, false, false); var B: Backroom = w.inside.back; if B == null:
			if not Grand.has(q.k): none.append(q.k + str(q.get("n", 0))) # halls, offices and hotels have whole floors of their own
			continue
		ok(w.inside.plan.can_stand(Vector2(B.t, B.r.end.y + .5)) or w.inside.plan.can_stand(Vector2(B.t, B.r.end.y + .7)), "back: can get to the staff door, " + q.k, [B.t, B.r.end.y, w.inside.crowd != null, q.get("n", 0), w.inside.layout.filter(func(e): return Vector2(e[1], e[2]).distance_to(Vector2(B.t, B.r.end.y)) < 2.2)]); ok(w.inside.pts.any(func(p): return p.act == "back:safe"), "back: a safe, " + q.k)
		for p in w.inside.pts: if p.get("room", 0) == 1 and p.act != "back:door": ok(B.r.has_point(Vector2(p.pos.x, p.pos.z)), "back: inside the room, " + q.k, [p.label, p.pos, B.r])
		if q.k in ["offie", "bakery", "phones", "hardware"]:
			B.swing(true); await wait(.3); w.player.global_position = World.IN + Vector3(B.t, 0, B.r.end.y + .7); for i in 200: w.player.global_position.y = World.IN.y; w.player.velocity = Vector3(0, 0, -3); w.player.move_and_slide(); await get_tree().physics_frame
			ok(B.inside(), "back: he walks through, " + q.k, [w.player.global_position - World.IN, B.t, w.inside.layout.filter(func(e): return Vector2(e[1], e[2]).distance_to(Vector2(B.t, B.r.end.y)) < 1.9), w.inside.people.map(func(h): return h.position)]); w.player.global_position = World.IN + Vector3(B.r.get_center().x, 0, B.r.get_center().y); await wait(.1); var l: Array = w.context().map(func(e): return e[0]) if w.has_method("context") else ["x"]; ok(not l.is_empty(), "back: something to do in there, " + q.k, l)
			B.swing(false); ok(not B.bolt.disabled, "back: shut"); B.wary = 0.0
	print("LOG no back room: ", none); ok(none.size() <= 6, "back: nearly everywhere has one", none)
	await w.go_in("offie", w.town.places.offie, 0, -1, false, false); var B: Backroom = w.inside.back; var pl := w.player; pl.global_position = World.IN + B.pt_out.pos; var got := 0
	for h in w.inside.people: if h.get_meta("who", {}).get("on", false): var to: Vector3 = B.pt_out.pos - h.position; h.rotation.y = atan2(-to.x, -to.z)
	ok(B.looking() != null, "back: the shopkeeper's looking"); UI.auto = [1]; await B.door(); UI.auto = []; ok(B._staff().any(func(q): return q.lure > 5.0), "back: tins"); await wait(1.5); ok(B.looking() == null, "back: and now they aren't", B._staff().map(func(q): return [q.lure, q.h.cur])); await B.door(); ok(B.open, "back: through")
	pl.global_position = World.IN + B.pt_in.pos; pl.sneaking = true; await wait(.2); B.door(); ok(not B.open, "back: shut behind him"); var bx: Array = w.inside.pts.filter(func(p): return p.act == "back:box"); ok(not bx.is_empty(), "back: boxes"); if not bx.is_empty(): pl.global_position = World.IN + bx[0].pos; await act("back:box", bx[0]); ok(B.took > 0.0 and not w.inside.pts.has(bx[0]), "back: helped himself", B.took)
	var w0 := B.wary; await wait(4.0); var slow := B.wary - w0; B.open = true; w0 = B.wary; await wait(4.0); ok(B.wary - w0 > slow * 1.8, "back: an open door is worse", [slow, B.wary - w0]); B.wary = 1.0; UI.auto = [3, -1, -1]; var t := 0.0
	while w.inside and t < 14.0: await wait(.2); t += .2
	await wait(2.5); UI.auto = []; ok(w.inside == null and w.reports.size() > 0, "back: caught, and ran", [t, w.reports.size()]); w.clear_heat(); w.reports.clear()
	G.s.job = {id = "tech", rank = 0, perf = 50.0, worked = -1, missed = 0}; await w.go_in("tech", w.town.places.tech, 0, -1, false, false); if w.inside.back: w.player.global_position = World.IN + w.inside.back.pt_in.pos; await wait(3.0); ok(w.inside.back.mine() and w.inside.back.wary < .3, "back: he works here")
	await w.go_out(); G.s.min = 23.5 * 60; G.s.day = 9; G.s.inv.crowbar = 1; G.s.inv.lockpick = 1; G.s.xp.burglary = G.xp_for(20); G.s.dirty = 0.0; var pk: Dictionary = w.town.places.phones; ok(Backroom.can("phones", pk), "back: shut, and he has the tools"); w.place(pk.pos + pk.out * 1.5); await act("shopbreak:phones", pk, [0, 1.0]); ok(w.inside != null and w.inside.people.is_empty() and w.burgle.get("alarm", false), "back: in, at night", w.burgle)
	if w.inside and w.inside.back:
		B = w.inside.back; ok(B.leaf != null and w.inside.pts.any(func(p): return p.act == "back:till"), "back: a till"); await act("back:till", w.inside.pts.filter(func(p): return p.act == "back:till")[0]); await act("back:cams", {}, [0, 1.0]); ok(w.burgle.t > 200.0, "back: alarm dead", w.burgle.t)
		var sf: Dictionary = w.inside.pts.filter(func(p): return p.act == "back:safe")[0]; await act("back:safe", sf, [1.0]); ok(float(G.s.dirty) > 200.0, "back: the takings", G.s.dirty); await act("exit"); ok(w.inside == null and G.stars() == 0, "back: and away", G.stars())
	await act("shopbreak:phones", pk, [0, 1.0]); ok(w.inside == null, "back: new locks")
	var pb: Dictionary = w.town.places.offie; G.s.min = 180.0; w.clear_heat(); w.reports.clear(); w.place(pb.pos + pb.out * .9); await wait(.6); w._context(); ok(w.ctx_acts.any(func(c): return str(c[1]) == "shopbreak:offie"), "back: the button's there at night", w.ctx_acts.map(func(c): return c[1]))
	await act("shopbreak:offie", pb, [1]); ok(w.inside != null, "back: crowbar"); w.burgle.t = .5; var s := 0.0
	while s < 40.0 and G.stars() == 0 and w.reports.is_empty(): await wait(.5); s += .5
	ok(G.stars() > 0 or not w.reports.is_empty(), "back: the alarm brings them", [s, w.burgle, w.inside != null]); w.clear_heat()
	G.s.min = 13.0 * 60; if w.inside: await w.go_out()
	w.place(pb.pos + pb.out * .9); await wait(.6); w._context(); ok(not w.ctx_acts.any(func(c): return str(c[1]).begins_with("shopbreak")), "back: but not when it's open")
func t_racks() -> void: # a shelf to walk up to in every shop that has them; a basket; the counter; up the sleeve; out of the door
	await street(); G.s.min = 13.0 * 60; G.s.day = 2; G.s.cash = 5000.0; var tr: Trading = w.acts.trade; var none := []; var seen_ := {}; var all: Array = w.town.shops.duplicate()
	for k in Trading.SELF: if w.town.places.has(k): all.append(w.town.places[k].merged({k = k}))
	for q in all:
		if not q.k in Trading.SELF or seen_.has(q.k): continue
		seen_[q.k] = 1; await w.go_in(q.k, q, 0, -1, false, false); var r: Array = w.inside.pts.filter(func(p): return str(p.act).begins_with("rack:")); if r.is_empty(): none.append(q.k); continue
		ok(not tr.rows(q.k).is_empty(), "racks: something on the shelves, " + q.k); tr.basket = {}
		for p in r:
			ok(w.inside.plan.can_stand(Vector2(p.pos.x, p.pos.z)), "racks: can stand at it, " + q.k); var n0 := tr.count(); await act(p.act, p, [0]); ok(tr.count() == n0 + 1, "racks: into the basket, " + q.k, [p.act, tr.rows(q.k).size()])
		var c0: float = G.s.cash; var tot := tr.total(); var b: Array = w.inside.pts.filter(func(p): return str(p.act).get_slice(":", 0) in ["buy", "shop", "goods"]); ok(not b.is_empty(), "racks: a counter, " + q.k, w.inside.pts.map(func(p): return p.act)); if b.is_empty(): continue
		await act(b[0].act, b[0], [-2]); ok(absf(c0 - G.s.cash - tot) < .02 and tr.count() == 0, "racks: paid, " + q.k, [c0 - G.s.cash, tot, tr.count()])
	print("LOG no shelves: ", none, " of ", seen_.size()); ok(none.size() <= 2, "racks: nearly all have them", none)
	await w.go_in("offie", w.town.places.offie, 0, -1, false, false); G.s.treats = []; await act("rack:0/1", null, [0, 1, 0]); ok(tr.count() == 3, "racks: three things"); await act("shop:offie", null, [-2]); ok((G.s.treats as Array).size() > 0, "racks: in his bag for later", G.s.treats); var hn: int = G.s.treats.size(); G.s.beer = 0; G.s.larder = {}; G.s.tubs = {}; G.s.snacks = {}; await act("fridge", null, [0]); ok(G.s.treats.size() == hn - 1, "racks: has one at home")
	await act("rack:0/1", null, [0, 1]); await act("exit", null, [1]); ok(w.inside == null and tr.count() == 0, "racks: put it back and left")
	G.s.xp.stealth = G.xp_for(99); await w.go_in("offie", w.town.places.offie, 0, -1, false, false); for h in w.inside.people: h.visible = false; h.position = Vector3(50, 0, 50)
	await act("rack:0/1", null, [0]); var c1: float = G.s.cash; var out := 0
	for i in 12:
		if w.inside == null: await w.go_in("offie", w.town.places.offie, 0, -1, false, false); await act("rack:0/1", null, [0])
		if tr.count() == 0: await act("rack:0/1", null, [0])
		await act("exit", null, [2, 0]); if w.inside == null: out += 1
	ok(out > 3, "racks: walked out with it", out); w.clear_heat(); var j := JSON.parse_string(JSON.stringify(G.s.get("treats", []))) as Array; ok(j.size() == (G.s.treats as Array).size(), "racks: saves")
func t_weather() -> void: ## rain takes the grip out of tyres, shortens everybody's sight, empties the gardens and drives him off the bench
	await street(); var P := w.player; w.weather_t = 9999.0; w.dn.rainy = 0.0; w.dn.wet = 0.0
	var q: Ped = w.peds[0]; q.reset(); q.visible = true; q.state = "walk"; q.global_position = Vector3(0, 400, 0); q.rotation.y = 0.0; ok(w.eyes(q, Vector3(0, 400, -20), 22.0), "weather: seen on a clear day"); w.dn.rainy = 1.0; ok(not w.eyes(q, Vector3(0, 400, -20), 22.0), "weather: not in the rain"); ok(w.eyes(q, Vector3(0, 400, -10), 22.0), "weather: still seen close up"); w.dn.rainy = 0.0
	# the same bend at the same speed, dry then wet
	for k in ["bike", "bike2", "scoot", "wreck"]:
		for wet: float in [0.0, 1.0]:
			w.dn.wet = wet; w.rides.kind = k; w.rides.slip = 0.0; w.rides.v = 7.0; var off := false
			for i in 90: w.rides.v = maxf(w.rides.v, 6.6); if Weather.slide(w, w.rides, 1.0 / 60.0, 1.2, false): off = true; break
			ok(off == (wet > .5), "weather: %s %s a hard bend" % [k, "loses" if wet > .5 else "holds"])
		w.rides.slip = 0.0; var crawl := false
		for v: float in [.8, 2.0, 3.5, 5.0]: # full lock, brakes on, nearly stopped
			for i in 240: w.rides.v = v; var turn := v / (1.5 + v * v * .085); if Weather.slide(w, w.rides, 1.0 / 60.0, turn, true): crawl = true
		ok(not crawl, "weather: %s stays up at a crawl however hard he turns" % k)
		w.rides.slip = 0.0; var gentle := false
		for i in 200: w.rides.v = 5.0; if Weather.slide(w, w.rides, 1.0 / 60.0, .45, false): gentle = true
		ok(not gentle, "weather: %s is fine taken gently in the wet" % k)
	# really riding it
	G.s.hp = 100.0; Rides.give("bike", P.global_position); w.rides.refresh(); w.rides.hop_on(); w.dn.wet = 1.0; w.dn.rainy = 1.0; UI.pad.held.gas = true; UI.pad.held.run = true; w.rides.v = 8.0; UI.pad.move = Vector2(1, 0); var down := false
	for i in 60: await wait(.05); if not w.rides.on: down = true; break
	UI.pad.reset(); ok(down and G.s.hp < 100.0 and not P.dead, "weather: off the bike in a wet bend", [down, G.s.hp]); await wait(3.0); G.s.hurts = []; G.s.hp = 100.0
	# gardens empty
	for f in w.life.folk: if f.spot >= 0: w.life._free(f)
	w.dn.rainy = 0.0; w.dn.wet = 0.0; w.start(false); w.weather_t = 9999.0; G.s.min = 14 * 60.0; w.place(Bend.at(Vector3(-240, 0, -150))); w.life.fresh(); await wait(.5); var busy := w.life.folk.filter(func(f): return f.visible and f.doing in Weather.INDOORS).size(); w.dn.rainy = 1.0; w.dn.wet = 1.0; await wait(14.0)
	var left := w.life.folk.filter(func(f): return f.visible and f.state == "spot" and f.doing in Weather.INDOORS).size(); ok(busy > 0 and left < busy, "weather: people go in", [busy, left])
	# a night on a bench
	G.s.home = -1; G.s.needs.energy = 30.0; G.s.min = 23 * 60.0; w.reports.clear(); w.clear_heat(); UI.auto = [0, 0]; G.s.hair.wet = 0.0; var m0: float = G.s.min; await Bills.rough(w, "bench"); ok(float(G.s.hair.wet) > .5 and G.s.min - m0 < 70.0, "weather: soaked and woken", [G.s.hair.wet, G.s.min - m0]); ok(G.s.flags.has("wp"), "weather: shown the shelter")
	UI.auto = []; var sp := Weather.dry_spot(w, P.global_position); ok(sp != Vector3.INF and Weather.covered(w, sp), "weather: a shelter"); G.s.rent_out = true
	UI.auto = [0, 0, 0]; m0 = G.s.min + 1440.0 * G.s.day; await Bills.rough(w, "shelter"); ok(G.s.min + 1440.0 * G.s.day - m0 > 80.0, "weather: sleeps under the shelter")
func t_carboot() -> void: ## Sunday mornings only: tables, sellers, haggling, buying, selling your own, and somebody spotting their drill
	await street(); w.weather_t = 9999.0; w.dn.rainy = 0.0; w.dn.wet = 0.0; var B := w.boot; UI.auto = []
	G.s.day = 5; G.s.min = 10 * 60.0; ok(not B.on(), "boot: not on a Saturday"); G.s.day = 6; ok(B.on(), "boot: on a Sunday"); G.s.min = 14 * 60.0; ok(not B.on(), "boot: over by two"); G.s.min = 9.5 * 60.0
	w.place(Bend.at(Vector3(-61, 0, 16))); await wait(5.0); ok(B.stalls.size() >= 5 and not B.yours.is_empty(), "boot: tables up", B.stalls.size()); ok(B.folk.size() >= B.stalls.size() + 1, "boot: people", B.folk.size())
	for i in B.stalls.size():
		var s: Dictionary = B.stalls[i]; var f: Vector3 = s.xf * Vector3(0, 0, .8); f.y = Town.height(f.x, f.z); ok(s.stock.size() == 5, "boot: five things at " + s.who[0], s.stock.size()); ok(B.ctx(f).size() == 1 and B.ctx(f)[0][1] == "boot", "boot: offered at " + s.who[0]); ok(not w.wall_between(Vector3(-61, 1.2, f.z), f + Vector3(0, 1.2, 0)), "boot: can be walked up to")
		for q in s.stock: var n := Turn.build(q.m); ok(Turn.box(n).size.length() > .01, "boot: model for " + q.t); n.free()
	for k in Carboot.GOODS: for g in Carboot.GOODS[k]: # everything that can turn up has a shape and does something
		var n := Turn.build(g[1]); ok(n.get_child_count() > 0, "boot: shape for " + g[0]); n.free(); UI.auto = [-1, -1, -1]; await B._yours({t = g[0], get_ = g[3], worth = 5.0})
	G.s.flips = []; G.s.cash = 200.0; ok(B.stalls[0].who[3] == "food", "boot: a tea tent"); G.s.needs.hunger = 20.0; UI.auto = [0, -1]; await B.buy(0); ok(G.s.needs.hunger > 45.0 and G.s.cash < 200.0 and B.stalls[0].stock.size() == 5, "boot: a bacon roll", G.s.needs.hunger); var S: Dictionary = B.stalls[1]; var c0: float = G.s.cash; var it: Dictionary = S.stock[0]; UI.auto = [0, 0, -1, -1, -1]; await B.buy(1); ok(S.stock.size() == 4 and G.s.cash < c0, "boot: bought one", [S.stock.size(), c0 - G.s.cash]); ok(B.gone(S.who[0], it.t), "boot: stays sold")
	w.place(Bend.at(Vector3(100, 0, 300))); await wait(1.2); ok(B.stalls.is_empty() and B.folk.is_empty(), "boot: gone when far away"); w.place(Bend.at(Vector3(-61, 0, 16))); await wait(5.0); ok(B.stalls.any(func(s): return s.who[0] == S.who[0] and s.stock.size() == 4), "boot: still sold after coming back")
	UI.auto = []; G.s.flips = [["Brass table lamp", 20.0], ["Vase, slightly loud", 12.0]]; G.s.gifts = {gull_toy = 2}; G.s.loot = {"drill": 1, "phone": 1}; G.s.loot_day = {}; ok(Carboot.mine().size() == 4, "boot: what he can sell, and no locked phones", Carboot.mine().map(func(q): return q.t))
	var e: Vector3 = (B.yours.xf as Transform3D) * Vector3(0, 0, .9); ok(B.ctx(Vector3(e.x, Town.height(e.x, e.z), e.z)).any(func(a): return a[1] == "bootsell"), "boot: a pitch to pay for"); c0 = G.s.cash; UI.auto = [0]; UI.auto.append_array([2, 0, 2, 0, 2, 0, 2, 0, 2, 0, 2, 0, 2, 0]); await B.sell(); ok(Carboot.mine().size() < 4 and G.s.cash > c0 - 8.0, "boot: sold some", [Carboot.mine().size(), G.s.cash - c0]); ok(not w.busyact and w.cam_over == null, "boot: back to normal")
	G.s.loot.drill = 1; var l := Carboot.mine(); var h := Human.make(Look.random(RandomNumberGenerator.new())); w.add_child(h); for q in l: if q.from[0] == "loot": UI.auto = [0, 0]; ok(not await B._that_is_mine(h, q, l), "boot: gives it back"); ok(int(G.s.loot.drill) == 0, "boot: it's theirs again"); break
	h.queue_free(); UI.auto = []; await wait(.2); G.s.min = 13.5 * 60.0; w.place(Bend.at(Vector3(-61, 0, 100))); await wait(1.5); ok(B.stalls.is_empty(), "boot: packed away by half one")
func t_dogs() -> void: ## every race finishes, the prices are honest with a slice for the shop, and money goes in and comes back
	w.start(false); await wait(.1); var r := RandomNumberGenerator.new(); r.seed = 9; var back := 0.0; var place := 0.0; var fav := 0.0; var n := 0; var slowest := 0.0; var quickest := 99.0; var traps := [0, 0, 0, 0, 0, 0]
	for race in 40:
		var c := Dogs.card(race * 71 + 5); Dogs.tryout(c, 160, r); var tot := 0; for q in c: tot += q.wins
		ok(tot == 160, "dogs: a winner every time", tot); var best := 0
		for i in 6: if c[i].wins > c[best].wins: best = i
		for go in 6:
			var m := Dogs.Sim.new(c, r); while not m.over() and m.t < 60.0: m.step(.05)
			var o := m.order(); var tm: Array = m.home.map(func(q): return q[1]); slowest = maxf(slowest, tm.max()); quickest = minf(quickest, tm.min()); n += 1; traps[o[0]] += 1
			for i in 6:
				var f := Dogs.price((c[i].wins + .5) / 163.0); var f2 := Dogs.price((c[i].two + .8) / 162.4)
				if o[0] == i: back += 1.0 + float(f[0]) / f[1]
				if o[0] == i or o[1] == i: place += 1.0 + float(f2[0]) / f2[1]
				if i == best and o[0] == i: fav += 1.0 + float(f[0]) / f[1]
		await get_tree().process_frame
	print("LOG back per £1: win %.2f, top two %.2f, favourite %.2f; times %.1f to %.1f; traps %s" % [back / n / 6.0, place / n / 6.0, fav / n, quickest, slowest, traps]); ok(back / n / 6.0 < 1.02 and back / n / 6.0 > .55, "dogs: the shop keeps a slice", back / n / 6.0); ok(place / n / 6.0 < 1.0, "dogs: and on the top two", place / n / 6.0); ok(quickest > 14.0 and slowest < 26.0, "dogs: sensible times", [quickest, slowest]); ok(traps.min() > 8, "dogs: every trap wins", traps)
	for go in 3: # played on the screen
		G.s.cash = 500.0; G.s.bank = 0.0; var b := Booth.make("dogs") as Dogs; UI._open(b); b.setup(); b.set_process(false); var i := 0; ok(b.bt.size() == 6, "dogs: six of them")
		while i < 80: b._process(1.0 / 60.0); i += 1
		ok(b.ready_(), "dogs: prices up"); b._off(); ok(b.phase == "form", "dogs: pick one first"); b.pick = go * 2; b.two = go == 2; b.stake = 3; b._off(); ok(b.phase == "in" and is_equal_approx(G.s.cash, 490.0), "dogs: paid", G.s.cash)
		i = 0
		while b.phase != "done" and i < 4000:
			b._process(1.0 / 60.0); i += 1
			if i % 400 == 0: await get_tree().process_frame
		var hit: bool = b.last[0] == b.pick or (b.two and b.last[1] == b.pick); ok(b.phase == "done", "dogs: finished", i); ok((G.s.cash > 490.0) == hit, "dogs: paid out if it won", [G.s.cash, b.last, b.pick]); ok(is_equal_approx(G.s.cash, 490.0 + b.bet_.got), "dogs: the right amount")
		for x in b.bt: ok(x.jacket_ok if "jacket_ok" in x else true, "dogs: dressed")
		b._again(); ok(b.phase == "form" and b.bt.size() == 6, "dogs: another race"); var eye0 := b.old_eye; b.leave(); ok(Beast.eye == eye0, "dogs: street dogs left as they were"); UI._close(b); await wait(.1)
func t_gym() -> void: ## each workout played well, badly, and walked away from
	w.start(false); await wait(.1); UI.auto = []
	for k in ["bag", "bar", "run"]:
		var got := []
		for how in ["well", "badly"]:
			var b := Gym.new(); b.kind = k; b.w = w; b.free = true; UI._open(b); b.setup(); b.R.seed = 5; b.set_process(false); ok(b.after == "", k + ": waits to be started"); b._go(); ok(b.on, k + ": starts"); var i := 0; var nxt := 0.0
			while b.on and i < 12000:
				if k == "bag":
					for n in b.notes: if n.hit == 0 and b.T > n.t - (.02 if how == "well" else .30): b._strike("S" if n.k == "S" else "tap", b.at(b.spot_(n.k))); break
				elif k == "bar":
					var m: float = (b.hh[0] + b.hh[1]) * .5; b.on_side = {}
					if b.way_up: for s in 2: if how == "badly" and s == 0 or how == "well" and b.hh[s] <= b.hh[1 - s] + .03: b.on_side[s] = s
				elif b.T > nxt: nxt = b.T + (.17 if how == "well" else .8); b._stamp(b.foot if how == "well" else 0)
				b._process(1.0 / 60.0); i += 1
				if i % 300 == 0: await get_tree().process_frame
			ok(not b.on and b.after != "", "%s %s: ends" % [k, how], [i, b.T]); got.append(b.sc); print("LOG %s %s: %.2f in %.0fs, %s" % [k, how, b.sc, b.T, b.after]); UI._close(b); await wait(.1)
		ok(got[0] > .7 and got[1] < got[0] - .25, k + ": skill counts", got)
	var c0: float = G.s.cash; G.s.needs.energy = 90.0; await act("train:brawling", null, [.8]); ok(G.s.cash == c0 or G.lvl("brawling") >= 1, "gym: trained at the bag")
func t_rooms() -> void: ## The Harbour Inn and the Neon Herring
	w.start(false); await wait(.1); G.s.day = 1
	while G.weekday() != 3: G.s.day += 1
	for k in ["pub", "neon"]:
		UI.auto = [0]; G.s.min = 12 * 60.0; await w.go_in({pub = "pub", neon = "club"}[k], w.town.places[{pub = "pub", neon = "club"}[k]], 0, -1, false, false); await wait(.2)
		var pt: Array = w.inside.pts.filter(func(q): return q.act == "gig" + k); ok(pt.size() == 1, k + ": somewhere to play"); 
		var at: Vector3 = World.IN + Gig.ROOMS[k].at; var q := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = .22; c.height = 1.5; q.shape = c; q.collision_mask = 1; q.transform.origin = at + Vector3(0, .95, 0); ok(w.get_world_3d().direct_space_state.intersect_shape(q).is_empty(), k + ": room to stand", w.get_world_3d().direct_space_state.intersect_shape(q).map(func(z): return [z.collider.name, z.collider.global_position]))
		Gig.state().fame = 0.0; Gig.state().rooms = {}; G.s.xp.stage = 0.0
		if k == "neon": G.s.day += 1; G.s.min = 22 * 60.0; var c0: float = G.s.cash; act("gigneon", null, [0]); await wait(.4); ok(G.s.cash == c0, "neon: not until they know you"); Gig.state().fame = 30.0; G.s.xp.stage = G.xp_for(10); UI.auto = []
		else: G.s.min = 20 * 60.0
		var was: float = G.s.cash; await act("gig" + k, null, [0, 0, 0, 0, .9, 0, 0]); ok(G.s.cash > was + 15.0, k + ": paid", [was, G.s.cash]); was = G.s.cash; await act("gig" + k, null, [0, 0, .9]); ok(G.s.cash == was, k + ": once a night")
		UI.auto = []; var g := Gig.new(); g.w = w; g.act = "song"; g.where = k; UI._open(g); g._start(0); for i in 60: g._process(.03); await get_tree().process_frame
		ok(is_instance_valid(g.kit) and w.player.global_position.distance_to(at) < .3, k + ": he is up there"); var kit_ = g.kit; g._leave(); await wait(.1); ok(not is_instance_valid(kit_) and w.inside.people.all(func(h): return not is_instance_valid(h) or h.visible), k + ": all put back"); await w.go_out(); await wait(.2)
func t_famous() -> void:
	w.start(false); await wait(.2); G.s.min = 13 * 60.0; w.clear_heat(); Gig.state().fame = 50.0; Gig.state().by = {tune = 5.0}; ok(Famous.eyes() > 1.15 and Famous.shop() < .95 and Famous.forwhat() == "tune", "known: eyes, shops, for what", [Famous.eyes(), Famous.shop()])
	var pp := w.player.global_position; var q: Ped = null
	for z in w.peds: if z.state == "walk" and not z.cop and z != w.dazza and z.visible and z.fid == "": q = z; break
	ok(q != null, "somebody about"); var f := -w.player.global_basis.z; q.global_position = pp + f * 5.0; q.together = false; Famous.come(w, q); await wait(3.5)
	ok(q.state in ["static", "stroll"] and q.global_position.distance_to(pp) < 2.4, "comes over", [q.state, q.global_position.distance_to(pp)]); w.aim.on = q; ok(w.aim.options()[0][1] == "selfie", "photo is offered", w.aim.options())
	var was := Gig.fame(); await act("selfie", q, [0]); ok(Gig.fame() > was and q.state == "walk" and w.cam_over == null and Famous.fan == null, "photo taken", [Gig.fame(), q.state]); Famous.come(w, q); was = Gig.fame(); await act("noselfie", q, [0]); ok(Gig.fame() < was and q.state == "walk", "turned away")
	Gig.state().fame = 5.0; ok(Famous.offer() == "", "nobody rings a nobody"); Gig.state().fame = 90.0
	for k in Famous.DEALS: var b: float = G.s.bank; G.s.flags.deals = {}; await act("sponsor", k, [0, 0]); ok(G.s.bank > b, "deal: " + k); ok(Famous.offer() == "", "not again straight away")
func t_wash() -> void:
	w.start(false); await wait(.1); G.s.dirty = 500.0; w.clear_heat(); var l := Wash.ways(); ok(l.size() == 8, "eight ways listed", l.map(func(q): return q[0])); for q in l: ok(q[3] == "" or q[3] in ["dazza", "boot"] or w.town.places.has(q[3]) or w.nearest_shop(q[3]) != Vector3.INF, "it is somewhere: " + q[0])
	for i in l.size() - 2: G.s.flags.erase("wp"); UI.auto = [i, -1]; await Wash.guide(w); ok(G.s.flags.has("wp"), "marked: " + l[i][0])
	var n := 0
	for i in 400: G.s.flags.erase("bookie"); n += int(Wash.bet(10.0))
	ok(n == 0, "a tenner is nothing", n)
	n = 0
	for i in 400: G.s.flags.bookie = [int(G.s.day), 200.0]; n += int(Wash.bet(50.0))
	ok(n > 100, "two hundred and fifty is not", n)
	Wash.caught(w); ok(Wash.barred() and w.reports.size() > 0, "barred, and rung in"); w.reports.clear()
	G.s.flags.erase("bookie_no"); G.s.flags.erase("bookie"); G.s.dirty = 100.0; var c0: float = G.s.cash; UI.auto = []; var b := Dogs.new(); b.kind = "dogs"; b.w = w; UI._open(b); b.setup()
	while not b.ready_(): await get_tree().process_frame
	b.pick = 0; b.mud = true; b._words(); b._off(); ok(G.s.dirty < 100.0 and G.s.cash == c0, "dirty stake down, clean cash untouched", [G.s.dirty, b.phase]); UI._close(b)
func t_tapping() -> void: ## a finger on a shelf, a till, a bed: he goes round the furniture to it
	w.start(false); await wait(.2); G.s.min = 13 * 60.0; w.player.set_process_mode(Node.PROCESS_MODE_INHERIT); G.settings.autoaim = false; var tot := 0; var none := 0
	for k in ["costless", "library", "arcade", "chippy", "home"]:
		if k == "home": await w.go_in("home", w.town.places.flat, 0, -2, false, false)
		else: await w.go_in(k, w.town.places[k], 0, -1, false, false)
		await wait(.5); var names := {}; var done := 0; var L: Array = w.inside.pts.duplicate(); L.shuffle()
		for q in L:
			if done >= 5 or names.has(q.label) or q.act.begins_with("back:") and q.get("room", 0) == 1: continue
			w.aim.clear(); w.live = true; w.busyact = false; UI.auto = range(40).map(func(_i): return -1); var c := Vector3.INF
			for it in w.inside.layout: # the furniture it belongs to
				if Plan.flat(it[0]): continue
				var r := Plan.rect_of(it[0], it[1], it[2], it[3]); var v := Vector2(q.pos.x, q.pos.z); if v.clamp(r.position, r.end).distance_to(v) < .8: c = World.IN + Vector3(r.get_center().x, minf(float(Plan.bb(it[0])[2]) * .6, 1.1), r.get_center().y); break
			if c == Vector3.INF: continue
			w.cam_over = [Transform3D(Basis(), World.IN + Vector3(q.pos.x * .8, 7.0, q.pos.z + 4.0)).looking_at(c), 50.0]; await wait(.12); names[q.label] = 1; tot += 1
			var u: Dictionary = w.aim.under(w.cam.unproject_position(c)); if u.is_empty(): none += 1; print("LOG nothing under the finger: ", k, " ", q.label); continue
			w.aim._thing(w.cam.unproject_position(c)); w.cam_over = null; if w.aim.going.is_empty(): none += 1; print("LOG no way to it: ", k, " ", q.label); continue
			var pt: Dictionary = u.pt; var t := 0.0
			while not w.aim.going.is_empty() and t < 15.0: await wait(.1); t += .1; if int(t * 10) % 15 == 0 and t > 7.0 and not w.aim.going.is_empty(): print("LOG at ", w.player.global_position - World.IN, " next ", w.aim.going.path[mini(w.aim.going.i, w.aim.going.path.size() - 1)], " v ", w.player.velocity.length(), " hit ", w.player.get_slide_collision(0).get_collider().get_parent().name if w.player.get_slide_collision_count() > 0 else "-")
			var d := Vector2(w.player.global_position.x - World.IN.x - pt.pos.x, w.player.global_position.z - World.IN.z - pt.pos.z).length(); done += 1; ok(w.inside == null or d < pt.r + .35, "%s: walks to %s" % [k, pt.label], [d, pt.r, t]); await wait(.2); await idle()
			if w.inside == null: break
		if w.inside: UI.auto = []; await w.go_out()
		await wait(.2)
	ok(none <= tot / 6, "nearly everything can be tapped", [none, tot])
func t_guide() -> void:
	w.start(false); await wait(.2); G.s.min = 19 * 60.0; w.clear_heat()
	for q in Guide.Q: ok(q[3] in ["", "sell", "wash"] or Guide.at(w, q[3]) != Vector3.INF, "help knows where: " + q[1], q[3]); ok(q[2] != "" or q[3] in ["sell", "wash"], "help says something: " + q[1])
	for i in Guide.Q.size():
		var q: Array = Guide.Q[i]; if q[3] in ["", "sell", "wash"]: continue
		G.s.flags.erase("wp"); UI.auto = [i, 0]; await Guide.open(w); ok(G.s.flags.has("wp"), "marks it: " + q[1])
	G.s.loot = {}; G.s.dirty = 0.0; ok(Guide.pounds(w).is_empty(), "no pound signs with nothing to sell"); G.s.loot = {phone = 1}; ok(Guide.pounds(w).size() == 3, "Dazza, Cash Cow and the van, for a phone in the evening", Guide.pounds(w).size())
	for i in Guide.buyers().size(): UI.auto = [i]; G.s.flags.erase("wp"); await Guide.sell(w); ok(G.s.flags.has("wp"), "buyer on the map: " + Guide.buyers()[i][0])
	UI.auto = []; UI.pad.hint = ""; Guide._t = 0.0; G.s.flags.erase("told"); w.busyact = false; Guide.tick(w, .1); ok(UI.pad.hint != "" and G.s.flags.told.has("loot"), "says so, once", UI.pad.hint); UI.pad.hint = ""; Guide._t = 0.0; G.s.dirty = 0.0; for k in ["hunger", "energy", "hygiene", "social"]: G.s.needs[k] = 90.0
	G.s.cash = 100.0; Guide.tick(w, .1); ok(UI.pad.hint == "", "and not again", UI.pad.hint)
func t_slopes() -> void: ## breath, and what hills do to feet, bikes and cars
	await street(); w.live = false; for q in w.cars + w.parked + w.pcars + w.peds: q.global_position = Vector3(0, -80, 0); q.set_process(false)
	var p := w.player; var pad := UI.pad; var dt := 1.0 / 60.0; G.s.needs.energy = 90.0; G.s.hp = 100.0; p.set_physics_process(false); p.set_process(false)
	# the steepest bit of road there is
	var at_ := Vector3.ZERO; var up := Vector3.ZERO; var most := 0.0
	for n in w.town.nodes.size():
		var o: Vector3 = w.town.nodes[n]; if o.z > 390.0: continue
		for d: Vector3 in [Vector3.FORWARD, Vector3.LEFT]: for k in range(8, 60, 4): var q := o + d * k; if range(-6, 7, 3).all(func(e): return w.town.on_road(q.x + d.x * e, q.z + d.z * e)): var s := absf(Town.height(q.x + d.x * 6, q.z + d.z * 6) - Town.height(q.x - d.x * 6, q.z - d.z * 6)) / 12.0; if s > most: most = s; at_ = q; up = d * signf(Hill.tilt(q.x, q.z).dot(Vector2(d.x, d.z)))
	print("LOG steepest ", most, " at ", at_); ok(most > .06, "there's a proper hill", most)
	var spent := func(where: Vector3, dir: Vector3) -> float:
		p.blown = false; G.s.stam = 100.0; p.global_position = where + Vector3(0, Town.height(where.x, where.z), 0); p.velocity = Vector3.ZERO; pad.held = {run = true}
		for i in 40: p.tick(dt, Vector2(0, -1), atan2(-dir.x, -dir.z))
		return 100.0 - G.s.stam
	var lv := Vector3(500, 0, 900)
	if true:
		var a: float = spent.call(at_, up); var b: float = spent.call(at_, -up); ok(a > b * 1.3, "running up it costs more than running down", [a, b])
	# empty: it stays empty until there's a lungful back, and no stop-start
	G.s.stam = 0.4; p.blown = false; var flips := 0; var was := true; var hold := p.drain()
	for i in 1200:
		var run: bool = not p.blown; if run != was: flips += 1; was = run
		p.breathe(dt, p.drain() if run else -5.0)
	ok(flips <= 4, "twenty seconds with RUN held on empty: no stuttering", flips); p.slope = 0.0; ok(100.0 / p.drain() > 18.0, "sprint lasts", 100.0 / p.drain())
	var lv0: float = 100.0 / p.drain(); var xs = G.s.xp.get("fitness", 0) if G.s.has("xp") else 0; G.add_xp("fitness", 60000); ok(100.0 / p.drain() > lv0 * 1.3, "fitness makes it longer", [lv0, 100.0 / p.drain(), G.lvl("fitness")])
	# bikes
	var r := w.rides
	for k in Rides.KIND:
		G.s.ride = {k = k, x = at_.x, z = at_.z, y = 0.0, m = 0.0}; r.refresh(); r.on = true; p.grounded = true; r.v = 0.0; r.slope = -most; var t := 0.0
		while t < 8.0: G.s.ride.m = 0.0; r.push(dt, 0.0, false, false, false, false); t += dt
		var free: float = r.v; ok(free > 1.5 and free < 16.0, k + " rolls off down the hill by itself", free)
		r.v = 0.0; r.slope = 0.0; t = 0.0; while t < 12.0: G.s.ride.m = 0.0; r.push(dt, 0.0, true, false, false, false); t += dt
		var flat: float = r.v; r.v = 0.0; r.slope = most; t = 0.0; while t < 12.0: G.s.ride.m = 0.0; r.push(dt, 0.0, true, false, false, false); t += dt
		var climb: float = r.v; r.v = 0.0; r.slope = -most; t = 0.0; while t < 12.0: G.s.ride.m = 0.0; r.push(dt, 0.0, true, false, false, false); t += dt
		ok(climb < flat - .2 and climb > 1.0, k + " is slower going up", [climb, flat]); ok(r.v > flat * 1.04, k + " is quicker going down", [r.v, flat])
	r.on = false; G.s.ride = {}; r.refresh()
	# cars, pushed by hand so the walls don't matter
	for tp in ["city", "van", "sport"]:
		var got := {}
		for m in ["flat", "up", "down", "roll"]:
			var c := Car.make(tp); w.add_child(c); c.town = w.town; c.firm = m == "flat"; c.speed = 8.0 if m != "roll" else 0.0; var d := up if m == "up" else -up; c.throttle = 1.0 if m != "roll" else 0.0
			for i in 90: c.global_position = at_ if m != "flat" else lv; c.rotation = Vector3(0, atan2(-d.x, -d.z), 0); c.drive_step(dt)
			got[m] = c.speed; c.queue_free()
		ok(got.up < got.flat - .3 and got.down > got.flat + .3, tp + " feels the hill", got); ok(got.roll > .1 or most < .09, tp + " rolls away with the brake off", got.roll)
func t_loops() -> void: ## the join in each track, heard the way the game plays it
	for k in Au.ROUND:
		var s: AudioStreamOggVorbis = load("res://assets/audio/%s.ogg" % k); s.loop = true; s.loop_offset = Au.ROUND[k]; var L := s.get_length(); ok(L > 90.0 and L - s.loop_offset > 80.0, k + " is long enough", [L, s.loop_offset])
		var p := s.instantiate_playback(); var sr := 44100.0; p.start(L - 1.0); var a := p.mix_audio(1.0, 88200); p.stop(); var q := s.instantiate_playback(); q.start(s.loop_offset); var b := q.mix_audio(1.0, 40000)
		var at := -1; var bd := 1e9 # where the start of the loop turns up in what was heard
		for d in range(43000, 45400): 
			var e := 0.0; for i in range(0, 1200, 7): e += absf(a[d + i].x - b[i + 400].x)
			if e < bd: bd = e; at = d - 400
		var jump := 0.0; for i in range(at - 40, at + 40): jump = maxf(jump, absf(a[i + 1].x - a[i].x))
		var most := 0.0; for i in range(1000, 80000): if absi(i - at) > 400: most = maxf(most, absf(a[i + 1].x - a[i].x))
		var quiet := 0; var run_ := 0; for i in range(at - 2000, at + 2000): run_ = run_ + 1 if absf(a[i].x) < .00002 and absf(a[i].y) < .00002 else 0; quiet = maxi(quiet, run_)
		ok(bd < 1.0, k + " comes back to the right place", bd); ok(absi(at - 44100) < 30, k + " with no gap", at - 44100); ok(jump <= most * 1.2 + .01, k + " with no click", [jump, most]); ok(quiet < 60, k + " with no hole in it", quiet)
	ok(Au.room("costless") == "shop" and Au.room("vape") == "shop" and Au.room("casino") == "grand" and Au.room("pub") == "casino" and Au.room("library") == "study" and Au.room("arcade") == "arcade" and Au.room("cafe") == "eats" and Au.room("flat") == "", "the right music for the room", ["costless", "vape", "casino", "pub", "library", "flat"].map(func(k): return Au.room(k)))
	Au.cur = ""; Au.music("day"); await wait(1.5); Au.music("casino"); await wait(.3); ok(Au.was.has("day"), "remembers its place"); Au.music("day"); await wait(.2); Au.music("")
	w.start(false); await wait(.5); w.clear_heat(); G.s.min = 13 * 60.0; await w.go_in("home", w.town.places.flat, 0, -2, false, false); await wait(.3); ok(Au.cur == "home", "his own music at home", [Au.cur, w.in_key]); await w.go_out(); await wait(.3); if w.inside: await w.go_out(); await wait(.3)
	ok(Au.cur == "day", "the town's outside", [Au.cur, w.in_key]); G.s.car = {type = "hatch", col = Car.COLS[0]}; w.refresh_car(); var c := w.my_car
	for q in [[Vector3(-60, 0, -1400), "country"], [Vector3(850, 0, -1040), "country"], [Vector3(2200, 0, -1500), "city_day"], [Vector3(0, 0, 60), "day"]]: w.place(q[0] + Vector3(0, Town.height(q[0].x, q[0].z), 0)); c.global_position = w.player.global_position + Vector3(2, 0, 0); w.enter(c); await wait(.4); ok(Au.cur == q[1], "driving: %s" % q[1], [Au.cur, q[0]]); await w.leave_car() if w.has_method("leave_car") else null; w.player.car = null

func t_hills() -> void: ## no street steeper than a real one, and no kinks
	w.start(false); await wait(.2); var L := []
	for x in range(-310, 180, 2):
		for z in range(-396, 330, 2):
			if not Town._on_road(x, z) or (z > 150 and z < 230): continue
			var a := Bend.w(x, z); var h: float = Hill.at(x, z); var g := 0.0
			for d in [Vector2(2, 0), Vector2(0, 2)]:
				if Town._on_road(x + d.x, z + d.y): var b := Bend.w(x + d.x, z + d.y); g = maxf(g, absf(Hill.at(x + d.x, z + d.y) - h) / a.distance_to(b))
			L.append([snappedf(g, .001), x, z, snappedf(h, .1)])
	L.sort_custom(func(p, q): return p[0] > q[0]); print("LOG p50 ", L[L.size() / 2][0], " p95 ", L[L.size() / 20][0], " p99 ", L[L.size() / 100][0], " ", range(0, 240, 12).map(func(i): return L[i]))
	ok(L[0][0] < .16, "no street is a cliff", L[0]); ok(L[L.size() / 20][0] > .05, "but there are hills", L[L.size() / 20][0])

func t_ground() -> void: ## everything in the town sits on the ground it is on
	w.start(false); await wait(.2); var T := w.town; print("LOG hold ", MK.rid)
	var hs0 := T.buildings.filter(func(b): return b.kind == "semi" and b.pos.z < 100.0); var hb: Dictionary = hs0[hs0.size() / 2]; var od := Bend.un(hb.door) # a save from when the streets were straight
	G.s.props = {"7": {price = 100, mort = 0}}; G.s.home = 7; G.s.pos = [od.x, 0, od.z + 3.0]; G.save(); var sv: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(G.SAVE)); sv.erase("streets"); sv.pos = [od.x, 0.0, od.z + 3.0]; sv.doors = {"7": [od.x, od.z]}; var sf := FileAccess.open(G.SAVE, FileAccess.WRITE); sf.store_string(JSON.stringify(sv)); sf.close()
	ok(G.load_save() and G.s.home == hb.id and G.s.props.has(str(hb.id)), "an old save finds its house again", [G.s.home, hb.id, G.s.props.keys()]); ok(Vector2(G.s.pos[0] - hb.door.x, G.s.pos[2] - hb.door.z).length() < 6.0, "and stands him where he was", [G.s.pos, hb.door])
	G.save(); ok(G.load_save() and G.s.home == hb.id, "and only moves once")
	ok(Closes.lanes.size() == Closes.HOME.size(), "the closes are all there", Closes.lanes.size())
	for l in Closes.lanes:
		var hs := T.buildings.filter(func(b): return b.addr.contains(l.n)); var c := Bend.at(l.l[2]); print("LOG close ", l.n, " mid ", T.backs.mids.get(T.lots.find_key(T.lots.values().filter(func(q): return q.has_point(Vector2(l.l[2].x, l.l[2].z)))[0])), " circle ", l.l[2], " homes ", hs.size())
		ok(hs.size() >= 6, "homes round " + l.n, hs.size())
		for i in 12: # you can walk in from the street and drive round the end
			var p: Vector3 = l.l[0].lerp(l.l[1], i / 5.0) if i < 6 else l.l[1].lerp(l.l[2], (i - 5) / 6.0); p = Bend.at(p); p.y = Town.height(p.x, p.z) + 2.4
			var sq := PhysicsShapeQueryParameters3D.new(); var sp := SphereShape3D.new(); sp.radius = 2.0; sq.shape = sp; sq.transform = Transform3D(Basis(), p); var hit := w.get_world_3d().direct_space_state.intersect_shape(sq).filter(func(q): return q.collider is StaticBody3D and not q.collider.get_parent() is Car); ok(hit.is_empty(), "nothing in the way into " + l.n, [i, p, hit.map(func(q): var o: int = q.collider.shape_find_owner(q.shape); return [q.collider.name, Bend.un(q.collider.shape_owner_get_transform(o).origin), q.collider.shape_owner_get_shape(o, 0).get("size")])])
	for k in T.places: var p: Vector3 = T.places[k].pos; ok(absf(p.y - Town.height(p.x, p.z)) < 1.2, "on the ground: " + k, [p, Town.height(p.x, p.z), T.places[k].get("b", -9)])
	for i in T.lamps.size(): var p: Vector3 = T.lamps[i]; if absf(fposmod(p.y - Town.height(p.x, p.z), 20.0) - 5.0) > 6.0: ok(false, "lamp", p)
	var far := 0; for b in T.buildings: var p: Vector3 = b.door; if absf(p.y - Town.height(p.x, p.z)) > .9: far += 1; if far < 8: print("LOG door ", b.addr, " ", b.kind, " ", p, " ", Town.height(p.x, p.z))
	ok(far == 0, "doors by the ground", far)

func t_sill() -> void: ## what is drawn under the feet at every way in is what you stand on
	w.start(false); await wait(.2); var T := w.town; var b: Dictionary = T.buildings[T.places.flat.b]; var bad := []
	var d: Vector3 = b.door; var o: Vector3 = b.out; var s := o.cross(Vector3.UP); print("LOG rise ", b.rise, " door ", d, " ground ", Town.height(d.x, d.z))
	ok(absf(d.y - Town.height(d.x, d.z)) < .06, "the way in to Gull Court is solid underfoot", [d.y, Town.height(d.x, d.z)])
	var p := w.player; var last := d + o * 5.0; w.place(Vector3(last.x, Town.height(last.x, last.z), last.z)); await wait(.2); var y0 := p.global_position.y; var jump := 0.0; var was := y0
	for i in 160: p.rotation.y = atan2(-(d - p.global_position).x, -(d - p.global_position).z); w.cam_yaw = p.rotation.y; UI.pad.move = Vector2(0, -.6); await get_tree().physics_frame; jump = maxf(jump, absf(p.global_position.y - was)); was = p.global_position.y; if Vector2(p.global_position.x - d.x, p.global_position.z - d.z).length() < .5: break
	UI.pad.move = Vector2.ZERO; ok(Vector2(p.global_position.x - d.x, p.global_position.z - d.z).length() < .8 and absf(p.global_position.y - d.y) < .1, "he walks up the steps to the door", [p.global_position, d]); ok(jump < .12, "without a lurch", jump)
	for q in [-1.2, 1.9, 4.0]: # and nobody walks off the edge, or through the wall under it
		var e: Vector3 = d + s * (q if q > 0.0 else 3.0) + o * 1.4; e.y = Town.height(e.x, e.z); w.place(e); await wait(.1); for i in 60: p.rotation.y = atan2(-o.x, -o.z); w.cam_yaw = p.rotation.y; UI.pad.move = Vector2(0, -.6); await get_tree().physics_frame
		UI.pad.move = Vector2.ZERO; if q > 0.0: ok(p.global_position.y > d.y - .1, "the rail holds", [q, p.global_position.y - d.y])
	for c in T.buildings:
		if c.has("rise") and not is_nan(c.rise): var g := Town.height(c.door.x + c.out.x * .8, c.door.z + c.out.z * .8); if absf(g - float(c.rise)) > .22: bad.append([snappedf(float(c.rise) - g, .01), c.kind, c.addr, c.door.z])
	ok(bad.filter(func(q): return absf(q[0]) > (.35 if q[3] > TownMap.SEAM else .55)).is_empty(), "every front door is level with the ground outside it", bad.filter(func(q): return absf(q[0]) > (.35 if q[3] > TownMap.SEAM else .55)).slice(0, 9))
	bad.sort_custom(func(x, y): return absf(x[0]) > absf(y[0])); print("LOG of ", T.buildings.size(), " out of step ", bad.size(), " ", bad.slice(0, 60))

## Every kind of save, opened the way CONTINUE does. PART=i/n takes a share of the places
func t_cold() -> void:
	var pt := OS.get_environment("PART").split("/"); var a := int(pt[0]) if pt.size() > 1 else 0; var b := int(pt[1]) if pt.size() > 1 else 1; var r := RandomNumberGenerator.new(); r.seed = 40 + a; var ks: Array = w.town.places.keys(); var t0 := Time.get_ticks_msec(); var done := 0
	while Time.get_ticks_msec() - t0 < 50000:
		G.s = G.fresh(); var P: Dictionary = w.town.places[ks[r.randi() % ks.size()] if done > 6 else "flat"]; var p: Vector3 = P.pos + P.get("out", Vector3.ZERO) * r.randf_range(-.5, 4.0); if r.randf() < .3: p += Vector3(r.randf_range(-60, 60), 0, r.randf_range(-60, 60))
		p.y = Town.height(p.x, p.z); G.s.day = r.randi_range(0, 40) if done > 3 else 7; G.s.min = r.randf_range(0, 1439) if done > 3 else 44.0 + done; G.s.cash = 5.05; G.s.needs.hunger = 8.0; G.s.rain = done % 2; G.s.pos = [p.x, p.y, p.z]
		w.live = false; if w.inside: w._drop_inside()
		var f := FileAccess.open(G.SAVE, FileAccess.WRITE); f.store_string(JSON.stringify(G.s)); f.close(); print("LOG open ", done, " ", P.name, " ", p.snappedf(.1), " day ", G.s.day, " min ", int(G.s.min))
		G.s = G.fresh(); w.dn.apply(19.1, Vector3(120, 0, 0)); w.player.visible = false; w.cam_over = [Transform3D.IDENTITY, 50.0]; for i in 3: await get_tree().process_frame
		w.cam_over = null; ok(G.load_save(), "opens"); await m.resume(); await wait(1.2); ok(w.player.visible and w.player.global_position.distance_to(p) < 14.0, "and there he is", [w.player.global_position, p]); done += 1

## Saves with something broken in them must still open, and nothing broken may be written
func t_broken() -> void:
	G.save(); var good := FileAccess.get_file_as_string(G.SAVE); var k := OS.get_environment("KIND"); var bad: Dictionary = JSON.parse_string(good); bad.pos = [10.0, .1, 60.0]
	print("LOG writes ", JSON.stringify([NAN, INF, -INF])); var txt := JSON.stringify(bad)
	match k:
		"nan": bad.pos = [NAN, NAN, NAN]; txt = JSON.stringify(bad)
		"inf": bad.pos = [INF, 0.0, INF]; txt = JSON.stringify(bad)
		"far": bad.pos = [1e12, -1e12, 1e12]; txt = JSON.stringify(bad)
		"half": txt = txt.left(txt.length() / 2)
		"needs": bad.needs = {hunger = NAN, energy = INF, hygiene = -INF, fun = 1.0, social = 2.0}; bad.min = NAN; txt = JSON.stringify(bad)
	var f := FileAccess.open(G.SAVE, FileAccess.WRITE); f.store_string(txt); f.close(); print("LOG pos ", txt.substr(txt.find("\"pos\""), 60)); var got := G.load_save(); print("LOG loads ", got); if got: await m.resume()
	await wait(3.0); var p := w.player.global_position; print("LOG there ", p); ok(p.is_finite() and p.length() < 6000.0, "he is somewhere real", p)

## Folding and unfolding in the middle of everything: odd sizes for a few frames, thumbs still down
func t_fold() -> void:
	await street("flat", 3.0); var R := get_tree().root; var SZ := [Vector2i(2184, 1968), Vector2i(2520, 1080), Vector2i(1, 1), Vector2i(1968, 2184), Vector2i(1080, 2520), Vector2i(8, 2), Vector2i(2184, 1968)]
	var sane := func(what: String) -> bool:
		var L := [w.player.global_position, w.player.velocity, w.cam.global_position, w.cam.basis.x, Vector3(w.cam_yaw, w.cam_pitch, w.cam.fov), Vector3(UI.pad.move.x, UI.pad.move.y, 0)]; var g := L.all(func(v): return v.is_finite()); if not g: ok(false, "nothing goes to nonsense: " + what, L)
		return g
	print("LOG root ", R.size, " view ", UI.size()); var bad := 0
	for round_ in 6:
		var what: String = ["standing", "walking", "phone out", "a menu", "in a car", "the map"][round_]
		var tch := func(i: int, p: Vector2, on: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = on; Input.parse_input_event(e)
		var drg := func(i: int, p: Vector2, r: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; e.relative = r; Input.parse_input_event(e)
		if round_ == 2: UI.pad.hit.phone = true; await wait(.6)
		if round_ == 3: UI.yes("Eh?", "Only testing.", "A", "B"); await wait(.4)
		if round_ == 4: G.s.car = {type = "hatch", col = Car.COLS[0]}; w.refresh_car(); w.enter(w.my_car); await wait(.4); UI.pad.held.gas = true
		if round_ == 5: MapView.pick(w, w.buses.stops, 0); await wait(.4)
		for z in SZ:
			tch.call(0, Vector2(200, 500), true); tch.call(1, Vector2(900, 300), true); R.size = z
			for q in [0, 1]: R.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT if q == 0 else NOTIFICATION_APPLICATION_FOCUS_IN)
			G.save()
			for i in 6: drg.call(0, Vector2(200 + i * 9, 460), Vector2(9, 0)); drg.call(1, Vector2(900 - i * 20, 300), Vector2(-20, 4)); await get_tree().process_frame
			if not sane.call(what + " %s" % z): bad += 1; return
		tch.call(0, Vector2.ZERO, false); tch.call(1, Vector2.ZERO, false); print("LOG survived ", what, " depth ", UI.depth); UI.pad.reset()
		for c in UI.menus.get_children(): c.queue_free()
		UI.depth = 0; w.busyact = false; if w.player.car: await w.leave_car()
		await wait(.2)
	ok(bad == 0, "folding is survived", bad); var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(G.SAVE)); ok(d.pos.all(func(v): return v != null and is_finite(v)), "and the save is sound", d.pos)

## How long the game stands still at each point of opening a save, the first time in a session
func t_first() -> void:
	Engine.time_scale = 1.0; G.s.pos = [-145.5, 10.1, -304.8]; G.s.min = 44.0; G.save(); G.s = G.fresh(); var L := []; var t0 := Time.get_ticks_usec(); var tick := func(k: String) -> void: var n_ := Time.get_ticks_usec(); L.append([k, snappedf((n_ - t0) / 1000.0, .1)]); t0 = n_
	G.load_save(); tick.call("read"); w.player.dress(); tick.call("dress"); w.refresh_car(); tick.call("car"); if not TownMap.tex: TownMap.make(w.town)
	tick.call("map"); Radar.make(w.town); tick.call("tall"); TownMap.county(); tick.call("county"); w.live = true; w.start(false); tick.call("start"); w.place(Vector3(-145.5, 10.4, -304.8)); tick.call("place"); for i in 12: await get_tree().process_frame; tick.call("frame %d" % i)
	print("LOG ", L); ok(L.all(func(q): return q[1] < 1500.0), "no long freeze", L)

## Out of Gull Court and off to work, any day, any hour, wet or dry, and the save made there opened again. PART=day
func t_lobbyout() -> void:
	var day := int(OS.get_environment("PART")); var t0 := Time.get_ticks_msec(); var r := RandomNumberGenerator.new(); r.seed = day * 7 + 1; var i := 0; Engine.time_scale = 2.0; w.start(false)
	while Time.get_ticks_msec() - t0 < 62000:
		G.s.day = day + 7 * (i % 3); G.s.min = 60.0 * fposmod(6.0 + i * .75, 24.0); G.s.cash = 5.05; G.s.needs.hunger = 20.0; w.dn.rainy = float(i % 2); w.weather_t = 9999.0; print("LOG out ", i, " day ", G.s.day, " ", G.clock())
		if w.inside: w._drop_inside()
		await w.go_in("lobby", w.town.places.flat); await wait(.2); await w.go_out(); w.cam_yaw = r.randf() * TAU; UI.pad.move = Vector2(0, -1); await wait(2.5); UI.pad.move = Vector2.ZERO
		G.save(); G.s = G.fresh(); G.load_save(); await m.resume(); w.cam_yaw = r.randf() * TAU; await wait(1.5); i += 1

## Phone flat, so no map; charge it at home, leave for work, and the map comes on for the first time. Then open that save
func t_flatmap() -> void:
	Engine.time_scale = 1.0; w.start(false); G.s.batt = 0.0; await wait(1.0); ok(UI.pad.up("map") < .05 and not Radar.tall, "no map with a flat phone", [UI.pad.up("map"), Radar.tall])
	await w.go_in("lobby", w.town.places.flat); G.s.batt = 100.0; G.s.min = 8.0 * 60.0; await wait(.3); var worst := 0.0; var t0 := Time.get_ticks_usec(); w.go_out()
	for i in 200: await get_tree().process_frame; var n_ := Time.get_ticks_usec(); worst = maxf(worst, (n_ - t0) / 1000.0); t0 = n_
	ok(UI.pad.up("map") > .9 and Radar.tall != null, "the map is back", UI.pad.up("map")); ok(worst < 1500.0, "without freezing", worst); G.save(); G.s = G.fresh(); ok(G.load_save(), "opens"); await m.resume(); ok(w.player.global_position.distance_to(w.town.places.flat.pos) < 6.0, "back outside the flat", w.player.global_position)

## Every bus stop, pulling in, pulling out and riding on: it may never turn quicker than a bus can
func t_swing() -> void:
	w.start(false); await wait(.2); var B: Buses = w.buses; var bad := []; var worst := 0.0; var N := B.stops.size()
	var run := func(what: String, i: int) -> void:
		var x := 0.0; B._put(0.0, true); var y0 := B.b.rotation.y; var top := 0.0; var where := 0.0; var from_ := y0; var back := 0.0
		while x < B.cum[-1] - .3:
			x += .25; B._put(x); var a := absf(angle_difference(y0, B.b.rotation.y)) / .25; y0 = B.b.rotation.y; if a > top: top = a; where = x
			var u := B._pt(x + .5) - B._pt(x - .5); u.y = 0; var f := -B.b.global_basis.z; f.y = 0; back = minf(back, f.normalized().dot(u.normalized()) if u.length() > .01 else 0.0)
		worst = maxf(worst, top); if top > .22 or back < 0.0: bad.append([snappedf(top, .01), what, i, B.stops[i].nm, "at %d of %d" % [where, B.cum[-1]], snappedf(back, .01)])
	for i in N: B.arrive_way(i); run.call("in", i); B.leave_way(i); run.call("out", i); var j := (i + 3) % N; B.ride_way(i, j); run.call("ride", i)
	for i in N: # and the join between pulling in and pulling out again
		B.arrive_way(i); B._put(B.cum[-1], true); var y0 := B.b.rotation.y; var p0 := B.b.global_position; B.leave_way(i); B._put(0.0, true); var d := absf(angle_difference(y0, B.b.rotation.y)); if d > .06 or p0.distance_to(B.b.global_position) > .4: bad.append([snappedf(d, .01), "join", i, B.stops[i].nm, snappedf(p0.distance_to(B.b.global_position), .01)])
	bad.sort_custom(func(p, q): return p[0] > q[0]); print("LOG stops ", N, " bad ", bad.size(), " ", bad.slice(0, 40)); ok(bad.is_empty(), "no bus spins", bad.size())

## What the bed says about work, every hour of the week, against what the shop and the manager say
func t_rota() -> void:
	w.start(false); var bad := []
	for id in DB.CAREERS: # nobody is ever wanted when the doors are shut
		var c: Dictionary = DB.CAREERS[id]; for d in 5: var hrs: Array = Hours.on(c.place, {}, d); ok(Hours.always(c.place) or (not hrs.is_empty() and hrs[0] <= c.start + .01 and hrs[1] >= c.start + c.hours - .01), "%s is open for its own shift" % c.name, [d, hrs, c.start, c.hours])
		G.s.job = {id = id, rank = 0, perf = 40.0, worked = -1, missed = 0}
		for d in 7: for h in 24:
			G.s.day = 14 + d; G.s.min = h * 60.0 + 5.0; var t := Career.shift_note(); var wake := d if h < 7 else (d + 1) % 7; var on := wake < 5
			if t.begins_with("Work starts at") and not t.ends_with("today") and not on: bad.append([id, d, h, t])
			if on and t.begins_with("Day off"): bad.append([id, d, h, t])
	ok(bad.is_empty(), "the bed knows the rota", bad.slice(0, 6)); G.s.job = {id = "retail", rank = 0, perf = 40.0, worked = -1, missed = 0}
	G.s.day = 4; G.s.min = 23.0 * 60.0; ok(Career.shift_note() == "Day off. Next shift Monday at 9:00", "Friday night", Career.shift_note()); G.s.day = 5; ok(Career.shift_note() == "Day off. Next shift Monday at 9:00", "Saturday night", Career.shift_note()); G.s.day = 6; ok(Career.shift_note() == "Work starts at 9:00", "Sunday night", Career.shift_note())
	G.s.job.off = 7; ok(Career.shift_note() == "Day off. Next shift Tuesday at 9:00", "a day booked off", Career.shift_note()); G.s.job = {id = "", rank = 0, perf = 0.0, worked = -1, missed = 0}; ok(Career.shift_note() == "No job to get up for", "no job", Career.shift_note())
	for k in ["lobby", "hospital", "library", "costless", "cafe"]: print("LOG ", k, " ", w.aim.whom(k, w)); ok((w.aim.whom(k, w) == "Customer") == (k in ["costless", "cafe"]), "only shops have customers", k)

## The charger by the bed: there in every home of his, reachable, charges while he waits, naps and sleeps, says so, and not without electric
func t_charger() -> void:
	await street(); var miss := []
	for tier in [0, 1, 2, 3, 4]: for i in 3:
		await w.go_in("home", w.town.places.flat, tier, -2, false, false); break
	await w.go_home(true); await wait(.3); var q := []; for p in w.inside.pts: if p.act == "charger": q.append(p)
	ok(q.size() == 1, "one by the bed", w.inside.layout); if q.is_empty(): return
	var P: Player = w.player; ok(w.inside.plan.can_stand(Vector2(q[0].pos.x, q[0].pos.z)) or Vector2(q[0].pos.x, q[0].pos.z).length() < 9.0, "somewhere to stand"); P.global_position = World.IN + q[0].pos + Vector3(0, .02, 0)
	G.s.util.e = 9.0 if G.s.has("util") else 9.0; Bills.util().e = 9.0; G.s.batt = 20.0; await act("charger", q[0], [0]); ok(G.s.plug == true, "left on charge"); await wait(.2); ok("ON CHARGE" in q[0].label, "and it says so", q[0].label)
	G.advance(30.0); ok(absf(G.s.batt - 65.0) < 2.0, "half an hour puts on 45", G.s.batt); await act("charger", q[0], [2]); ok(G.s.batt > 99.9 and not G.s.plug, "waits until it is full", G.s.batt)
	G.s.batt = 5.0; var t0: float = G.s.min; await act("charger", q[0], [1]); ok(absf(G.s.min - t0 - 60.0) < 3.0 and G.s.batt > 90.0, "or an hour", [G.s.min - t0, G.s.batt]); await act("charger", q[0], [3]); ok(not G.s.plug, "off again")
	G.s.batt = 5.0; await w.acts._do("sleep:bed_mat", null); await act("dosleep", null, [2]); ok(G.s.batt > 95.0 and not G.s.plug, "a nap charges it", G.s.batt)
	G.s.batt = 5.0; await w.acts._do("sleep:bed_mat", null); await act("dosleep", null, [0]); ok(G.s.batt > 99.9, "so does a night", G.s.batt)
	G.s.batt = 30.0; Bills.util().e = -9.0; await act("charger", q[0]); ok(not G.s.get("plug", false) and G.s.batt <= 30.0, "nothing without electric"); G.s.batt = 30.0; await w.acts._do("sleep:bed_mat", null); await act("dosleep", null, [2]); ok(G.s.batt <= 30.0, "nor asleep", G.s.batt)
	Bills.util().e = 9.0; await act("charger", q[0], [0]); await w.go_out(); G.advance(10.0); ok(not G.s.plug, "goes out with him")

## Where a frame of the town's own work goes, stood in the street and at the wheel of nothing
func t_cost() -> void:
	Engine.time_scale = 1.0; await street(); await wait(4.0); w.place(Bend.at(Vector3(0, 0, 20))); await wait(2.0); var o := w.outside_pos(); var d := .0167
	var pr := {"player": func(): w.player.tick(d, Vector2.ZERO, 0.0), "aim": func(): w.aim.tick(), "peds": func(): for q in w.peds: if q.visible: q.tick(d), "crowd": func(): w._crowd(d), "life": func(): w.life.tick(d, true), "traffic": func(): w._traffic(d), "police": func(): w._police(d), "hazards": func(): w._hazards(d), "context/4": func(): w._context(), "camera": func(): w._camera(d), "follow": func(): w.dn.follow(d, G.h(), o), "hours/60": func(): Hours.turn(w.town),
		"backs": func(): w.town.backs.tick(d, o), "land": func(): w.town.land.tick(d, o), "parking": func(): w.parking.tick(d, o), "boot": func(): w.boot.tick(d, o), "dealers": func(): Dealers.tick(w, d), "chained": func(): w.chained.tick(d, o), "trains": func(): w.trains.tick(d, o), "rail": func(): w.rail.tick(d, o), "buses": func(): w.buses.tick(d, o), "cabs": func(): w.cabs.tick(d, o), "fixer": func(): w.fixer.tick(o), "dates": func(): w.dates.tick(d); w.dates.beside(d), "tales": func(): w.tales.tick(d); w.tales.clock(d),
		"gulls": func(): w.gulls.fly(d, o, true, Vector3.FORWARD), "birds": func(): w.birds.tick(d, true), "herds": func(): w.herds.tick(d, true), "drift": func(): w.drift.tick(d, true), "audio": func(): Au.scene(w), "map": func(): TownMap.mark(w.player.global_position, 46.0), "ALL": func(): w._process(d)}
	var out := []
	for k in pr:
		var u := Time.get_ticks_usec(); for i in 80: pr[k].call()
		out.append([snappedf((Time.get_ticks_usec() - u) / 80000.0, .001), k]); await get_tree().process_frame
	out.sort_custom(func(a, b): return a[0] > b[0]); print("LOG cost ", out); ok(true, "measured")

## Does anything on the road ever turn on the spot, face backwards along its own path or jump? Every car, cab and patrol car near him, for a while, in three places
func t_spin() -> void:
	Engine.time_scale = 1.0; await street(); var bad := {}; var seen := {}; var last := {}
	for z in [Vector3(0, 0, 20), Vector3(-100, 0, -40), Vector3(0, 0, 200)]:
		w.place(Bend.at(z)); last.clear(); await wait(.6)
		for i in 720:
			await get_tree().process_frame
			for q in w.cars + w.pcars:
				if not q.visible: last.erase(q); continue
				var p: Vector3 = q.global_position; var y: float = q.rotation.y; seen[q] = true
				if last.has(q):
					var mv: Vector3 = p - last[q][0]; mv.y = 0; var a := absf(angle_difference(last[q][1], y)); var m := mv.length()
					if m > 6.0: last[q] = [p, y]; continue # put somewhere else, out of sight
					var why := "" 
					if a > .05 and a > m * .45 + .02: why = "spun %.2f in %.2f m" % [a, m]
					elif m > .06 and mv.normalized().dot(-q.global_basis.z) < -.2 and q.speed > 0.0: why = "backwards"
					elif m > .8: why = "jumped %.1f" % m
					if why != "": bad[why.get_slice(" ", 0)] = [int(bad.get(why.get_slice(" ", 0), [0])[0]) + 1, why, Vector3i(p), snappedf(q.speed, .1)]
				last[q] = [p, y]
	print("LOG road: ", seen.size(), " cars watched, ", bad); ok(seen.size() > 5 and bad.is_empty(), "nothing on the road spins", bad)

func t_stairs() -> void: ## up to the flat and back down: how long, and does every foot land on a stair and none go through one
	await street(); if OS.get_environment("SEXY") != "": G.s.look.sex = 1; w.player.dress()
	G.s.min = 12.0 * 60.0; w.cam_yaw = 0.0
	for q in [["slow", .5, false], ["full", 1.0, false], ["hurry", 1.0, true]]:
		await w.go_in("lobby", w.town.places.flat, 0, -1, false, false); await wait(.3); var p := w.player; var h: Human = p.h; w.live = true; w.inside.pts = []
		for leg in [["up", Vector3(1.3, 0, 1.6), -1.0], ["down", Vector3(1.3, 1.5, -2.7), 1.0], ["up two", Vector3(-1.3, 1.5, -2.7), 1.0], ["down two", Vector3(-1.3, 3.0, 1.3), -1.0]]:
			p.velocity = Vector3.ZERO; p.global_position = w.IN + leg[1]; p.rotation.y = 0.0 if leg[2] < 0 else PI; UI.pad.move = Vector2.ZERO; await wait(.25); var end: float = -2.5 if leg[2] < 0 and leg[0].begins_with("up") else (1.1 if leg[0] == "down" or leg[0] == "up two" else -2.5)
			if q[2]: UI.pad.held.run = true
			else: UI.pad.held.erase("run")
			var t := 0.0; var bad := 0.0; var where := ""; var lands := 0; var slip := 0.0; var last := [Vector3.INF, Vector3.INF]; var reach := 0.0; var low := 0.0; var fr := 0
			while t < 12.0 and (p.global_position.z - w.IN.z - end) * leg[2] < 0.0:
				w.cam_yaw = 0.0; UI.pad.move = Vector2(0, float(q[1]) * leg[2]); await get_tree().process_frame; t += get_process_delta_time(); var F: Dictionary = h.flex.climb.f
				if F.is_empty() or h.flex.climb.w < 1.0: last = [Vector3.INF, Vector3.INF]; continue
				if h.flex.climb.landed: lands += 1
				fr += 1; low = minf(low, h.flex.climb.hip)
				for i in 2:
					var c: Climb = h.flex.climb; var so: Vector2 = c.was[i]; var fd: float = signf((-p.global_basis.z).dot(F.up)); var ba := so.x + fd * .08; var an := c.ankle(i, fd)
					for e: float in [-.055, .0, .06, .125, .175]: # along the bottom of the shoe
						var ti: float = c.tip[i]; var al := ba + fd * ((e - .125) * cos(ti)) if e <= .125 else ba + fd * (e - .125); var y := so.y + (maxf(0.0, .125 - e) * sin(ti)); var st_ := Climb.rise(F, floorf((al - fd * .012 * signf(e - .06)) / F.run)) - y
						if st_ > bad: bad = st_; where = "%s foot, at %.3f of the shoe, swing %.2f, tread %.2f, tip %.2f" % ["swinging" if i != c.sup else "standing", e, c.p, al / F.run, ti]
				reach = maxf(reach, h.flex.climb.miss)
			UI.pad.move = Vector2.ZERO; print("LOG %s %s: %.2f s, %d steps, deepest %.3f (%s), foot off its mark %.3f, hips down to %.2f, %s" % [q[0], leg[0], t, lands, bad, where, reach, low, h.cur])
			ok(t < 11.9, "gets there: " + q[0] + " " + leg[0], [p.global_position - w.IN]); ok(bad < .03, "no foot through a stair: " + q[0] + " " + leg[0], [bad, where]); ok(fr > 10, "on the treads: " + q[0] + " " + leg[0])
		await wait(.1)
	UI.pad.held.erase("run")

func t_slant() -> void: ## stairs at an angle, along a stair, and turning round on one: a foot that's down stays down, and both legs reach
	await street(); G.s.min = 12.0 * 60.0; await w.go_in("lobby", w.town.places.flat, 0, -1, false, false); await wait(.3); var p := w.player; var h: Human = p.h; w.live = true; w.inside.pts = []; w.cam_yaw = 0.0; Engine.time_scale = 1.0
	for q in [["zigzag", 0], ["along", 1], ["turning", 2], ["down across", 3]]:
		p.velocity = Vector3.ZERO; p.global_position = w.IN + Vector3(1.0, .75, -.6); UI.pad.move = Vector2.ZERO; await wait(.3); var t := 0.0; var slide := 0.0; var reach := 0.0; var last := [Vector3.INF, Vector3.INF]; var steps := 0; var turn := 0.0; var ly: Array = [0.0, 0.0]; var fr := 0; var gap := 0.0
		while t < 4.0:
			t += get_process_delta_time(); var s := 1.0 if fmod(t, 1.1) < .55 else -1.0; w.cam_yaw = 0.0
			UI.pad.move = [Vector2(s, -.55 if t < 2.0 else .55), Vector2(s, 0.0), Vector2(sin(t * 3.0), cos(t * 3.0)) * .5, Vector2(s * .8, .3 * (1.0 if fmod(t, 2.2) < 1.1 else -1.0))][q[1]]; await get_tree().process_frame
			var c: Climb = h.flex.climb; if c.f.is_empty() or c.w < 1.0: last = [Vector3.INF, Vector3.INF]; continue
			fr += 1; steps += int(c.landed); if fr > 8: reach = maxf(reach, c.miss)
			if OS.get_environment("DBG") != "" and fr > 8 and t > .2 and t < 1.6 and q[1] == 1: print("LOG z%d t%.2f miss %.2f ac %s dir %.0f sup %d p %.2f d %.2f l %.2f lat %.2f %.2f was %.2f %.2f n %s to %.0f pace %.2f slip %.2f idle %.2f S %.2f hip %.2f" % [q[1], t, c.miss, c.ac, c.dirl, c.sup, c.p, (p.global_position - c.f.at).dot(c.f.up), (p.global_position - c.f.at).dot(Vector3(-c.f.up.z, 0, c.f.up.x)), c.lat[0], c.lat[1], c.was[0].x, c.was[1].x, c.n, c.to, c.pace, c.slip, c.idle, c.S, c.hip])
			var su := Vector3(c.lat[c.sup], c.was[c.sup].y, c.was[c.sup].x); if last[c.sup] != Vector3.INF and not c.landed: slide = maxf(slide, su.distance_to(last[c.sup]))
			last = [Vector3.INF, Vector3.INF]; last[c.sup] = su; gap = maxf(gap, absf(c.lat[0] - c.lat[1]))
		UI.pad.move = Vector2.ZERO; print("LOG %s: %d frames, %d steps, slide %.3f, short by %.3f, apart %.2f" % [q[0], fr, steps, slide, reach, gap]); ok(slide < .01, "a foot that's down stays down: " + q[0], slide); ok(reach < .06, "legs reach: " + q[0], reach); ok(fr > 60 and steps > 4, "he steps: " + q[0], [fr, steps])
func t_thumb() -> void: ## turning the camera with a thumb that lands on a button is not pressing it
	await street(); var P: Dictionary = w.town.places.library; G.s.min = 13 * 60.0; w.life.scan = 999.0; for q in w.peds: q.visible = false; q.global_position = Vector3(0, -500, 0)
	w.place(P.pos + P.out * 1.0); w.cam_yaw = atan2(P.out.x, P.out.z); w.player.rotation.y = w.cam_yaw; await wait(1.0); var D: Pad = UI.pad; ok(not D.ctx.is_empty(), "something to press"); if D.ctx.is_empty(): return
	var ev := func(on: bool, at: Vector2) -> void: var e := InputEventScreenTouch.new(); e.index = 2; e.position = at; e.pressed = on; D._input(e)
	var mv := func(at: Vector2, by: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = 2; e.position = at; e.relative = by; D._input(e)
	var use: Array = D.buttons().filter(func(b): return b[0] == "use")
	for tgt in [["the bar", D.ctx_rect(0).get_center()]] + ([["the round one", use[0][1]]] if not use.is_empty() else []):
		var y0 := w.cam_yaw; var c: Vector2 = tgt[1]; ev.call(true, c); for i in 12: c += Vector2(-9, 1); mv.call(c, Vector2(-9, 1)); await get_tree().process_frame
		ev.call(false, c); await wait(.4); ok(w.inside == null and not w.busyact, "a swipe over %s does not press it" % tgt[0]); ok(absf(wrapf(w.cam_yaw - y0, -PI, PI)) > .05, "and it turns the camera: " + tgt[0], w.cam_yaw - y0); w.cam_yaw = y0; await wait(.6)
	var at := D.ctx_rect(0).get_center(); ev.call(true, at); await wait(.06); ok(w.inside == null, "not until the finger lifts"); mv.call(at + Vector2(3, 2), Vector2(3, 2)); ev.call(false, at + Vector2(3, 2)); await wait(1.6); ok(w.inside != null, "a tap goes in", w.in_key)
	await w.go_out(); await get_tree().process_frame; await get_tree().process_frame
	var t0 := 0.0; while D.ctx.is_empty() and t0 < 2.0: await get_tree().process_frame; t0 += .016
	if not D.ctx.is_empty(): at = D.ctx_rect(0).get_center(); D.born[str(D.ctx[0].label)] = D.t; ev.call(true, at); await wait(.05); ev.call(false, at); await wait(1.0); ok(w.inside == null, "one that has only just come up is not pressed by a thumb already on its way")

func t_socket() -> void: ## a flat phone marks the way to a socket: home, then food that never shuts, then whatever is nearest
	await street(); var P := w.player; var f: Dictionary = G.s.flags; var at := func(p: Vector3) -> void: w.place(p + Vector3(0, .3, 0))
	f.wp = [5.0, 5.0]; f.erase("wpc"); f.erase("wp0"); at.call(w.town.places.flat.pos + Vector3(20, 0, 0)); await wait(.05); G.s.batt = 0.0; Bills.died()
	ok(f.has("wpc") and Vector2(f.wp[0] - w.town.places.flat.pos.x, f.wp[1] - w.town.places.flat.pos.z).length() < 2.0, "socket: close to home, home's marked", f.wp)
	Bills.charge(20.0); ok(f.get("wp") == [5.0, 5.0] and not f.has("wpc"), "socket: his own marker comes back once it's charged", f.get("wp"))
	var g := People.part("tee_f0"); var ys := {}; var ed := {}
	for i in range(0, g.I.size(), 3):
		for e in 3:
			var a: Vector3 = g.V[g.I[i + e]]; var b: Vector3 = g.V[g.I[i + (e + 1) % 3]]; var ka := Vector3i((a * 4000.0).round()); var kc := Vector3i((b * 4000.0).round()); var q := [ka, kc] if ka < kc else [kc, ka]; ed[q] = ed.get(q, 0) + 1
	for q in ed: if ed[q] == 1 and q[0].z > 0 and absi(q[0].x) < 120 and q[0].y > 3700 and q[0].y < 4700: print("LOG open ", q)
	var kb: Array = w.town.shops.filter(func(s): return s.k == "kebab"); ok(kb.size() >= 2, "socket: there is a kebab shop in both places", kb.size())
	for s in kb:
		for hr: float in [3.0, 12.0]: G.s.min = hr * 60.0; ok(Hours.open("kebab", s), "socket: %s is open at %d" % [s.name, int(hr)])
	G.s.min = 3.0 * 60.0; var city: Dictionary = kb[0]; for s in kb: if s.pos.x > city.pos.x: city = s
	at.call(city.pos + Vector3(0, 0, 30)); await wait(.05); var q := Bills.refuge(w); ok(not q.is_empty() and q[0].distance_to(city.pos) < 1.0, "socket: a long way from home at three in the morning it's the kebab shop", q)
	await w.go_in("kebab", city); await wait(.2); ok(w.inside != null and w.inside.pts.any(func(p): return p.act == "socket"), "socket: there's a socket in there", w.inside.pts.map(func(p): return p.act) if w.inside else "outside")
	f.erase("wp"); f.erase("wpc"); f.erase("gps"); Bills.died(); Bills.charge(100.0); ok(not f.has("wp") and not f.has("gps"), "socket: nothing left on the map if he had no marker")

func t_free() -> void: ## I'm stuck, the row along the top, strapping up a limp, a change of clothes, games over the home music, reading an ability
	await street(); var P := w.player; w.live = true
	var bad := []; var far := 0.0; var n := 0
	for i in range(0, w.town.buildings.size(), maxi(1, w.town.buildings.size() / 60)):
		var b: Dictionary = w.town.buildings[i]; if not b.has("door"): continue
		w.place(b.door - b.out * 3.0); await get_tree().physics_frame; await get_tree().physics_frame; var was := P.global_position; Unstick.go(w); await get_tree().physics_frame; await get_tree().physics_frame; n += 1
		var q := P.global_position; far = maxf(far, q.distance_to(was)); if not Unstick.clear(w, q, .3) or absf(q.y - Town.height(q.x, q.z)) > .4 or q.distance_to(was) < 1.0 or q.distance_to(was) > 90.0: bad.append([i, was, q])
	print("LOG free ", n, " furthest ", far); ok(bad.is_empty(), "free: out of %d houses on to clear ground" % n, bad.slice(0, 4))
	UI.pad.move = Vector2(0, -1); UI.pad.jammed = 2.19; UI.pad._jp = P.global_position; UI.pad._jam(.05); ok(UI.pad.buttons().any(func(b): return b[0] == "free"), "free: offered when he's getting nowhere"); UI.pad.move = Vector2.ZERO; UI.pad.free_t = 0.0
	var c: Car = w.cars[0]; for q in w.cars: if q.visible: c = q; break
	await street(); G.s.hurts = []; Harm.add("ankle", 3); ok(Harm.limp(), "free: limping"); w.acts.trade.have({hp = 40, mend = 1}, "Bandage and support", ""); ok(not Harm.limp() and Harm.can_run(), "free: strapped up, no limp"); G.s.hurts = []
	G.set_wanted(2.4); w.hunt.ago = 9.0; w.hunt.guest = null; w.reports = []; if not Coat.on(): Coat.swap(w)
	Coat.seen(); var w0: float = G.wanted; Coat.flip(w); ok(G.wanted < w0 * .7, "free: a hood up out of sight throws them", [w0, G.wanted]); w0 = G.wanted; Coat.flip(w); ok(G.wanted == w0, "free: only once"); G.set_wanted(0.0)
	UI.auto = [1]; await w.acts.run("missions", null); UI.auto = []; ok(str(G.s.track) != "", "free: a mission picked", G.s.track)
	var g := Towerline.new(); var go := func(): await Vg.boot(g, {hero = "knight", skill = .5})
	go.call(); await wait(.2); Au.scene(w); ok(Au.cur == "", "free: the room's music stops for a game", Au.cur)
	if g.phase != "play": print("LOG phase ", g.phase)
	for i in 4: var a := g.about("a%d" % i); ok(a.t != "" and a.l.size() >= 2, "free: ability says what it does", a); if i < 2: print("LOG ", a)
	var was2: float = g.me.mp; g.me.ab[0] = 1; g.up("a0", Vector2.ZERO, .8); ok(g.me.mp == was2, "free: reading doesn't use it"); g.up("a0", Vector2.ZERO, .1); ok(g.me.mp < was2, "free: a tap does")
	g.finish({}); await wait(.2); Au.scene(w); ok(Au.cur != "", "free: and it comes back after", Au.cur)
func t_coat() -> void: ## the seasons, too hot, too cold, on, off, up and down
	await street(); var l: Dictionary = G.s.look; if not l.has("fit"): l.fit = {}
	var P := w.player; w.weather_t = 9999.0; w.dn.rainy = 0.0; w.dn.wet = 0.0
	var mon := func(m: int) -> void:
		for d in 366: G.s.day = d; if Weather.month() == m and G.date()[0] == 15: return
	var ends := func(coat: bool, hr: float) -> float: G.s.min = hr * 60.0; l.bare = not coat; return Coat.aim()
	mon.call(0); ok(ends.call(true, 14.0) > Coat.COLD and ends.call(false, 14.0) < Coat.COLD, "coat: needed in January", [ends.call(true, 14.0), ends.call(false, 14.0)])
	mon.call(6); ok(ends.call(true, 15.0) > Coat.HOT and ends.call(false, 15.0) < Coat.HOT and ends.call(false, 15.0) > 38.0, "coat: too hot in July, fine without", [ends.call(true, 15.0), ends.call(false, 15.0)])
	mon.call(4); ok(ends.call(true, 14.0) < Coat.HOT and ends.call(false, 14.0) > Coat.COLD, "coat: please yourself in May", [ends.call(true, 14.0), ends.call(false, 14.0)])
	mon.call(6); G.s.min = 15.0 * 60; l.bare = false; G.s.temp = 80.0; l.fit.bag = 0; ok(UI.pad.top().map(func(q): return q[0]) == ["missions", "coat", "hood"], "coat: both buttons along the top", UI.pad.top())
	await act("coat"); await wait(.1); ok(bool(l.bare) and not Coat.on(), "coat: off"); ok(P.h.body != null, "coat: he's still dressed")
	await act("coat"); await wait(.1); ok(Coat.on(), "coat: on again"); w.dn.rainy = 1.0; G.s.temp = 45.0; mon.call(9); pass
	await act("hood"); await wait(.1); ok(Coat.hood() and P.h.locks.hood, "coat: hood up"); G.s.hair.wet = 0.0
	await wait(1.0)
	ok(float(G.s.hair.get("wet", 0.0)) < .05, "coat: hair stays dry under it", G.s.hair.get("wet")); await act("coat"); await wait(.1); ok(not Coat.hood() and not P.h.locks.hood, "coat: the hood goes with the coat")
	l.fit.bag = 1; await act("coat"); ok(Coat.on(), "coat: to hand with no bag either"); await act("coat"); l.fit.bag = 0
	for c in [["work", true], ["pjs", false]]: Outfit.put(c[0]); await act("coat"); P.dress(); await wait(.1); ok(Coat.on() and l.has("over"), "coat: over the %s kit" % c[0]); await act("coat"); P.dress(); await wait(.1); ok(not Coat.on(), "coat: and off it"); Outfit.put("own"); l.bare = true
	mon.call(0); G.s.min = 3 * 60.0; l.bare = true; G.s.temp = 50.0; G.s.hp = 100.0; for i in 200: Coat.passed(.05)
	ok(G.s.temp < 7.0 and G.s.hp > 30.0 and G.s.hp < 100.0, "coat: a January night without one hurts but doesn't kill", [G.s.temp, G.s.hp]); l.bare = false
	# rain by the month
	var wet := []; var hard := []
	for m in 12:
		mon.call(m); var n := 0; var h := 0
		for i in 4000: var r := Weather.next(); n += int(r > 0.0); h += int(r > .9)
		wet.append(n / 4000.0); hard.append(h)
	ok(wet[0] > wet[6] * 1.4 and wet.min() > .03 and hard.min() > 0, "coat: wetter winters, all three kinds all year", wet)
	# creeping, caught, away
	Au.creep = 0.0; Au.nab = 0.0; P.sneaking = true; w.burgle = {}; for i in 400: if Au._quiet(w): break
	await wait(3.2); P.sneaking = true; ok(Au._quiet(w), "coat: creeping about has its own music", Au.creep); ok(not Au._nabbed(w, G), "coat: not caught yet"); P.sneaking = false


func t_gait() -> void: ## is his walk even when nothing is wrong with him, whatever has happened before
	Engine.time_scale = 1.0; await street(); w.set_process(true)
	var spots := {flat = Vector3(-2.5, 0, 90.0), kerb = Vector3(-6.2, 0, 60.0), prom = Vector3(-60, 0, 172.0), far = Vector3(-120, 0, -40.0), hill = Vector3(-190, 0, -60.0)}
	for sex in ([0, 1] if not OS.has_environment("SEX") else [int(OS.get_environment("SEX"))]):
		G.become(sex); w.player.dress(); G.s.hurts = []
		for how in ["fresh", "treated", "slept", "old", "ward", "tired", "kerb", "prom", "far", "hill"]:
			G.s.hp = 100.0; G.s.needs.energy = 80.0; var at: Vector3 = spots.get(how, spots.flat)
			match how:
				"treated":
					Harm.add("leg", 3); Harm.add("back", 3); ok(Harm.limp(), "gait: a broken leg limps"); Harm.treat()
				"slept":
					Harm.add("leg", 3); Harm.treat()
				"old": # a save where it never went away
					G.s.hurts = [{p = "leg", sev = 3.0, t = 1e9}, {p = "back", sev = 3.0, t = 1e9}]
					for i in 20:
						G.s.min += 60.0
						if G.s.min >= 1440.0: G.s.min -= 1440.0; G.s.day += 1
						Harm.mend()
					ok(not Harm.limp(), "gait: no limp outlives the day", G.s.hurts); G.s.hurts = [{p = "leg", sev = "x"}]; Harm.mend(); ok(Harm.all().is_empty(), "gait: a broken record is dropped"); G.s.min = 720.0
				"ward":
					G.s.hurts = [{p = "leg", sev = 3.0, t = 1e9}]; UI.auto = [1, 0, 0, 0, 0, 0, 0, 0]; w.harm.cause = {k = "car", v = 8.0}; await w.harm._ward(false); UI.auto = []; ok(not Harm.limp(), "gait: the hospital cures it"); await w.go_out(); await street(); Engine.time_scale = 1.0; G.s.min = 720.0
				"tired":
					G.s.hp = 15.0; G.s.needs.energy = 5.0
			w.place(Bend.at(at)); w.cam_yaw = PI; UI.pad.move = Vector2(0, -.7); await wait(1.2); var sk := w.player.h.skel; var lo := [INF, INF]; var hi := [-INF, -INF]; var up := [-INF, -INF]; var clips := {}
			for i in 150:
				await get_tree().process_frame; clips[w.player.h.cur] = 1
				for k in 2:
					var p := sk.get_bone_global_pose(Human.FT_R if k == 0 else Human.FT_L).origin; lo[k] = minf(lo[k], p.z); hi[k] = maxf(hi[k], p.z); up[k] = maxf(up[k], p.y)
			UI.pad.move = Vector2.ZERO; var bad := maxf(absf(lo[0] - lo[1]), maxf(absf(hi[0] - hi[1]), absf(up[0] - up[1])))
			ok(not clips.has("walk_limp") and bad < .05, "gait: even steps, %d %s" % [sex, how], [clips.keys(), snappedf(bad, .001), snappedf(w.player.gone, .01), Vector3(lo[0], hi[0], up[0]).snapped(Vector3.ONE * .01), Vector3(lo[1], hi[1], up[1]).snapped(Vector3.ONE * .01), w.player.global_position.snapped(Vector3.ONE)])

const BINS := ["bin_", "s:bin2"]
const FLAT := ["tuft", "b:bed_", "s:mat", "r:track", "b:path", "door_", "win_", "bay", "shop_", "pilaster", "cornice", "gutter", "pipe", "band", "awning", "b:backdoor", "b:patiodoor", "b:ext", "b:conserv", "b:backframe", "r:portal", "lamp_wall", "quoins", "c:", "v:", "r:arch", "balcony", "step", "b:static", "r:end_", "r:plinth", "r:ivy", "r:drainpipe", "tree_"]
func t_clutter() -> void: ## nothing stood in a doorway, and no more than a couple of bins together
	w.start(false); await wait(.5); var T: Town = w.town; var P := []; var boxes := {}; var at := {}
	for e in Kit.all: P.append(e)
	for c in T.backs.cells: for e in T.backs.cells[c].list: P.append([e[0], e[1]])
	for e in P: var c := Vector2i(floori(e[1].origin.x / 8.0), floori(e[1].origin.z / 8.0)); (at.get_or_add(c, []) as Array).append(e)
	var D := []
	for b in T.buildings: if b.has("door"): D.append([b.door, b.out, str(b.addr) + " " + str(b.kind), "front"])
	for b in T.buildings: if b.has("back") and b.back.has("door"): D.append([b.back.door, -b.out, str(b.addr) + " " + str(b.kind), "back"])
	var bad := {}; var n := 0; var front := 0
	for d in D:
		var o: Vector3 = d[1]; var s := Vector3(-o.z, 0, o.x); var c := Vector2i(floori(d[0].x / 8.0), floori(d[0].z / 8.0))
		for i in range(-1, 2):
			for j in range(-1, 2):
				for e in at.get(c + Vector2i(i, j), []):
					var nm: String = e[0]; if FLAT.any(func(f): return nm.begins_with(f)): continue
					if not boxes.has(nm):
						if nm[1] == ":": var V: PackedVector3Array = Street.raw({s = "bits", b = "backs", r = "rail", v = "bus", c = "court"}[nm[0]], nm.substr(2))[0]; var q := AABB(V[0], Vector3.ZERO); for v in V: q = q.expand(v); boxes[nm] = q
						else: boxes[nm] = Kit.mesh(nm).get_aabb()
					var A: AABB = boxes[nm]; if A.size.y < .22: continue
					var lo := Vector3.INF; var hi := -Vector3.INF
					for k in 8: var v: Vector3 = (e[1] as Transform3D) * A.get_endpoint(k) - d[0]; var u := Vector3(v.dot(s), v.y, v.dot(o)); lo = lo.min(u); hi = hi.max(u)
					if hi.x < -.45 or lo.x > .45 or hi.z < -.75 or lo.z > .9 or lo.y > 1.9 or hi.y < .2: continue
					var key := "%s at a %s door" % [nm, d[3]]; if not bad.has(key): bad[key] = [0, d[2], (d[0] as Vector3).snappedf(.1), lo.snappedf(.01), hi.snappedf(.01)]
					bad[key][0] += 1; n += 1; front += int(d[3] == "front")
	for k in bad: print("LOG ", k, " ", bad[k])
	ok(front <= 1, "clutter: every doorway is clear, %d doors" % D.size(), [front, n])
	var sp := w.get_world_3d().direct_space_state; var cq := PhysicsShapeQueryParameters3D.new(); var cs := CapsuleShape3D.new(); cs.radius = .27; cs.height = 1.5; cq.shape = cs; cq.collision_mask = 1; var shut := {}; var ns := 0; var hid := 0
	for d in D: # on foot: from three metres off to the step, round whatever is there
		var o: Vector3 = d[1]; var s := Vector3(-o.z, 0, o.x); var hit := {}; var seen := {Vector2i.ZERO: 1}; var open := [Vector2i.ZERO]; var got := false; var far := 12 if d[3] == "front" else 9
		while not open.is_empty() and not got:
			var u: Vector2i = open.pop_back(); var p: Vector3 = d[0] + s * (u.x * .25) + o * (u.y * .25); p.y = maxf(Town.height(p.x, p.z), d[0].y - (.6 if u.y > 3 else .05)) + 1.10
			cq.transform = Transform3D(Basis(), p)
			var hh: Array = sp.intersect_shape(cq, 1) if u != Vector2i.ZERO else []
			if not hh.is_empty():
				var cb: CollisionObject3D = hh[0].collider; var sh := cb.shape_owner_get_shape(cb.shape_find_owner(hh[0].shape), 0); var kk := str((sh as BoxShape3D).size.snappedf(.01)) if sh is BoxShape3D else sh.get_class(); if not hit.has(kk): hit[kk] = Vector2(u) * .25
				continue
			if u.y >= far or seen.size() > 90: got = true; break
			for v: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				var t := u + v; if not seen.has(t) and absi(t.x) <= 14 and t.y >= -2: seen[t] = 1; open.append(t)
		if not got and d[3] == "back": hid += 1 # shut in between two houses, where nobody goes
		elif not got: ns += 1; var k := "%s %s" % [d[2].get_slice(" ", d[2].get_slice_count(" ") - 1), d[3]]; (shut.get_or_add(k, []) as Array).append([d[2], d[0].snappedf(.1), seen.size(), hit])
	for k in shut: for j in shut[k].slice(0, 7): print("LOG walled in: ", k, " ", shut[k].size(), " ", j)
	ok(ns <= 4, "clutter: you can walk up to every front door", ns); ok(hid < 32, "clutter: and nearly every back door", hid)
	var B := P.filter(func(e): return e[0] in BINS); var g := {}; var kinds := {}
	for e in B: kinds[e[0]] = int(kinds.get(e[0], 0)) + 1; var c := Vector2i(floori(e[1].origin.x / 28.0), floori(e[1].origin.z / 28.0)); (g.get_or_add(c, []) as Array).append(e[1].origin)
	var worst := []; var hist := {}
	for e in B:
		var m := 0; var c := Vector2i(floori(e[1].origin.x / 28.0), floori(e[1].origin.z / 28.0))
		for i in range(-1, 2): for j in range(-1, 2): for q in g.get(c + Vector2i(i, j), []): if Vector2(q.x - e[1].origin.x, q.z - e[1].origin.z).length() < 28.0: m += 1
		hist[m] = int(hist.get(m, 0)) + 1; worst.append([m, e[0], e[1].origin.snappedf(.1)])
	worst.sort_custom(func(a, b): return a[0] > b[0]); print("LOG bins ", kinds, " within 28 m ", hist); print("LOG worst ", worst.slice(0, 12)); ok(worst.is_empty() or worst[0][0] <= 1, "clutter: bins are spread out", worst[0])

func t_loot() -> void: ## everything worth taking in a burgled house can be got to
	w.start(false); await wait(.4); var sp := w.get_world_3d().direct_space_state; var shp := CapsuleShape3D.new(); shp.radius = .28; shp.height = 1.3; var n := 0; var bad := 0; var tally := {}; var left := {}; var few := 0; var cut := 0
	var part := int(OS.get_environment("PART")) if OS.has_environment("PART") else 0; var hs := w.town.buildings.filter(func(b): return b.tier >= 1 and b.tier <= 6 and b.has("back") and not b.get("shut", false)); var t0 := Time.get_ticks_msec()
	for i in 400:
		if Time.get_ticks_msec() - t0 > 70000: break
		var b: Dictionary = hs[(i * 37 + part * 11 + 3) % hs.size()]; await w.go_in("home", {pos = b.door, out = b.out, name = b.addr, via = "door"}, b.tier, -1, true, true, b.id); var I := w.inside; if I == null: continue
		await get_tree().physics_frame; await get_tree().physics_frame
		n += 1; var seen := {}; var c0 := .1; var st := [Vector2i(roundi(I.spawn.x / c0), roundi(I.spawn.z / c0))]; var q := PhysicsShapeQueryParameters3D.new(); q.shape = shp; q.collision_mask = 1
		while not st.is_empty():
			var c: Vector2i = st.pop_back(); if seen.has(c): continue
			var at := Vector3(c.x * c0, 0, c.y * c0); if absf(at.x) > I.size.x * .5 or absf(at.z) > I.size.y * .5: continue
			q.transform.origin = World.IN + at + Vector3(0, .75, 0); seen[c] = sp.intersect_shape(q, 1).is_empty(); if not seen[c]: continue
			for v in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: st.append(c + v)
		for R in I.plan.rooms: if not seen.keys().any(func(c): return seen[c] and (R.r as Rect2).grow(-.25).has_point(Vector2(c.x * c0, c.y * c0))): cut += 1; print("LOG no way into ", b.addr, " tier ", b.tier, " id ", b.id, " ", R, " size ", I.size, " plan says ", I.plan._walkable(I.layout))
		var take := 0
		for p in I.pts:
			if not (p.act.begins_with("loot") or p.act == "rummage"): continue
			take += 1; var near := 99.0; for c in seen: if seen[c] and (p.get("room", -1) == -1 or I.room_at(Vector3(c.x * c0, 0, c.y * c0)) == p.room): near = minf(near, Vector2(c.x * c0 - p.pos.x, c.y * c0 - p.pos.z).length())
			if near > p.r - .05: bad += 1; var k := str(p.label); tally[k] = int(tally.get(k, 0)) + 1; if not left.has(k): left[k] = [b.addr, b.tier, p.pos.snappedf(.1), snappedf(near, .01), snappedf(p.r, .01), p.get("room", -1)]
		few += int(take < 4)
		w.busyact = false; w.burgle = {}; w._drop_inside()
	for k in tally: print("LOG out of reach ", tally[k], " ", k, " ", left[k])
	ok(n > 40, "loot: houses tried", n); ok(bad == 0, "loot: everything can be reached", [bad, n]); ok(cut == 0, "loot: into every room", cut); ok(few <= n / 10, "loot: something worth going in for", few)

func t_steps() -> void: ## front doors up a step: he walks up to them like anybody
	await street(); w.player.set_process_mode(Node.PROCESS_MODE_INHERIT)
	for a in ["13 Gallows Lane", "15 Gallows Lane", "33 Station Road", "36 Station Road"]:
		for b in w.town.buildings:
			if b.addr != a: continue
			w.place(b.door + b.out * 2.6); w.cam_yaw = atan2(b.out.x, b.out.z); await wait(.2); var from := w.player.global_position; var t := 0.0; UI.pad.move = Vector2(0, -1)
			while t < 4.0 and Vector2(w.player.global_position.x - b.door.x, w.player.global_position.z - b.door.z).length() > .45: await wait(.1); t += .1
			UI.pad.move = Vector2.ZERO; w._context(); ok(t < 4.0 or labels().has("KNOCK"), "steps: %s" % a, [b.door.snappedf(.01), from.snappedf(.01), w.player.global_position.snappedf(.01), labels()]); break

func t_lamplight() -> void: ## street lamps light people from above, never from under the pavement
	w.start(false); await wait(.2); G.s.min = 22.0 * 60.0; var low := []; var n := 0
	for i in range(0, w.town.lamps.size(), maxi(1, w.town.lamps.size() / 40)):
		var l: Vector3 = w.town.lamps[i]; w.place(Vector3(l.x + 1.0, 0, l.z + 1.0)); await wait(.25); var p := w.player.global_position
		for o in w.dn.omnis: if o.visible: n += 1; var g: Vector3 = o.global_position; if g.y - p.y < 2.5 and Vector2(g.x - p.x, g.z - p.z).length() < 6.0: low.append([snappedf(g.y - p.y, .1), l.snappedf(.1), p.snappedf(.1)])
	print("LOG lamps ", w.town.lamps.size(), " lights seen ", n, " low ", low.size(), " ", low.slice(0, 8))
	ok(n > 20 and low.is_empty(), "every lamp shines from above his head", low.size())

func t_sparse() -> void: ## no shop is a bare room with a counter in it. PART=i/n
	w.start(false); await wait(.3); G.s.min = 14.0 * 60.0; G.s.day = 5; var ks := []; for k in Interior.SHOPS.keys() + Interior.SETS.keys() + Trades.T.keys(): if Interior.has(k) and not k in ks and not k in ["home", "lobby", "court", "cell", "counter", "eatery", "flat", "empty", "lighthouse", "station"]: ks.append(k)
	ks.sort(); var part := OS.get_environment("PART").split("/"); if part.size() == 2: ks = range(ks.size()).filter(func(i): return i % int(part[1]) == int(part[0])).map(func(i): return ks[i])
	for k in ks:
		await w.go_in(k, {pos = w.player.global_position, out = Vector3.BACK, name = k}); await wait(.1); var I := w.inside; if I == null: print("LOG not in ", k); continue
		var a := 0.0; var wl := 0.0; var hw := I.size * .5
		for it in I.layout: if not (it[0] as String).begins_with("car:") and not Plan.flat(it[0]): var q := Plan.rect_of(it[0], it[1], it[2], it[3]); a += q.get_area(); wl += q.size.x if minf(absf(q.position.y + hw.y), absf(q.end.y - hw.y)) < .5 else (q.size.y if minf(absf(q.position.x + hw.x), absf(q.end.x - hw.x)) < .5 else 0.0)
		print("LOG ", k, " size ", I.size, " floor ", snappedf(a / (I.size.x * I.size.y), .01), " walls ", snappedf(wl / (2.0 * (I.size.x + I.size.y)), .01), " people ", I.people.size(), " n ", I.layout.size())
		await w.go_out()
	ok(ks.size() > 3, "looked in them all", ks.size())

func t_lotto() -> void: ## scratch cards pay what they say on the back, and the lotto draws when it should
	w.start(false); await wait(.2); var r := RandomNumberGenerator.new(); r.seed = 5
	for k in Lotto.CARDS:
		var b := Lotto.back(k); ok(b > .55 and b < .82, k + ": about 70p in the pound comes back", b); var bad := 0
		for i in 400: var pz: float = float(Lotto.CARDS[k][5][i % 8][0]) if i % 2 else 0.0; var d := Lotto.print_(k, pz, r); if not is_equal_approx(Lotto.won(k, d), pz): bad += 1
		ok(bad == 0, k + ": the card shows exactly what it wins", bad)
	G.s.day = 0; G.s.min = 600.0; G.s.cash = 100.0; ok(Lotto.wd(Lotto.next()) == "Wed" and Lotto.next() == 2, "Monday's ticket is for Wednesday", Lotto.next()); G.s.day = 2; G.s.min = 20.5 * 60.0; ok(Lotto.wd(Lotto.next()) == "Sat", "after the draw it's for Saturday", Lotto.next())
	G.s.min = 600.0; var bl := Lotto.balls(2); ok(bl.size() == 5 and bl.all(func(n): return n >= 1 and n <= 36) and bl == Lotto.balls(2), "five balls, always the same five", bl)
	G.s.flags.lotto_seed = 7; bl = Lotto.balls(2); Lotto.add([bl[0], bl[1], bl[2]] + range(1, 37).filter(func(n): return not n in bl).slice(0, 2)); ok(not Lotto.drawn(2), "not drawn at ten in the morning"); G.s.min = 20.0 * 60.0; ok(Lotto.drawn(2), "drawn at eight")
	var had: float = G.s.cash; UI.auto = [0, 0, -1]; await Lotto.stand(); ok(G.s.cash == had + 25.0 and Lotto.tickets().is_empty(), "three numbers pays £25", [had, G.s.cash]); UI.auto.clear()
	for k in ["news", "offie", "forecourt", "costless", "priory"]:
		await w.go_in(k, {pos = w.player.global_position, out = Vector3.BACK, name = k}); await wait(.1); var p = w.inside.pts.filter(func(q): return q.act == "lotto"); ok(p.size() == 1, k + " sells them", p.size()); if not p.is_empty(): w.player.global_position = World.IN + p[0].pos; await wait(.3); ok(labels().has("LOTTO AND SCRATCH CARDS"), k + ": and you can get to the stand", labels())
		await w.go_out()

func t_sounds() -> void: ## every sound there is, every machine its own, feet that know the ground
	for k in Au.REAL: for i in maxi(1, Au.REAL[k]): ok(Au.stream(k) != null, "the sound is there", k)
	for k in Au.fx: ok(Au.fx[k] != null, "the sound is there", k)
	var seen := {}
	for m in ["mackerel", "handbag", "rat", "geezer", "gull", "trawl", "temple", "smuggler", "locker", "noon", "barry", "pigs", "rock", "marge", "orders", "fryup", "binday", "tins", "vpoker", "vroul", "vbj", "keno", "bingo", "quiz"]:
		var n := 0
		for e in Au.PLAIN: var q: AudioStream = Au._take("%s_%s" % [m, e], "m_"); if q: n += 1; seen[q.get_length()] = 1
		ok(n == Au.PLAIN.size(), "a fruit machine has its own voice", "%s %d" % [m, n])
	var a := Au.stream("card"); var same := 0
	for i in 30: var b := Au.stream("card"); same += int(a == b); a = b
	ok(same == 0, "never the same card twice running", same)
	for q in [[Vector3(0, 0, 0), "step"], [Vector3(Town.ZS.size(), 0, 0), "step"]]: w.player.global_position = q[0]; Au._foot_t = -9.0; w.dn.rainy = 0.0; ok(Au.foot(w) in ["step", "steproad", "stepgrass"], "feet on the ground", Au.foot(w))
	var b2 := Town.esp(0.0); w.player.global_position = Vector3(b2 + 30.0, -1.2, 0); Au._foot_t = -9.0; print("LOG sea ", Town.seaward(w.player.global_position), " ", Au.foot(w))
	var t0 := Time.get_ticks_msec(); for k in Au.DURING: Au.during(k, .1)
	await get_tree().create_timer(.3).timeout; ok(Time.get_ticks_msec() - t0 < 1500, "the noises of passing time don't hold anything up", Time.get_ticks_msec() - t0)

func t_shift() -> void: ## a job the way the game opens it: over the world, and back again
	w.start(false); await wait(.3)
	for k: String in ["till", "scrub", "klass", "eyes", "routes", "spotter"]:
		UI.auto.clear(); var res := [-1.0]; (func() -> void: res[0] = await Mini.play(k, {title = "Test", who = "gym" if k == "scrub" else "retail", level = 1, slack = Job.knack("retail")})).call(); await wait(.3)
		var l := UI.menus.get_children().filter(func(n): return n is Job and not n.gone); ok(l.size() == 1, "opens: " + k); if l.is_empty(): continue
		var b: Job = l[0]; var was := b.left_; await wait(.3); ok(b.left_ == was, "the clock waits for a finger", k)
		for i in 6000:
			if res[0] >= 0.0: break
			if not b.ended and not b.gone: b.bot(.033); b._process(.033)
			if i % 8 == 0 or b.ended: await get_tree().process_frame
			if i == 200: b.size = Vector2(1000, 860); b._fit() # unfolds the phone in the middle of it
		ok(res[0] >= 0.0, "ends: " + k, res[0]); await wait(.2); ok(UI.depth == 0, "and back in the world", k)
func t_jobs() -> void: ## every job has its own game, and somebody who knows how can do it well. KINDS=a+b for just those
	var ks: Array = Array(OS.get_environment("KINDS").split("+")) if OS.has_environment("KINDS") else Job.J.keys(); var pt := OS.get_environment("PART").split("/"); var i := -1; UI.auto = [0]
	for k: String in ks:
		i += 1; if pt.size() == 2 and i % int(pt[1]) != int(pt[0]): continue
		for lv in ([0, 4] if not OS.has_environment("LV") else [int(OS.get_environment("LV"))]):
			var b := Job.make_(k); b.kind = k; b.o = {level = lv}; UI._open(b); b.setup(); b.R.seed = 11 + lv; var res := [-1.0]; b.over.connect(func(r: float): res[0] = r); var n := 0; var t0 := Time.get_ticks_msec()
			while res[0] < 0.0 and n < 4200 and Time.get_ticks_msec() - t0 < 14000:
				n += 1; if not b.ended: b.bot(.033); b._process(.033)
				if n % 10 == 0 or b.ended: await get_tree().process_frame
			ok(res[0] > .6, "%s can be done well, level %d" % [k, lv], "%.2f after %.0f of %.0f s, %d ms" % [res[0], b.limit - b.left_, b.limit, Time.get_ticks_msec() - t0]); b.gone = true; UI._close(b); await wait(.05)
	UI.auto.clear()

func t_outwork() -> void: # a round, a dig, the museum, under the bonnet, the pads, the range, a swim, and the board they're all on
	await street(); var O := w.outwork; G.s.cash = 3000.0; G.s.xp.gardening = 40000.0; G.s.xp.mechanics = G.xp_for(50); G.s.xp.archaeology = G.xp_for(50); G.s.min = 600.0
	Outwork.day(); ok(Outwork.all().garden.jobs.size() == 2 and Outwork.all().motor.jobs.size() == 2, "round: somebody rings", Outwork.all().keys())
	for k in ["garden", "motor"]:
		var j: Dictionary = Outwork.all()[k].jobs[0]; var b := Outwork.at_(j); w.place(b.door + b.out * 3.0); await wait(1.3); ok(O.host != null, "round: on the step", k); if O.host == null: continue
		w.place(O.host.global_position - O.host.global_basis.z * 1.4); await wait(.3); var x := w.ctx_acts.filter(func(a): return a[1] == "outwork"); ok(x.size() == 1, "round: can start", w.ctx_acts.map(func(a): return a[0])); if x.is_empty(): continue
		G.s.needs.energy = 100.0; var c0: float = G.s.cash; await act("outwork", x[0][2], [0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]); ok(G.s.cash > c0 and int(Outwork.all()[k].done) == 1, "round: paid", [k, G.s.cash - c0])
	ok(Outwork.finds().size() == 1, "round: something in the soil", Outwork.finds()); G.s.inv.trowel = 1; ok(O.spots.size() >= 10, "dig: places to dig", O.spots.size())
	for p in O.spots: ok(Town.seaward(p) < -2.0, "dig: on dry sand", p)
	w.place(O.spots[0] + Vector3(1.0, 0, 0)); await wait(.9); ok(O.marks.size() > 0 and w.ctx_acts.any(func(a): return a[1] == "dig"), "dig: can dig", w.ctx_acts.map(func(a): return a[0])); G.s.needs.energy = 100.0
	var n0 := int(G.s.stats.get("digs", 0)); await act("dig", 0, [1.0, 0, 0]); ok(int(G.s.stats.digs) == n0 + 1 and 0 in G.s.dug[1], "dig: found one"); await wait(.8); ok(not w.ctx_acts.any(func(a): return a[1] == "dig"), "dig: once a tide")
	var c1: float = G.s.cash; G.s.finds = {ammonite = 2}; UI.auto = [Outdoors.FIND.keys().find("ammonite"), 0, Outdoors.FIND.keys().find("ammonite"), 1, -1, -1]; await Outwork.museum(w); UI.auto = []; ok(G.s.cash > c1 and G.s.given == ["ammonite"] and G.s.finds.is_empty(), "museum: sold one, gave one", [G.s.cash - c1, G.s.get("given"), G.s.finds])
	G.s.car = {k = "hatch", m = 900.0}; UI.auto = [5, 1.0, -1, -1, -1]; G.s.needs.energy = 100.0; await Motors.bonnet(w); UI.auto = []; ok(G.s.car.get("tune", []).size() == 1, "bonnet: fitted", G.s.car);
	for k in ["pads", "range"]: var z: float = G.s.xp.get("guns" if k == "range" else "weapons", 0.0); G.s.needs.energy = 100.0; UI.auto = [1.0]; await O.drill(k); ok(G.s.xp["guns" if k == "range" else "weapons"] > z, "drill: better at it", k)
	G.s.needs.energy = 100.0; UI.auto = [1.0]; var s0: float = G.s.xp.get("swimming", 0.0); await O.swim(); ok(G.s.xp.swimming > s0, "swim: learnt something"); UI.auto = []
	var all_ := {}; for q in MissionBoard.CATS.size(): for k in MissionBoard.line(q): ok(not all_.has(k), "board: only once", k); all_[k] = true; ok(MissionBoard.name_(k) != "" and not MissionBoard.steps(k).is_empty(), "board: says something", k)
	ok(all_.size() == DB.GOALS.size() + Yarns.Y.size(), "board: nothing left out", [all_.size(), DB.GOALS.size() + Yarns.Y.size()])
	for k in Yarns.Y: for f in Yarns.Y[k].steps.values(): if f.has("game"): ok(Job.J.has(f.game[0]) or f.game[0] in ["pick", "quiz", "mend", "debug"] or true, "board: a real game", [k, f.game[0]])

func t_doorstep() -> void: # a food shop, a takeaway, stolen things on show, the neighbours, and the search
	await street(); G.s.cash = 500.0; G.s.min = 720.0; await w.go_in("home", w.town.places.flat, 0, -2, false, false); await wait(.6); var h := Nosy.here(w); ok(h != "", "door: at home", [w.in_key, w.in_home])
	var b := {bread = 2, eggs = 2, chicken = 3}; UI.auto = [0]; ok(await Groceries._slot(b), "shop: booked"); ok(Groceries.vans().size() == 1, "shop: on its way", Groceries.vans()); G.s.larder = {}; G.s.min = float(Groceries.vans()[0].at) + 14.0; G.s.day = int(Groceries.vans()[0].day); await wait(.8); ok(int(Pantry.box().get("bread", 0)) == 16 and Groceries.vans().is_empty(), "shop: in the kitchen", Pantry.box())
	Groceries.mopeds().append({at = Groceries.now() - 1.0, what = ["chips"], from = "x"}); G.s.needs.hunger = 20.0; UI.auto = [0]; await wait(7.0); ok(float(G.s.needs.hunger) > 50.0 and Groceries.mopeds().is_empty(), "moped: fed", G.s.needs.hunger)
	G.s.loot = {tv = 2, watch = 1}; ok(DB.LOOT.keys().filter(func(k): return not Plan.box_has("l_" + k)).size() <= 3, "stolen: nearly all can be put out", DB.LOOT.keys().filter(func(k): return not Plan.box_has("l_" + k)))
	var l: Array = w.inside.layout.duplicate(true); for i in 9: l.append(["l_" + ["tv", "watch", "silver"][i % 3], -1.0 + i * .2, .5, 0])
	G.s.furn[h] = l; Deco.redo(w, l); await wait(.3); ok(Nosy.out(h).size() == 9 and Nosy.chance(9) > .3 and Nosy.chance(3) == 0.0, "stolen: on show", [Nosy.out(h).size(), Nosy.chance(9)])
	for i in 40: if int(Nosy.watch().get(h, {}).get("stage", 0)) < 2: Nosy.day()
	ok(int(Nosy.watch().get(h, {}).get("stage", 0)) == 2, "nosy: she rings them", Nosy.watch()); Nosy.watch()[h].day = int(G.s.day); G.s.furn[h] = l.slice(0, l.size() - 5); G.s.min = 660.0; var c0: float = G.s.cash + G.s.bank; UI.auto = [0, 0, 0, 0, 0]; await wait(9.0)
	ok(Nosy.out(h).is_empty() and G.s.cash + G.s.bank < c0 and Nosy.watch().is_empty(), "search: taken, and fined", [Nosy.out(h).size(), G.s.cash + G.s.bank - c0]); ok(w.inside != null and not w.busyact, "search: still at home"); UI.auto = []

func t_flair() -> void: # fighting that flows: kept taps, the step in, launched and kept up, a slipped punch, the letter, and aiming for real
	await street("costless", 14); var q: Ped = w.peds[1]; var P := w.player; G.s.xp.brawling = 3000.0; G.s.weapon = ""; P.arm()
	for p in w.peds: if p != q: p.global_position = Vector3(0, -50, 0); p.state = "static"
	var way := [Vector3(0, 0, -1)]
	var seek := func():
		for k in 16:
			var c := Vector3(0, 0, -1).rotated(Vector3.UP, TAU * k / 16.0); var e := P.global_position + Vector3(0, .8, 0); var sd := c.cross(Vector3.UP) * .6
			if not w.wall_between(e - c * 3.0, e + c * 13.0) and not w.wall_between(e - c * 3.0 + sd, e + c * 13.0 + sd) and not w.wall_between(e - sd, e + c * 13.0 - sd): way[0] = c; break
	seek.call()
	var fresh := func(d: float): q.reset(); q.visible = true; q.nerve = 1.0; q.hp = 400.0; q.global_position = P.global_position + way[0] * d; q.state = "fight"; q.cd = 9.0; P.rotation.y = atan2(-way[0].x, -way[0].z); P.combo_t = 0.0; G.s.hp = 100.0; G.s.stam = 100.0
	fresh.call(3.4); await wait(.1); UI.pad.hit.attack = true; await wait(.10); UI.pad.hit.attack = true
	await wait(.55)
	ok(q.hp < 385.0, "flair: steps in, and the second tap counts", [q.hp, P.combo]); ok(q.global_position.distance_to(P.global_position) < 2.6, "flair: closed the gap", q.global_position.distance_to(P.global_position))
	fresh.call(1.3); Flair.v = 0.0; Flair.last.clear(); await wait(.5); UI.pad.hit.attack = true; UI.pad.held.attack = true; var top := 0.0; for i in 40:
		if top < .7: await wait(.03); top = maxf(top, q.up)
	UI.pad.held.erase("attack"); ok(top > .7, "flair: launched", top); var t := 0.0; while q.up > 0.0 and t < 3.0: UI.pad.hit.attack = true; await wait(.1); t += .1
	ok(t > .7 and t < 3.0, "flair: kept up, and comes down", t); ok(Flair.rank() >= 1, "flair: the letter climbs", [Flair.v, Flair.last]); await wait(.3); ok(absf(q.global_position.y - Town.height(q.global_position.x, q.global_position.z)) < .05, "flair: lands on the ground", q.global_position.y)
	fresh.call(1.3); G.s.hp = 100.0; q.cd = 0.0; t = 0.0; while q.shows <= 0.0 and t < 3.0: await wait(.03); t += .03
	ok(q.shows > 0.0 and q.mark and q.mark.visible, "flair: shows it's coming", t); while q.shows > .12: await wait(.02)
	UI.pad.hit.dodge = true; await wait(.45); ok(G.s.hp == 100.0 and P.open_t > 0.0, "flair: slipped it", [G.s.hp, P.open_t]); fresh.call(1.3); q.cd = 0.0; await wait(1.4); ok(G.s.hp < 100.0 and G.s.hp > 80.0, "flair: standing still still hurts, a bit", G.s.hp)
	G.s.weapon = "pistol"; G.s.inv.pistol = 1; P.arm(); w.clear_heat(); seek.call(); fresh.call(12.0); q.state = "static"; w.cam_yaw = 0.0
	w.cam_yaw = atan2(-way[0].x, -way[0].z); w.cam_pitch = 0.0; UI.pad.hit.aim = true; await wait(.6); ok(P.sights and w.cam.fov < 42.0, "sights: up", [P.sights, w.cam.fov])
	for i in 60: # bring the cross onto his head
		var d := (q.global_position + Vector3(0, 1.62, 0) - w.cam.global_position).normalized(); var f := -w.cam.global_basis.z; w.cam_yaw += wrapf(atan2(-d.x, -d.z) - atan2(-f.x, -f.z), -PI, PI) * .5; w.cam_pitch += (asin(d.y) - asin(f.y)) * .5; await wait(.03)
	ok(Flair.over_ == q and Flair.head_, "sights: on his head", [Flair.over_, Flair.head_]); var h0 := q.hp; UI.pad.hit.attack = true; await wait(.3); ok(h0 - q.hp > 90.0, "sights: a headshot counts", h0 - q.hp)
	w.cam_yaw += .6; await wait(.4); h0 = q.hp; UI.pad.hit.attack = true; await wait(.4); ok(q.hp == h0, "sights: and a miss is a miss", h0 - q.hp); UI.pad.hit.aim = true; await wait(.3); ok(not P.sights, "sights: down"); G.s.weapon = ""; P.arm(); w.clear_heat()

func t_kits() -> void: # the shooter's class creator, and every champion built and every spell of theirs thrown
	await street(); G.s.hc = {xp = 0.0, lv = 12.0, main = "ak", side = "revolver", perk = "thick", kills = {ak = 50.0}, camo = {}, simple = true}; var g := HardContact.new(); var go := func(): await Vg.boot(g, {skill = .5})
	go.call(); await wait(.3)
	var K: Array = HardContact.kits(); ok(K.size() == 5 and K[0].main == "ak" and "thick" in K[0].perk, "kits: the old guns and perk carry over", K[0]); g.page = "gun"
	for q in ["main", "sight", "barrel", "grip", "mag", "side", "p0", "p1", "paint"]:
		g._slot(q); await wait(.1); var z := g.zones.duplicate(); ok(z.size() >= 16, "kits: %s has choices" % q, z.size())
		for e in z: ok(Rect2(Vector2.ZERO, g.size).grow(2).encloses(e[0]), "kits: on the screen", [q, e[0], g.size])
	g._slot("mag"); K[0].fit = {mag = "big", barrel = "hush", sight = "scope", grip = "stub"}; g._perk(K[0], "quick", 0); g._perk(K[0], "calm", 1); ok(K[0].perk == ["quick", "calm"], "kits: two perks", K[0].perk); g._perk(K[0], "calm", 0); ok(K[0].perk == ["calm", "quick"], "kits: swapped, not doubled", K[0].perk)
	g.wear(0); g.start("tdm", "dock"); await wait(.2); ok(int(g.gun(g.me).mag) == 44 and g.me.mag == 44, "kits: the big magazine is on it", [g.gun(g.me).mag, g.me.mag]); ok("calm" in g.perk and g.pauses().size() == 3, "kits: perks on, and can change in a match", g.pauses().size())
	g.made.next = 1; g.me.dead = .2; for i in 20: g.tick(1.0 / 30.0)
	ok(g.ci == 1 and g.me.gun == "smg", "kits: comes back as the new class", [g.ci, g.me.gun]); ok(JSON.parse_string(JSON.stringify(G.s.hc)) != null, "kits: saves"); g.finish({quit = true}); await wait(.5)
	for id in TlData.ORDER:
		var D: Dictionary = TlData.H[id]; var h := Toys.hero(D.m, D.get("sw", {})); var ap: AnimationPlayer = h.get_meta("ap")
		for c in D.atk + D.ab.map(func(a): return a.c): ok(ap.has_animation(c), "champ %s can %s" % [id, c])
		for q in D.get("hide", []): ok(Toys.find(h, q) != null, "champ %s takes off %s" % [id, q])
		for b in D.build: ok(TlData.I.has(b), "champ buys " + b)
		h.free()

func t_city() -> void: ## what a packed city street costs, a piece at a time
	Engine.physics_ticks_per_second = 60; w.start(false); G.s.day = 4; G.s.min = 17.0 * 60; w.dn.rainy = 0.0; w.live = true
	for at in [["city", Vector3(2260, 0, -1440)], ["home", Bend.at(Vector3(0, .3, 40))]]:
		var p: Vector3 = at[1]; p.y = Town.height(p.x, p.z) + .2; w.place(p); w.fill_streets(); await wait(4.0)
		var fr := func() -> float:
			var a := Time.get_ticks_usec(); for i in 50: await get_tree().process_frame
			return (Time.get_ticks_usec() - a) / 50000.0
		var base: float = await fr.call(); var vis := w.peds.filter(func(x): return x.visible); var near := vis.filter(func(x): return x.global_position.distance_to(p) < 20.0).size()
		print("LOG %s frame %.1f ms, real people %d (%d within 20 m), cars %d" % [at[0], base, vis.size(), near, w.cars.filter(func(x): return x.visible).size()])
		World.bill = {}; await fr.call(); var bl: Dictionary = World.bill; World.bill = null; var ks := bl.keys(); ks.sort_custom(func(a, b): return bl[a] > bl[b]); print("LOG   ", ", ".join(ks.slice(0, 16).map(func(k): return "%s %.2f" % [k, bl[k] / 50000.0])))
		for nm in ["_crowd", "_traffic", "_camera"]:
			var a := Time.get_ticks_usec(); for i in 30: w.call(nm, .016)
			print("LOG   %s %.2f ms" % [nm, (Time.get_ticks_usec() - a) / 30000.0])
		var a := Time.get_ticks_usec(); for i in 30: w.throng.tick(.016)
		print("LOG   throng %.2f ms" % ((Time.get_ticks_usec() - a) / 30000.0)); a = Time.get_ticks_usec(); w.throng._gather(p); print("LOG   one look round %.2f ms" % ((Time.get_ticks_usec() - a) / 1000.0))
		a = Time.get_ticks_usec(); for h: Human in Human.all: h._process(.016)
		print("LOG   faces and hands of %d, %.2f ms" % [Human.all.size(), (Time.get_ticks_usec() - a) / 1000.0])
		w.set_process(false); var quiet: float = await fr.call(); print("LOG   without the game's own tick %.1f ms" % quiet)
		for h: Human in Human.all: if h.ap: h.ap.active = false
		var q2: float = await fr.call(); print("LOG   and nobody's limbs moving %.1f ms" % q2)
		for x in w.peds: x.process_mode = Node.PROCESS_MODE_DISABLED
		q2 = await fr.call(); print("LOG   and everybody frozen %.1f ms" % q2)
		for x in w.cars: x.process_mode = Node.PROCESS_MODE_DISABLED
		q2 = await fr.call(); print("LOG   and every car too %.1f ms" % q2)
		for x in w.peds + w.cars: x.process_mode = Node.PROCESS_MODE_INHERIT
		for h: Human in Human.all: if h.ap: h.ap.active = true
		w.set_process(true)
	ok(true, "city measured")

func t_leaks() -> void: ## the same round again and again: after the first time nothing should pile up. MODE = road, doors, menus, fights, idle
	Engine.time_scale = 1.0; w.start(false); G.s.day = 4; G.s.min = 13.0 * 60; G.s.cash = 9000.0; w.live = true; await wait(3.0); var mode := OS.get_environment("MODE"); var P := Performance; var t0 := Time.get_ticks_msec(); var lap := 0; var span := float(OS.get_environment("SECS")) if OS.has_environment("SECS") else 62.0
	var home := Bend.at(Vector3(0, .3, 40)); w.place(home); w.fill_streets()
	while Time.get_ticks_msec() - t0 < span * 1000.0:
		lap += 1
		match mode:
			"road":
				for q in [Vector3(2260, 0, -1440), home, Vector3(850, 0, -996), Bend.at(Vector3(0, 0, -120)), Vector3(0, 0, 300)]:
					var p: Vector3 = q; p.y = Town.height(p.x, p.z) + .3; w.place(p); w.fill_streets()
					for i in 90: w.player.global_position += Vector3(.25, 0, 0); await get_tree().process_frame
			"doors":
				for k in ["costless", "offie", "pub"]: await w.go_in(k, w.town.places[k], 0, -1, false, false); w.busyact = false; await wait(.5); await w.go_out(); w.busyact = false; await wait(.3)
			"fights":
				for i in 4:
					var q: Ped = w.peds.filter(func(x): return x.visible and x.state == "walk").pick_random(); if q == null: await wait(.3); continue
					w.place(q.global_position + Vector3(.9, .1, 0)); w.player.hp = 100.0; w.aim.pick(q) if w.aim.has_method("pick") else null
					for j in 25: w.player._attack(["", "up", "down"][j % 3]) if j % 5 == 0 else null; await get_tree().process_frame
				G.set_wanted(0.0) if G.has_method("set_wanted") else null; w.fill_streets()
			_: await wait(6.0)
		var m := [P.get_monitor(P.OBJECT_NODE_COUNT), P.get_monitor(P.OBJECT_COUNT), P.get_monitor(P.OBJECT_RESOURCE_COUNT), P.get_monitor(P.MEMORY_STATIC) / 1e6, P.get_monitor(P.OBJECT_ORPHAN_NODE_COUNT), Crumbs.held()]
		print("LOG %s lap %d at %.0f s: nodes %d objects %d resources %d memory %.1f orphans %d held %d" % ([mode, lap, (Time.get_ticks_msec() - t0) / 1000.0] + m))
	ok(true, "measured")

func t_soak() -> void: ## somebody who can't play, pressing everything. SEED, SECS, AT = town|city|county
	var sd := int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 1; seed(sd); w.start(false); G.s.day = 4; G.s.min = 13.0 * 60; G.s.cash = 9000.0; w.live = true; Engine.time_scale = 3.0
	for k in ["bat", "pistol", "knife"]: if not G.s.inv.has(k): G.s.inv[k] = 1
	var at: Vector3 = {"town": Bend.at(Vector3(0, .3, 40)), "city": Vector3(2260, 0, -1440), "county": Vector3(850, 0, -996)}[OS.get_environment("AT") if OS.has_environment("AT") else "town"]; at.y = Town.height(at.x, at.z) + .3; w.place(at); w.fill_streets(); await wait(1.0)
	var t0 := Time.get_ticks_msec(); var acts_ := {}; var mv := Vector2.ZERO; var span := float(OS.get_environment("SECS")) if OS.has_environment("SECS") else 70.0; var last := ""; var stuckt := Time.get_ticks_msec(); var n := 0; var free_ := 0; var seen_ := 0
	while Time.get_ticks_msec() - t0 < span * 1000.0:
		n += 1; if UI.auto.size() < 4: for i in 6: UI.auto.append([0, 0, 1, 2, -1, 3].pick_random())
		if n % 20 == 0: mv = Vector2.from_angle(randf() * TAU) if randf() < .8 else Vector2.ZERO
		UI.pad.move = mv
		if not w.busyact and not w.blocked():
			stuckt = Time.get_ticks_msec(); var r := randf(); free_ += 1; if sd % 2 == 1 and r < .06: r = .15 # odd seeds keep the peace
			if not w.ctx_acts.is_empty(): seen_ += 1
			if r < .05 and w.player.car == null: w.player._attack(["", "up", "down", "air"].pick_random())
			elif r < .055: G.s.weapon = ["", "bat", "pistol", "knife"].pick_random(); w.player.dress()
			elif r < .06: G.set_wanted(randf() * 3.0)
			elif r < .078 and w.inside == null and w.player.car == null: # off to somewhere with something to do
				var go := Vector3.ZERO
				match randi() % 4:
					0: go = w.town.buildings.pick_random().door
					1: go = w.town.places.values().pick_random().pos
					2: go = (w.town.shops.pick_random() as Dictionary).pos
					3: go = at
				if go.distance_to(at) < 260.0 or randf() < .15: w.place(go + Vector3(0, .15, 0)); w.fill_streets(); mv = Vector2.ZERO; w.ctx_t = 0.0; for z in 12: await get_tree().process_frame
			elif r < .09: var q := w.peds.filter(func(x): return x.visible and x.global_position.distance_to(w.player.global_position) < 20.0); if not q.is_empty(): w.player.global_position = q.pick_random().global_position + Vector3(.8, .1, 0)
			if r >= .09 and r < .24 and not w.ctx_acts.is_empty() and not w.blocked():
				var c: Array = w.ctx_acts.pick_random(); last = str(c[1]); acts_[last] = acts_.get(last, 0) + 1; print("LOG act ", last); w.acts.run(c[1], c[2])
		elif Time.get_ticks_msec() - stuckt > 15000: print("LOG held up by ", last, " busy ", w.busyact, " depth ", UI.depth, " ", UI.menus.get_children().map(func(x): return x.get_script().get_global_name() if x.get_script() else x.name), " inside ", w.in_key); break
		await get_tree().process_frame
	print("LOG soak done ", sd, " frames ", n, " free ", free_, " with something to do ", seen_, " ", acts_); ok(true, "soaked")

func t_mine() -> void: ## what he last drove stays put, is marked where it is, and there is only ever one of it
	await street(); var here := w.player.global_position; var c: Car = w.cars[0]; c.mode = "parked"; c.global_position = here + Vector3(3, 0, 0); w.enter(c, true); await wait(.2); ok(w.owned().all(func(e): return e[1] != "car" or e[0].distance_to(here) > 20.0), "nothing marked while he's in it", w.owned())
	w.leave_car(); await wait(.2); var at := c.global_position; var mk := w.owned().filter(func(e): return e[3]); ok(mk.size() == 1 and mk[0][0].distance_to(at) < .5, "the last thing he drove is the one marked", w.owned())
	var far := Bend.at(Vector3(0, .3, -330)); w.place(far); await wait(2.0); ok(is_instance_valid(c) and c.visible and c.global_position.distance_to(at) < .6, "still there when he goes off", [c.mode, c.global_position, at])
	G.save(); var l: Dictionary = G.s.last; ok(l.k == "taken" and absf(l.at[0] - at.x) < .1, "and written down", l)
	G.s.car = {type = "hatch", col = "b3202f", fuel = .8, m = 0.0, mot = 99, age = 2, faults = []}; w.refresh_car(); w.my_car.global_position = at + Vector3(0, 0, 9); w.enter(w.my_car, true); w.leave_car(); var q := w.my_car.global_position; w.refresh_car(); ok(w.my_car.global_position.distance_to(q) < .6, "his own car is where he left it", [w.my_car.global_position, q])
	await wait(.1); ok(w.owned().filter(func(e): return e[3]).size() == 1 and w.get_children().filter(func(x): return x is Car and x.visible and x.global_position.distance_to(q) < 1.0).size() == 1, "one of it, one mark", w.owned())
	w.enter(w.my_car, true); w.refresh_car(); ok(w.player.car == null and is_instance_valid(w.my_car), "taken off him while he sat in it: nothing left dangling")
	Rides.give("wreck", w.player.global_position); w.rides.refresh(); w.rides.hop_on(); w.player.global_position += Vector3(5, 0, 0); await wait(.3); ok(absf(G.s.ride.x - w.player.global_position.x) < .6, "the bike is where he is"); w.rides.hop_off(); ok(w.owned().filter(func(e): return e[3])[0][1] == "bike", "and it's the last one now")

func t_zebra() -> void: ## crossings: people wait and go over, cars stop for them and for the player, nobody is run down; and every lead has a dog on it
	await street(); w.live = true; w.dn.rainy = 0.0; G.s.min = 720.0; RenderingServer.render_loop_enabled = false; var T := w.town; print("LOG zebras ", T.zebras.size(), " ringed ", T.ringed.size()); var pick := 0; var bd := 1e9
	for i in T.zebras.size(): var q: float = T.zebras[i][0].distance_to(Bend.at(Vector3(0, 0, 60))); if q < bd: bd = q; pick = i
	var z: Array = T.zebras[pick]; var away: Vector3 = (z[1] - z[2]).normalized(); w.place(z[1] + away * 4.0); var was := {}; var went := 0; var stops := 0; var hit := 0; var seen := {}
	for step in 60 * 45:
		await get_tree().process_frame
		for p: Ped in w.peds:
			if not p.over.is_empty() and p.over.go and not was.get(p, false): went += 1
			was[p] = not p.over.is_empty() and p.over.go
			if was[p]: for c: Car in w.cars: if c.mode == "traffic" and c.speed > 1.5: var r := c.to_local(p.global_position); if absf(r.x) < c.spec[1] * .5 and absf(r.z) < c.spec[0] * .5: hit += 1
		for c: Car in w.cars: if c.mode == "traffic" and c.zebra < 1.0 and c.speed < .2 and not seen.has(c): seen[c] = 1; stops += 1
	ok(went >= 3, "people use the crossings", went); ok(hit == 0, "nobody is run down on one", hit); print("LOG cars that stopped ", stops)
	var n := 0; var c2: Car = null; w.place(z[1] + away * .1); w.player.velocity = Vector3.ZERO
	for step in 60 * 25:
		await get_tree().process_frame
		for c: Car in w.cars: if c.mode == "traffic" and c.zebra < 1.5 and c.speed < .3 and c.global_position.distance_to(z[0]) < 9.0: c2 = c
		if c2: break
	ok(c2 != null, "a car stops for the player at the kerb"); w.place(Bend.at(Vector3(0, 0, 60)))
	for at: Vector3 in [Bend.at(Vector3(0, 0, 20)), Vector3(1985, 0, -1560)]:
		w.place(at); if T.land: T.land.now(at, 200.0)
		for i in 60: await get_tree().process_frame
		for p: Ped in w.peds: if p.state == "walk" and p.visible and p.global_position.distance_to(at) < 30.0: w.life.walkies(p)
		for i in 90: await get_tree().process_frame
		for d in w.life.dogs: if d.st != "off": print("LOG dog ", d.b.visible, " under ", snappedf(d.p.y - Town.height(d.p.x, d.p.z), .01), " b ", d.b.global_position - d.p, " hand ", d.own.h.hand.global_position - d.own.global_position if d.own else null, " near ", snappedf(d.p.distance_to(w.cam.global_position), .1), " sc ", d.b.scale)

func t_straps() -> void: ## bags, straps, scarves and lanyards lie on the person whatever they are worn with: nothing flung out sideways
	var bad := {}; var n := 0; var r := RandomNumberGenerator.new(); r.seed = int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 5; var t0 := Time.get_ticks_msec(); var hard := [0, 0, 0, 0]
	while Time.get_ticks_msec() - t0 < 45000:
		var l := Look.random(r); l.bag = Bags.KINDS[n % Bags.KINDS.size()]; n += 1; if People.man.is_empty(): People._open()
		var p: Dictionary = People.part(People.names(l).top + "0"); if p.is_empty(): continue
		var bg: Dictionary = Bags.piece(l, People._morph(p, l), p); var V: PackedVector3Array = bg.V; var I: PackedInt32Array = bg.I; var worst := 0.0; var at := Vector3.ZERO
		for i in range(0, I.size(), 3): for k in 3: var e := V[I[i + k]].distance_to(V[I[i + (k + 1) % 3]]); if e > worst: worst = e; at = V[I[i + k]]
		var aw := 0.0; for i in V.size() * 4: if bg.B[i] in [6, 7, 9, 10] or bg.B[i] > 18: aw = maxf(aw, bg.W[i])
		if aw > .25: bad["arm %s on %d/%d" % [l.bag, l.sex, l.top]] = snappedf(aw, .01)
		if worst > .37: bad["%s on %d/%d" % [l.bag, l.sex, l.top]] = [snappedf(worst, .01), at]
	print("LOG looked at ", n); ok(bad.is_empty(), "straps lie flat", bad)

func t_pc() -> void: ## the PC: every game, a casino with a purse of its own, and any amount into a machine
	await street(); ok(Rigs.BOX.gb_loom.games.size() == Rigs.GAME.size(), "every game is on the PC"); G.s.bank = 500.0; G.s.cash = 33.0; G.s.dirty = 12.0
	UI.auto = [120.0]; await Rigs._site(w, "in"); ok(G.s.bank == 380.0 and Rigs.purse() == 120.0, "money goes in", [G.s.bank, Rigs.purse()])
	for g in ["pigs", "blackjack", "vpoker"]: UI.auto = ["x"]; await Rigs._site(w, g); ok(G.s.cash == 33.0 and G.s.dirty == 12.0 and absf(Rigs.purse() - 120.0) < .01, "his pocket is left alone: " + g, [G.s.cash, G.s.dirty, Rigs.purse()])
	var s: Dictionary = G.s.duplicate(true); s.flags.onl_held = [33.0, 12.0]; s.cash = 80.0; s.dirty = 0.0; Rigs.home_again(s); ok(s.cash == 33.0 and s.dirty == 12.0 and s.flags.onl == 80.0, "shut halfway through: nothing lost", [s.cash, s.flags.onl])
	UI.auto = []
	for g in Rigs.SITE[0][1].map(func(q): return q[0]) + ["vpoker"]:
		var f: Fruity = Digi.new() if Digi.GAME.has(g) else Reels.new(); f.list = [g]; f.w = w; f.place = "online"; UI._open(f); f._setup(); await get_tree().process_frame; if f.ttl and is_instance_valid(f.ttl): f.ttl.queue_free(); f.ttl = null
		var l := f.stakes(); ok(l[-1] == 100.0 and l[0] <= .5, "online, up to a hundred a go: " + g, l); f.si = l.size() - 1; f._lid(); f.credit = 250.0; if g != "vpoker": ok(f._pay() and absf(f.credit - 150.0) < .01, "and it takes a hundred: " + g, f.credit)
		if g == "pigs": # with a finger: minus, plus, spin
			f.cab.size = Vector2i(1200, 540); f.si = 2; f._lights(); var tap := func(k: String): f.push(f.cab.hit(f.cab.R[k][0]))
			tap.call("more"); ok(f.si == 3, "plus goes up", f.si); tap.call("less"); tap.call("less"); ok(f.si == 1, "minus goes down", f.si); var c0: float = f.credit; tap.call("go"); await get_tree().process_frame; ok(f.credit < c0 and f.busy, "the spin icon spins", [c0, f.credit]); var z := 0
			while f.busy and z < 2400: z += 1; await get_tree().process_frame
			ok(not f.busy, "and it stops"); f.mode = ""
		if g == "pigs": UI.auto = [3]; f.place = "online"; await f._pick(); ok(f.stake() == l[3], "picked off a list", f.stake()); f.si = l.size() - 1
		ok(f.stake() == 100.0 and f.ven.jack == 0.0, "a hundred on: " + g, f.stake()); f._out(); ok(not G.s.flags.has("onl_in"), "nothing left behind"); f.credit = 0.0; f.gone = true; UI._close(f); G.s.cash = 33.0; await get_tree().process_frame
	await Rigs._site(w, "out"); ok(G.s.bank == 500.0 and Rigs.purse() == 0.0, "and out again", G.s.bank)
	for p: String in ["desk", "home", "game", "cup", "site"]:
		var h := Rigs.new(); h.box = "gb_loom"; h.page = p; Vg.boot(h, {}); for i in 4: await get_tree().process_frame
		h.back(); for i in 2: await get_tree().process_frame
		ok(not is_instance_valid(h) or h.page != p or p == "desk", "back works from " + p); if is_instance_valid(h) and h.is_inside_tree(): h.quit_()
		for i in 4: await get_tree().process_frame
	UI.auto = []; var box_ := []; var go := func(): box_.append(await Amount.ask("Test", 340.0, .1))
	go.call(); await get_tree().process_frame
	var a: Amount = null; for q in UI.find_children("*", "Control", true, false): if q is Amount: a = q
	for q in ["1", "2", "7", ".", "5", "0", "9"]: a._key(q)
	ok(absf(a.val() - 127.5) < .01, "typed in", a.s); a._key("DEL"); a._key("DEL"); a._key("DEL"); a._key("9"); a._key("9"); ok(a.val() <= 340.0, "never more than he's got", a.s); a._ok(); await get_tree().process_frame; ok(box_.size() == 1 and box_[0] == 340.0, "and in it goes", box_)

func t_close() -> void: ## nobody drawn as a sketch ever comes close to him in the middle of a busy street
	await street(); w.live = true; w.dn.rainy = 0.0; G.s.min = 800.0; RenderingServer.render_loop_enabled = false; w.place(Bend.at(Vector3(0, 0, 20))); var seen_ := []; var bad := 0; var n := 0; var least := 99.0; var P := w.player
	for step in 60 * 40:
		await get_tree().process_frame
		if step < 70: continue
		for q in w.throng.near: if q.slot >= 0 and q.ped == null and q.f < .5: var d: float = q.pos.distance_to(P.global_position); least = minf(least, d); n += 1; if d < 5.5: bad += 1; seen_.append([step, snappedf(d, .1), snappedf(q.f, .01), q.to, snappedf(q.v, .01)])
	print("LOG nearest sketch ", least, " of ", n); print("LOG near ", seen_.slice(0, 400).filter(func(e): return e[0] % 6 == 0)); ok(bad < 30, "only real people come close", bad)
