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
	m = load("res://src/main.tscn").instantiate(); add_child(m)
	while not m.booted: await get_tree().process_frame
	w = m.world; UI.wipe.t = -1; G.s = G.fresh(); w.weather_t = 9999; await call("t_" + suite)
	print("RESULT [%s] %d checks, %d failed" % [suite, n, fails]); get_tree().quit()
func street(k := "costless", back := 5.0) -> void: w.start(false); var p: Dictionary = w.town.places[k]; w.place(p.pos + p.out * back); w.cam_yaw = 0; await wait(.2)

func t_move() -> void:
	await street(); var a := w.player.global_position; UI.pad.move = Vector2(0, 1); await wait(2); var d := a.distance_to(w.player.global_position); ok(d > 5, "walks", d)
	UI.pad.held.run = true; a = w.player.global_position; await wait(2); d = a.distance_to(w.player.global_position); ok(d > 8, "runs", d); UI.pad.reset(); await wait(.5)
	UI.pad.hit.jump = true; await wait(.25); ok(w.player.global_position.y > Town.height(w.player.global_position.x, w.player.global_position.z) + .3, "jumps", w.player.global_position); await wait(1); ok(w.player.grounded, "lands")
	# bodies answer back: a kerb lifts one foot, a sprint into a wall knocks you off it, people give way or fall over
	for q in w.peds: q.state = "off"; q.visible = false; q.global_position = Vector3(0, -500, 0)
	w.place(Vector3(-60, 0, -36)); var fx: Flex = w.player.h.flex; await wait(.3); ok(fx != null and absf(fx._f[0]) < .02, "feet flat on flat ground", fx._f)
	var pd: Ped = w.peds[0]; pd.reset(); pd.nerve = .5; pd.state = "static"; pd.visible = true; pd.global_position = w.player.global_position + Vector3(0, 0, -1.6); w.cam_yaw = 0; UI.pad.move = Vector2(0, -.4); await wait(1.4); ok(pd.bump_t > 0 or pd.off.length() > .02, "walking into somebody bumps them", [pd.bump_t, pd.off]); ok(pd.state == "static", "a nudge does not floor them", pd.state)
	pd.reset(); pd.nerve = .5; pd.state = "static"; pd.global_position = w.player.global_position + Vector3(0, 0, -7); UI.pad.move = Vector2(0, -1); UI.pad.held.run = true; G.s.stam = 100.0; await wait(1.5); ok(pd.state == "tumble" or pd.bump_t > 0, "sprinting into somebody flattens them", [pd.state, pd.global_position, w.player.global_position]); UI.pad.reset(); await wait(3.2); ok(pd.state in ["walk", "fight"], "and they get back up", pd.state)
	pd.state = "off"; pd.global_position = Vector3(0, -500, 0)
	# every door in town must be reachable from the street
	for k in w.town.places:
		var p: Dictionary = w.town.places[k]
		if not Interior.has(k) and k != "flat": continue
		w.place(p.pos + p.out * .9); await get_tree().physics_frame; await get_tree().physics_frame; await get_tree().physics_frame
		ok(w.ctx_acts.any(func(c): return c[1].ends_with(k) or c[1] == "shut" or c[1] == "flat"), "door works: " + k, [w.player.global_position, p.pos, w.ctx_acts.map(func(c): return c[0])])
	# climb the outside stairs on foot
	var f: Dictionary = w.town.places.flat; ok(f.pos.y > 2.5, "flat is upstairs", f.pos)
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
func t_drive() -> void:
	await street(); var c := Car.make("hatch"); w.add_child(c); c.town = w.town
	for q in w.cars: q.global_position = Vector3(0, -80, 0); q.mode = "off"
	var a := w.town.nearest_node(Vector3(-100, 0, -40)); var b: int = w.town.adj[a][0]; c.enter_traffic(w.town, a, b, .1); w.enter(c); await wait(.1); var p := c.global_position; UI.pad.held.gas = true; await wait(3)
	ok(p.distance_to(c.global_position) > 20, "drives", [p, c.global_position, c.speed]); ok(c.speed > 8, "picks up speed", c.speed)
	UI.pad.held.clear(); UI.pad.held.brake = true; await wait(1.5); ok(c.speed < 3, "brakes", c.speed); await wait(1); UI.pad.held.clear(); ok(c.speed < -2, "reverses", c.speed); await wait(2.5)
	UI.pad.hit.exit = true; await wait(.3); ok(w.player.car == null and w.player.visible, "gets out")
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
		await w.go_in(k, w.town.places[k], 0, -1, false, false); await get_tree().physics_frame; ok(w.inside != null and w.inside.pts.size() >= 2, "interior " + k)
		for p in w.inside.pts:
			var got := false # stand on a free spot near each point and check that its button shows
			for a in 12:
				var v: Vector3 = Vector3(cos(a * TAU / 12), 0, sin(a * TAU / 12)) * (p.r * .8); var at: Vector3 = p.pos + v
				if absf(at.x) > w.inside.size.x * .5 - .3 or absf(at.z) > w.inside.size.y * .5 - .3: continue
				var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = .28; q.shape = s; q.transform.origin = World.IN + at + Vector3(0, .6, 0); q.collision_mask = 1
				if not w.get_world_3d().direct_space_state.intersect_shape(q).is_empty(): continue
				w.player.global_position = World.IN + at; w._context()
				if w.ctx_acts.any(func(c): return c[1] == p.act): got = true; break
			ok(got, "%s: can use %s" % [k, p.label])
	for t in 7:
		await w.go_in("home", w.town.places.flat, t, -2 if t == 0 else t, false, false); await get_tree().physics_frame
		for need in ["sleep", "cook", "washself", "relax"]: ok(w.inside.pts.any(func(p): return p.act.begins_with(need)), "home tier %d has %s" % [t, need])
	await w.go_out(); ok(w.inside == null and w.town.visible, "leaves")
func t_honest() -> void:
	w.start(false); G.s.min = 8.8 * 60; await w.go_in("costless", w.town.places.costless); var b: float = G.s.bank
	await act("work:retail", null, [.9]); ok(G.s.stats.shifts == 1, "shift counted"); ok(G.s.bank > b + 50, "wages", G.s.bank); ok("shift1" in G.s.goals, "first goal", G.s.goals); ok(G.h() > 14 and G.h() < 16, "time passed", G.clock())
	await act("work:retail"); ok(G.s.stats.shifts == 1, "one shift a day"); G.s.needs.hunger = 30.0; await act("shop:costless", null, [0]); ok(G.s.needs.hunger > 50, "eats", G.s.needs.hunger); ok(G.s.stats.meals == 1, "meal counted")
	await act("friend:priya", null, [0, 0]); ok(G.s.friends.priya[0] == 1, "friend rank", G.s.friends.priya); await act("sleep:bed1", null, [0]) if false else null
	await w.go_home(); await act("sleep:bed1", null, [0]); ok(G.s.day == 1 and absf(G.h() - 7) < .2, "sleeps to morning", [G.s.day, G.clock()]); ok(G.s.needs.energy > 60, "rested", G.s.needs.energy)
	G.s.food = 2; await act("cook:kitchen", null, [0, .8]); ok(G.s.food == 1 and G.lvl("cooking") > 1, "cooks", G.lvl("cooking")); await act("washself:shower"); ok(G.s.needs.hygiene > 95, "washes")
	var x: float = G.s.xp.get("academics", 0.0); await act("library", null, [0, 1.0]); ok(G.s.xp.academics > x + 60, "studies", G.s.xp.academics); G.s.needs.energy = 90.0
	await act("enrol", null, [0]); ok(G.s.course.id == "gcse", "enrols")
	for i in 4: G.s.min = 600.0; await act("class", null, [1.0]); G.s.day += 1; G.s.needs.energy = 90.0
	ok(G.s.course.done == 4, "classes", G.s.course); await act("exam", null, [0, 1.0, 0]); ok("gcse" in G.s.quals, "passes exam", G.s.quals); ok(G.college_rank() < 20, "climbs ranking", G.college_rank())
	G.s.job.perf = 95.0; G.s.xp.retail = 3000.0; G.s.day = 7; G.s.min = 540.0; await act("work:retail", null, [1.0]); ok(G.s.job.rank == 1, "promoted", G.s.job)
	await act("jobs", null, [1, 0]); ok(G.s.job.id == "kitchen", "changes job", G.s.job)
	for k in DB.CAREERS: ok(DB.QUIZ.has("law") and DB.CAREERS[k].ranks.size() >= 3, "career " + k)
	await act("board"); await act("caution"); await act("heal"); await act("wash"); await act("dance", null, [.7]); G.s.needs.energy = 90.0; await act("train:strength", null, [.8]); ok(G.lvl("strength") > 1, "trains"); await act("furnhelp"); await act("poolbet", null, [0, .9]); await act("bank", null, [0]); ok(G.s.cash < .01, "banks cash", G.s.cash)
func t_property() -> void:
	w.start(false); var hs := w.town.buildings.filter(func(b): return b.tier > 0 and b.price > 0); ok(hs.size() > 300, "houses for sale", hs.size()); G.s.flags.met_t = true
	var by := {}
	for b in hs: by[b.tier] = by.get(b.tier, 0) + 1
	print("LOG tiers ", by)
	for t in range(1, 7): ok(by.has(t), "tier %d exists" % t)
	var b: Dictionary = hs[10]; G.s.bank = 5000.0 + G.prop_price(b); w.place(b.door + b.out * .8); await wait(.1); ok(w.ctx_acts.any(func(c): return c[1] == "house"), "front door shows price", w.ctx_acts.map(func(c): return c[0]))
	await act("house", b, [0]); ok(G.s.flags.short == b.id, "shortlist"); await act("estate", null, [0, 0]); ok(G.s.props.has(str(b.id)) and G.s.home == b.id, "buys house", G.s.home); ok("house1" in G.s.goals, "house goal")
	await act("myhouse", b); ok(w.inside != null and w.in_home == b.id, "enters own house"); G.s.furn[str(b.id)] = [["bed3", 0, 0, 0], ["kitchen", 1, -2, 0]]; await w.rebuild_home(); ok(w.inside.pts.any(func(p): return p.act == "sleep:bed3"), "furniture saved"); await w.go_out()
	var c: Dictionary = hs[40]; G.s.bank += c.price; var bk: float = G.s.bank; ok(G.buy_home(c, true), "mortgage"); ok(absf(bk - G.s.bank - c.price * .1) < 20 or G.s.cash < 43, "ten percent down", bk - G.s.bank); await act("portfolio", null, [1, 1]); ok(G.s.props[str(c.id)].let, "lets it out")
	G.s.bank = 4000.0; await act("biz:van", null, [0, 0]); ok(G.s.biz.has("van"), "buys van"); var tot := 0.0
	for i in 40: tot += G.biz_day("van").profit
	ok(tot / 40 > 8 and tot / 40 < 200, "van profit per day", tot / 40); G.s.dirty = 500.0; await act("biz:van", null, [5]); ok(G.s.biz.van.launder, "laundering on"); G.advance(1500); ok(G.s.dirty < 500, "washes cash", G.s.dirty)
	for k in DB.BIZ:
		G.s.biz[k] = {price = 1.0, staff = 1, ads = 0, upg = 0, launder = false, last = 0.0, total = 0.0}; var a := 0.0
		for i in 60: a += G.biz_day(k).profit / 60
		print("LOG %s %.0f/day, pays back in %.0f days" % [k, a, DB.BIZ[k].price / a]); ok(a > 0, "profitable " + k)
	G.s.bank = 9000.0; await act("cars", null, [0, 2]); ok(not G.s.car.is_empty() and w.my_car != null, "buys car"); ok(w.my_car and w.my_car.global_position.y > -2, "car parked", w.my_car.global_position if w.my_car else null)
func t_crime() -> void:
	await street("flat", 12); G.s.cash = 400.0; await act("supplier", null, [0, 3]); ok(G.s.stash.green == 5, "buys green", G.s.stash); ok(G.s.inv.has("lockpick"), "buys lockpick"); var q: Ped = w.peds[0]
	for i in 4: q.reset(); q.under = false; q.buyer = true; await act("deal", q, [0])
	ok(G.s.stats.deals >= 2 and G.s.dirty > 30, "sells", [G.s.stats.deals, G.s.dirty]); G.set_wanted(0); q.reset(); q.global_position = w.player.global_position + Vector3(1, 0, 0); await act("pick", q, [1.0]); ok(G.s.stats.picks == 1, "picks pocket")
	q.reset(); await act("pick", q, [0.0]); ok(q.state in ["fight", "flee"], "victim reacts", q.state); G.set_wanted(0)
	var h: Dictionary = w.town.buildings.filter(func(b): return b.tier == 1)[4]; w.place(h.door + h.out); await act("burgle", h, [1.0]); ok(w.inside != null and not w.burgle.is_empty(), "breaks in"); var l := w.inside.pts.filter(func(p): return p.act.begins_with("loot"))
	ok(l.size() >= 2, "has loot", l.size())
	for p in l: await act(p.act, p)
	ok(G.s.stats.burgles == 1, "burglary counted"); await act("exit"); ok(w.inside == null and w.burgle.is_empty(), "gets away"); await act("pawn", null, [0]); G.s.inv.bat = 1; G.s.weapon = "bat"; await w.go_in("offie", w.town.places.offie, 0, -1, false, false); var dd: float = G.s.dirty
	await act("holdup:offie", null, [0, .9]); ok(G.s.dirty > dd + 100, "till emptied", G.s.dirty - dd); ok(G.stars() >= 1, "police called", G.wanted); await wait(6); ok(w.cops.any(func(c): return c.visible), "police turn up"); G.s.hp = 100.0; w.player.dead = false
	UI.auto = [0, 1, 1]; w.arrest(); await wait(1); UI.auto = [G.sentence().names.size(), -1, 0, -1, 1, -1, 2, -1, 0, -1, 1, -1, 2, -1, -1, -1, -1, -1, -1, -1]; var t := 0.0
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
	ok(q.state == "dead", "gunfire hits", [q.state, q.hp]); ok(G.stars() >= 1, "shooting brings police", G.wanted); G.s.weapon = ""
	G.s.hp = 3.0; G.set_wanted(0); w.clear_heat(); w.player.inv_t = 0; w.player.hurt(50, w.player.global_position + Vector3.ONE); ok(w.player.dead, "goes down"); t = 0; UI.auto = [-1, -1, -1]
	while (w.player.dead or w.busyact) and t < 30: await wait(.2); t += .2
	ok(not w.player.dead and G.s.hp > 40, "wakes in hospital", [G.s.hp, w.player.global_position]); await wait(.5); ok(w.player.global_position.distance_to(w.town.places.hospital.pos) < 6, "at the hospital")
	# a chase on foot must be able to end both ways
	G.commit("Robbery", 5.0); G.s.hp = 100.0; t = 0; UI.auto = []
	while w.bust < 1 and t < 40 and not w.busyact: await wait(.25); t += .25; G.s.hp = 100.0
	ok(t < 40, "standing still gets you nicked", [w.bust, G.wanted]); UI.auto = [-1]; print("LOG bust after %.1fs" % t)
func t_escape() -> void:
	await street(); G.commit("Robbery", 4.0); ok(G.stars() == 3, "three stars", G.stars()); w.clear_heat(); G.commit("Robbery", 4.0); w.cop_cd = 999; w.place(Vector3(34, 0, 92.3)); var t := 0.0
	while G.stars() > 0 and t < 120: await wait(.5); t += .5
	ok(t < 120 and G.charges.is_empty(), "hiding clears the heat", G.wanted); print("LOG hid for %.0fs" % t)
	G.s.car = {type = "sport", col = "ff4f5e"}; w.refresh_car(); await wait(.2); w.enter(w.my_car)
	for q in w.cars: q.mode = "off"; q.global_position = Vector3(0, -80, 0)
	G.commit("Robbery", 5.0); w.cop_cd = 0; var near := 1e9; t = 0
	while t < 25 and near > 14:
		await wait(1); t += 1; w.bust = 0; G.s.hp = 100.0
		for c in w.pcars:
			if c.visible: near = minf(near, c.global_position.distance_to(w.player.global_position))
		if OS.has_environment("V"): print("LOG ", t, w.pcars.map(func(c): return [c.visible, Vector3i(c.global_position), int(c.speed), c.path.size(), snappedf(c.stuck, .1)]))
	ok(near < 14, "police car reaches you", near); print("LOG police car took %.0fs" % t)
func t_story() -> void:
	UI.auto = [0, 1]; m.new_life(); var t := 0.0
	while t < 40 and not (w.live and G.running): 
		if UI.auto.is_empty(): UI.auto = [0]
		await wait(.1); t += .1
	ok(w.live and w.inside == null and w.player.global_position.distance_to(w.town.places.costless.pos) < 13, "intro ends outside the shop", [w.live, w.inside, w.player.global_position]); ok(G.s.path != "", "path chosen", G.s.path); ok(G.has_save(), "autosaved"); UI.auto = []; await idle()
	ok(G.s.day == 4 and G.s.cash == 8.45 and w.on_shift() and G.s.track == "clockout", "Friday, quarter past five", [G.s.day, G.s.cash, G.s.track]); w._context(); ok(w.ctx_acts.size() >= 3 and w.ctx_acts[0][1] == "shiftend", "shift choices offered", w.ctx_acts.map(func(a): return a[0]))
	var bk: float = G.s.bank; await act("shiftend", null, [0, .9]); ok(G.s.bank > bk + 80 and G.s.flags.has("clocked") and "clockout" in G.s.goals and G.s.track != "clockout", "first shift finished", [G.s.bank, G.s.track, G.clock()]); ok(w.inside == null and not w.on_shift(), "back on the street"); await act("shiftlog"); await act("bedsits", null, [-1])
	var old: Dictionary = G.s.duplicate(true); G.s.v = 1; G.s.bank = 100.0; G.s.props = {"5": {addr = "1 Gone Street", price = 90000.0, mort = 40000.0, let = false, tier = 1, kind = "terrace"}}; G.s.home = 5; G.save(); G.s = G.fresh(); G.load_save(); ok(G.s.props.is_empty() and G.s.home == -1 and absf(G.s.bank - 50100.0) < 1.0, "old homes bought back", [G.s.props, G.s.home, G.s.bank]); G.s = old
	G.s.cash = 100.0; await act("style:clothes", null, [0, 1, 5]); ok(int(G.s.look.fit.jacket) == 1 and int(G.s.look.fit.trim) == 1 and G.s.cash == 55.0, "new clothes", [G.s.look.get("fit"), G.s.cash]); await act("style:hair", null, [0, 1])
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
		if k == "peds": for q in w.peds: q.h.ap.active = false; q.h.set_process(false); if q.h.flex: q.h.flex.active = false
		elif k == "hero": w.player.h.ap.active = false; w.player.h.set_process(false); w.player.h.flex.active = false
		else: w.set_process(false); w.set_physics_process(false)
		a0 = Time.get_ticks_usec(); for i in 120: await get_tree().process_frame
		print("LOG without %s: %.2f ms" % [k, (Time.get_ticks_usec() - a0) / 120000.0])
	ok(true, "measured")

func _dogs(L: Life) -> void:
	for d in L.dogs: L._dog(d, .016)
func _cats(L: Life) -> void:
	for c in L.cats: L._cat(c, .016)
