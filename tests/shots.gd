extends Node
## Developer harness: SHOT=<name> renders one in-game situation to shots/<name>.png. Run through tools/shot.sh.
var m: Main
func _ready() -> void:
	draw(false); m = load("res://src/main.tscn").instantiate(); add_child(m) # nothing is drawn while loading; needs --fixed-fps
	while not m.booted: await get_tree().process_frame
	var tb := Time.get_ticks_msec(); var w := m.world; var k := OS.get_environment("SHOT"); G.s.min = 60 * float(OS.get_environment("H") if OS.has_environment("H") else "14"); UI.wipe.t = -1
	if OS.get_environment("SEX") == "1":
		G.become(1)
		for q in OS.get_environment("WEAR").split(",", false): G.s.look.fit[q.split(":")[0]] = int(q.split(":")[1])
		w.player.dress()
	G.s.cash = 1240; w.dn.rainy = 0; w.weather_t = 999
	if OS.has_environment("RAIN"): w.dn.rainy = 1; w.dn.wet = 1; w.weather_t = 99
	draw(OS.has_environment("RAIN")) # drawing is off while the scene plays out, which needs --fixed-fps; rain particles only move on drawn frames
	if has_method("s_" + k): await call("s_" + k, w)
	if OS.has_environment("LOD"): get_viewport().mesh_lod_threshold = float(OS.get_environment("LOD")); Hero.always = true
	if OS.has_environment("SC"): Pace.me.set_process(false); get_viewport().scaling_3d_scale = float(OS.get_environment("SC")); get_viewport().mesh_lod_threshold = 1.25 / float(OS.get_environment("SC"))
	if OS.has_environment("FSR"): get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR; get_viewport().fsr_sharpness = float(OS.get_environment("FSR"))
	if OS.has_environment("AA"): get_viewport().screen_space_aa = int(OS.get_environment("AA")) as Viewport.ScreenSpaceAA
	if OS.has_environment("RANGE"): # everything stays detailed this many times further away: shows what is missing in the distance
		var rk := float(OS.get_environment("RANGE")); for q in w.find_children("*", "GeometryInstance3D", true, false): q.visibility_range_begin *= rk; q.visibility_range_end *= rk
		get_viewport().mesh_lod_threshold = 0.0
	var ts := Time.get_ticks_msec(); draw(true)
	for i in 7: await get_tree().process_frame
	await RenderingServer.frame_post_draw; DirAccess.make_dir_absolute("res://shots"); get_viewport().get_texture().get_image().save_png("res://shots/%s.png" % (k + OS.get_environment("SUF"))); print("LOG ok %s boot %.1fs play %.1fs draw %.1fs draws %d tris %dk" % [k, tb / 1000.0, (ts - tb) / 1000.0, (Time.get_ticks_msec() - ts) / 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000]); get_tree().quit()
func _init() -> void: Hero.always = OS.has_environment("FINE")
func street(w: World, k := "costless", back := 9.0) -> void:
	w.start(false); var p: Dictionary = w.town.places[k]; w.place(p.pos + p.out * back); w.cam_yaw = atan2(p.out.x, p.out.z); w.player.rotation.y = w.cam_yaw; for i in 40: await get_tree().process_frame
func s_foot(w: World) -> void: await street(w)
func s_target(w: World) -> void: # the reference picture: St. Mary Street, a quarter past five
	w.start(false); w.place(Bend.at(Vector3(-2.5, 0, 79.8))); w.cam_yaw = PI; w.cam_pitch = 0.0; w.player.rotation.y = PI; G.s.day = 4; G.s.min = 17.25 * 60; G.s.cash = 8.45; G.s.flags.onshift = 4; G.s.track = "clockout"; for i in 60: await get_tree().process_frame
func s_peds(w: World) -> void: # a row of townsfolk in daylight
	w.start(false); w.place(Bend.at(Vector3(2.2, 0, 70))); G.s.min = 17.0 * 60; w.cam_yaw = PI; UI.hud.visible = false; await get_tree().process_frame
	var r := RandomNumberGenerator.new(); r.seed = int(OS.get_environment("SEED"))
	for i in w.peds.size():
		var p: Ped = w.peds[i]; if i < 14: var l := Look.fresh(r); if OS.has_environment("BAG"): l.bag = Bags.KINDS[(i + int(OS.get_environment("BAG"))) % 6]; p.h.build(l)
		p.state = "static" if i < 14 else "off"; p.visible = i < 14; p.global_position = Vector3(1.9 - (i % 7) * .80 - (.4 if i > 6 else 0.0), Town.height(1.9 - (i % 7) * .80 - (.4 if i > 6 else 0.0), 76), 76.0 + (1.3 if i > 6 else 0.0)) if i < 14 else Vector3(0, -500, 0); p.rotation.y = 0.0 if OS.get_environment("KEY") != "back" else PI; p.h.play("idle"); if OS.has_environment("BAG"): p.visible = i < 6; pass
	w.cam_over = [Transform3D(Basis(), Vector3(-.2, 1.35, 72.6)).looking_at(Vector3(-.2, 1.12, 76)), 24.0] if OS.has_environment("BAG") else [Transform3D(Basis(), Vector3(-.6, 1.35, 71.4)).looking_at(Vector3(-.6, .95, 76)), 40.0]; w.cam.global_transform = w.cam_over[0]
	for i in 30: await get_tree().process_frame
func s_street(w: World) -> void: # KEY: x,z,yaw degrees[,hour]
	var q := OS.get_environment("KEY").split(","); w.start(false); w.place(Vector3(float(q[0]), 0, float(q[1]))); w.cam_yaw = deg_to_rad(float(q[2])); w.cam_pitch = 0.0; w.player.rotation.y = w.cam_yaw; G.s.min = (float(q[3]) if q.size() > 3 else 14.0) * 60; for i in 60: await get_tree().process_frame
func s_deck(w: World) -> void: # KEY: along,off,up,yaw,hour from the flat's door
	var q := OS.get_environment("KEY").split_floats(","); await street(w); var d: Dictionary = w.town.places.flat; w.place(d.pos + (d.out as Vector3) * q[1] + Vector3(0, q[2], q[0])); w.cam_yaw = deg_to_rad(q[3]); w.cam_pitch = 0.0; w.player.rotation.y = w.cam_yaw; G.s.min = q[4] * 60.0
	if q.size() > 5: for b in w.town.buildings: if b.pos.distance_to(d.pos) < 46: print("LOG b ", b.kind, " ", b.addr, " ", b.pos.snappedf(.1), " w ", snappedf(b.w, .1), " out ", b.out, " rc ", w.town.lots[Vector2i(1, 0)])
	for i in 40: await get_tree().process_frame
func s_spots(w: World) -> void: # who is where near KEY x,z
	await s_street(w); var me := w.outside_pos(); var S: Array = w.town.backs.spots
	for i in S.size(): if S[i][0].distance_to(me) < 25: print("LOG spot ", i, S[i], " d ", S[i][0].distance_to(me), " used ", w.life.used.has(i))
	for p in w.life.folk: print("LOG folk ", p.spot, " ", p.state, " ", p.doing, " ", p.global_position, " vis ", p.visible)
func s_flat(w: World) -> void: await street(w, "flat", 9)
func s_home(w: World) -> void: w.start(true); for i in 40: await get_tree().process_frame
func s_opening(_w: World) -> void: # straight after the intro, as a new player sees it
	UI.auto = [0, 1]; m.new_life(); var t := 0.0
	while t < 60 and not (m.world.live and m.world.inside == null and G.s.day == 4):
		t += .1; if UI.auto.is_empty(): UI.auto = [0]
		await get_tree().create_timer(.1).timeout
	UI.auto = []; for i in 40: await get_tree().process_frame
func s_title(_w: World) -> void: m.title(); for i in 60: await get_tree().process_frame
func s_phone(w: World) -> void: await street(w); w.acts.run("phone", null); for i in 30: await get_tree().process_frame
func s_map(w: World) -> void: # KEY: uk, sel, far
	await street(w); var key := OS.get_environment("KEY"); for z in range(-120, 150, 18): TownMap.mark(Vector3(0, 0, z), 46.0)
	for x in range(-90, 110, 16): TownMap.mark(Vector3(x, 0, 40), 40.0)
	if "far" in key: G.s.been = {dorchester = 1, poole = 1, bournemouth = 1, southampton = 2, portland = 1, winchester = 3, london = 4}; G.s.trips = {"weymouth dorchester": 1, "weymouth portland": 1, "dorchester poole": 1, "poole bournemouth": 1, "bournemouth southampton": 1, "southampton winchester": 1, "winchester london": 1}
	w.acts.run("map", null); for i in 8: await get_tree().process_frame
	var m: MapView = null; for q in UI.menus.get_children(): if q is MapView: m = q
	if "uk" in key: m._level(1)
	if "sel" in key: m.sel = "costless" if m.lv == 0 else "southampton"
	if "far" in key: m.kw[1] = 1.9; m.cw[1] = Nation.at("southampton") + Vector2(-20, -60)
	for i in 90: await get_tree().process_frame
func s_skills(w: World) -> void: await street(w); Phone.skills(); for i in 30: await get_tree().process_frame
func s_goals(w: World) -> void: await street(w); MissionBoard.open(); for i in 30: await get_tree().process_frame
func s_deco(w: World) -> void:
	w.start(true)
	for i in 10: await get_tree().process_frame
	w.acts.run("decorate", null); for i in 60: await get_tree().process_frame
func s_talk(w: World) -> void: await street(w, "flat", 9); w.acts.friend("dazza", w.dazza); for i in 90: await get_tree().process_frame
func s_car(w: World) -> void:
	await street(w); var c := Car.make(OS.get_environment("KEY") if OS.get_environment("KEY") != "" else "sport"); w.add_child(c); c.town = w.town; var a := w.town.nearest_node(Bend.at(Vector3(180, 0, 60))); c.enter_traffic(w.town, a, w.town.adj[a][0], .1); w.enter(c)
	for i in 60: UI.pad.held.gas = true; await get_tree().process_frame
func s_fight(w: World) -> void:
	await street(w); for i in 2: var q: Ped = w.peds[i]; q.global_position = w.player.global_position + Vector3(-.6 + i * 1.6, 0, -1.2 - i); q.state = "fight"; q.visible = true; q.hp = 60
	for i in 40:
		if i % 12 == 0: UI.pad.hit.attack = true
		await get_tree().process_frame
func s_cops(w: World) -> void: await street(w); G.commit("Robbery", 6.0); G.s.hp = 100; for i in 260: await get_tree().process_frame; G.s.hp = 100; w.bust = 0
func s_plan(w: World) -> void: # a shop from above
	await street(w); w.live = true; await w.go_in(OS.get_environment("KEY"), w.town.places[OS.get_environment("KEY")], 0, -1, false, false); w.player.visible = false; var z := w.inside.size; var h := maxf(z.y * 1.25, z.x * .85); w.cam_over = [Transform3D(Basis(), World.IN + Vector3(0, h * 1.45, h * .95)).looking_at(World.IN + Vector3(0, 0, .2)), 38.0]
	for n in 40: await get_tree().process_frame
func _still() -> Image:
	draw(true)
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var g := get_viewport().get_texture().get_image(); draw(false); return g
func s_seawall(w: World) -> void: # KEY: x from the kerb, z, which way he looks
	w.start(false); var K := OS.get_environment("KEY").split(","); var z := float(K[1]); w.place(Vector3(Town.esp(z) + float(K[0]), 0, z)); w.cam_yaw = float(K[2]); w.player.rotation.y = w.cam_yaw; UI.hud.visible = false
	for i in 40: await get_tree().process_frame
func s_shop(w: World) -> void: # KEY: the shop, seconds to let it run, how many pictures, camera x,y,z, looking at x,z
	w.start(false); var K := OS.get_environment("KEY").split(","); await w.go_in(K[0], w.town.places[K[0]], 0, -1, false, false); w.busyact = false; UI.hud.visible = false; var im := []; w.player.global_position = World.IN + Vector3(w.inside.size.x * .5 - .6, 0, w.inside.size.y * .5 - .6)
	for i in int(K[1]) * 60: await get_tree().process_frame
	w.cam_hard = func(): return [Transform3D(Basis(), World.IN + Vector3(float(K[3]), float(K[4]), float(K[5]))).looking_at(World.IN + Vector3(float(K[6]), .7, float(K[7]))), 62.0]
	for n in int(K[2]):
		for i in 150: await get_tree().process_frame
		im.append(await _still())
	_strip(im, 2, "shop")
func s_wire(w: World) -> void: # KEY: the car, then ":lock" to break the column first
	await street(w); w.live = true; var K := OS.get_environment("KEY").split(":"); var c := Car.make(K[0] if K[0] != "" else "hatch"); w.add_child(c); c.town = w.town; c.mode = "parked"; c.global_position = Vector3(92, Town.height(92, 20), 20); w.place(c.global_transform * Vector3(2.0, 0, 1.6))
	draw(false)
	for i in 20: await get_tree().process_frame
	var go := func(): await CarDoor.get_in(w, c, {zone = .2, lock = K.size() > 1})
	go.call(); var im := []; var hw: HotWire = null
	while hw == null:
		await get_tree().process_frame; if Engine.get_process_frames() % 60 == 0: print("LOG ", Time.get_ticks_msec(), " ", RenderingServer.render_loop_enabled, " ", w.player.global_position, w.player.h.cur, " ", w.player.car, " ", UI.menus.get_children())
		for q in UI.menus.get_children(): if q is HotWire: hw = q
	for i in 70: await get_tree().process_frame
	draw(true); for q in 3: await get_tree().process_frame
	im.append(await _still()); hw.held = true; draw(false)
	for i in 46: await get_tree().process_frame
	draw(true); for q in 3: await get_tree().process_frame
	im.append(await _still())
	for i in 40: await get_tree().process_frame
	draw(true); for q in 3: await get_tree().process_frame
	im.append(await _still()); draw(false); hw.rev = hw.band; hw.held = false; hw._let_go(); hw.rev = hw.band; hw._let_go()
	for i in 85: await get_tree().process_frame
	draw(true); for q in 3: await get_tree().process_frame
	im.append(await _still()); _strip(im, 2, "wire")
func s_bikes(w: World) -> void: # KEY: which one of today's locked bikes
	await street(w); var n := int(OS.get_environment("KEY")); var C := w.chained; var S := range(C.slots.size()).filter(func(i): return not C.at(i).is_empty()); var q: Array = C.slots[S[n]]; w.place(q[0] + q[2] * 1.5 + Vector3(-q[2].z, 0, q[2].x) * .9); w.cam_yaw = atan2(q[2].x, q[2].z) + .3; w.player.rotation.y = w.cam_yaw; w.cam_pitch = -.12; for i in 40: await get_tree().process_frame
	G.s.inv.cutters = 1; w.aim.on = C.here.get(S[n]); w.ctx_t = 0.0; for i in 10: await get_tree().process_frame
	draw(true); for i in 6: await get_tree().process_frame
func s_lot(w: World) -> void: # one car on a dealer's lot. KEY: kingfisher, banger or halcyon
	await street(w); G.s.bank = 9000.0; var k := OS.get_environment("KEY"); var l := Dealers.stock(w, k); var s: Dictionary = l[l.size() / 2]; w.place(w.parking.slots[s.slot][0] + w.parking.slots[s.slot][1] * 3.4); for i in 30: await get_tree().process_frame
	draw(true); for i in 3: await RenderingServer.frame_post_draw
	Dealers.deal(w, s, Store.open(Dealers.LOT[k][0], Dealers.LOT[k][5], Color(Dealers.LOT[k][6])), w.parking.here.get(s.slot)); for i in 70: await get_tree().process_frame
func s_store(w: World) -> void: # the half-screen shop. KEY: item to look at
	await street(w); await w.go_in("bakery", {pos = Vector3(0, 0, 70), out = Vector3.BACK, name = "bakery", n = 0}, 0, -1, false, false); for i in 30: await get_tree().process_frame
	draw(true); for i in 3: await RenderingServer.frame_post_draw # a picture has to exist before it can be blurred
	var s := Store.open("Portland Bakes", "Baked here since five this morning", UI.TEAL); var at := int(OS.get_environment("KEY")) if OS.has_environment("KEY") else 0
	s.pick([{t = "Crusty white loaf", sub = "Eight slices, still warm", m = "loaf", right = "£2.40", tags = ["8 slices", "for the kitchen"], info = "Still warm. Goes in the cupboard at home."}, {t = "Cheese straw", sub = "The baker recommends them, repeatedly", m = "cheesestraw", right = "£1.60", tags = ["+12 food", "+5 fun"]}, {t = "Sausage roll", sub = "Flaky, hot, over too soon", m = "sausroll", right = "£2.20", tags = ["+22 food"]}, {t = "Belgian bun", sub = "Icing first or last, your choice", m = "icedbun", right = "£2.00"}, {t = "Cream tea for one", sub = "Scone, jam, cream, a pot of tea", m = "creamtea", right = "£5.80", tags = ["+30 food", "+14 fun", "25 min"]}, {t = "Celebration cake", sub = "Boxed up, for somebody you like", m = "cake", right = "£24.00", tags = ["gift"]}, {t = "Old sofa", sub = "Off the kerb", m = "f:sofa_tat", right = "£20.00", off = true}, {t = "Scooter", sub = "50cc", m = "bike:scoot", right = "£640.00"}], {at = at})
	for i in 70: await get_tree().process_frame
func s_buy(w: World) -> void: # any real counter. KEY="place|act|item index|taps before", taps as a,b,c
	var K := OS.get_environment("KEY").replace(";", "|").split("|"); await street(w); G.s.cash = 64.2; for k in ["eggs", "milk", "butter", "cheese", "bread", "beans", "tomtin", "spag", "mince", "onion", "potato"]: Pantry.add(k, 1)
	if K[0] == "home": await w.go_home(true)
	else: await w.go_in(K[0], w.town.places.get(K[0], w.town.shops.filter(func(q): return q.k == K[0])[0] if not w.town.places.has(K[0]) else {}), 0, -1, false, false)
	for i in 30: await get_tree().process_frame
	if K[1] == "album": for i in 9: Cards.mine().append_array(Cards.pack())
	if K[1] == "album" and K.size() > 2: Cards.mine().append([48, 1, 9.6, 0]); Cards.mine().append([54, 0, 9.0, 9])
	draw(true); for i in 3: await RenderingServer.frame_post_draw
	match K[1]:
		"album": Album.open()
		"pack": Album.unwrap(Cards.pack().slice(0, 5) + [Cards.draw("r"), Cards.draw("h"), Cards.draw("s")])
		"duel": 
			for i in 3: Cards.mine().append_array(Cards.pack())
			Album.duel()
		_: w.acts.run(K[1], null)
	for i in 8: await get_tree().process_frame
	draw(false); for i in 50: await get_tree().process_frame
	if K.size() > 2 and K[2] != "":
		for c in UI.menus.get_children():
			if c is Store: c._tap(int(K[2]))
			elif c is Album and c.mode == "look": c.big = int(K[2]); c.tb = c.t
			elif c is Album and c.mode == "pack": for i in 6: c.face[i] = c.t - 1.0
			elif c is Album: c._play(1)
	for i in (30 if K[1] == "duel" else 90): await get_tree().process_frame
func s_bite(w: World) -> void: # eating and drinking, as a strip. KEY=model,model
	await street(w); await w.go_in("chippy", w.town.places.chippy, 0, -1, false, false); w.player.global_position = World.IN + Vector3(0, 0, -.7); w.busyact = true; for i in 20: await get_tree().process_frame
	var P := []
	for k in OS.get_environment("KEY").split(","):
		Bite.play(w, k, 4.4); var t := 0.0
		for q in [.45, 1.15, 1.7, 3.0]:
			while t < q: t += get_process_delta_time(); await get_tree().process_frame
			P.append(await _snap())
		while t < 4.8: t += get_process_delta_time(); await get_tree().process_frame
	var n := OS.get_environment("KEY").split(",").size(); var z: Vector2i = P[0].get_size(); var W := Image.create(z.x * 4, z.y * n, false, P[0].get_format()); for i in P.size(): W.blit_rect(P[i], Rect2i(Vector2i.ZERO, z), Vector2i(i % 4 * z.x, i / 4 * z.y))
	W.save_png("res://shots/bite_strip.png"); print("LOG strip")
func s_rooms(w: World) -> void: # shop after shop from just inside the window, one picture each. KEY=bakery:0,charity:1
	await street(w); UI.hud.visible = false; w.player.visible = false; var hd := OS.has_environment("HR"); G.s.min = float(OS.get_environment("HR")) * 60.0 if hd else 13.0 * 60.0
	for q in OS.get_environment("KEY").split(","):
		var p := q.split(":"); var n := int(p[1]) if p.size() > 1 else 0; await w.go_in(p[0], {pos = Vector3(0, 0, 70), out = Vector3.BACK, name = p[0], n = n}, 0, -1, false, false); w.player.visible = false; var z := w.inside.size
		var c := World.IN + Vector3(z.x * .10, minf(w.inside.hi + 1.0, 4.6) + z.y * .10, z.y * .5 + 3.4 + z.y * .16); w.live = false; w.cam_over = [Transform3D(Basis(), c).looking_at(World.IN + Vector3(0, .7, -z.y * .10)), 52.0 if z.x < 12 else 58.0]; w.cam.global_transform = w.cam_over[0]; w.cam.fov = w.cam_over[1]
		draw(true)
		for i in 8: w.inside.see(c, World.IN + Vector3(0, 0, 0), 1.0); w.cam.global_transform = w.cam_over[0]; w.cam.fov = w.cam_over[1]; await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.save_png("res://shots/room_%s_%d.png" % [p[0], n]); print("LOG room %s people %d" % [q, w.inside.people.size()]); draw(false)
func s_in(w: World) -> void: await street(w); var k := OS.get_environment("KEY"); await w.go_in(k, w.town.places[k], 0, -1, false, false); w.player.position = World.IN + Vector3(.6, 0, 1.6); w.cam_yaw = .3; for i in 30: await get_tree().process_frame
func s_big(w: World) -> void: w.start(false); await w.go_in("home", w.town.places.flat, 5, 9, false, false); for i in 30: await get_tree().process_frame
func s_mini(w: World) -> void: await street(w); Mini.play(OS.get_environment("KEY"), {}); for i in 40: await get_tree().process_frame
func s_casino(w: World) -> void: await street(w); Casino.play(OS.get_environment("KEY")); for i in 30: await get_tree().process_frame
func s_court(w: World) -> void: await street(w); G.commit("Armed robbery", 4); G.commit("Assault", 1); w.arrest(); for i in 190: await get_tree().process_frame
func s_pass(w: World) -> void: await street(w); UI.pass_time("Sleeping, badly", 600); for i in 24: await get_tree().process_frame
func s_splash(w: World) -> void: await street(w); UI.splash("Promoted", "Supervisor. £14 an hour.", UI.ACID, 9); for i in 20: await get_tree().process_frame
## Acting at the till, as a strip. KEY: clip[,x,y,forward of the camera[,x,y,forward it looks at[,fov]]] measured from where he stands
func s_till(w: World) -> void:
	await street(w); await w.go_in("costless", w.town.places.costless, 0, -1, false, false); w.live = false; w.busyact = true; UI.hud.visible = false; var q := OS.get_environment("KEY").split(","); var P := []; var p := w.player; Opening.stand(w); var clip: String = q[0]
	var a := Opening.at(float(q[1]), float(q[2]), float(q[3])) if q.size() > 3 else Opening.at(.55, 1.7, 1.5); var b := Opening.at(float(q[4]), float(q[5]), float(q[6])) if q.size() > 6 else Opening.at(0, 1.1, .2); var fv := float(q[7]) if q.size() > 7 else 40.0
	if clip == "till_phone": p.h.hold("phone")
	p.h.play(clip, 1.0, true); p.h.ap.speed_scale = 1.0; w.cam_over = [Transform3D(Basis.IDENTITY, a).looking_at(b, Vector3.UP), fv]; w.cam.global_transform = w.cam_over[0]; w.cam.fov = fv; w.inside.dark_peek = true; w.inside.see(a, p.global_position, 1.0); Opening.focus(w, a.distance_to(b))
	for i in 8:
		var T := p.h.ap.current_animation_length * (i + .3) / 8.0
		while p.h.ap.current_animation_position < T - .02 and p.h.ap.is_playing(): await get_tree().process_frame
		P.append(await _snap())
	_strip(P, 4, "till_" + clip)
func _snap() -> Image: # draw just long enough for one picture
	draw(true); for i in 3: await RenderingServer.frame_post_draw
	var a := get_viewport().get_texture().get_image(); draw(false); return a
func _strip(P: Array, cols: int, nm: String) -> void:
	var a: Image = P[0]; var W := a.get_width(); var H := a.get_height(); var out := Image.create(W * cols, H * ceili(P.size() / float(cols)), false, Image.FORMAT_RGB8)
	for i in P.size(): var q: Image = P[i]; q.convert(Image.FORMAT_RGB8); out.blit_rect(q, Rect2i(0, 0, W, H), Vector2i(i % cols * W, i / cols * H))
	out.save_png("res://shots/strip_%s.png" % nm)
## Shop windows close up. KEY: first shop, how many, metres back, hour, 1 = the version drawn far away
func s_fronts(w: World) -> void:
	var q := Array(OS.get_environment("KEY").split(",")).map(func(e): return float(e)); w.start(false); UI.hud.visible = false; G.s.min = q[3] * 60; w.dn.apply(q[3], w.player.global_position); var P := []; var seen := {}; w.live = false; w.player.visible = false
	for b: Dictionary in w.town.buildings:
		if b.kind != "shop" or seen.has(b.name): continue
		seen[b.name] = 1; if seen.size() <= int(q[0]) or seen.size() > int(q[0] + q[1]): continue
		var c: Vector3 = b.pos + b.out * (b.d * .5); w.place(c + b.out * 2.0); w.cam_over = [Transform3D(Basis.IDENTITY, c + b.out * q[2] + Vector3(.4, 1.65, 0)).looking_at(c + Vector3(0, 1.62, 0), Vector3.UP), 62.0]; w.cam.global_transform = w.cam_over[0]; w.cam.fov = 62.0
		if q.size() > 4 and q[4] > 0:
			for mi in w.town.get_children(): if mi is MeshInstance3D and mi.global_position.distance_to(c) < 1.0: mi.visible = mi.visibility_range_begin > 0; mi.visibility_range_begin = 0.0
		for i in 6: await get_tree().process_frame
		P.append(await _snap()); print("LOG front ", seen.size(), " ", b.name)
	_strip(P, 4, "fronts_%d%s" % [int(q[0]), "f" if q.size() > 4 and q[4] > 0 else ""])
## Looking in at one shop from where a player would stand. KEY: part of the name, sideways, metres back, hour
func s_peer(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); w.start(false); UI.hud.visible = false; G.s.min = float(q[3]) * 60; var hit: Dictionary = {}
	for b: Dictionary in w.town.buildings: if hit.is_empty() and q[0].to_lower() in str(b.name).to_lower(): hit = b
	var c: Vector3 = hit.pos + hit.out * (hit.d * .5); var side: Vector3 = hit.out.cross(Vector3.UP); w.place(c + hit.out * float(q[2]) + side * float(q[1])); w.player.visible = false; w.dn.apply(float(q[3]), c); w.live = false
	w.cam_over = [Transform3D(Basis.IDENTITY, c + hit.out * float(q[2]) + side * float(q[1]) + Vector3(0, 1.62, 0)).looking_at(c + Vector3(0, 1.45, 0) - hit.out * .8, Vector3.UP), 58.0]; w.cam.global_transform = w.cam_over[0]; w.cam.fov = 58.0; for i in 40: await get_tree().process_frame
## The opening, caught at the seconds listed in KEY
func s_opening_strip(_w: World) -> void: # first number: how many lines to pass over
	var Q := Array(OS.get_environment("KEY").split(",")); Opening.jump = int(Q.pop_front()); var T := Q.map(func(q): return int(float(q) * float(OS.get_environment("FPS")))); m.intro(); var n := 0; var P := []; draw(false)
	for t: int in T:
		while n < t: await get_tree().process_frame; n += 1
		P.append(await _snap()); n += 3
	_strip(P, 4 if P.size() > 6 else 2, "opening_" + OS.get_environment("KEY").get_slice(",", 0))
func s_intro(_w: World) -> void: # not drawing the frames nobody sees; needs --fixed-fps, which shot.sh passes
	m.intro(); draw(false)
	for i in int(OS.get_environment("FR")): await get_tree().process_frame
	draw(true)
	for i in 8: await get_tree().process_frame
func s_estate(w: World) -> void: # KEY: area or "all", then which house
	await street(w); G.s.flags.met_t = 1; var q := OS.get_environment("KEY").split(","); EstateMap.open(w); await get_tree().process_frame; var m: EstateMap = null; for n in UI.find_children("*", "Control", true, false): if n is EstateMap: m = n
	G.s.views = [[int(m.L[3].id), 0, 14, false], [int(m.L[9].id), 1, 10, false]]; if q[0] != "" and q[0] != "all": m._area(q[0]); if q.size() > 1: m._pick(m.L.filter(func(b): return b.area == q[0])[int(q[1])])
	for i in 90: await get_tree().process_frame
func s_night(w: World) -> void: await street(w, "club", 16)
func s_high(w: World) -> void:
	w.start(false); var p: Dictionary = w.town.places.chippy; w.place(p.pos + p.out * 3.0); w.cam_yaw = 0.15; w.player.rotation.y = 0
	for i in 50: await get_tree().process_frame
func s_front(w: World) -> void: w.start(false); w.place(w.town.places.clock.pos + Vector3(-6, 0, 8)); w.cam_yaw = .3; for i in 40: await get_tree().process_frame
func s_fold(w: World) -> void:
	await street(w); w.acts.run("phone", null); await get_tree().create_timer(1).timeout
	get_window().size = Vector2i(1600, 680); for i in 10: await get_tree().process_frame
## Free camera on the nth building of a kind (KEY=terr12) or at a named place (KEY=pier).
func s_look(w: World) -> void:
	w.start(false); var key := OS.get_environment("KEY"); var kd := key.rstrip("0123456789"); var n := int(key.trim_prefix(kd)); var b := {}
	if w.town.places.has(kd): b = w.town.places[kd].duplicate(); b.door = b.pos
	else:
		for x in w.town.buildings: if x.kind == kd: b = x; n -= 1; if n < 0: break
	var s: Vector3 = b.out.cross(Vector3.UP); var bk: float = float(OS.get_environment("BK")) if OS.has_environment("BK") else 9.0
	w.place(b.door + b.out * (bk - 3.0) + s * 14.0); await get_tree().process_frame
	var c := Camera3D.new(); add_child(c); c.fov = 55; c.position = b.door + b.out * bk + s * 5.0 + Vector3(0, 1.9, 0); c.look_at(b.door - s * 2.0 + Vector3(0, 2.6, 0)); c.current = true; UI.hud.visible = false if UI.get("hud") else true
	for i in 30: c.current = true; await get_tree().process_frame

## The lead, close up. KEY: yaw,height,span[,feel[,clip]]
func s_hero(w: World) -> void:
	if OS.get_environment("SEX") == "1":
		G.s.look = Look.lead(1); G.s.hair = Groom.fresh(1)
	if OS.get_environment("SEX") == "1" or OS.get_environment("WEAR") != "":
		var ft: Dictionary = G.s.look.get("fit", {}); for q in OS.get_environment("WEAR").split(",", false): ft[q.split(":")[0]] = int(q.split(":")[1])
		G.s.look.fit = ft; w.player.dress()
	await street(w, "chippy", 6); var q := OS.get_environment("KEY").split(","); var p := w.player; var yaw := deg_to_rad(float(q[0])); var ty := float(q[1]); var sp := float(q[2])
	if q.size() > 3 and p.h is Hero: p.h.express(q[3])
	if q.size() > 4: p.h.play(q[4])
	if OS.has_environment("CUT") and OS.get_environment("CUT") != "": (p.h as Hero).trim(OS.get_environment("CUT"))
	UI.toast_box.visible = false
	for c in w.peds: c.visible = false
	if OS.has_environment("QUIET"): w.throng.visible = false
	if OS.has_environment("QUIET"): for h: Human in Human.all: if h != p.h: h.visible = false
	if OS.has_environment("QUIET"): for b in w.find_children("*", "Beast", true, false): b.visible = false
	var sk: Skeleton3D = p.h.skel; for e in ["r", "l"]: var a := sk.get_bone_global_pose(sk.find_bone("th_" + e)).origin; var b := sk.get_bone_global_pose(sk.find_bone("sh_" + e)).origin; var c := sk.get_bone_global_pose(sk.find_bone("ft_" + e)).origin; print("LOG knee ", e, " ", a, b, c, " bend ", rad_to_deg((b - a).angle_to(c - b)), " drop ", p.h.flex._drop if p.h.flex else 0, " cur ", p.h.cur, " ", p.h.ap.current_animation, " y ", p.global_position.y - Town.height(p.global_position.x, p.global_position.z))
	var tg := p.global_position + Vector3(0, ty, 0); var dir := Vector3(-sin(p.rotation.y + yaw), .06, -cos(p.rotation.y + yaw)).normalized(); var dist := sp * .5 / tan(deg_to_rad(14)); w.cam_over = [Transform3D(Basis(), tg + dir * dist).looking_at(tg), 28.0]; w.cam.global_transform = w.cam_over[0]; w.cam.fov = 28.0; UI.hud.visible = false
	for i in 60: await get_tree().process_frame

## A strip of poses from one clip, side on. KEY: clip[,count[,yaw[,sex or h]]]
func s_clip(w: World) -> void:
	w.start(false); w.place(Bend.at(Vector3(-60, 0, -372))); var q := OS.get_environment("KEY").split(","); var n := int(q[1]) if q.size() > 1 else 8; var ya := deg_to_rad(float(q[2]) if q.size() > 2 else 90.0); var o := Vector3(-100, 0, -420); UI.hud.visible = false; await get_tree().process_frame
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; fl.position = o; var fm := StandardMaterial3D.new(); fm.albedo_color = Color("a8a49c"); fl.material_override = fm; add_child(fl)
	for i in n:
		var l: Dictionary = Look.random(RandomNumberGenerator.new()) if q.size() > 3 and q[3] != "h" else G.s.look.duplicate(); if q.size() > 3 and q[3] != "h": l.sex = int(q[3])
		var h := Human.make(l, 0); add_child(h); h.position = o + Vector3((i - (n - 1) * .5) * 1.25, 0, 0); h.rotation.y = ya; h.cur = q[0]; h.ap.stop(); h.ap.play(q[0], 0.0); h.ap.seek(h.ap.current_animation_length * i / n, true); h.ap.speed_scale = 0
	w.cam_over = [Transform3D(Basis(), o + Vector3(0, 1.0, 14.0)).looking_at(o + Vector3(0, .95, 0)), 1.0]; var fv := rad_to_deg(2 * atan(n * 1.25 * .5 / 14.0 / get_viewport().get_visible_rect().size.aspect())); w.cam_over[1] = fv; w.cam.global_transform = w.cam_over[0]; w.cam.fov = fv; Engine.set_meta("part", true); for i in 20: await get_tree().process_frame

## Gestures caught half way. KEY: yaw,act,act,...
func s_acts(w: World) -> void:
	w.start(false); w.place(Bend.at(Vector3(-60, 0, -372))); var q := OS.get_environment("KEY").split(","); var o := Vector3(-100, 0, -420); var n := q.size() - 1; UI.hud.visible = false; await get_tree().process_frame
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; fl.position = o; var fm := StandardMaterial3D.new(); fm.albedo_color = Color("a8a49c"); fl.material_override = fm; add_child(fl); var hs := []
	for i in n: var h := Human.make(G.s.look.duplicate(), 0); add_child(h); h.position = o + Vector3((i - (n - 1) * .5) * 1.25, 0, 0); h.rotation.y = deg_to_rad(float(q[0])); h.loosen().floor_y = 0.0; h.flex.feet = false; hs.append(h)
	w.cam_over = [Transform3D(Basis(), o + Vector3(0, 1.0, 14.0)).looking_at(o + Vector3(0, 1.0, 0)), 1.0]; var fv := rad_to_deg(2 * atan(n * 1.25 * .5 / 14.0 / get_viewport().get_visible_rect().size.aspect())); w.cam_over[1] = fv; w.cam.global_transform = w.cam_over[0]; w.cam.fov = fv; Engine.set_meta("part", true)
	for k in 20:
		for i in n: hs[i].flex.acts = [[q[i + 1], Flex.ACTS[q[i + 1]][0] * .45, 1.0]]
		await get_tree().process_frame

func s_birds(w: World) -> void: # KEY: kinds (the models close up), flock, scatter
	var k := OS.get_environment("KEY"); await s_target(w); UI.hud.visible = false
	if k == "kinds":
		var o := Vector3(-3.4, Town.height(-3.4, 82), 82.0); var i := 0; for p in w.peds: p.state = "off"; p.global_position = Vector3(0, -500, 0)
		w.birds.visible = false; w.birds.set_process(false); w.birds.w = w; for q in w.birds.b: q.st = "off"
		for r in [["pigeon", Vector4(1, 0, 0, 0), 1.0], ["pigeon2", Vector4(1, 1, 0, 0), 1.0], ["pigeon", Vector4(0, 0, 1.4, 1), 1.0], ["gull", Vector4(1, 0, 0, 0), 1.42], ["gull", Vector4(0, 0, -.9, 1), 1.42], ["sparrow", Vector4(1, 0, 0, 0), .5]]:
			var m := MeshInstance3D.new(); m.mesh = Street.mesh("bits", r[0]); add_child(m); m.scale = Vector3.ONE * float(r[2]); m.position = o + Vector3(1.05 - i * .42 - (.25 if i > 3 else 0.0), .10 if r[1].x < .5 else 0.0, 0); m.rotation.y = 2.2 if r[1].x > .5 else 2.7; m.set_instance_shader_parameter("pose", r[1]); i += 1
		w.player.visible = false; w.cam_over = [Transform3D(Basis(), o + Vector3(0, .75, -1.9)).looking_at(o + Vector3(0, .16, 0)), 42.0]
	else:
		var f: Dictionary = w.birds.flocks[0]; f.c = Vector3(-2.6, Town.height(-2.6, 84), 84.5); f.t = 99.0; var i := 0
		for q in w.birds.b: if q.fl == 0: q.p = w.birds._spot(f.c, 1.7); q.st = "ground"; q.t = randf(); i += 1
		w.cam_pitch = -.10; for j in 80: await get_tree().process_frame
		if k == "scatter": w.birds.startle(w.player.global_position + Vector3(0, 0, 1), 12.0); for j in 26: await get_tree().process_frame
		for q in w.birds.b: print("LOG bird ", q.kind, " ", q.st, " ", q.p.snapped(Vector3.ONE * .1), " fold ", snappedf(q.fold, .01))
	for j in 10: await get_tree().process_frame
## One modelled street piece on its own. KEY: file,name,yaw,distance,height[,lod]
func s_part(w: World) -> void:
	w.start(false); w.place(Bend.at(Vector3(-60, 0, -372))); var q := OS.get_environment("KEY").split(","); var o := Vector3(-100, 0, -420); var g := MeshInstance3D.new(); g.mesh = Street.mesh(q[0], q[1], int(q[5]) if q.size() > 5 else 0); g.position = o; add_child(g); var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; fl.position = o + Vector3(0, -.01, 0); var fm := StandardMaterial3D.new(); fm.albedo_color = Color("b8ab98"); fl.material_override = fm; add_child(fl)
	var ya := deg_to_rad(float(q[2])); var d := float(q[3]); var hh := float(q[4]); UI.hud.visible = false; await get_tree().process_frame
	var tg := o + Vector3(0, hh, 0); w.cam_over = [Transform3D(Basis(), tg + Vector3(sin(ya) * d, 1.65 - hh, -cos(ya) * d)).looking_at(tg), 50.0]; w.cam.global_transform = w.cam_over[0]; w.cam.fov = 50.0; Engine.set_meta("part", true)
	for i in 30: await get_tree().process_frame

## The real thing, caught as a strip. KEY: wall|ped|car,angle,run(0/1),seconds between pictures
func s_bump(w: World) -> void:
	await street(w); var q := OS.get_environment("KEY").split(","); var p := w.player; UI.hud.visible = false; for x in w.peds + w.cars + w.parked: x.global_position = Vector3(0, -300, 0); x.visible = false; if x is Ped: x.state = "off"
	var o := Vector3(-60, 0, -372); o.y = Town.height(o.x, o.z); var pd: Ped = w.peds[0]; var an := deg_to_rad(float(q[1])); w.place(o + Vector3(0, 0, 5.5)); w.cam_yaw = 0; await get_tree().create_timer(.3).timeout
	if q[0] == "ped": pd.reset(); pd.nerve = .5; pd.state = "static"; pd.visible = true; pd.global_position = o; pd.rotation.y = PI + an; pd.fid_t = 99
	elif q[0] == "wall": var b := StaticBody3D.new(); b.collision_layer = 1; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(9, 4, .3); cs.shape = bx; b.add_child(cs); var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = bx.size; mi.mesh = bm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color("9a6a58"); mi.material_override = mt; b.add_child(mi); add_child(b); b.global_position = o; b.rotation.y = an
	else: var c := Car.make("hatch"); w.add_child(c); c.town = w.town; c.global_position = o; c.rotation.y = an
	UI.pad.move = Vector2(0, -1); if q[2] == "1": UI.pad.held.run = true
	var im := []; var hit := false
	for i in 300:
		await get_tree().process_frame; w.cam_over = [Transform3D(Basis(), o + Vector3(3.6, 1.3, 1.6)).looking_at(o + Vector3(0, .95, .9)), 38.0]
		if not hit and (p.bump_t > .3 or q[0] == "ped" and pd.bump_t > .3): hit = true; UI.pad.reset()
		if hit:
			draw(true); for z in 2: await RenderingServer.frame_post_draw
			im.append(get_viewport().get_texture().get_image()); draw(false); await get_tree().create_timer(float(q[3])).timeout
			if im.size() >= 8: break
	if im.is_empty(): print("LOG never touched ", p.global_position, " ped ", pd.global_position, pd.state, pd.visible); return
	var W: int = im[0].get_width(); var H: int = im[0].get_height(); var out := Image.create(W * 4, H * 2, false, im[0].get_format()); for i in im.size(): out.blit_rect(im[i], Rect2i(0, 0, W, H), Vector2i((i % 4) * W, (i / 4) * H))
	out.save_png("res://shots/strip_%s.png" % OS.get_environment("KEY").replace(",", "_"))

## The opening questions. KEY: how many to answer first (9 shows the result)
func s_pair(_w: World) -> void:
	m.title_on = false; for c in UI.menus.get_children(): c.queue_free()
	Origin.who(); await get_tree().create_timer(.3).timeout
	for r in UI.menus.get_children(): for c in r.get_children(): if c is Origin.Two and OS.get_environment("KEY") == "1": c.pick(1)
	await get_tree().create_timer(1.6).timeout
func s_origin(_w: World) -> void:
	var n := int(OS.get_environment("KEY")); m.title_on = false; for c in UI.menus.get_children(): c.queue_free()
	draw(false); Engine.time_scale = 6.0 # needs --fixed-fps; only skips frames nobody saves
	Origin.run(); await get_tree().create_timer(.8).timeout
	for i in n:
		var bs := []; for r in UI.menus.get_children(): for b in r.get_children(): if b is UI.Btn and not b.is_queued_for_deletion(): bs.append(b)
		bs[(i * 3 + 1) % bs.size()].pressed.emit(); await get_tree().create_timer(.9).timeout
	await get_tree().create_timer(1.6).timeout; Engine.time_scale = 1.0; draw(true); for i in 5: await get_tree().process_frame

## From above. KEY: x,z,height[,and from which side: x,z],span,tilt
func s_top(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); w.start(false); w.live = false; UI.hud.visible = false; var c := Vector3(float(q[0]), 0, float(q[1])); w.town.backs.now(c, 95.0); for q2 in w.town.backs.get_children(): q2.visibility_range_end = 0.0
	w.player.global_position = c + Vector3(0, -50, 0); G.s.min = 13 * 60; w.dn.apply(13.0, c)
	var tilt := deg_to_rad(float(q[3])); var d := float(q[2]); w.cam.global_transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -tilt), c + Vector3(0, sin(tilt) * d, -cos(tilt) * d)); w.cam.fov = 50; w.cam.far = 900.0; for i in 10: await get_tree().process_frame

## Dog walkers coming down the pavement. KEY: frames, distance
func s_dogs(w: World) -> void:
	await street(w); UI.hud.visible = false; for x in w.peds + w.cars + w.parked: x.global_position = Vector3(0, -300, 0); x.visible = false; if x is Ped: x.state = "off"; x.resident = true
	var b: Town.Walk = w.town.blocks[0]; for r: Town.Walk in w.town.blocks: if r.rect.has_point(Vector2(-110, -240)): b = r
	var q0 := OS.get_environment("KEY").split(","); var n := 4; var pos := Vector3.ZERO
	for i in n: var q: Ped = w.peds[i]; q.resident = false; q.reset(); q.on_loop(b, 40.0 - i * 3.4); q.sgn = 1.0; q.pace = 1.3; q.visible = true; q.side = 0.0; q.global_position = q.lp(q.along); q.face(q.lp(q.along + 1) - q.lp(q.along), 1000, 1); w.life.walkies(q); pos = q.global_position
	w.place(pos + Vector3(0, 0, 8)); var tm := Time.get_ticks_msec()
	for i in int(q0[0]):
		await get_tree().process_frame; var c: Ped = w.peds[1]; var f := -c.global_basis.z; var t := c.global_position; w.cam_over = [Transform3D(Basis(), t + (f * .8 + f.cross(Vector3.UP) * .75).normalized() * float(q0[1]) + Vector3(0, 1.3, 0)).looking_at(t + f * .5 + Vector3(0, .6, 0)), 46.0]; w.cam.global_transform = w.cam_over[0]
		if i % 20 == 0: print("LOG f%d %d ms proc %.1f phys %.1f" % [i, Time.get_ticks_msec() - tm, Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000]); tm = Time.get_ticks_msec()

## A herd in its field, from the hedge. KEY: kind,which,dist,hour
func s_herd(w: World) -> void:
	await street(w); UI.hud.visible = false; w.player.visible = false; var q := OS.get_environment("KEY").split(","); G.s.min = float(q[3]) * 60.0; var ks := []
	for a in range(-8, 26): for b in range(-23, -5): var h := Herds.what(Vector2i(a, b)); if h.get("kind", "") == q[0]: ks.append(h)
	var h: Dictionary = ks[int(q[1])]; var c := Vector3(h.c.x, Land.level(h.c.x, h.c.y), h.c.y); var e := c + Vector3(float(q[2]) * .8, 0, float(q[2]) * .6); e.y = Land.level(e.x, e.z) + 1.7; w.place(Vector3(e.x, e.y - 1.7, e.z))
	for i in 90: await get_tree().process_frame; w.herds.tick(.05, true)
	w.cam_over = [Transform3D(Basis(), e).looking_at(c + Vector3(0, .8, 0)), 50.0]; w.cam.global_transform = w.cam_over[0]; for i in 8: await get_tree().process_frame

## Farm animals in a line. KEY: kind,yaw,dist,graze(0/1),speed
func s_beasts(w: World) -> void:
	await street(w); UI.hud.visible = false; for x in w.peds + w.cars + w.parked: x.global_position = Vector3(0, -300, 0); x.visible = false
	var q := OS.get_environment("KEY").split(","); var o := Vector3(-60, 0, -1400); w.place(o); var cs := Beast.coats(q[0]); var l := []; var H := 1.0
	for i in cs.size(): var b := Beast.make(q[0], cs[i]); w.add_child(b); H = b.H; b.position = o + Vector3((i - (cs.size() - 1) * .5) * H * 2.1, 0, -float(q[2]) * H * 1.5); b.position.y = Town.height(b.position.x, b.position.z); b.rotation.y = deg_to_rad(float(q[1])); b.pose({sniff = float(q[3]), wag = .1, up = .42}); b.snap(); l.append(b)
	for i in 40: await get_tree().process_frame; for b in l: b.tick(.05, float(q[4]))
	var c := o + Vector3(0, Town.height(o.x, o.z) + H * 1.1, 0); w.player.visible = false; w.cam_over = [Transform3D(Basis(), c).looking_at(Vector3(o.x, l[1].position.y + H * .65, l[1].position.z)), 46.0]; w.cam.global_transform = w.cam_over[0]; for i in 6: await get_tree().process_frame

## Everything people get up to, in a row. KEY: start index
func s_doing(w: World) -> void:
	await street(w); UI.hud.visible = false; for x in w.peds + w.cars + w.parked: x.global_position = Vector3(0, -300, 0); x.visible = false; if x is Ped: x.state = "off"; x.spot = -1
	w.life.folk.clear(); var o := Vector3(-120, 0, -250); var ks: Array = ["dig", "water", "harvest", "chop", "use", "yoga", "detect", "paint", "fish", "read", "walk_carry", "talk", "smoke", "phone", "idle", "sit"].slice(int(OS.get_environment("KEY")), int(OS.get_environment("KEY")) + 8); w.place(o + Vector3(0, 0, 30))
	for i in ks.size(): var q: Ped = w.peds[i]; q.resident = true; q.take_spot(0, o + Vector3((i - 3.5) * 1.4, 0, 0), Vector3(-.75, 0, 1).normalized(), ks[i]); q.global_position.y = Town.height(q.global_position.x, q.global_position.z)
	for i in 60 + randi() % 40: await get_tree().process_frame
	w.cam_over = [Transform3D(Basis(), o + Vector3(0, 1.6 + Town.height(o.x, o.z), 11.0)).looking_at(o + Vector3(0, .9 + Town.height(o.x, o.z), 0)), 28.0]; w.cam.global_transform = w.cam_over[0]

## A street scene as you would walk up to it. KEY: activity[,which one[,distance[,yaw]]]
func s_scene(w: World) -> void:
	await street(w); UI.hud.visible = false; var q := OS.get_environment("KEY").split(","); var S := w.town.backs.spots.filter(func(e): return e[2] == q[0]); var e: Array = S[int(q[1]) if q.size() > 1 else 0]; var dist := float(q[2]) if q.size() > 2 else 6.0; var dir: Vector3 = (e[1] as Vector3).rotated(Vector3.UP, deg_to_rad(float(q[3]) if q.size() > 3 else 25.0)); var pp: Vector3 = e[0] + dir * (dist + 2.5)
	w.place(Vector3(pp.x, 0, pp.z)); w.life.fresh(); w.player.visible = false; for i in 70: await get_tree().process_frame
	var c: Vector3 = e[0] + Vector3(0, Town.height(e[0].x, e[0].z), 0); w.cam_over = [Transform3D(Basis(), c + dir * dist + Vector3(0, 1.7, 0)).looking_at(c + Vector3(0, .85, 0)), 46.0]; w.cam.global_transform = w.cam_over[0]

## Somebody's front door, open. KEY: kind,index[,camera yaw]
func s_door(w: World) -> void:
	await street(w); UI.hud.visible = false; var q := OS.get_environment("KEY").split(","); var L := w.town.buildings.filter(func(b): return b.kind == q[0] and b.tier > 0); var b: Dictionary = L[int(q[1])]
	w.place(b.door); w.cam_yaw = atan2(b.out.x, b.out.z); w.player.rotation.y = w.cam_yaw; for i in 30: await get_tree().process_frame
	G.s.min = 12 * 60.0; w.busyact = true; await w.acts.doors._open(b); var a := float(q[2]) if q.size() > 2 else 30.0; var c: Vector3 = b.door - b.out * .9; c.y = b.door.y
	w.cam_over = [Transform3D(Basis(), c + (b.out as Vector3).rotated(Vector3.UP, deg_to_rad(a)) * 3.4 + Vector3(0, 1.55, 0)).looking_at(c + Vector3(0, 1.10, 0)), 46.0]; w.cam.global_transform = w.cam_over[0]
	for i in 40: await get_tree().process_frame

## Over a garden fence, as a strip. KEY: which house, 1 for a window instead
func s_climb(w: World) -> void:
	await street(w); UI.hud.visible = false; var q := OS.get_environment("KEY").split(","); var L := w.town.buildings.filter(func(b): return b.has("yard") and b.has("back")); var b: Dictionary = L[int(q[0])]; var out: Vector3 = b.out; var side := Vector3(-out.z, 0, out.x); var p := w.player; var im := []
	var gp: Vector3 = b.back.gate; var at := gp + side * 1.4 - out * .15; if q.size() > 1 and q[1] == "1": at = b.back.win
	w.place(at); w.cam_yaw = atan2(-out.x, -out.z); p.rotation.y = w.cam_yaw; for i in 30: await get_tree().process_frame
	var c := p.global_position; var ctx := w.ctx_acts.map(func(a): return a[0]); print("LOG ", b.addr, " ", ctx, " alarm ", b.back.alarm, " unlocked ", b.back.unlocked); w.cam_over = [Transform3D(Basis(), c + side * 3.4 - out * 1.2 + Vector3(0, 2.5, 0)).looking_at(c + out * .4 + Vector3(0, 1.1, 0)), 50.0]
	if q.size() > 1 and q[1] == "1": w.acts.doors._through(b)
	else:
		var cl := w.acts.doors.climbable(); print("LOG ", cl); if cl.is_empty(): return
		p.climb(cl)
	draw(false)
	for i in 8:
		draw(true); for z in 2: await RenderingServer.frame_post_draw
		im.append(get_viewport().get_texture().get_image()); draw(false); await get_tree().create_timer(float(q[2]) if q.size() > 2 else .10).timeout
	draw(true); var W: int = im[0].get_width(); var H: int = im[0].get_height(); var o := Image.create(W * 4, H * 2, false, im[0].get_format()); for i in 8: o.blit_rect(im[i], Rect2i(0, 0, W, H), Vector2i((i % 4) * W, (i / 4) * H))
	o.save_png("res://shots/strip_climb_%s.png" % OS.get_environment("KEY").replace(",", "_"))

## The changing room. KEY: tab, then what to try on; or "hair,3"
## KEY: trade, which one, then "front", "in", or a tab and a choice
func s_salon(w: World) -> void:
	await street(w); G.s.cash = 400.0; var q := OS.get_environment("KEY").split(","); var l := w.town.shops.filter(func(e): return e.k == q[0]); print("LOG ", q[0], " ", l.map(func(e): return [e.uid, e.name])); var e: Dictionary = l[int(q[1]) % l.size()]
	if q[2] == "front": w.player.visible = false; var eye: Vector3 = e.pos + e.out * 8.5 + e.out.cross(Vector3.UP) * 2.0; eye.y = Hill.at(eye.x, eye.z) + 1.9; w.player.global_position = eye; w.cam_over = [Transform3D(Basis(), eye).looking_at(e.pos + Vector3(0, 2.3 + Hill.at(e.pos.x, e.pos.z) - e.pos.y, 0)), 52.0]
	else:
		await w.go_in(q[0], e, int(e.n), -1, false, false); w.player.position = World.IN + Vector3(.2, 0, 1.5); for i in 10: await get_tree().process_frame
		if q[2] == "in": w.player.visible = false; w.cam_over = [Transform3D(Basis(), World.IN + Vector3(.6, 3.2, 5.6)).looking_at(World.IN + Vector3(0, .7, -.4)), 58.0]
		else:
			Wardrobe.open(w, true, true, "nails" if q[0] == "nails" else "salon"); await get_tree().process_frame; for n in UI.find_children("*", "Control", true, false): if n is Wardrobe: n._tab(int(q[2])); if q.size() > 3: n._pick(n.parts[int(q[2])][1], int(q[3]))
	for i in 150: await get_tree().process_frame

func s_wear(w: World) -> void:
	await street(w); if OS.get_environment("KEY").ends_with("she"): G.become(1); w.player.dress()
	await get_tree().process_frame; G.s.cash = 260.0; var q := OS.get_environment("KEY").split(","); var hd: bool = q[0] == "hair"; await w.go_in("barber" if hd else "clothes", w.town.places["barber" if hd else "clothes"], 0, -1, false, false); w.player.position = World.IN + Vector3(.4, 0, 1.2); for i in 10: await get_tree().process_frame
	Wardrobe.open(w, true, hd); await get_tree().process_frame; var m: Wardrobe = null; for n in UI.find_children("*", "Control", true, false): if n is Wardrobe: m = n
	if not hd: m._tab(int(q[0]))
	if q.size() > 1: m._pick("hair" if hd else ("*" if q[0] == "0" else Wardrobe.PARTS[int(q[0])][1]), int(q[1]))
	for i in 150: await get_tree().process_frame

## Inside a home. KEY: tier, house id[, room number[, yaw degrees[, hour]]]; room -1 looks down on the lot
func s_inn(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); G.s.min = 60.0 * (float(q[4]) if q.size() > 4 else 13.0); await street(w); w.live = true; await w.go_in("home", w.town.places.flat, int(q[0]), -2 if int(q[1]) == -2 else -1, q.size() > 5, false, int(q[1])); var P := w.inside.plan; var i := int(q[2]) if q.size() > 2 else 0
	print("LOG rooms ", P.rooms.map(func(r): return r.k), " cls ", P.cls, " ", w.inside.style, " pieces ", w.inside.layout.size(), " ok ", P._walkable(w.inside.layout))
	if i < 0: w.player.visible = false; var h := maxf(P.size.y * 1.25, P.size.x * .85); w.cam_over = [Transform3D(Basis(), World.IN + Vector3(0, h * 1.45, h * .95)).looking_at(World.IN + Vector3(0, 0, .2)), 38.0]
	else:
		var rr: Rect2 = P.rooms[i].r; var c := rr.get_center(); var b := 9.0; var bp := c
		for x in 12: for z in 12: var p := rr.position + rr.size * Vector2((x + .5) / 12.0, (z + .5) / 12.0); if P.can_stand(p) and p.distance_to(c + Vector2(0, .5)) < b: b = p.distance_to(c + Vector2(0, .5)); bp = p
		w.player.position = World.IN + Vector3(bp.x, 0, bp.y); w.cam_yaw = deg_to_rad(float(q[3]) if q.size() > 3 else 0.0); w.player.rotation.y = w.cam_yaw + .5; w.cam_pitch = -.32
	for n in 40: await get_tree().process_frame

## The cars, side by side on the seafront road. KEY: turn in degrees[, hour[, distance]]
func s_garage(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); G.s.min = 60.0 * (float(q[1]) if q.size() > 1 else 14.0); await street(w); w.live = false; UI.hud.visible = false; var o := w.town.nearest_node(Bend.at(Vector3(40, 0, 60))); var n: Vector3 = w.town.nodes[o] + Vector3(0, 0, 14)
	for c in w.cars + w.parked: c.visible = false
	var ks := ["hatch", "city", "saloon", "estate", "sport", "suv", "van", "police", "taxi"]; var cs := ["b3202f", "7fb4d8", "2a3560", "5d6274", "ffd23f", "2d6f5a", "f4f1ea", "", ""]
	for i in 9: var c := Car.make(ks[i], cs[i]); w.add_child(c); c.global_position = n + Vector3((i % 3 - 1) * 3.4, 0, (i / 3) * -6.4 + 6); c.rotation.y = deg_to_rad(float(q[0])); c.crew(3.0); c.mode = "traffic"; c.lights(1.0 if G.is_night() else 0.0); for j in 20: c._springs(.03)
	if q.size() > 3: n += Vector3((int(q[3]) % 3 - 1) * 3.4, 0, (int(q[3]) / 3) * -6.4)
	var d: float = float(q[2]) if q.size() > 2 else 15.0; w.player.visible = false; w.cam_over = [Transform3D(Basis(), n + Vector3(0, d * .42, 6 + d * .8)).looking_at(n + Vector3(0, .2, .5)), 40.0]
	for i in 12: w._camera(.03); w.dn.apply(G.h(), n); await get_tree().process_frame

## Driving, seen from outside. KEY: car,turn,distance,height[,frames[,steer]]
func s_wheel(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); await street(w); UI.hud.visible = false; var c := Car.make(q[0]); w.add_child(c); c.town = w.town; var a := w.town.nearest_node(Bend.at(Vector3(180, 0, 60))); c.enter_traffic(w.town, a, w.town.adj[a][0], .1); w.enter(c); var n := int(q[4]) if q.size() > 4 else 40
	for i in n:
		UI.pad.held.gas = true; if q.size() > 5: UI.pad.move = Vector2(float(q[5]) if i > n * .6 else 0.0, 0)
		var x := c.global_transform; w.cam_over = [Transform3D(Basis(), x.origin + x.basis * (Vector3(0, float(q[3]), 0) + Basis(Vector3.UP, deg_to_rad(float(q[1]))) * Vector3(0, 0, float(q[2])))).looking_at(x.origin + Vector3(0, .8, 0)), 42.0]; await get_tree().process_frame
	print("HERO vis=", w.player.visible, " ", w.player.global_position - c.global_position, " sc=", w.player.scale, " hvis=", w.player.h.visible, " car ", c.global_position, " v=", c.speed)

## Greenhill Park. KEY: x,z from the middle,yaw[,height[,hour[,distance to look]]]
func s_park(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); G.s.min = 60.0 * (float(q[4]) if q.size() > 4 else 13.0); await street(w); UI.hud.visible = false; var c := w.town.park_rc.get_center(); var o := Vector3(c.x + float(q[0]), 0, c.y + float(q[1])); print("LOG park ", w.town.park_rc)
	w.place(o + Vector3(0, 0, 0)); w.life.fresh(); w.player.visible = false; var ya := deg_to_rad(float(q[2])); var hh := float(q[3]) if q.size() > 3 else 1.9; var f := Vector3(sin(ya), 0, -cos(ya))
	w.cam_over = [Transform3D(Basis(), o + Vector3(0, hh, 0)).looking_at(o + f * 12.0 + Vector3(0, 1.0 if hh < 4.0 else -hh * .1, 0)), 58.0]; for i in 60: await get_tree().process_frame
func s_kit(w: World) -> void: # furniture laid out in rows to look at. KEY: a,b,c
	await street(w); w.live = true; await w.go_in("home", w.town.places.flat, 5, -1, false, false, 9); w.player.visible = false; var I := w.inside
	for c in I.get_children(): if c is MeshInstance3D: c.visible = false
	var ks := OS.get_environment("KEY").split(","); var cols := 7; var x := 0.0; var z := 0.0; var wide := 0.0
	for i in ks.size():
		var b := Plan.bb(ks[i])
		if i % cols == 0 and i > 0: x = 0.0; z += 3.0
		x += -b[0] + .25; I._mesh(I.bits(ks[i], Transform3D(Basis(), Vector3(-x, 0, z)))); x += b[1] + .25; wide = maxf(wide, x)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 40); fl.mesh = pm; fl.position.y = -.005; var sm := StandardMaterial3D.new(); sm.albedo_color = Color("9fb0ba"); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fl.material_override = sm; I.add_child(fl)
	var c := World.IN + Vector3(-wide * .5, .5, z * .5); I.sides.clear(); I.shades.clear(); w.cam_over = [Transform3D(Basis(), c + Vector3(.4, 2.6 + z * .6, -5.0 - z * .8)).looking_at(c + Vector3(0, .1, 0)), 8.0 + wide * 4.4]
	for n in 40: await get_tree().process_frame
func s_who(w: World) -> void: # what everyone in a shop is up to
	await s_in(w)
	for p in w.inside.people: print("LOG who ", p.position, " ", p.cur, " ", p.ap.current_animation, " hips ", p.sk.get_bone_pose_position(0) if "sk" in p else "", " ", p.ap.has_animation("eat"))
func s_air(w: World) -> void: # looking down on the town. KEY: x,z,height
	var q := OS.get_environment("KEY").split(","); w.start(false); w.place(Vector3(float(q[0]), 0, float(q[1]))); G.s.min = float(OS.get_environment("HR") if OS.has_environment("HR") else "13") * 60; UI.hud.visible = false
	for i in 30: await get_tree().process_frame
	var c := Vector3(float(q[0]), 0, float(q[1])); w.town.backs.now(c, 90.0); w.cam_over = [Transform3D(Basis(), c + Vector3(0, float(q[2]), .1)).looking_at(c, Vector3(0, 0, -1)), 50.0]
	if q.size() > 4: var up := Vector3(0, 3, 0) + Vector3.UP * Hill.at(c.x, c.z); w.cam_over = [Transform3D(Basis(), c + up + Vector3(float(q[3]), float(q[2]), float(q[4]))).looking_at(c + up), 60.0]
	for i in 30: await get_tree().process_frame
func s_find(w: World) -> void: # where pieces with KEY in the name have been put
	w.start(false); var k := OS.get_environment("KEY")
	for c in w.town.backs.cells: for e in w.town.backs.cells[c].list: if k in e[0]: print("LOG ", e[0], " ", (e[1].origin as Vector3).snapped(Vector3.ONE * .1), " faces ", (-e[1].basis.z as Vector3).snapped(Vector3.ONE * .1))
func s_cmp(w: World) -> void: # Aethel in a row with townsfolk, same light, same distance. KEY: first person, how many, distance, height looked at, seen from (degrees), hour
	var q := OS.get_environment("KEY").split(","); w.start(false); G.s.min = 60.0 * (float(q[5]) if q.size() > 5 else 14.0); var n := int(q[1]); var i0 := int(q[0]); w.place(Bend.at(Vector3(0, 0, 70))); UI.hud.visible = false; await get_tree().process_frame
	var line := []; for p in w.peds: if not p.resident or true: line.append(p)
	for p in w.peds: p.state = "off"; p.visible = false; p.global_position = Vector3(0, -500, 0)
	var c := Vector3(0, .02, 74.0); var gap := .82; var yaw := deg_to_rad(float(q[4]))
	w.player.global_position = c + Vector3(-gap * n * .5, 0, 0); w.player.rotation.y = yaw; w.player.h.play("idle"); w.live = false
	for i in n: var p: Ped = line[(i0 + i) % line.size()]; p.state = "static"; p.visible = true; p.global_position = c + Vector3((i + 1 - n * .5) * gap, 0, 0); p.rotation.y = yaw; p.h.play("idle");
	var d := float(q[2]); var hy := float(q[3]); w.cam_over = [Transform3D(Basis(), c + Vector3(0, hy + .06, -d)).looking_at(c + Vector3(0, hy, 0)), 32.0]; w.cam.global_transform = w.cam_over[0]
	for i in 40: await get_tree().process_frame

## What a view costs: triangles and draws by kind of thing, main picture and shadows apart. cost:x,z,yaw
func s_cost(w: World) -> void:
	await s_street(w); for i in 6: await get_tree().process_frame
	var vp := get_viewport().get_viewport_rid(); var RS := RenderingServer
	for q in [["seen", RS.VIEWPORT_RENDER_INFO_TYPE_VISIBLE], ["shadow", RS.VIEWPORT_RENDER_INFO_TYPE_SHADOW]]: print("LOG %s: objects %d, tris %dk, draws %d" % [q[0], RS.viewport_get_render_info(vp, q[1], RS.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME), RS.viewport_get_render_info(vp, q[1], RS.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000, RS.viewport_get_render_info(vp, q[1], RS.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)])
	RS.render_loop_enabled = true
	var th := get_viewport().mesh_lod_threshold
	for k: float in [0.0, th, 2.0 * th]: 
		get_viewport().mesh_lod_threshold = k
		for i in 4: await get_tree().process_frame
		print("LOG lod %.1f: seen %dk, shadow %dk" % [k, RS.viewport_get_render_info(vp, RS.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RS.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000, RS.viewport_get_render_info(vp, RS.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RS.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000])
	get_viewport().mesh_lod_threshold = th
	var cam := get_viewport().get_camera_3d(); var F := cam.get_frustum(); var by := {}; var tops := []; var casts := []
	for n in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D; if not g.is_visible_in_tree(): continue
		var bb := g.global_transform * g.get_aabb(); var out := false
		for pl: Plane in F: if pl.distance_to(bb.get_support(-pl.normal)) > 0.0: out = true; break
		var d := maxf(0.0, bb.get_center().distance_to(cam.global_position)); if g.visibility_range_end > 0.0 and d > g.visibility_range_end: continue
		if d < g.visibility_range_begin: continue
		var t := 0; var m: Mesh = null; var c := 1
		if g is MeshInstance3D: m = g.mesh
		elif g is MultiMeshInstance3D and g.multimesh: m = g.multimesh.mesh; c = g.multimesh.visible_instance_count if g.multimesh.visible_instance_count >= 0 else g.multimesh.instance_count
		if m == null: continue
		for s in m.get_surface_count(): t += (m.surface_get_array_index_len(s) if m is ArrayMesh and m.surface_get_array_index_len(s) > 0 else (m.surface_get_array_len(s) if m is ArrayMesh else 36)) / 3
		var p: Node = g; var own := ""
		while p and p != get_tree().root:
			if p.get_script(): own = (p.get_script() as Script).resource_path.get_file().get_basename(); break
			p = p.get_parent()
		var k := own + " " + str(g.name).rstrip("0123456789@_").left(18) + ("" if not g is MultiMeshInstance3D else " (multi)"); if not by.has(k): by[k] = [0, 0, 0, 0]
		if not out and OS.has_environment("TOP") and t * c > 1500: tops.append([t * c, "%s %s x%d at %.0f m%s" % [own, str(g.get_path()).right(60), c, d, " casts" if g.cast_shadow != 0 else ""]])
		if not out: by[k][0] += t * c; by[k][1] += m.get_surface_count()
		if OS.has_environment("CAST") and g.cast_shadow != 0 and d < 60.0 and t * c > 900: casts.append([t * c, "%s %s x%d of %d at %.0f m" % [own, g.get_meta("nm", str(g.get_path()).right(50)), c, t, d]])
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and d < 90.0: by[k][2] += t * c; by[k][3] += m.get_surface_count()
		if OS.has_environment("WHAT") and own == OS.get_environment("WHAT").trim_prefix("-") and g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and d < 90.0 and t > 200: print("LOG   %s %d tris at %.0f m" % [str(g.get_path()).right(120), t * c, d])
	casts.sort_custom(func(x, y): return x[0] > y[0]); for q in casts.slice(0, 40): print("LOG   cast %7d  %s" % q)
	tops.sort_custom(func(x, y): return x[0] > y[0]); for q in tops.slice(0, 60): print("LOG   top %7d  %s" % q)
	var K := by.keys(); K.sort_custom(func(x, y): return by[x][0] + by[x][2] > by[y][0] + by[y][2])
	for k in K.slice(0, 32): print("LOG %-44s seen %7d tris %4d draws | casts %7d tris %4d draws" % [k, by[k][0], by[k][1], by[k][2], by[k][3]])
## Where the picture's time goes, on this machine's own renderer: only the proportions mean anything. KEY as street
func s_bench(w: World) -> void:
	await s_street(w); UI.hud.visible = false; w.live = false; for i in 4: await get_tree().process_frame
	draw(true); Engine.max_fps = 0; var vp := get_viewport(); var dn := w.dn; var base := [0.0]
	var settle := func() -> float: # the first frames after any change are drawn with slower stand-in shaders: wait until the time stops falling
		var last := 1e9; var best := 1e9
		for r in 12:
			var a := Time.get_ticks_usec(); for i in 3: await get_tree().process_frame
			var ms := (Time.get_ticks_usec() - a) / 3000.0; best = minf(best, ms); if r > 1 and absf(ms - last) < .03 * last and ms < best * 1.04: break
			last = ms
		return best
	var go := func(nm: String, off: Callable, on: Callable) -> void:
		var was: float = await settle.call(); if off.is_valid(): off.call()
		var ms: float = await settle.call(); print("LOG %-26s %7.1f ms  of %7.1f  saves %5.1f%%" % [nm, ms, was, 100.0 * (1.0 - ms / was)]); if on.is_valid(): on.call()
	if OS.has_environment("SC"): Pace.me.set_process(false); vp.scaling_3d_scale = float(OS.get_environment("SC")); vp.mesh_lod_threshold = 1.25 / vp.scaling_3d_scale
	print("LOG as it is %.1f ms" % (await settle.call()))
	await go.call("no ink", func(): dn.ink.visible = false, func(): dn.ink.visible = true)
	await go.call("no smoothing", func(): vp.screen_space_aa = 0, func(): w.quality())
	await go.call("finest smoothing", func(): vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA, func(): w.quality())
	await go.call("no 3D at all", func(): vp.disable_3d = true, func(): vp.disable_3d = false)
	await go.call("no shadows", func(): dn.sun.shadow_enabled = false, func(): dn.sun.shadow_enabled = true)
	await go.call("shadows 40 m", func(): dn.sun.directional_shadow_max_distance = 40.0, func(): w.quality())
	await go.call("no hero", func(): w.player.visible = false, func(): w.player.visible = true)
	await go.call("no people", func(): for p in w.peds: p.h.visible = false, func(): for p in w.peds: p.h.visible = true)
	await go.call("half resolution", func(): vp.scaling_3d_scale = .5, func(): vp.scaling_3d_scale = float(OS.get_environment("SC")) if OS.has_environment("SC") else 1.0)
	for nm in ["street", "ground", "glass", "kit", "street_leaf", "street_in", "street_rail", "sky"]:
		var m: ShaderMaterial = Mats.named(nm) if nm != "sky" else dn.sm; var s := m.shader; var fl := Shader.new()
		fl.code = "shader_type spatial;\nvoid fragment(){ALBEDO=vec3(.5);}" if nm != "sky" else "shader_type sky;\nvoid sky(){COLOR=vec3(.5);}"
		await go.call("plain " + nm, func(): m.shader = fl, func(): m.shader = s)
## Every upward-facing triangle in town, written out so that floors lying in the same plane can be found. KEY: x,z to build round (repeat with ;)
func s_floors(w: World) -> void:
	w.start(false); var f := FileAccess.open("user://floors.bin", FileAccess.WRITE); var names := []
	for q in OS.get_environment("KEY").split(";"): var v := q.split(","); w.town.backs.now(Vector3(float(v[0]), 0, float(v[1]))); w.town.backs.now(Vector3(float(v[0]), 0, float(v[1])), 150.0)
	for i in 5: await get_tree().process_frame
	for n in w.town.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D; if mi.mesh == null or not mi.is_visible_in_tree() or mi.visibility_range_begin > 0.0 or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY: continue
		for s in mi.mesh.get_surface_count():
			var mt: Material = mi.get_active_material(s); if mt is ShaderMaterial and (mt as ShaderMaterial).shader.resource_path.get_file() in ["shadow.gdshader", "glass.gdshader", "glow.gdshader"]: continue
			var a: Array = mi.mesh.surface_get_arrays(s); var V: PackedVector3Array = mi.global_transform * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array); var I: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(V.size())); var out := PackedVector3Array()
			for i in range(0, I.size(), 3):
				var p := V[I[i]]; var q := V[I[i + 1]]; var r := V[I[i + 2]]; var c := (r - p).cross(q - p); if c.y > .97 * c.length() and c.y > .0004: out.append_array([p, q, r])
			if out.is_empty(): continue
			names.append(str(n.name) + ":" + (mt as ShaderMaterial).shader.resource_path.get_file().get_basename() if mt is ShaderMaterial else str(n.name)); f.store_32(out.size() / 3); f.store_buffer(out.to_byte_array())
	f.close(); print("LOG floors ", names.size(), " ", ProjectSettings.globalize_path("user://floors.bin"))

## Everything drawn in town and everything solid, written out so the two can be compared (tools/art/solidcheck.py)
func s_solids(w: World) -> void:
	w.start(false); var T := w.town; var f := FileAccess.open("user://solids.bin", FileAccess.WRITE); var names := []
	for x in range(-300, 260, 100): for z in range(-360, 360, 100): T.backs.now(Vector3(x, 0, z), 110.0)
	for i in 5: await get_tree().process_frame
	var put := func(nm: String, m: Mesh, xs: Array) -> void:
		for s in m.get_surface_count():
			var mt: Material = m.surface_get_material(s); if mt is ShaderMaterial and (mt as ShaderMaterial).shader.resource_path.get_file() in ["shadow.gdshader", "glow.gdshader"]: continue
			var a: Array = m.surface_get_arrays(s); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var I: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(V.size()))
			names.append(nm); f.store_32(V.size()); f.store_32(I.size()); f.store_32(xs.size()); f.store_buffer(V.to_byte_array()); f.store_buffer(I.to_byte_array())
			for x: Transform3D in xs: f.store_buffer(PackedFloat32Array([x.basis.x.x, x.basis.y.x, x.basis.z.x, x.origin.x, x.basis.x.y, x.basis.y.y, x.basis.z.y, x.origin.y, x.basis.x.z, x.basis.y.z, x.basis.z.z, x.origin.z]).to_byte_array())
	for n in T.find_children("*", "GeometryInstance3D", true, false):
		if not n.is_visible_in_tree() or n.visibility_range_begin > 0.0 or n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY: continue
		if n is MeshInstance3D and n.mesh: put.call("mesh:" + str(n.mesh.get_meta("nm", n.name)), n.mesh, [n.global_transform])
		elif n is MultiMeshInstance3D: var xs := []; for i in n.multimesh.instance_count: xs.append(n.global_transform * n.multimesh.get_instance_transform(i)); put.call("kit:" + str(n.get_meta("nm", "")), n.multimesh.mesh, xs)
	f.close(); var bx := []
	for c in w.find_children("*", "CollisionShape3D", true, false):
		if c.shape is BoxShape3D and c.get_parent() is StaticBody3D and (c.get_parent().collision_layer & 1): var x: Transform3D = c.global_transform; var z: Vector3 = c.shape.size; bx.append([x.basis.x.x, x.basis.x.y, x.basis.x.z, x.basis.y.x, x.basis.y.y, x.basis.y.z, x.basis.z.x, x.basis.z.y, x.basis.z.z, x.origin.x, x.origin.y, x.origin.z, z.x, z.y, z.z])
	var H := []; for z in range(-400, 400, 2): var r := []; for x in range(-340, 300, 2): r.append(snappedf(Town.height(x, z), .001)); H.append(r)
	var o := FileAccess.open("user://solids.json", FileAccess.WRITE); o.store_string(JSON.stringify({names = names, boxes = bx, h = H, b = T.buildings.map(func(q): return [q.kind, q.addr, q.pos.x, q.pos.z, q.door.x, q.door.z])})); o.close(); print("LOG solids ", names.size(), " meshes, ", bx.size(), " boxes ", ProjectSettings.globalize_path("user://solids.json"))
## The controls in each situation: near a door, open or shut, a person, crouched behind them, a car. KEY: door,hour | talk | pick | fight | drive | fence
func s_hud(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); await street(w); var P := w.player; G.s.cash = 1240.5
	var bare := func() -> void: for c in w.cars: c.global_position = Vector3(0, -80, 0); c.mode = "off"
	if q[0] == "door": G.s.min = float(q[2]) * 60.0; var pl: Dictionary = w.town.places[q[1]]; w.place(pl.pos + pl.out * 1.3); w.cam_yaw = atan2(pl.out.x, pl.out.z) + .35; P.rotation.y = atan2(pl.out.x, pl.out.z)
	elif q[0] in ["talk", "pick", "mug"]:
		var pd: Ped = w.peds[1]; pd.reset(); pd.resident = false; pd.spot = -1; pd.state = "static" if q[0] != "pick" else "spot"; pd.at = Vector3(1.0, 0, 60); pd.doing = "phone"; pd.facing = Vector3(0, 0, 1); pd.visible = true; pd.global_position = pd.at; w.place(Bend.at(Vector3(1.0, 0, 58.9))); P.rotation.y = PI; w.cam_yaw = PI + .3; pd.rotation.y = 0.0 if q[0] != "pick" else PI
		if q[0] == "pick": P.sneaking = true
		if q[0] == "mug": G.s.inv = {knife = 1, bat = 1}; G.s.weapon = "knife"; P.arm()
	elif q[0] == "drive": var c := Car.make("hatch"); w.add_child(c); c.town = w.town; c.global_position = Vector3(-60, 0, -41.6); c.rotation.y = PI / 2; w.enter(c)
	elif q[0] == "fence":
		for b in w.town.buildings: if b.has("back") and not (b.back as Dictionary).is_empty() and b.pos.distance_to(Vector3(-100, 0, -60)) < 70.0: print("LOG ", b.back.keys(), " ", b.pos); break
	bare.call(); for i in 40: await get_tree().process_frame
	print("LOG ", w.ctx_acts.map(func(a): return [a[0], a[4] if a.size() > 4 else ""]))
func s_twob(w: World) -> void:
	await street(w); await w.go_home(true); G.s.min = 9 * 60; w.player.position = World.IN + Vector3(.4, 0, w.inside.size.y * .5 - 1.0); w.cam_yaw = .25; w.cam_pitch = -.42; w.cam_d = 6.5; print("LOG lay ", w.inside.layout, " size ", w.inside.size); print("LOG pts ", w.inside.pts.map(func(q): return [q.label, q.act])); for i in 40: await get_tree().process_frame
func s_ride(w: World) -> void: # KEY: kind,side yaw
	var q := OS.get_environment("KEY").split(","); await street(w); w.live = true; w.start(false); w.place(Bend.at(Vector3(-2, 0, 60))); await get_tree().process_frame; Rides.give(q[0], w.player.global_position + Vector3(.3, 0, 0)); w.rides.refresh(); w.rides.hop_on(); w.player.rotation.y = 0.0
	for i in 90: w.player.tick(1.0 / 60, Vector2(float(q[2]) if q.size() > 2 and i > 45 else 0.0, -1), 0.0); await get_tree().process_frame
	w.live = false; var p := w.player.global_position; var a := deg_to_rad(float(q[1])) + w.player.rotation.y; w.cam_over = [Transform3D(Basis(), p + Vector3(sin(a) * 3.0, 1.25, cos(a) * 3.0)).looking_at(p + Vector3(0, .85, 0)), 42.0]; print("LOG ride at ", p, " ", w.rides.global_position); for i in 8: await get_tree().process_frame
func s_web(w: World) -> void:
	await street(w); for i in 7: G.s.friends[["priya", "dazza", "mags"][i % 3]] = [i % 4 + 1, 0.0, -1]; var q: Ped = w.peds[i * 2]; var p := Folk.meet(q); p.named = true; p.rel = [62, 24, 8, -30, 48, 15, 80][i]; p.ro = 1 if i == 6 else 0; if i % 2 == 0: Folk.relative(p.id)
	for c in ["anita", "margaret", "constance"]: Folk.known(c)
	for c in ["dev", "dean", "harriet", "farida", "lorraine"]: Folk._heard(c)
	Web.open(); for i in 260: await get_tree().process_frame
func s_chat2(w: World) -> void: await street(w); var q: Ped = w.peds[3]; Folk.chat(q, w); for i in 60: await get_tree().process_frame
func s_dazza(w: World) -> void:
	await street(w); w.start(false); var d := w.dazza; d.visible = true; w.place(d.global_position + Vector3(0, 0, .95)); w.player.rotation.y = d.rotation.y; w.player.h.play("idle"); var f := -d.global_basis.z; var m := d.global_position + Vector3(0, 0, .48); w.cam_over = [Transform3D(Basis(), m + f * 3.4 + Vector3(0, 1.35, 0)).looking_at(m + Vector3(0, 1.02, 0)), 38.0]; for i in 60: await get_tree().process_frame
func s_people(w: World) -> void:
	await street(w); G.s.phone = 1; G.s.friends.priya = [2, 0.0, -1]; for c in ["anita", "margaret", "constance", "dev"]: Folk.known(c).rel = randf_range(-20, 60)
	Phone.open(w.acts); for i in 40: await get_tree().process_frame
	Phone.contacts(w); for i in 200: await get_tree().process_frame
func s_phone2(w: World) -> void: await street(w); G.s.phone = 1; G.s.apps = ["swap", "gigs"]; Phone.open(w.acts); for i in 50: await get_tree().process_frame

func s_leap(w: World) -> void: # a jump as he does it in the game, eight pictures. KEY: speed 0 or 1[, every so many seconds[, x,z,yaw]]
	var q := OS.get_environment("KEY").split(","); await street(w); for e in w.peds: e.state = "off"; e.visible = false; e.global_position.y = -90.0
	w.live = false; UI.hud.visible = false; w.place(Vector3(float(q[2]), 0, float(q[3])) if q.size() > 4 else Vector3(-2, 0, 62)); var p := w.player; var yaw := deg_to_rad(float(q[4])) if q.size() > 4 else 0.0; p.rotation.y = yaw; w.cam_yaw = yaw; var run: bool = q[0] == "1"; var im := []; var dt := 1.0 / 60.0
	if run: UI.pad.held.run = true
	for i in 50: p.tick(dt, Vector2(0, -1) if run else Vector2.ZERO, yaw); await get_tree().process_frame
	UI.pad.hit.jump = true; var gap := float(q[1]) if q.size() > 1 else .085; var side := Basis(Vector3.UP, yaw)
	for i in 8:
		var c := p.global_position; c.y = Town.height(c.x, c.z); w.cam.global_transform = Transform3D(Basis(), c + side * Vector3(3.6, 1.25, 0.0)).looking_at(c + Vector3(0, 1.05, 0)); w.cam.fov = 46.0; im.append(await _snap()); print("LOG ", i, " ", p.h.cur, " y ", snappedf(p.global_position.y - c.y, .01), " v ", snappedf(p.velocity.length(), .1))
		var n := roundi(gap / dt); for z in n: p.tick(dt, Vector2(0, -1) if run else Vector2.ZERO, yaw); await get_tree().process_frame
	_strip(im, 4, "leap_%s" % q[0])

func s_aim(w: World) -> void: # the screen with somebody chosen. KEY: ped, car, idle, bike, shop, near
	var k := OS.get_environment("KEY"); await street(w); w.live = true; G.running = true; w.place(Bend.at(Vector3(-4.6, 0, 70))); w.cam_yaw = 0.0; w.cam_pitch = -.12; w.player.rotation.y = 0.0; w.parking.tick(0.0, w.player.global_position, true); for i in 8: await get_tree().process_frame
	var q: Ped = w.peds[0]
	if k in ["ped", "near", "hot"]: q.reset(); q.visible = true; q.state = "static"; q.global_position = w.player.global_position + Vector3(.5, 0, -2.6 if k != "ped" else -4.2); q.rotation.y = PI
	if k == "ped": w.aim.on = q; w.aim.by_hand = true; G.s.weapon = "bat"; G.s.inv.bat = 1; G.s.flags.tapped = 1
	if k == "car": var st := w.parking.close(w.player.global_position, 14.0); if st: w.aim.on = st; w.cam_yaw = atan2(-(st.global_position - w.player.global_position).x, -(st.global_position - w.player.global_position).z); G.s.flags.tapped = 1
	if k == "bike": Rides.give("wreck", w.player.global_position); w.rides.refresh(); w.rides.hop_on(); G.s.ride.m = w.rides.lasts() * .6; UI.pad.held.gas = true
	if k == "shop": await w.go_in("bakery", w.town.shops.filter(func(s): return s.k == "bakery")[0], 0, -1, false, false); w.live = true; w.aim.on = w.inside.people[0]
	if k == "stars": G.commit("Theft", 1.4, true); G.s.hp = 32.0; G.s.needs.hunger = 9.0
	for i in (290 if k in ["idle", "stars"] else 70): await get_tree().process_frame
	UI.pad.held.erase("gas"); print("LOG ", w.ctx_acts.map(func(a): return [a[0], a[4] if a.size() > 4 else ""]), " mode ", UI.pad.mode, " show ", UI.pad.show)

func s_pedal(w: World) -> void: # riding, eight pictures a sixth of a turn apart. KEY: kind,side yaw
	var q := OS.get_environment("KEY").split(","); await street(w); w.live = false; UI.hud.visible = false; for e in w.peds: e.state = "off"; e.visible = false; e.global_position.y = -90.0
	w.start(false); w.live = false; w.place(Bend.at(Vector3(-2, 0, 66))); await get_tree().process_frame; Rides.give(q[0], w.player.global_position + Vector3(.3, 0, 0)); w.rides.refresh(); w.rides.hop_on(); w.player.rotation.y = 0.0; UI.pad.held["run" if q.size() > 2 else "gas"] = true; G.s.stam = 100.0; var im := []; var p := w.player
	for i in 60: p.tick(1.0 / 60, Vector2.ZERO, 0.0); await get_tree().process_frame
	for i in 8:
		var a := deg_to_rad(float(q[1])); var c := p.global_position; w.cam.global_transform = Transform3D(Basis(), c + Vector3(sin(a) * 3.2, 1.1, cos(a) * 3.2)).looking_at(c + Vector3(0, .82, 0)); w.cam.fov = 40.0; im.append(await _snap())
		for z in 7: p.tick(1.0 / 60, Vector2.ZERO, 0.0); await get_tree().process_frame
	UI.pad.reset(); _strip(im, 4, "pedal_%s" % "_".join(q))

func s_mount(w: World) -> void: # a leg over. KEY: side yaw[,off]
	var q := OS.get_environment("KEY").split(","); await street(w); w.live = false; UI.hud.visible = false; for e in w.peds: e.state = "off"; e.visible = false; e.global_position.y = -90.0
	w.start(false); w.live = false; w.place(Bend.at(Vector3(-2, 0, 66))); await get_tree().process_frame; Rides.give("wreck", w.player.global_position + Vector3(1.2, 0, 0)); w.rides.refresh(); var im := []; var p := w.player; p.rotation.y = 0.0; p.h.play("idle"); for i in 20: await get_tree().process_frame
	if q.size() > 1: w.rides.hop_on(); for i in 30: p.tick(1.0 / 60, Vector2.ZERO, 0.0); await get_tree().process_frame
	var c := w.rides.global_position; if q.size() > 1: w.rides.dismount()
	else: w.rides.mount()
	for i in 12:
		var a := deg_to_rad(float(q[0])); w.cam.global_transform = Transform3D(Basis(), c + Vector3(sin(a) * 3.4, 1.2, cos(a) * 3.4)).looking_at(c + Vector3(0, .85, 0)); w.cam.fov = 42.0; im.append(await _snap()); for z in 6: await get_tree().process_frame
	_strip(im, 4, "mount%d" % (q.size() - 1))

func s_fp(w: World) -> void: # only the hand and the phone, KEY: which phone[,distance[,near]]
	var q := OS.get_environment("KEY").split(","); w.live = false; UI.hud.visible = false; w.visible = false; G.s.phone = int(q[0]); var h := Handset.new(); h.w = w; h.kind = int(q[0]); h.up = 1.0; h.lit = 1.0; draw(true); UI.add_child(h); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.pic = Control.new(); h.add_child(h.pic); h._rig(); h.scr = Control.new(); h.pic.add_child(h.scr); h._place(); for i in 12: await get_tree().process_frame
	h.rig.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if q.size() > 1 and q[1] != "": var x := h.rig.h.held.global_transform.orthonormalized(); h.rig.cam.position += x.basis.z * (float(q[1]) - .42); h.rig.cam.fov = rad_to_deg(2.0 * atan(h.size.y / h.S * .5 / float(q[1])))
	if q.size() > 2: h.rig.cam.near = float(q[2])
	for i in 6: await get_tree().process_frame

func s_mob(w: World) -> void: # his phone. KEY: 0, 1 or 2 which phone[,stats|goals|people|today|worm|cracks]
	var q := OS.get_environment("KEY").split(","); await street(w); w.live = true; G.running = true; w.place(Bend.at(Vector3(-3, 0, 66))); w.cam_yaw = 0.3; G.s.phone = int(q[0]); G.s.cash = 43.17; G.s.bank = 212.5; G.s.apps = ["swap", "gigs"]; G.s.needs.hunger = 22.0; G.s.needs.social = 41.0
	for i in 7: var p := Folk.meet(w.peds[i * 2]); p.named = true; p.rel = [62, 24, 8, -30, 48, 15, 80][i]; p.num = i % 2 == 0
	for i in 10: await get_tree().process_frame
	if q.size() > 1 and q[1] == "cracks": G.s.crack = 3; G.s.crack_at = 4
	draw(true); Phone.open(w.acts); for i in 40: await get_tree().process_frame
	var h := Handset.on; while h.page.is_empty(): await get_tree().process_frame
	for i in 30: await get_tree().process_frame
	var go: String = {stats = "STATS", goals = "MISSIONS", people = "PEOPLE", settings = "SETTINGS", worm = "WORM"}.get(q[1] if q.size() > 1 else "", "")
	if q.size() > 1 and q[1] == "today": h.hx = .8
	if go != "": for i in h.page.items.size(): if h.page.items[i].t == go: h._tell(i); break
	for i in 40: await get_tree().process_frame
	if q.size() > 2: h._tell(int(q[2])); for i in 40: await get_tree().process_frame
	print("LOG ", h.page.k, " ", h.scr.position, " ", h.scr.size, " S ", h.S)

func s_way(w: World) -> void: # the route line. KEY: hud|map
	await street(w); w.live = true; G.running = true; w.place(Bend.at(Vector3(-3, 0, 66))); w.cam_yaw = .3; TownMap.hometown(w.town); G.s.track = "furn" if false else DB.GOALS[1][0]; G.s.flags.wp = [-190.0, -60.0]; G.s.flags.gps = "own"; Motors.find_key(w, w.player.global_position); G.s.lookmap = true
	for g in DB.GOALS: if g[4] != "" and g[4] != "news" and w.town.places[g[4]].pos.distance_to(w.player.global_position) > 90.0: G.s.track = g[0]; break
	UI.pad.set("map_t", 99.0); for i in 30: await get_tree().process_frame
	if OS.get_environment("KEY") == "map": var m := MapView.new(); m.w = w; m.set_meta("covers", true); UI._open(m); m.kw[0] = 4.0; m.sel = "@" + w.town.shops[3].uid if false else ""; for i in 90: await get_tree().process_frame
	print("LOG goal ", w.goal_mark(), " own ", w.own_mark(), " way ", Gps.now(w).size())

func s_coach(w: World) -> void: # the bus standing at a real stop. KEY: front|kerb|back|aisle|seat|over|driver|post[,stop]
	var kk := OS.get_environment("KEY").split(","); var i := int(kk[1]) if kk.size() > 1 else 0; await street(w); var B := w.buses; print("LOG stops ", B.stops.size(), " ", B.stops.map(func(q): return q.nm))
	w.live = true; G.running = true; UI.hud.visible = false; var S: Dictionary = B.stops[i]; w.place(S.sh - S.out * .1); w.fill_streets(); for q in w.cars: q.visible = false
	var on := kk[0] in ["seat", "aisle", "over", "lap", "face"]; B.at = i; B.arrive_way(i); B._put(B.cum[-1], true); B._show(true); B._faces(); B.st = "stand"; B.t = 999.0; B.door_to = 0.0 if on else 1.0
	for q in 50: await get_tree().process_frame
	w.live = false; if on: B._seat(); w.player.h.ap.advance(3.0); Human.lens = Vector3.INF
	var b := B.b; var V: Array = {front = [Vector3(-3.2, 1.75, -10.6), Vector3(-.4, 1.35, -1.6), 44], kerb = [Vector3(-4.6, 1.9, -8.2), Vector3(-1.0, 1.3, -.6), 60], back = [Vector3(7.0, 3.0, 10.5), Vector3(0, 1.2, 1), 42], far = [Vector3(8.5, 1.6, -7.0), Vector3(0, 1.4, -.4), 50], aisle = [Vector3(.05, 1.85, 4.2), Vector3(0, 1.35, -3), 62], seat = [Vector3(.40, 1.63, -.28), Vector3(-1.02, 1.49, .10), 46], face = [Vector3(-.34, 1.68, -.74), Vector3(-1.06, 1.47, .26), 50], lap = [Vector3(.75, 1.42, -.12), Vector3(-1.0, 1.05, .15), 52], over = [Vector3(-.30, 1.86, 1.22), Vector3(-1.62, 1.42, -.9), 54], driver = [Vector3(-3.0, 1.9, -8.0), Vector3(.5, 1.4, -3.4), 30]}[kk[0]]
	var o: Vector3 = b.global_transform * V[0]; w.cam.global_transform = Transform3D(Basis.looking_at(b.global_transform * V[1] - o), o); w.cam.fov = float(V[2])
	for q in 6: await get_tree().process_frame
	var hh: Human = w.player.h; var inv: Transform3D = b.get_node("body").global_transform.affine_inverse(); print("LOG him ", inv * w.player.global_position, " hips ", inv * (hh.skel.global_transform * hh.skel.get_bone_global_pose(0).origin), " low ", range(hh.skel.get_bone_count()).map(func(q): return snappedf((inv * (hh.skel.global_transform * hh.skel.get_bone_global_pose(q).origin)).y, .01)), " h ", hh.position, " cur ", hh.cur)

func s_trip(w: World) -> void: # the ride as a strip. KEY: from,to[,seconds between pictures]
	var kk := OS.get_environment("KEY").split(","); var i := int(kk[0]); var j := int(kk[1]); var every := float(kk[2]) if kk.size() > 2 else 1.6; await street(w); w.live = true; G.running = true; var B := w.buses; var S: Dictionary = B.stops[i]; w.place(S.p - S.out * .8); w.fill_streets()
	B.at = i; B.arrive_way(i); B._put(B.cum[-1], true); B._show(true); B._faces(); B.st = "held"; B.door = 1.0; B.door_to = 1.0; var over := [false]; var im := []; draw(false)
	if OS.has_environment("BAGS"): Carry.got("costless", [["i:eggs", 9]], 9.0)
	var go := func(): await B.ride(i, j); over[0] = true
	go.call(); var t := 0.0; var nx := .5
	while not over[0] and im.size() < 24:
		await get_tree().process_frame; t += get_process_delta_time()
		if t >= nx: nx += every; im.append(await _snap())
	draw(true); _strip(im, 4, "trip" + OS.get_environment("SUF")); print("LOG trip ", im.size(), " pictures, ", t, " s, him ", w.player.global_position.round(), " stop ", B.stops[j].p.round(), " ", B.stops[j].nm)

func s_stops(w: World) -> void: # picking a stop. KEY: which one is tapped, -1 for none
	await street(w); w.live = true; G.running = true; var B := w.buses; w.place(B.stops[3].p - B.stops[3].out); var m := MapView.new(); m.w = w; m.picks = B.stops; m.here = 3; m.set_meta("covers", true); UI._open(m); for i in 30: await get_tree().process_frame
	var k := int(OS.get_environment("KEY")); if k >= 0: m._tap(m.town_pt(B.stops[k].p)); for i in 60: await get_tree().process_frame
func s_raid(w: World) -> void: # a break-in with people at home. KEY: which house[,s to stand up]
	var q := OS.get_environment("KEY").split(","); await street(w); w.live = true; G.running = true; G.s.min = 19.5 * 60; G.s.xp.burglary = 40000.0; var D := w.acts.doors; draw(false)
	var hs := w.town.buildings.filter(func(b): return b.tier in [1, 2] and b.has("back") and not b.get("shut", false) and D.state(b).home and not D.state(b).asleep); var b: Dictionary = hs[int(q[0])]; w.place(b.back.win - b.out * .8); await get_tree().process_frame; await D.enter(b, "window")
	var im := []
	for i in 4:
		for k in (30 if i == 0 else 330): w.raid.folk.map(func(o): o.sus = minf(o.sus, .2 * i)); await get_tree().process_frame
		if i == 3: w.player.sneaking = q.size() < 2; w.raid.noise(w.player.global_position - World.IN, 20.0)
		if i == 3: for k in 60: await get_tree().process_frame
		im.append(await _snap())
	_strip(im, 2, "raid")

func s_cab(w: World) -> void: # a taxi ride as a strip. KEY: from,to
	var kk := OS.get_environment("KEY").split(","); await street(w); w.live = true; G.running = true; G.s.cash = 50.0; var C := w.cabs; var P := w.town.places; w.place(P[kk[0]].pos + P[kk[0]].out); C.call_for(P[kk[1]].pos, "there"); C.wait_t = -1.0; C.at = 0; C.arrive_way(0); C._put(C.cum[-1], true); C._show(true); C._faces(); C.st = "stand"; C.t = 50.0; w.place(C.stops[0].p); w.cam_yaw = C.b.rotation.y - .9
	var over := [false]; var im := []; draw(false); for i in 20: await get_tree().process_frame
	im.append(await _snap()); var go := func(): await C.board(); over[0] = true
	go.call(); var t := 0.0; var nx := 3.0
	while not over[0] and im.size() < 6: await get_tree().process_frame; t += get_process_delta_time(); if t >= nx: nx += 3.9; im.append(await _snap())
	draw(true); _strip(im, 3, "cab"); print("LOG cab ", im.size(), " ", t)
func s_whither(w: World) -> void:
	await street(w); w.live = true; G.running = true; var m := MapView.new(); m.w = w; m.cab = w.cabs; m.set_meta("covers", true); UI._open(m); for i in 30: await get_tree().process_frame
	m._tap(m.town_pt(w.town.places.library.pos)); for i in 60: await get_tree().process_frame
func s_nicked(w: World) -> void: # everything new worth taking, laid out, and the man with the van
	await street(w); w.live = true; G.running = true; G.s.min = 18.6 * 60; G.s.day = 0; while w.fixer.spot() == Vector3.ZERO or w.fixer.law: G.s.day += 1
	var F := w.fixer; w.place(F.pos + Vector3(60, 0, 0)); w.fill_streets(); await get_tree().process_frame; w.place(F.pos - F.get_meta("out") * 2.6 - F.get_meta("d") * 5.4); for i in 30: await get_tree().process_frame
	w.player.rotation.y = atan2(-(F.man.global_position.x - w.player.global_position.x), -(F.man.global_position.z - w.player.global_position.z)); w.cam_yaw = w.player.rotation.y + .5; for i in 30: await get_tree().process_frame
	var im := [await _snap()]; var ks := ["headphones", "camera", "handbag", "perfume", "drill", "trainers", "whisky", "coins", "medal", "vinyl", "speaker"]; var root := Node3D.new(); w.add_child(root); root.global_position = w.player.global_position + Vector3(0, 40, 0)
	var top := MeshInstance3D.new(); top.mesh = BoxMesh.new(); top.mesh.size = Vector3(2.6, .04, 1.3); top.position.y = -.02; root.add_child(top); var l := []
	for i in ks.size(): l.append([Street.raw("rooms", "l_" + ks[i]), Transform3D(Basis(Vector3.UP, .35), Vector3(1.0 - (i % 4) * .62, 0, -.38 + (i / 4) * .42))])
	var inn := Interior.new(); var mi: MeshInstance3D = inn._mesh(l); if mi.get_parent(): mi.get_parent().remove_child(mi)
	root.add_child(mi); var at := root.global_position; w.cam_hard = func(): return [Transform3D(Basis.looking_at(Vector3(0, -1.05, 1.5)), at + Vector3(0, 1.35, -1.9)), 48.0]
	for i in 10: await get_tree().process_frame
	im.append(await _snap()); _strip(im, 2, "nicked")

func s_settle(w: World) -> void: # in and out of a car, then the sofa, the bed and the guitar
	await street(w); w.live = false; G.s.min = 13 * 60.0; G.s.car = {type = OS.get_environment("KEY") if CarDoor.LINES.has(OS.get_environment("KEY")) else "hatch", col = Car.COLS[2]}; w.refresh_car(); var c := w.my_car; w.place(CarDoor.spot(c, .9, 1.2)); w.fill_streets(); for i in 30: await get_tree().process_frame
	var im := []; var P := w.player; var ref := {o = Vector3(1.4, 1.7, 1.8)}; w.cam_hard = func(): return [Transform3D(Basis(), c.global_transform * Vector3(3.5, 1.7, 2.3)).looking_at(c.global_transform * Vector3(.8, .85, -.1), Vector3.UP), 42.0]
	P.h.flex.stop(); CarDoor.fit(c); CarDoor.swing(c, 1.0); P.collision_layer = 0; P.collision_mask = 0; var seat := c.body.global_transform * c.seat(); var st := CarDoor.spot(c, .16, float(c.L.seat[2]) + .10); var s1 := CarDoor.spot(c, .40, CarDoor.z1(c) + .02); var y2 := c.rotation.y + PI * .5; var yw := c.rotation.y; w.busyact = true
	for k: float in [.12, .42, .62, 1.0]:
		var g := smoothstep(.0, .30, k); var h := smoothstep(.26, .92, k); P.global_position = s1.lerp(st, g).lerp(seat.origin, h); P.rotation.y = lerp_angle(y2, yw, smoothstep(0, .34, k)); P.scale = Vector3.ONE * lerpf(1.0, .9, h); P.h.play("getin", 0.0, true); P.h.ap.seek(k * .92, true); w._camera(.02)
		for i in 6: await get_tree().process_frame
		im.append(await _snap())
	CarDoor.unfit(c); w.busyact = false; w.cam_hard = Callable(); P.scale = Vector3.ONE; P.h.flex.start() if P.h.flex.has_method("start") else null
	var B := Plan.bare(); B.append(["guitar", -2.7, 1.5, 0]); B.append(["sofa_3", 1.4, .7, 0]); B.append(["bed2", -1.4, .2, 0]); G.s.furn["-2"] = B; await w.go_home(true); w.cam_hard = func(): return [Transform3D(Basis(), P.global_position + ref.o).looking_at(P.global_position + Vector3(0, .75, 0), Vector3.UP), 52.0]; ref.o = Vector3(1.4, 1.7, 1.8)
	var so := ""; for e in w.inside.layout: if e[0] in Settle.SOFAS: so = e[0]
	print("LOG sofa ", so, w.inside.layout.map(func(e): return e[0])); w.player.dead = false
	if OS.get_environment("KEY") == "tune":
		im = []; print("LOG w1 ", P.h.skel.get_bone_global_rest(1).origin); await w.acts._do("relax:guitar", null); w.busyact = true; for s in [.1, -.6]:
			w.cam_hard = func(): return [Transform3D(Basis(), P.global_position - P.global_basis.z * 1.5 + P.global_basis.x * s + Vector3(0, 1.45, 0)).looking_at(P.global_position + Vector3(0, 1.15, 0), Vector3.UP), 48.0]
			for i in 30: await get_tree().process_frame; w._camera(.02)
			im.append(await _snap())
		_strip(im, 2, "tune"); return
	if OS.get_environment("KEY") == "bed": # getting in, the covers, the phone, and out
		im = []; P.global_position = World.IN + Vector3(.2, 0, -.6); w.busyact = true; w.cam_hard = func(): return [Transform3D(Basis(), World.IN + Vector3(.75, 1.75, -1.45)).looking_at(World.IN + Vector3(-1.4, .55, .25), Vector3.UP), 50.0]
		w.acts._do("sleep:bed2", null)
		for i in 12: await get_tree().create_timer(.42).timeout; w._camera(.02); im.append(await _snap()); print("LOG ", i, " ", Settle.on.get("kind", "-"), " ", P.h.cur, " ", (P.global_position - World.IN).snappedf(.01), " ", P.dead)
		if Settle.on.is_empty(): _strip(im, 4, "bed"); return
		P.h.play(Settle.phone()); for i in 40: await get_tree().process_frame
		im.append(await _snap()); await get_tree().create_timer(.3).timeout; w.cam_hard = func(): return [Transform3D(Basis(), World.IN + Vector3(-.6, 1.35, .9)).looking_at(World.IN + Vector3(-1.4, .75, .75), Vector3.UP), 50.0]
		for i in 10: await get_tree().process_frame; w._camera(.02)
		im.append(await _snap()); Settle.up(w); for i in 2: await get_tree().create_timer(.55).timeout; im.append(await _snap())
		_strip(im, 4, "bed"); return
	for a in ["relax:" + so, "", "relax:guitar", "sleep:bed2"]:
		if a == "": await Settle.lie(w)
		else:
			if not Settle.on.is_empty(): await Settle.up(w)
			await w.acts._do(a, null)
		ref.o = (World.IN + Vector3(0, 2.1, 0) - P.global_position).normalized() * 2.5; ref.o.y = 1.75; for i in 30: await get_tree().process_frame
		im.append(await _snap())
	_strip(im, 4, "settle")

func s_harm(w: World) -> void: # found on the pavement, the ambulance, coming round in the ward, being robbed
	await street(w); w.live = true; G.s.min = 13 * 60.0; w.fill_streets(); for i in 20: await get_tree().process_frame
	var P := w.player; var im := []; var q: Ped = w.peds[0]; q.reset(); q.fid = ""; q.visible = true; q.state = "walk"; q.global_position = P.global_position + Vector3(3, 0, 1); Harm.add("leg", 2); w.busyact = true; P.dead = true; P.h.flex.stop(); P.h.play("knock_b", 1.0, true); P.h.ap.seek(1.6, true)
	var K := OS.get_environment("KEY")
	if K == "ward": P.dead = false; w.harm._ward(false); await get_tree().create_timer(5.0).timeout; im.append(await _snap()); _strip(im, 1, "ward"); return
	w.harm._found(q); await get_tree().create_timer(2.4).timeout; im.append(await _snap()); await get_tree().create_timer(3.4).timeout
	w.harm._shut(); w.cam_hard = Callable(); w.harm._ambulance(); await get_tree().create_timer(4.2).timeout; im.append(await _snap()); _strip(im, 2, "harm")
func s_arcade(w: World) -> void: # KEY: a machine, or room
	await street(w); G.s.cash = 84.6; G.s.tix = 175; G.s.min = 14 * 60.0
	if OS.get_environment("KEY") == "room": await w.go_in("arcade", w.town.shops.filter(func(q): return q.k == "arcade")[0], 0, -1, false, false); await get_tree().create_timer(1.5).timeout; await _snap(); return
	var l := []
	for k in ["fruit", "pusher", "claw", "whack", "drive", "wave", "pin"]:
		var m := Cabinet.new(); m.k = k; UI._open(m); m._setup(); m.R.seed = 5; await get_tree().create_timer(.2).timeout; if not k in ["fruit", "pusher"]: m._start()
		if k == "fruit": m.stop = [6, 1, 8]; m._settle(true); m.can_hold = true; m._ui()
		for z in {claw = 1, whack = 46, drive = 90, wave = 60, pin = 45}.get(k, 20): m._process(.03)
		await get_tree().create_timer(.2).timeout; l.append(await _snap()); m.left.emit(); UI._close(m); await get_tree().create_timer(.1).timeout
	_strip(l, 2, "arcade")
func s_robe(w: World) -> void: # KEY: which earned outfit; the wardrobe at home, half of them earned
	if OS.get_environment("SUF").ends_with("she"): G.become(1); w.player.dress()
	w.start(false); await w.go_home(true); G.s.feats = ["gold", "champ", "scholar"]; G.s.own = ["jacket15", "jacket18", "jacket17"]; Wardrobe.open(w, false); for i in 20: await get_tree().process_frame
	var c: Wardrobe = UI.find_children("*", "Wardrobe", true, false)[0]; c._pick("!", int(OS.get_environment("KEY"))); c.spin = 0.0; for i in 60: await get_tree().process_frame
func s_mop(w: World) -> void: # KEY: mess,wet[,yaw]
	var q := OS.get_environment("KEY").split_floats(","); w.start(false); w.place(Bend.at(Vector3(-2.5, 0, 79.8))); G.s.min = 13 * 60; UI.hud.visible = false; G.s.hair.mess = q[0]; G.s.hair.wet = q[1]
	for i in 60: await get_tree().process_frame
	var y := deg_to_rad(q[2] if q.size() > 2 else 25.0); var p := w.player.global_position + Vector3(0, 1.62, 0); w.player.rotation.y = 0.0; w.cam_over = [Transform3D(Basis(), p + Vector3(sin(y), .02, -cos(y)) * 1.35).looking_at(p), 28.0]; w.cam.global_transform = w.cam_over[0]
	for i in 60: await get_tree().process_frame
func s_above(w: World) -> void: # KEY: x,z,height[,hour]: straight down, with everything solid outlined in red
	var q := OS.get_environment("KEY").split_floats(","); w.start(false); w.place(Vector3(q[0], 0, q[1])); G.s.min = 13 * 60; UI.hud.visible = false; w.player.visible = false; for i in 40: await get_tree().process_frame
	w.cam_over = [Transform3D(Basis(Vector3.RIGHT, -PI * .5), Vector3(q[0], q[2], q[1])), 50.0]; w.cam.global_transform = w.cam_over[0]; var im := ImmediateMesh.new(); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color.RED; mt.no_depth_test = true; im.surface_begin(Mesh.PRIMITIVE_LINES, mt); var c := Vector2(q[0], q[1])
	for s: CollisionShape3D in w.town.find_children("*", "CollisionShape3D", true, false):
		if not s.shape is BoxShape3D or Vector2(s.global_position.x, s.global_position.z).distance_to(c) > q[2]: continue
		var z: Vector3 = s.shape.size * .5; var x := s.global_transform
		if z.y > 8.0 and z.x > 30: continue
		for e in [[-1, -1, 1, -1], [1, -1, 1, 1], [1, 1, -1, 1], [-1, 1, -1, -1]]: im.surface_add_vertex(x * Vector3(z.x * e[0], z.y, z.z * e[1])); im.surface_add_vertex(x * Vector3(z.x * e[2], z.y, z.z * e[3]))
	im.surface_end(); var mi := MeshInstance3D.new(); mi.mesh = im; w.add_child(mi); for i in 40: await get_tree().process_frame
func s_round(w: World) -> void: # KEY: which drink (-1 the whole bar), then seconds into the pour, venue
	var q := OS.get_environment("KEY").split(","); await street(w); G.s.min = 19 * 60; UI.auto = []; var k := q[2] if q.size() > 2 else "pub"; G.s.cash = 80; var pl: Dictionary = w.town.places.get(k, {}); if pl.is_empty(): for e in w.town.shops: if e.k == k: pl = e
	await w.go_in(k, pl, 0, -1, false, false); w.player.position = World.IN + Vector3(.6, 0, -1.6); Round.open(w, true); await get_tree().process_frame
	var r: Round = UI.find_children("*", "Round", true, false)[0]; if int(q[0]) >= 0: r._look(int(q[0]))
	if float(q[1]) > 0: r._order(true)
	await get_tree().create_timer(maxf(.8, float(q[1]))).timeout
func s_side(w: World) -> void: # KEY: phone model
	await street(w); G.s.phone = int(OS.get_environment("KEY")); G.s.cash = 300; Side.all().merge({cakes = {rep = 42.0, jobs = [], done = 9, total = 310.0, helper = false}, fixing = {rep = 8.0, jobs = [], done = 1, total = 24.0, helper = false}}); seed(5); for k in ["cakes", "fixing", "cakes"]: Side.ring(k)
	Side.all().cakes.jobs[0].day = G.s.day; UI.auto = []; Side.open(w); for i in 60: await get_tree().process_frame
func s_sash(w: World) -> void: # KEY: which house: opening the back window and going in, as a strip
	await street(w); G.running = false; UI.hud.visible = false; var D := w.acts.doors; var hs := w.town.buildings.filter(func(b): return b.has("back") and not b.back.open and not b.get("shut", false)); var b: Dictionary = hs[int(OS.get_environment("KEY"))]; w.place(b.back.win - b.out * .7); w.player.rotation.y = atan2(-b.out.x, -b.out.z)
	for i in 50: await get_tree().process_frame
	var bs := Basis(Vector3.UP, atan2(-b.out.x, -b.out.z)); var e: Vector3 = w.player.global_position + bs * Vector3(-2.3 * b.back.hs, 1.75, 1.5); w.cam_over = [Transform3D(Basis(), e).looking_at(b.back.sill + Vector3(-0, w.player.global_position.y - b.back.sill.y + 1.25, 0)), 62.0]; for i in 10: await get_tree().process_frame
	draw(false); var im := []; D._through(b); var t := 0.0; var want := [.55, .85, 1.1, 1.4, 1.9, 2.15, 2.4, 2.65, 2.9, 3.15, 3.4, 3.6]
	while w.busyact and im.size() < 12: await get_tree().process_frame; t += get_process_delta_time(); if t >= want[im.size()]: im.append(await _snap())
	_strip(im.slice(8), 4, "sash")
func s_props(w: World) -> void: # KEY: names joined by commas, metres apart, height looked at, metres back[,hour]
	var q := OS.get_environment("KEY").split(","); await street(w); UI.hud.visible = false; w.player.visible = false; var nums := []; var nm := []; for a in q: (nums if a.is_valid_float() else nm).append(float(a) if a.is_valid_float() else a)
	if nums.size() > 3: G.s.min = nums[3] * 60
	var at := Vector3(-2.0, 0, 86.0); at.y = Town.height(at.x, at.z) + .03; for h in w.peds: if h.global_position.distance_to(at) < 9: h.visible = false
	for i in nm.size(): var m := MeshInstance3D.new(); m.mesh = Street.mesh("backs" if Street._index("bits").man.get(nm[i]) == null else "bits", nm[i]); m.position = at + Vector3((i - (nm.size() - 1) * .5) * -nums[0], nums[1] if nm[i].begins_with("name") else 0.0, 0); m.rotation.y = .3; w.add_child(m)
	w.cam_over = [Transform3D(Basis(), at + Vector3(.3, nums[1] + .35, -nums[2])).looking_at(at + Vector3(0, nums[1], 0)), 45.0]; for i in 60: await get_tree().process_frame

func s_seat(w: World) -> void: # sat on a bench. KEY: which bench,feed the birds
	var q := OS.get_environment("KEY").split(","); await street(w); w.live = true; UI.hud.visible = true; var l := []; for k in Touch.at: for e in Touch.at[k]: if e[0] == "bench" and e[1].origin.z < 150: l.append(e)
	var e: Array = l[int(q[0])]; w.place(e[1] * Vector3(.4, 0, -.95)); for i in 20: await get_tree().process_frame
	await Touch.sit(w, e); if q.size() > 1: Pantry.box().bread = 2; await Touch.birds(w); for i in 500: await get_tree().process_frame
	w.refresh(); for i in 40: await get_tree().process_frame
func s_rear(w: World) -> void: # KEY: type,paint,yaw
	var q := OS.get_environment("KEY").split(","); await street(w); UI.hud.visible = false; w.player.visible = false; var at := Vector3(-2.0, 0, 84.0); at.y = Town.height(at.x, at.z) + .02
	for h in w.peds: if h.global_position.distance_to(at) < 9: h.visible = false
	var c := Car.make(q[0], q[1]); c.process_mode = Node.PROCESS_MODE_DISABLED; w.add_child(c); c.global_position = at; c.rotation.y = deg_to_rad(float(q[2])); w.cam_over = [Transform3D(Basis(), at + Vector3(float(q[3]) if q.size() > 3 else .8, 1.9, float(q[4]) if q.size() > 4 else 5.4)).looking_at(at + Vector3(float(q[3]) * .25 if q.size() > 3 else 0.0, .9, 0)), 50.0]; for i in 60: await get_tree().process_frame

func s_fish(w: World) -> void: # KEY: cast|wait|fight|card|book[;kind[;pier]]
	var q := OS.get_environment("KEY").split(";"); await street(w); G.s.inv.rod = 1; G.s.xp.fishing = 9000.0
	if q[0] == "book":
		for k in Angling.SEA: if randf() < .8: Angling.land(k, Angling.weigh(k))
		Angling.book(); for i in 90: await get_tree().process_frame
		return
	w.place(Vector3(Town.esp(-60) + 84.0, 0, -56.0) if q.size() > 2 else Vector3(-60, 0, 164.2)); for i in 20: await get_tree().process_frame
	draw(false); Angling.go(w); await get_tree().create_timer(2.6).timeout; var a: Angling
	for c in UI.menus.get_children(): if c is Angling: a = c
	a._cast(); await get_tree().create_timer(.34 if q[0] == "cast" else 2.6).timeout
	if q[0] == "cast" or q[0] == "wait": draw(true)
	if q[0] == "cast" or q[0] == "wait": return
	a.on = q[1] if q.size() > 1 else "bass"; a.kg = float(Angling.SEA[a.on][3]) * .6; a.st = "fight"; a.t = 0.0; a.far = 5.0; a.hold_ = true; a.running = true; a.run_t = 9.0; a.strain = .2; w.player.h.play("reel"); await get_tree().create_timer(.7).timeout
	if q.size() > 3: w.cam_over = [Transform3D(Basis(), w.player.global_position + Vector3(5.5, 2.2, 1.5)).looking_at(w.player.global_position + Vector3(0, 1.6, 1.2)), 45.0]; await get_tree().create_timer(.4).timeout
	if q[0] == "fight": draw(true); return
	seed(4); var u0 := Time.get_ticks_msec(); a._land(); print("LAND ", Time.get_ticks_msec() - u0); await get_tree().create_timer(1.4).timeout; print("AFTER ", Time.get_ticks_msec() - u0); draw(true)


func s_lark(w: World) -> void: # KEY: slide|hoop|scope|deck|board|show[;n]   n: which one / where it points
	var q := OS.get_environment("KEY").split(";"); await street(w); G.s.min = 13 * 60.0; G.s.cash = 50.0; var l := []
	for k in Touch.at: for e in Touch.at[k]: if e[0] == q[0]: l.append(e)
	l.sort_custom(func(a, b): return a[1].origin.length() < b[1].origin.length()); var e: Array = l[0]; if q[0] == "scope": for x in l: if absf(x[1].origin.z + 102.0) < 2.0: e = x
	w.place(e[1] * Vector3(0, 0, {slide = -4.5, hoop = -4.4, scope = .95, deck = -1.0, board = -1.2, show = -3.0}[q[0]])); w.cam_yaw = e[1].basis.get_euler().y + (PI if q[0] != "scope" and q[0] != "deck" else .7); w.player.rotation.y = w.cam_yaw; for i in 40: await get_tree().process_frame
	if q.size() > 2: return
	draw(false); w.acts.run("touch:" + q[0], e); var a: Larks
	await get_tree().create_timer({slide = 3.6, hoop = 2.2, scope = .6, deck = 1.8, board = .8, show = .5}[q[0]]).timeout
	for c in UI.menus.get_children(): if c is Larks: a = c
	if q[0] == "hoop" and q.size() > 1: a.pow_ = .72; a._shoot(); await get_tree().create_timer(.85).timeout
	if q[0] == "scope" and q.size() > 1:
		for m in a.marks: if m[0].contains(q[1]): var d: Vector3 = (m[1] - a.eye).normalized(); a.yaw = wrapf(atan2(-d.x, -d.z) - a.base, -PI, PI); a.pitch = asin(d.y)
		await get_tree().create_timer(.4).timeout
	draw(true); for i in 5: await get_tree().process_frame
func s_eyes(w: World) -> void: # talking to somebody, through his eyes. KEY: which person, or cafe
	var k := OS.get_environment("KEY"); G.add_xp("charisma", 4000); G.add_xp("tech", 800); G.add_xp("repair", 500)
	if k == "cafe": await street(w); await w.go_in(k, w.town.places[k], 0, -1, false, false); var c: Human = w.inside.people.filter(func(h): return not (h.get_meta("who", {}) as Dictionary).is_empty())[0]; w.player.global_position = c.global_position - c.global_basis.z * 1.5; w.acts.run("chatin", c)
	else: await street(w); var q: Ped = w.peds.filter(func(p): return p.visible and p.state == "walk" and p.lead == null)[int(k)]; w.player.h.go(3.0); w.player.global_position = q.global_position + Vector3(.2, 0, 1.4); w.acts.run("chat", q)
	for i in 100: await get_tree().process_frame
	if not UI.menus.get_children().is_empty(): var r: Control = UI.menus.get_child(-1); var e := InputEventMouseButton.new(); e.pressed = true; e.button_index = MOUSE_BUTTON_LEFT; r.gui_input.emit(e)
	for i in 60: await get_tree().process_frame
func s_sheet(w: World) -> void: # the skills page of somebody a few weeks in
	await street(w); var i := 0
	for k in DB.SKILLS: i += 1; G.s.xp[k] = G.xp_for(1 + (i * 17) % 61) + 40.0 * (i % 5)
	G.s.xp.fishing = G.xp_for(99); Phone.skills()
	for q in 40: await get_tree().process_frame
	UI.menus.get_child(-1).on = 4; G.add_xp("charisma", 300)
	for q in 20: await get_tree().process_frame
func s_lobby(w: World) -> void: # KEY: x,y,z,yaw,pitch inside the way in to the flats
	var q := OS.get_environment("KEY").split_floats(","); w.start(false); await w.go_in("lobby", w.town.places.flat, 0, -1, false, false); w.player.global_position = w.IN + Vector3(q[0], q[1] + .05, q[2]); w.player.velocity = Vector3.ZERO; w.cam_yaw = deg_to_rad(q[3]); w.cam_pitch = q[4]; w.player.rotation.y = w.cam_yaw
	for i in 50: await get_tree().process_frame
func s_bags(w: World) -> void: # KEY: basket:7 or bags:costless,bakery,... then |yaw|clip
	var q := OS.get_environment("KEY").split("+"); await street(w); UI.hud.visible = false; w.player.h.hold(""); G.s.weapon = ""; w.live = false; var h: Human = w.player.h; var c := Carry.on(h); c.show_(q[0]); var y := deg_to_rad(float(q[1]) if q.size() > 1 else 30.0)
	h.play(q[2] if q.size() > 2 else "idle"); for i in 70: c.show_(q[0]); await get_tree().process_frame
	var p := w.player.global_position + Vector3(0, .86, 0); w.cam_over = [Transform3D(Basis(), p + Vector3(sin(y), .18, -cos(y)) * 2.5).looking_at(p), 40.0]; w.cam.global_transform = w.cam_over[0]; for i in 6: await get_tree().process_frame
func s_barbags(w: World) -> void: # shopping over the handlebars. KEY: bike kind;yaw
	var q := OS.get_environment("KEY").split(";"); await street(w); UI.hud.visible = false; Carry.got("costless", [["i:eggs", 9]], 9.0); w.live = false; var P := w.player; w.rides.make(q[0]); w.rides.global_transform = P.global_transform; w.rides.on = true; w.rides.visible = true
	for i in 60: P.velocity = Vector3.ZERO; P._ride_pose(.02) if P.has_method("_ride_pose") else w.rides.ride(.02, 2.0, 0.0); Carry.on(P.h).show_(Carry.want(P)); await get_tree().process_frame
	var y := deg_to_rad(float(q[1])); var p := P.global_position + Vector3(0, .9, 0); w.cam_over = [Transform3D(Basis(), p + Vector3(sin(y), .18, -cos(y)) * 2.9).looking_at(p), 40.0]; w.cam.global_transform = w.cam_over[0]; for i in 6: await get_tree().process_frame
func s_film(w: World) -> void: # a sequence as a strip. KEY: phone or bed or out;seconds between pictures;how many[;yaw]
	var q := OS.get_environment("KEY").split(";"); await street(w); w.live = true; G.running = true; UI.hud.visible = false; var im := []; var every := float(q[1]); var n := int(q[2]); draw(false)
	if q.size() > 4: var B := Plan.bare(); B.append([q[4], -1.4, .2, 0]); G.s.furn["-2"] = B
	if q[0] != "phone": await w.go_home(true); for i in 30: await get_tree().process_frame
	else: w.live = true; for i in 60: await get_tree().process_frame
	var bed: Array = []; if q[0] != "phone": for e in w.inside.layout: if Settle.bed(e[0]): bed = e
	if q[0] == "out": await Settle.to(w, bed[0], null, ""); for i in 60: await get_tree().process_frame
	if q[0] == "phone": Phone.open(w.acts)
	elif q[0] == "bed": print("LOG bed ", bed, Plan.bb(bed[0])); w.player.global_position = World.IN + w.inside.spawn; Settle.to(w, bed[0], null, "")
	else: Settle.up(w)
	if q[0] == "bed": for i in 400: if Settle.on.is_empty(): await get_tree().process_frame
	var t := 0.0; var nx := 0.0; var guard := 0
	while im.size() < n and guard < 3000:
		if bed.size() > 0: var c := World.IN + Vector3(bed[1], .35, bed[2]); var y := deg_to_rad(float(q[3])); w.cam_over = [Transform3D(Basis(), c + Vector3(sin(y) * 2.3, 1.0, -cos(y) * 2.3)).looking_at(c), 52.0]; w.cam.global_transform = w.cam_over[0]
		await get_tree().process_frame; t += get_process_delta_time(); guard += 1
		if q[0] == "phone" and im.size() == n / 2 and Handset.on and Handset.on.up >= 1.0 and not w.has_meta("sh"): w.set_meta("sh", 1); Handset.on._tell(-1)
		if t >= nx: nx += every; im.append(await _snap())
	draw(true); _strip(im, 5, "film" + OS.get_environment("SUF"))
func s_corner(w: World) -> void: # the map in the corner. KEY: which phone;zoom;x,z
	var q := OS.get_environment("KEY").split(";"); await street(w); G.s.phone = int(q[0]); G.settings.mapz = int(q[1]); w.live = true; G.running = true; UI.hud.visible = true; var v := q[2].split(","); w.place(Vector3(float(v[0]), 0, float(v[1]))); w.set_mark(Vector3(-20, 0, 120)) if w.has_method("set_mark") else null
	for i in 70: await get_tree().process_frame
func s_sat(w: World) -> void: # sat down, from the side. KEY: sofas and so on, then the bed's edge, then a bench outside
	await street(w); w.live = false; G.s.min = 13 * 60.0; UI.hud.visible = false; var P := w.player; var im := []; var B := Plan.bare(); B.append(["sofa_3", 1.4, .7, 0]); B.append(["bed2", -1.4, .2, 0]); G.s.furn["-2"] = B; await w.go_home(true); w.player.dead = false; w.busyact = true
	var so := ""; for e in w.inside.layout: if e[0] in Settle.SOFAS: so = e[0]
	var eye := func(d: Vector3) -> void: var c := Transform3D(Basis(), P.global_transform * d).looking_at(P.global_transform * Vector3(0, .62, -.1), Vector3.UP); w.cam_hard = func(): return [c, 44.0]
	await w.acts._do("relax:" + so, null); eye.call(Vector3(-1.7, 1.15, -1.5)); for i in 40: await get_tree().process_frame; w._camera(.02)
	im.append(await _snap()); await Settle._go(w, Settle.on.seat, Settle.on.yaw, "sit", .5); eye.call(Vector3(-2.2, .75, -.2)); for i in 40: await get_tree().process_frame; w._camera(.02)
	im.append(await _snap()); await Settle.up(w); w.acts._do("sleep:bed2", null)
	for i in 400: await get_tree().process_frame; if P.h.cur == "sit": break
	for i in 36: await get_tree().process_frame
	eye.call(Vector3(-1.5, 1.0, -1.7)); w._camera(.02); im.append(await _snap()); _strip(im, 3, "sat")
func s_step(w: World) -> void: # standing outside a public door as the player sees it, with the screen on. KEY: place,metres out[,metres to the side]
	await street(w); var q := OS.get_environment("KEY").split(","); var pl: Dictionary = w.town.places[q[0]]; var o: Vector3 = pl.out; var sd := Vector3(o.z, 0, -o.x); w.place(pl.pos + o * float(q[1]) + sd * (float(q[2]) if q.size() > 2 else 0.0)); w.cam_yaw = atan2(o.x, o.z); w.player.rotation.y = w.cam_yaw; for i in 90: await get_tree().process_frame
	w.live = true; G.running = true; if q.size() > 3: w.aim.by_hand = true; w.aim.on = w.aim._spot(w.aim.doors(16.0).filter(func(e): return e[2] == pl.name)[0])
	for i in 40: await get_tree().process_frame
	print("LOG ", pl.pos, " he is at ", w.player.global_position, " ", w.ctx_acts.map(func(c): return c[0]))
func s_shut(w: World) -> void: # KEY: name of the shop, day of the week 0..6, hour, metres back, metres along; several with ; between -> strip_shut.png
	w.start(false); var im := []; UI.hud.visible = false
	for one in OS.get_environment("KEY").split(";"):
		var K := one.split(","); var q: Dictionary = w.town.shops.filter(func(x): return x.name == K[0])[0]; var o: Vector3 = q.out; var s := Vector3(-o.z, 0, o.x); w.place(q.pos + o * (float(K[3]) - 1.0) + s * 6.0)
		G.s.day = G.s.day - G.weekday() + 7 + int(K[1]); G.s.min = float(K[2]) * 60.0; Hours.turn(w.town); w.dn.apply(G.h(), w.player.global_position)
		w.cam_hard = func(): return [Transform3D(Basis(), q.pos + o * float(K[3]) + s * float(K[4]) + Vector3(0, 1.7, 0)).looking_at(q.pos + s * float(K[4]) * .4 + Vector3(0, 1.9, 0)), 58.0]
		draw(false) # nothing to see while it settles
		for i in 40: await get_tree().process_frame
		draw(true)
		for i in 4: await get_tree().process_frame
		im.append(await _still())
	_strip(im, 2, "shut")
func s_room(w: World) -> void: # KEY: the shop;camx,camy,camz,lookx,looky,lookz[,fov];... -> strip_room.png
	w.start(false); var K := OS.get_environment("KEY").split(";"); await w.go_in(K[0], w.town.places[K[0]], 0, -1, false, false); w.busyact = false; UI.hud.visible = false; var im := []; w.player.global_position = World.IN + Vector3(w.inside.size.x * .5 - .6, 0, w.inside.size.y * .5 - .6)
	draw(false)
	for i in 60: await get_tree().process_frame
	for s in K.slice(1):
		var a := s.split_floats(","); w.cam_hard = func(): return [Transform3D(Basis(), World.IN + Vector3(a[0], a[1], a[2])).looking_at(World.IN + Vector3(a[3], a[4], a[5])), a[6] if a.size() > 6 else 62.0]
		draw(false)
		for i in 20: await get_tree().process_frame
		draw(true)
		for i in 4: await get_tree().process_frame
		im.append(await _still())
	_strip(im, 2, "room")

## Drawing on or off while a scene plays out (needs --fixed-fps). The view itself goes off too: the engine still draws a frame whenever something new has been uploaded, and a dog's lead is new every frame
func draw(on: bool) -> void: RenderingServer.render_loop_enabled = on; RenderingServer.viewport_set_active(get_viewport().get_viewport_rid(), on)
func s_tale(w: World) -> void: # somebody's story, part way through. KEY: story;step;hour;metres out;yaw to add[;menu|talk|near]
	var q := OS.get_environment("KEY").split(";"); await street(w); G.s.day = 3; G.s.flags.tale_day = 3; G.s.min = float(q[2]) * 60.0; G.s.phone = 2; w.dates.next_call = 1e12; w.live = true; G.running = true; UI.hud.visible = true; var T := w.tales
	if q[1] != "-": Tales.all()[q[0]] = {s = q[1], heard = true, cool = 0.0, got = [], end = "", day = 3, way = []}
	Tales.track(q[0]); var st: Dictionary = Tales.step_of(q[0]) if q[1] != "-" else Yarns.Y[q[0]].steps.a; var p := T.spot_of(st.runs[0] if st.has("runs") else st.at); w.place(p.pos + p.out * float(q[3])); w.cam_yaw = atan2(p.out.x, p.out.z) + deg_to_rad(float(q[4])); w.player.rotation.y = w.cam_yaw
	for i in 150: await get_tree().process_frame
	var m := q[5] if q.size() > 5 else ""
	if m == "talk":
		var a: Ped = T.scenes[Tales.key(q[0]) if q[1] != "-" else "?" + q[0]][st.who]; w.place(a.global_position - a.global_basis.z * 1.5); w.player.rotation.y = a.rotation.y + PI
		for i in 20: await get_tree().process_frame
		w.acts.run("tale", ["see", q[0], st.who]); for i in 100: await get_tree().process_frame
	elif m == "low": w.player.sneaking = true; for i in 40: await get_tree().process_frame
	elif m == "menu": for z in ["marrow", "lamp", "purse"]: Tales.all()[z] = {s = "a" if z != "purse" else "won", heard = true, cool = 0.0, got = [], end = "" if z != "purse" else "won", day = 3, way = []}
	if m == "menu": Tales.all()["donkeys"] = {heard = true}; Tales.all()["gammon"] = {heard = true}; Tales.open(w); for i in 50: await get_tree().process_frame
func s_portraits(w: World) -> void: # the cast, head and shoulders. KEY: names
	await street(w); UI.hud.visible = false; w.live = false; var ids := OS.get_environment("KEY").split(","); var im := []; w.place(Bend.at(Vector3(2.0, 0, 70))); G.s.min = 13 * 60.0
	for q in w.peds: q.visible = false; q.state = "off"
	for i in ids:
		var h := Human.make(CastLooks.of(i), 1); w.add_child(h); h.global_position = Vector3(1.5, Town.height(1.5, 76), 76); h.rotation.y = 0.0; h.play("idle"); w.player.global_position = h.global_position + Vector3(4, 0, 4); Human.spoken = h
		var y := h.global_position.y + 1.45 * h.scale.y; w.cam_hard = func(): return [Transform3D(Basis(), Vector3(1.78, y + .02, 74.6)).looking_at(Vector3(1.5, y - .02, 76)), 22.0]
		for k in 50: await get_tree().process_frame; w._camera(.02)
		im.append(await _snap()); h.queue_free()
	_strip(im, 6, "portraits")
## His tent on the grass. KEY: hour, metres back, height, degrees round
func s_tent(w: World) -> void:
	await street(w); var q := Array(OS.get_environment("KEY").split(",")).map(func(e): return float(e)); w.live = false; UI.hud.visible = false; G.s.min = q[0] * 60.0; w.dn.apply(q[0], w.player.global_position); seed(int(OS.get_environment("SPOT")) if OS.has_environment("SPOT") else 4); draw(false)
	for i in 600:
		var p := Vector3(randf_range(-200, 90), 0, randf_range(-110, 150)); p.y = Town.height(p.x, p.z); w.place(p); await get_tree().physics_frame
		if w.camp.no(w.player.global_position) == "": break
	var pp := w.player.global_position; var c := pp - w.player.global_basis.z * 2.3; G.s.tent = [c.x, Town.height(c.x, c.z), c.z, w.player.rotation.y + PI]; w.camp.refresh(); print("LOG tent at ", c)
	var d := Vector3(0, 0, -1).rotated(Vector3.UP, float(G.s.tent[3]) + deg_to_rad(q[3])); w.player.global_position = c + Vector3(-d.z, 0, d.x) * 1.7; w.player.rotation.y = float(G.s.tent[3]) + PI + .6; w.cam_over = [Transform3D(Basis(), c + d * q[1] + Vector3(0, q[2], 0)).looking_at(c + Vector3(0, .65, 0)), 46.0]; w.cam.global_transform = w.cam_over[0]; w.cam.fov = 46.0; w.live = true; w.cam_hard = func(): return w.cam_over
	for i in 30: await get_tree().process_frame
	draw(true)
## The phone he is holding, one after another. KEY: phone number, battery, saver
func s_phones(w: World) -> void:
	await street(w); var q := Array(OS.get_environment("KEY").split(",")).map(func(e): return int(e)); G.s.phone = q[0]; G.s.batt = float(q[1]); G.s.saver = q.size() > 2 and q[2] == 1; Phone.open(w.acts)
	for i in 100: await get_tree().process_frame
## A page of the phone, or the plain menu when it is dead. KEY: phone, battery, which: bills, battery, dead, shop
func s_apps(w: World) -> void:
	await street(w); var q := OS.get_environment("KEY").split(","); G.s.phone = int(q[0]); G.s.batt = float(q[1]); G.s.cash = 420.0; Bills.util().e = 1.4; Bills.flat().owed = 170.0; Bills.flat().weeks = 2
	match q[2]:
		"bills": _tap(w, "BILLS")
		"battery": _tap(w, "BATTERY")
		"home", "GULL LINE", "SHIFTWORK", "FULL TIME", "WALLFLOWER", "APP STORE":
			G.s.apps = ["bus", "shift", "ball", "wall"]; Easel.finish("view", 3, .85, ""); Easel.finish("view", 0, .6, ""); G.s.art[0].ask = 21.0; G.s.min = 960.0; G.s.day = 5
			if q[2] == "home": Phone.open(w.acts)
			else: _tap(w, q[2])
		"dead": Phone.open(w.acts)
		"shop": await w.go_in("phones", w.town.shops.filter(func(e): return e.k == "phones")[0], 0, -1, false, false); w.acts.run("phoneshop", null)
		"camp": await w.go_in("camping", w.town.shops.filter(func(e): return e.k == "camping")[0], 0, -1, false, false); w.acts.run("buy:camping", null)
	for i in 160: await get_tree().process_frame
func _tap(w: World, nm: String) -> void:
	Phone.open(w.acts); for i in 90: await get_tree().process_frame
	var h := Handset.on; for i in h.page.items.size(): if h.page.items[i].t == nm: h._tell(i)

## The changing prompt at home. KEY: sex, what is on, 0 the front door or 1 out of the shower
func s_change(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); await street(w); G.become(int(q[0])); await w.go_home(true); w.player.dress(); Outfit.put(q[1]); for i in 30: await get_tree().process_frame
	if q[2] == "0": Outfit.change(w, "Home", "Shoes off. Do you want to get changed?")
	elif q[2] == "1": Outfit.change(w, "Clean", "Dry, more or less. What are you putting on?")
	for i in 50: await get_tree().process_frame
func s_view(w: World) -> void: # a view with nobody in the way, for painting from. KEY: x,z,yaw,hour,height,pitch
	var q := OS.get_environment("KEY").split_floats(","); w.start(false); w.place(Vector3(q[0], 0, q[1])); G.s.min = q[3] * 60.0; UI.hud.visible = false; w.player.visible = false
	RenderingServer.render_loop_enabled = false # quicker: only the last few frames are drawn, clocked by --fixed-fps
	for i in 50: await get_tree().process_frame
	for c in UI.get_children(): if c is CanvasLayer or c is Control: c.visible = false
	w.player.visible = false; w.cam_over = [Transform3D(Basis.from_euler(Vector3(deg_to_rad(q[5]), deg_to_rad(q[2]), 0)), Vector3(q[0], Hill.at(q[0], q[1]) + q[4], q[1])), 52.0]
	for i in 30: await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 10: await get_tree().process_frame
func s_mishap(w: World) -> void: # KEY: which kind
	w.start(false); var m := Vector3.ZERO; for i: int in w.town.fast: if w.town.nodes[i].x > 900.0: m = w.town.nodes[i]; break
	w.place(m); var i := w.town.nearest_fast(m); w.mishaps.set_out(i, (w.town.nodes[w.town.tadj[i][0]] - w.town.nodes[i]).normalized(), OS.get_environment("KEY")); var M := w.mishaps; w.place(M.at - M.dir * 70.0 + Vector3(M.dir.z, 0, -M.dir.x) * 9.0); w.fill_streets(); UI.hud.visible = false
	for k in 200: await get_tree().process_frame
	w.player.visible = false; w.cam_over = [Transform3D(Basis.looking_at(M.dir * 30.0 + Vector3(-M.dir.z, -5, M.dir.x) * 1.5, Vector3.UP), M.at - M.dir * 32.0 + Vector3(M.dir.z, 0, -M.dir.x) * 7.5 + Vector3.UP * 6.5), 52.0]
	for k in 20: await get_tree().process_frame
func s_easel(w: World) -> void: # KEY: view,n or free,0 or wall,0
	var q := OS.get_environment("KEY").split(","); w.start(false); UI.hud.visible = false; await get_tree().process_frame
	if q[0] == "wall":
		G.s.xp.art = G.xp_for(12); for i in 3: Easel.finish("view", [3, 0, 6][i], .85, "")
		G.s.art[2].ask = 96.0; Easel.gallery(); for i in 40: await get_tree().process_frame
		return
	var e := Easel.new(); e.mode = q[0]; e.nth = int(q[1]); e.set_meta("covers", true); UI._open(e); e.start()
	if q[0] == "free": draw(true)
	if q[0] == "free" and q[1] == "1": e.ink.lim = 400
	for i in 80: await get_tree().process_frame
	if q[0] == "view":
		e.set_process(false); e.bugs = [{p = Vector2(26, 24), v = Vector2(9, 3), w = 0.0}, {p = Vector2(44, 60), v = Vector2(-8, 5), w = 2.0}]; e.dir = Vector2.UP; e.at = Vector2(70, 83); for i in 84: e._tick()
		e.at = Vector2(0, 40); e.dir = Vector2.RIGHT; for i in 24: e._tick()
		e.dir = Vector2.UP; for i in 9: e._tick()
		e.light = 61.0; e.t = 5.0; e.queue_redraw()
	else:
		var r := e._canvas(); var rn := RandomNumberGenerator.new(); rn.seed = 3
		var go := func(c: int, sh: int, tl: int, wd: float, pts: Array) -> void:
			e.col = Color(Easel.PAL[c]); e.shade = sh; e.tool = tl; e.width = wd; e._dab(r.position + (pts[0] as Vector2) * r.size, true)
			for k in range(1, pts.size()):
				for z in 12: e._dab(r.position + (pts[k - 1] as Vector2).lerp(pts[k], (z + 1) / 12.0) * r.size, false)
			e.cur = []; e.ink.flatten(); await get_tree().process_frame; await get_tree().process_frame
		for i in 9: await go.call(11, 2 - i / 4, 1, 64.0, [Vector2(.03, .04 + i * .065), Vector2(.5, .05 + i * .065), Vector2(.97, .03 + i * .065)])
		for i in 4: await go.call(12, -i / 2, 1, 64.0, [Vector2(.02, .62 + i * .06), Vector2(.98, .62 + i * .06)])
		for i in 4: await go.call(8, 1 - i / 2, 1, 64.0, [Vector2(.02, .82 + i * .05), Vector2(.5, .81 + i * .05), Vector2(.98, .83 + i * .05)])
		await go.call(8, 1, 0, 64.0, [Vector2(.78, .2), Vector2(.782, .2)]); await go.call(6, 0, 0, 26.0, [Vector2(.3, .62), Vector2(.36, .66), Vector2(.48, .66), Vector2(.53, .62)]); await go.call(0, 0, 3, 64.0, [Vector2(.41, .6), Vector2(.41, .36)]); await go.call(0, 0, 3, 64.0, [Vector2(.45, .6), Vector2(.43, .4)]); await go.call(3, 0, 0, 9.0, [Vector2(.4, .64), Vector2(.4, .3)])
		for i in 7: await go.call(0, 0, 2, 64.0, [Vector2(.12 + i * .05, .16 + .02 * sin(i)), Vector2(.15 + i * .05, .16)])
		print("LOG marks ", e.ink.n, " strokes held ", e.ink.get_child_count(), " of ", e.strokes.size()); e.t = 9.0
	for i in 12: await get_tree().process_frame

func s_gig(w: World) -> void: # KEY: tune|song|joke , which , seconds in [, street]
	var q := OS.get_environment("KEY").split(","); await street(w); G.s.min = 20.0 * 60.0; UI.hud.visible = false
	if q.size() < 4: await w.go_in("clubhouse", {pos = w.town.places.clubhouse.pos, out = w.town.places.clubhouse.out, name = "x"}, 0, -1, false, false)
	elif q[3] != "street": var pk: String = {pub = "pub", neon = "club"}[q[3]]; G.s.day = 4; G.s.min = (20.0 if q[3] == "pub" else 22.0) * 60.0; await w.go_in(pk, {pos = w.town.places[pk].pos, out = w.town.places[pk].out, name = "x"}, 0, -1, false, false)
	if OS.get_environment("SEX") == "1": G.s.look.sex = 1; w.player.dress()
	var g := Gig.new(); g.w = w; g.act = q[0]; g.where = "club" if q.size() < 4 else q[3]; UI._open(g); g._start(int(q[1])); var end := float(q[2]); var T := 0.0
	while T < end:
		T += 1.0 / 60.0
		if g.act == "tune": for n in g.notes: if n.hit == 0 and g.t > n.a - .01 and randf() < .9: g._tap(n.lane)
		if g.act == "song": g.hold = true; for n in g.notes: if g.t >= n.a - .1 and g.t < n.a + n.l: g.aim = n.m + .5 * sin(T * 4.0)
		if g.act == "joke" and g.phase == "pick" and g.pt > .5 and T < end - 1.2: g._choose(g.opts.find(1)); 
		await get_tree().process_frame
	draw(true); for i in 6: await get_tree().process_frame
func s_van(w: World) -> void: # KEY: which static van. The room inside it
	await street(w); UI.hud.visible = false; G.s.min = 15.0 * 60.0; var b: Dictionary = Seaspray.vans(w)[int(OS.get_environment("KEY"))]; G.s.van = {id = b.id, till = 9999}; await w.go_in("home", {pos = b.door, out = b.out, name = b.addr}, b.tier, b.id if OS.get_environment("KEY") != "0" else -3); w.player.visible = false
	var z := w.inside.size; var c := World.IN + Vector3(z.x * .10, 4.6, z.y * .5 + 3.6); w.live = false; w.cam_over = [Transform3D(Basis(), c).looking_at(World.IN + Vector3(0, .5, -.4)), 52.0]; draw(true)
	for i in 8: w.inside.see(c, World.IN, 1.0); w.cam.global_transform = w.cam_over[0]; w.cam.fov = w.cam_over[1]; await get_tree().process_frame
func s_club(w: World) -> void: # KEY: gig, desk, skills. A menu as it looks on the phone
	G.s.min = 20.0 * 60.0; G.s.cash = 400.0; var k := OS.get_environment("KEY")
	await w.go_in("clubhouse", w.town.places.clubhouse, 0, -1, false, false); (func(): if k == "gig": Gig.night(w) else: Seaspray.desk(w)).call()
	draw(true)
	for i in 40: await get_tree().process_frame
func s_hung(w: World) -> void: # KEY: flat or stall
	G.s.art = []; for i in 8: Easel.finish("view", i, .85, "")
	for i in 900: await get_tree().process_frame # the level messages clear
	G.s.min = 12.0 * 60.0; G.s.cash = 200.0
	if OS.get_environment("KEY") == "stall":
		await street(w); var c: Vector3 = w.town.places.clock.pos; w.place(c + Vector3(4, 0, 2)); w.player.rotation.y = -.6; UI.auto = [0]; UI.auto = [0]; Hung.stall(w); UI.auto = []; for i in int(OS.get_environment("HR") if OS.get_environment("HR") != "" else "700"): await get_tree().process_frame
		draw(true); return
	G.s.furn["-2"] = Plan.home(0, 5).lay if OS.get_environment("KEY") == "x" else Plan.bare(); for i in 5: Easel.mine()[i].hung = "-2"
	await w.go_home(true); UI.hud.visible = false; w.live = false; var z := w.inside.size; var c := World.IN + Vector3(z.x * .06, 2.2, z.y * .5 + .6); w.cam_over = [Transform3D(Basis(), c).looking_at(World.IN + Vector3(0, 1.0, -1.0)), 60.0]; draw(true)
	for i in 8: w.inside.see(c, World.IN + Vector3(0, 0, 1), 1.0); w.cam.global_transform = w.cam_over[0]; w.cam.fov = w.cam_over[1]; await get_tree().process_frame
func s_styles(w: World) -> void: # every townsperson's hairstyle up close. KEY: turn in degrees[,only,these]
	await street(w); UI.hud.visible = false; w.live = false; var K := OS.get_environment("KEY").split(","); var im := []; w.place(Bend.at(Vector3(2.0, 0, 70))); G.s.min = 13 * 60.0
	for q in w.peds: q.visible = false; q.state = "off"
	for i in 24:
		if K.size() > 1 and not str(i) in K.slice(1): continue
		var r := RandomNumberGenerator.new(); r.seed = 40 + i; var l := {}; for go in 90: l = Look.random(r); if l.hair == i and not l.has("hat"): break
		l.hair = i; l.hat = 0; if OS.has_environment("TOP"): l.top = int(OS.get_environment("TOP").split(",")[im.size() % OS.get_environment("TOP").split(",").size()]); l.bag = "" if not OS.has_environment("BAG") else Bags.KINDS[im.size() % 6]; l.sex = im.size() % 2
		var h := Human.make(l, 1); w.add_child(h); h.global_position = Vector3(1.5, Town.height(1.5, 76), 76); h.rotation.y = deg_to_rad(float(K[0])); h.play(OS.get_environment("C") if OS.has_environment("C") else "idle"); w.player.global_position = h.global_position + Vector3(4, 0, 4); Human.spoken = h
		var y := h.global_position.y + (1.45 if not OS.has_environment("TOP") else 1.2) * h.scale.y; w.cam_hard = func(): return [Transform3D(Basis(), Vector3(1.5, y + .02, 74.6)).looking_at(Vector3(1.5, y + .03, 76)), 22.0]
		for k in 50: await get_tree().process_frame; w._camera(.02)
		im.append(await _snap()); h.queue_free()
	_strip(im, 8, "styles" + K[0])

func s_joy(w: World) -> void: # KEY: world | menu | phone | map, with a controller in hand
	await street(w); Gamepad.on = true; var k := OS.get_environment("KEY"); draw(true)
	match k:
		"world": UI.hud.visible = true; w.live = true; for i in 40: await get_tree().process_frame
		"menu": UI.menu("Kitchen", range(6).map(func(i): return {t = ["Fridge", "Hob", "Kettle", "Sink", "Cupboard", "Bin"][i], sub = "Something to do here"}), {}); for i in 70: await get_tree().process_frame
		"phone": G.s.phone = 3; Phone.open(w.acts); for i in 90: await get_tree().process_frame
	Gamepad.on = true; for i in 12: await get_tree().process_frame
func s_pro(w: World) -> void: # a sports career. KEY: room, mates, fans, sheet, offers, terms
	await street(w); var K := OS.get_environment("KEY"); G.s.xp.esports = G.xp_for(22); Rigs.lad("tl").e = 1290.0; Rigs.lad("tl").n = 40; var k := "esp"; G.s.bank = 900.0
	if K != "offers": Pro.sign_(k, 2, "boss" if K == "sheet" else "player"); var m := Pro.me(k); m.fans = 320.0; m.trust = 66.0; m.role = 1; for f in 3: m.sup.append({n = Pro.FANS[f][0], who = Pro.FANS[f][1], mem = [{t = "star", foe = 4}]})
	if K == "room": var t := League.when(k, League.next(k)); G.s.day = t / 1440; G.s.min = t % 1440 - 50.0
	if K == "mates": Pro.me(k).mates[1].mem = [{t = "star", foe = 4, k = 11, d = 2}]
	draw(true); for i in 3: await RenderingServer.frame_post_draw
	match K:
		"room": Pro.open(w, k, true)
		"mates": Pro._mates(k, Pro.me(k)); for i in 6: await get_tree().process_frame
		"fans": Pro._fans(k, Pro.me(k))
		"offers": Pro._look(w, k)
		"sheet": Pro.take_charge(w, k, League.next(k))
	for i in 50: await get_tree().process_frame
func s_righome(w: World) -> void: # the consoles in a flat of his own
	await street(w); w.live = true
	await w.go_in("home", w.town.places.flat, 5, -1, false, false, 9); var I := w.inside; print("LOG ", I.layout.size(), " ", I.plan.rooms.map(func(r): return r.r)); for q in OS.get_environment("KEY").split(";"): var e := q.split(","); I._mesh(I.bits(e[0], Plan.xf(float(e[1]), float(e[2]), float(e[3]))))
	for n in 40: await get_tree().process_frame
func s_rig(w: World) -> void: # a console switched on. KEY: which, page, game[,lots]
	await street(w); var K := OS.get_environment("KEY").split(","); draw(false); G.s.bank = 640.0; var r := Rigs.rec()
	if K.size() > 3: r.games = ["hc", "tc", "bb"]; for g in Rigs.GAME: r.r[g] = {e = 820.0 + (hash(g) % 80) * 9.0, best = 1610.0, w = 31, l = 22, d = 2, run = 3, n = 55, last = [1, 1, 1, -1, 1, 0, -1, -1, 1, 1]}
	if K.size() > 3: r.won = [["tl", 0, 3], ["bb", 1, 5]]; G.s.xp.esports = G.xp_for(24) + 30
	var g := Rigs.new(); g.box = K[0]; g.page = K[1]; g.pick = K[2] if K.size() > 2 else ""; g.intro = 1.1 if K[1] == "intro" else 0.0; Vg.boot(g, {}); draw(true); for i in 14: await get_tree().process_frame
	if K[1] == "intro": g.intro = 1.0; g.set_process(false); g.hud.queue_redraw(); for i in 4: await get_tree().process_frame
func s_vg(w: World) -> void: # a console game. KEY: which, then how far in (secs), then anything it wants (hero, "shop", "aim0")
	await street(w); var K := OS.get_environment("KEY").split(","); draw(false); var g: Vg; var op := {skill = .5}
	match K[0]:
		"tower": g = Towerline.new(); if K[1] != "pick": op.hero = K[2] if K.size() > 2 else "ranger"
		"tc": # tc,pick,page  or  tc,secs,what
			g = TopCorner.new(); if K[1] != "pick": op.home = K[3] if K.size() > 3 else "albion"; op.away = K[4] if K.size() > 4 else "rovers"
		"cc":
			g = CardTable.new(); if K[1] != "pick": op.cls = K[2]
		"bb":
			g = Boostball.new(); if K[1] != "pick": op.size = int(K[2]); op.mode = K[3]
		"hc":
			g = HardContact.new(); if K[1] != "pick": op.mode = K[2]; op.map = K[3]
	Vg.boot(g, op); for i in 3: await get_tree().process_frame
	if K[1] != "pick":
		if K[0] == "tower": g.me.bot = true
		for i in int(float(K[1]) * 30): g.tick(1.0 / 30.0)
		if K.size() > 3 and K[3] == "fight":
			for i in 9000:
				g.tick(1.0 / 30.0); var l: Array = g.foes(g.me.p, 6.0, 0, ["hero"]); if not g.me.dead and l.size() > 0 and g.me.wind > 0.0 and (g.shots.size() > 1 or g.zones_.size() > 0): break
		if K[0] == "tower": g.me.bot = false
		if K.size() > 3 and K[3] == "shop": g.shop = true; g.modal = true
		if K.size() > 3 and K[3] == "tab": g.o.board = true
		if K.size() > 3 and K[3].begins_with("read"): g.held["a" + K[3].substr(4)] = [0, Vector2(100, 100), Vector2(100, 100), g.t - 1.0]
		if K.size() > 3 and K[3].begins_with("aim"): g.held["a" + K[3].substr(3)] = [0, Vector2(100, 100), Vector2(160, 40), g.t]
	if K[0] == "hc" and K[1] == "pick" and K.size() > 2: G.s.hc.lv = 7; G.s.hc.kills = {m4 = 44}; HardContact.kits()[0].fit = {sight = "dot", mag = "big", grip = "stub"}; g.page = "gun"; g._slot(K[2])
	if K[0] == "tower" and K[1] == "pick" and K.size() > 2: g.sel = K[2]; g._show()
	if K[0] == "hc" and K[1] != "pick": # wait for something to be going on in front of you. a: down the sights
		g.me.bot = true
		for i in 4000:
			g.tick(1.0 / 30.0); var e = g._over(g.me, 3.0); if g.me.dead <= 0.0 and e != null and e.p.distance_to(g.me.p) < 15.0 and e.p.distance_to(g.me.p) > 5.0 and g.clock > float(K[1]): break
		g.me.bot = false; g.made.fl = .5; if K.size() > 4: g.equip(0) if K[4] == "a" else null; g.pull_gun = 0.0; g.aiming = K[4] == "a"
		for i in 12: g.tick(1.0 / 60.0)
		if K.size() > 4 and K[4] == "end": g._whistle()
		if K.size() > 4 and K[4] == "top": g.set_process(false); g.hud.visible = false; g.env.fog_enabled = false; g.cam.fov = 50; g.cam.transform = Transform3D(Basis(), Vector3(0, 44, 26)).looking_at(Vector3(0, 0, 2)); g.vm.visible = false; g.sun.directional_shadow_max_distance = 90
	if K[0] == "tc":
		if K[1] == "pick":
			g.page = K[2]; if K[2] == "season": g._season_new(); g.mine = "albion"; g.mode = "season"; for i in 7: g.foe = (g.fixtures(CardTable.rec() if false else TopCorner.rec().season, i).filter(func(f): return "albion" in f)[0] as Array).filter(func(z): return z != "albion")[0]; g._season_done(randi() % 4, randi() % 3)
			if K[2] == "cup": g._cup_new(); TopCorner.rec().cup.log.append(["x", 2, 1, 0]); TopCorner.rec().cup.r = 1
		else: # what: any side goal pens cor end
			g.set_process(false); g.st.bodies = true; var P: Pitch = g.g; var W: String = K[2]; var sec := float(K[1]); P.human = 0 if W != "goal" else -1
			for i in 60 * 700:
				P.human = -1; g.tick(1.0 / 60.0); P.human = 0; if W == "any" and g.t < 0: break
				if i > sec * 60 and (W == "any" and P.phase == "play" and P.own and P.own.side == 0 and P.up(0, P.bp) > .6 or W == "def" and P.phase == "play" and P.own and P.own.side == 1 and P.up(0, P.bp) < .42 or W == "goal" and P.phase == "goal" and g.goal_t > 2.2 or W == "rep" and g.st.play > 0 and g.replay < 5.9 or W == "cor" and P.phase == "set" and P.dead.k == "cor" and P.dead.get("ready", false) and P.dead.s == 0 or W == "end" and g.phase == "end" and g.end_t > 1.0 or W == "save" and P.all.any(func(z): return z.st == "dive" and z.act.begins_with("f_dive") and z.stt < .85 and z.stt > .6)): break
			P._pick() if P.own == null else null; P.me = P.own if P.own and P.own.side == 0 else P.me; g.tick(1.0 / 60.0); if W == "any": g.hold["s"] = g.t - .5
			g.hud.queue_redraw(); for i in 3: await get_tree().process_frame
	if K[0] == "cc": # KEY cc,turns,class,what
		if K[1] == "pick":
			if K[2] == "tin": g._open(); for i in 4: g._turnover(i)
			elif K[2] == "pot": g._pot()
			else: g.page = K[2]
			for i in 40: g.tick(1.0 / 30.0)
		elif K[1] != "0":
			g._begin(); g.o.auto = true
			for i in 20000:
				g.tick(1.0 / 30.0); if g.s.no >= int(K[1]) and g.s.turn == 0 and g.pre.is_empty() and g.wait_ <= 0.0: break
			g.o.erase("auto"); if K.size() > 3 and K[3] == "card": for i in g.s.p[0].hand.size(): if g.s.can_play(i): g.sel = {k = "hand", i = i}
			if K.size() > 3 and K[3] == "hit": for i in g.s.p[0].board.size(): if g.s.can_hit(i): g.sel = {k = "min", i = i}; g.drag = true; g.dp = g._at(1, -1)
			if K.size() > 3 and K[3] == "end": g.s.over = 0; g._whistle(); g.end_t = 2.0
	if K[0] == "bb" and K[1] == "pick" and K.size() > 2: g.page = "car"
	if K[0] == "bb" and K[1] != "pick":
		g.me.bot = true
		for i in 9000:
			g.tick(1.0 / 60.0); if g.clock > float(K[1]) and g.phase == "play" and (g.bp.distance_to(g.me.p) < 6.0 if K.size() < 5 else (g.bp.y > 4.0 and g.bp.distance_to(g.me.p) < 12.0 if K[4] == "air" else true)): break
		g.me.bot = false; if K.size() > 4 and K[4] == "end": g.left = 0.0; g.side = [3, 2]; g._whistle(); g.end_t = 2.0
		if K.size() > 4 and K[4] == "top": g.set_process(false); g.cam.fov = 50; g.cam.transform = Transform3D(Basis(), Vector3(48, 40, 30)).looking_at(Vector3(0, 0, 2))
	if OS.has_environment("NOHUD"): g.hud.visible = false; if K[0] == "hc" and g.vm: g.vm.visible = true
	draw(true); for i in 14: await get_tree().process_frame
	if K[0] == "tower" and K.size() > 4: for i in int(K[4]): await get_tree().process_frame
	if K.size() > 4 and K[4] == "dead": g.me.dead = 2.6; g.die_by = "Marigold"; for i in 3: await get_tree().process_frame
func s_rec(w: World) -> void: # real football. KEY: room | <secs>,<any|have|def|goal|end|stand>[,us,foe,hour]
	var k := (OS.get_environment("KEY") if OS.get_environment("KEY") != "" else "4,any").split(","); G.s.min = 60.0 * (float(k[4]) if k.size() > 4 else 15.0); G.s.needs.energy = 90.0; G.s.xp.football = G.xp_for(20)
	w.start(false); w.place(Grounds.C + Vector3(14, .1, -26)); await get_tree().create_timer(.5).timeout
	if k[0] == "room" or k[0] == "menu":
		await w.go_in("rec", w.town.places.rec, 0, -1, false, false); await get_tree().create_timer(.8).timeout; if k[0] == "menu": Gameday.room(w); await get_tree().create_timer(.8).timeout
		return
	var mt := Pro.people("foot", 0, 6); Gameday.play(w, {foe = int(k[3]) if k.size() > 3 else 3, us = int(k[2]) if k.size() > 2 else 0, skill = .45, ours = .5, mates = mt, gate = 70, bodies = true}); while Vg.on == null or Vg.on.g == null: await get_tree().process_frame
	var gd: Gameday = Vg.on; var t := 0.0; var want := k[1] if k.size() > 1 else "any"; if want == "stand": gd.wide = true
	while t < 260.0:
		if gd._has() == 2: gd.stick = Vector2(.2, -.9)
		else: gd.stick = Vector2.ZERO; gd.hold.back = 1.0
		gd.tick(1.0 / 30.0); t += 1.0 / 30.0
		if t > float(k[0]) and (want in ["any", "stand"] or (want == "have" and gd.g.own == gd.g.me and gd.g.me.v.length() > 3.0) or (want == "def" and gd._has() == 0 and gd.g.own) or (want == "goal" and gd.g.phase == "goal") or gd.phase == "end"): break
	if want == "goal": for i in 40: gd.tick(1.0 / 30.0)
	if gd.phase == "end": for i in 40: gd.tick(1.0 / 30.0)
	gd.stick = Vector2.ZERO; await get_tree().create_timer(.25).timeout

func s_cri(w: World) -> void: # cricket. KEY: menu | room | <bat|bowl|match>,<moment>[,hour]  moments: wait run fly play dead end, with .1 to .9 of a second into it after a colon
	var k := (OS.get_environment("KEY") if OS.get_environment("KEY") != "" else "bat,fly").split(","); G.s.min = 60.0 * (float(k[2]) if k.size() > 2 else 15.0); G.s.needs.energy = 90.0; G.s.xp.cricket = G.xp_for(20)
	w.start(false); w.place(Grounds.OV + Vector3(-43, .1, 0)); w.player.rotation.y = PI * .5; w.cam_yaw = PI * .5; await get_tree().create_timer(.5).timeout
	if k[0] == "out": return
	if k[0] in ["room", "menu"]:
		await w.go_in("hope", w.town.places.hope, 0, -1, false, false); await get_tree().create_timer(.8).timeout; if k[0] == "menu": Wicket.room(w); await get_tree().create_timer(.8).timeout
		return
	Wicket.play(w, {foe = 3, us = 0, skill = .45, ours = .5, gate = 60, bodies = true, auto = true, shaky = .02, mode = k[0], balls = 40}); while Vg.on == null or not (Vg.on is Wicket) or Vg.on.ump == null: await get_tree().process_frame
	var g: Wicket = Vg.on; var q := (k[1] as String).split(":"); var at_ := float(q[1]) if q.size() > 1 else .2; var t := 0.0; var nth := int(k[3]) if k.size() > 3 else 1; var was := ""; var seen_ := 0
	while t < 400.0:
		if g.st != was: was = g.st; seen_ += int(was == q[0] or was + "!" == q[0] and g.plan.has("bd"))
		var into: float = g.pt if g.st == "play" else (g.ft if g.st == "fly" else (g.end_t if g.st == "end" else (g.stt if g.st != "dead" else 9.0))); if (g.st == q[0] or (q[0] == "play!" and g.st == "play" and g.plan.has("bd"))) and seen_ >= nth and into >= at_: break
		g.tick(1.0 / 60.0); t += 1.0 / 60.0; if int(t * 60) % 3 == 0: await get_tree().process_frame
	g.set_process(false); g.shake = 0; await get_tree().create_timer(.25).timeout

func s_rug(w: World) -> void: # rugby. KEY: out | menu | <mode>,<how many seconds into it>[,hour,which time]  modes: have def att ruck try conv kick end
	var k := (OS.get_environment("KEY") if OS.get_environment("KEY") != "" else "have,.5").split(","); G.s.min = 60.0 * (float(k[2]) if k.size() > 2 else 14.0); G.s.needs.energy = 90.0; G.s.xp.rugby = G.xp_for(20)
	w.start(false); w.place(Grounds.RG + Vector3(4, .1, -28)); w.player.rotation.y = PI; w.cam_yaw = PI; await get_tree().create_timer(.5).timeout
	if k[0] == "out": return
	if k[0] == "menu": await w.go_in("hope", w.town.places.hope, 0, -1, false, false); await get_tree().create_timer(.8).timeout; Rugger.club(w); await get_tree().create_timer(.8).timeout; return
	Rugger.play(w, {foe = int(k[4]) if k.size() > 4 else 3, us = 0, skill = .45, ours = .5, gate = 50, bodies = true}); while Vg.on == null or not (Vg.on is Rugger) or Vg.on.ref_ == null or Vg.on.ref_.h == null: await get_tree().process_frame
	var g: Rugger = Vg.on; g.set_process(false); var t := 0.0; var into := 0.0; var need := float(k[1]) if k.size() > 1 else .3; if k[0] == "conv": g.last_side = 0; g.try_x = 9.0; g._conversion(); if need > .9: g._boot()
	var P := load("res://tests/play.gd").new() as Node; var c := 0; var sc := 0
	while t < 500.0:
		c += 1; if not (k[0] == "conv" and g.ph == "conv" and need < 50.0): P._rugthumb(g, c)
		g.tick(1.0 / 60.0); t += 1.0 / 60.0; var on: bool = {"have": g.own == g.me and g.ph == "play", "def": g.own != null and g.own.s == 1 and g.ph == "play", "att": g.own != null and g.own.s == 0 and g.own != g.me, "ruck": g.ph == "ruck", "try": g.ph == "try", "conv": g.ph == "conv" and g.conv.s == 0, "kick": g.ph == "air" and g.fly.get("k", "") == "kick", "end": g.ph == "end"}.get(k[0], true)
		into = into + 1.0 / 60.0 if on else 0.0; if into >= need: break
		if c % 3 == 0: await get_tree().process_frame
	P.free(); g.shake = 0; await get_tree().create_timer(.15).timeout; g.tick(.0001); await get_tree().process_frame; g.tick(.0001); g.hud.queue_redraw(); await get_tree().process_frame
func s_golf(w: World) -> void: # golf. KEY: out | room | menu | <hole>,<moment>[:secs][,hour][,mode]   moments: intro foe aim pow fly green putt holed end. "far" pins it from the fairway
	var k := (OS.get_environment("KEY") if OS.get_environment("KEY") != "" else "0,aim").split(","); G.s.min = 60.0 * (float(k[2]) if k.size() > 2 and k[2] != "" else 11.0); G.s.needs.energy = 90.0; G.s.xp.golf = G.xp_for(20); G.earn(200.0)
	w.start(false); w.place(Bend.at(Vector3(188, .1, -345))); w.player.rotation.y = 0.0; w.cam_yaw = 0.0; await get_tree().create_timer(.5).timeout
	if k[0] == "out": return
	if k[0] in ["room", "menu"]:
		await w.go_in("links", w.town.places.links, 0, -1, false, false); await get_tree().create_timer(.8).timeout; if k[0] == "menu": Golf.room(w); await get_tree().create_timer(.8).timeout
		return
	var hn := int(k[0]); Golf.play(w, {mode = k[3] if k.size() > 3 else "match", holes = [hn] if k[1] != "end" else [0, 1, 2, 3, 4, 5], us = 0, foe = 1, skill = .5, bodies = true, mates = [{n = "A B", sk = .5}, {n = "C D", sk = .5}]}); while Vg.on == null or not (Vg.on is Golf) or Vg.on.ph == "": await get_tree().process_frame
	var g: Golf = Vg.on; g.set_process(false); var want := k[1].get_slice(":", 0); var secs := float(k[1].get_slice(":", 1)) if ":" in k[1] else .4; var t := 0.0; var into := 0.0; var c := 0
	if want == "green" or want == "putt" or want == "holed": g.ph = "aim"; g.bp = g.pin + Vector3(-4.5, 0, 2.6); g.bp.y = Links.up(g.bp) + .036; g.lie = "green"; g.str_ = 2; g._again()
	while t < 400.0:
		c += 1; var d := 1.0 / 60.0
		if want in ["fly", "end", "putt", "holed", "rest"] and g.ph == "aim" and g.pt > .3: if want == "holed": g.bp = g.pin + Vector3(-1.2, 0, .6); g.bp.y = Links.up(g.bp) + .036; g._pick(); g._stand()
		if want in ["fly", "end", "putt", "holed", "rest"] and g.ph == "aim" and g.pt > .3: g._bot()
		if want == "pow" and g.ph == "aim" and g.pt > .3: g._tap()
		if want == "end" and g.ph in ["intro", "foe", "rest", "holed", "lost"]: g.tapped(Vector2.ZERO)
		g.tick(d); t += d; into = into + d if g.ph == {green = "aim", putt = "fly"}.get(want, want) else 0.0; if into >= secs: break
		if c % 3 == 0: await get_tree().process_frame
	await get_tree().create_timer(.15).timeout; g.tick(.0001); await get_tree().process_frame; g.tick(.0001); g.hud.queue_redraw(); await get_tree().process_frame
func s_toasts(w: World) -> void: # messages over the street: a short one, a long one
	w.start(false); await get_tree().create_timer(.6).timeout; UI.toast("In the bag for home", UI.TEAL); UI.news("Heard in passing: Dean Stone's outside the gym, trying to give somebody eighty pounds, and nobody will take it off him.", Color("e0a94a")); await get_tree().create_timer(.6).timeout
func s_perks(w: World) -> void: # the ability tree. KEY: skill,level,tab,path,which,"had"
	await street(w); var k := OS.get_environment("KEY").split(",")
	for q in DB.SKILLS: G.s.xp[q] = G.xp_for(3 + absi(hash(q)) % 22)
	G.s.perks = []
	if k[0] != "": G.s.xp[k[0]] = G.xp_for(int(k[1]))
	if k.size() > 5: Perk.take(k[0], 0, 1); Perk.take(k[0], 1, 1)
	var s := SkillSheet.new(); s.set_meta("covers", true); UI._open(s); if k[0] != "": s.show_(k[0])
	s.tab = int(k[2]); if k.size() > 4 and k[3] != "": s.pick = [int(k[3]), int(k[4])]
	await get_tree().create_timer(1.6).timeout
func s_career(w: World) -> void: # KEY: ladder|jobs|ask|side|wear|trouble,job,rank
	await street(w); var k := OS.get_environment("KEY").split(","); G.s.job = {id = k[1], rank = int(k[2]), perf = 82.0, worked = -1, missed = 0, n = 2}; G.s.xp[DB.CAREERS[k[1]].skill] = G.xp_for(35); G.s.min = 610.0
	match k[0]:
		"ladder": Career.ladder()
		"jobs": w.acts.jobs()
		"ask": Career.interview(); await get_tree().create_timer(1.5).timeout; UI.auto = [0]
		"side": Career.choose()
		"wear": Outfit.put("work"); await w.go_in(DB.CAREERS[k[1]].place, w.town.places[DB.CAREERS[k[1]].place]); var p: Dictionary = w.inside.pts.filter(func(q): return q.act == "work:" + k[1])[0]; w.player.global_position = w.inside.global_position + p.pos if w.inside.global_position.distance_to(w.player.global_position) < 40.0 else w.player.global_position
	await get_tree().create_timer(2.5).timeout
func s_backroom(w: World) -> void: # KEY: place,out|in|open|menu|night|cams
	await street(w); var k := OS.get_environment("KEY").split(","); w.live = true; G.s.min = 780.0 if k[1] != "night" else 1410.0; var pl: Dictionary = w.town.places[k[0]] if w.town.places.has(k[0]) else w.town.shops.filter(func(q): return q.k == k[0])[0]
	await w.go_in(k[0], pl, 0, -1, k[1] == "night"); var B: Backroom = w.inside.back; if B == null: return
	if k[1] == "night": w.burgle = {t = 50.0, max = 62.0, tier = 2, got = 0, alarm = true, id = -1, why = "alarm"}
	if k[1] == "cams": w.player.global_position = World.IN + Vector3(B.cam_at().x, 0, B.cam_at().z); w.player.rotation.y = 0.0; w.cam_yaw = 0.0; await get_tree().create_timer(2.5).timeout; return
	w.player.global_position = World.IN + (B.pt_out.pos + Vector3(0, 0, .3) if k[1] in ["out", "menu", "open"] else Vector3(B.r.get_center().x, 0, B.r.get_center().y + .3)); w.player.rotation.y = 0.0; w.cam_yaw = 0.0
	if k[1] in ["open"]: B.swing(true)
	if k[1] == "menu": B._menu(w.inside.people[0])
	await get_tree().create_timer(2.5).timeout
func s_rack(w: World) -> void: # KEY: place,at|shelf|till|walk
	await street(w); var k := OS.get_environment("KEY").split(","); w.live = true; G.s.min = 780.0; var pl: Dictionary = w.town.places[k[0]] if w.town.places.has(k[0]) else w.town.shops.filter(func(q): return q.k == k[0])[0]
	await w.go_in(k[0], pl, 0, -1); var l: Array = w.inside.pts.filter(func(p): return str(p.act).begins_with("rack:")); if l.is_empty(): return
	w.player.global_position = World.IN + (l[0].pos if k[1] != "walk" else Vector3(0, 0, w.inside.size.y * .5 - 1.6)); w.player.rotation.y = 0.0 if k[1] != "walk" else 2.4; w.cam_yaw = 0.0; var tr: Trading = w.acts.trade
	if k[1] != "at": var i := 0; for r in tr.rows(k[0]).slice(0, 4): tr.picked["g:" + str(r.t)] = r; tr.basket["g:" + str(r.t)] = 1 + i % 2; i += 1
	if k[1] == "shelf": tr.rack(str(l[0].act).substr(5))
	if k[1] == "till": tr.till()
	await get_tree().create_timer(2.5).timeout

## The Sunday car boot. KEY: lane | table | buy | sell | rain
func s_boot(w: World) -> void:
	var k := OS.get_environment("KEY"); await street(w); w.weather_t = 9999.0; w.dn.rainy = 0.0; w.dn.wet = 0.0; G.s.day = 6; G.s.min = 10 * 60.0; w.place(Bend.at(Vector3(-61, 0, 30))); w.player.rotation.y = 0.0; w.cam_yaw = 0.0
	var t := 0.0; while t < 6.0: t += w.get_process_delta_time(); await get_tree().process_frame
	var B := w.boot; var S: Dictionary = B.stalls[1]; var X: Transform3D = S.xf
	if k == "table": var a := X * Vector3(.2, 0, .95); w.place(Vector3(a.x, Town.height(a.x, a.z), a.z)); w.player.rotation.y = atan2(X.basis.z.x, X.basis.z.z); w.cam_over = [Transform3D(Basis(), X * Vector3(.9, 1.65, 2.1)).looking_at(X * Vector3(0, .9, 0)), 50.0]
	if k == "buy": w.place(X * Vector3(0, 0, .95)); draw(true); for i in 3: await RenderingServer.frame_post_draw
	if k == "buy": B.buy(1)
	if k == "sell": G.s.flips = [["Brass table lamp", 20.0], ["Vase, slightly loud", 12.0]]; G.s.gifts = {gull_toy = 2, bear_toy = 1}; G.s.loot = {"drill": 1, "laptop": 1}; G.s.cash = 50.0; var n := Node3D.new(); B.add_child(n); n.global_transform = B.yours.xf; n.add_child(Carboot.table(Color("2f5f7a"))); B.put(n, Carboot.mine().slice(0, 6)); X = B.yours.xf; var a := X * Vector3(0, 0, -.72); w.place(Vector3(a.x, Town.height(a.x, a.z), a.z)); w.player.rotation.y = atan2(-X.basis.z.x, -X.basis.z.z); w.cam_over = [Transform3D(Basis(), X * Vector3(1.25, 1.75, 3.3)).looking_at(X * Vector3(0, .98, -.1)), 46.0]
	if k == "menu": G.s.flips = [["Brass table lamp", 20.0], ["Vase, slightly loud", 12.0]]; G.s.gifts = {gull_toy = 2, bear_toy = 1}; G.s.loot = {"drill": 1, "laptop": 1}; B.sell()
	if k == "aisle": w.place(Vector3(-61, 0, B.stalls[2].xf.origin.z + 5.5)); w.cam_yaw = 0.0
	t = 0.0; while t < (9.0 if k == "buy" else 3.0): t += w.get_process_delta_time(); await get_tree().process_frame

## The greyhounds. KEY: form | pick | in | <seconds into the race> | done
func s_dogrun(w: World) -> void:
	G.s.dirty = 80.0
	var k := OS.get_environment("KEY"); await street(w); draw(true); for i in 3: await RenderingServer.frame_post_draw
	G.s.cash = 64.0; Booth.play("dogs", w); await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame
	var b: Dogs = null; while b == null: await get_tree().process_frame; for c in UI.menus.get_children(): if c is Dogs: b = c
	while not b.is_node_ready() or b.bt.size() < 6: await get_tree().process_frame
	b.set_process(false); b.R.seed = 4; for i in 70: b._process(.034)
	if k == "form": return
	b.pick = 2; b._words(); for i in 60: b._process(.034)
	if k == "pick": return
	b._off(); for i in 45: b._process(.034)
	if k == "in": return
	while b.phase == "in": b._process(.034)
	if k == "done": while b.phase != "done": b._process(.034)
	var n := int(float(k) / .034) if k != "done" else 50
	for i in n: b._process(.034)

## Working out. KEY: kind,seconds in[,done]
func s_gym(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); await street(w); draw(true); for i in 3: await RenderingServer.frame_post_draw
	var b := Gym.new(); b.kind = q[0]; b.w = w; b.free = true; UI._open(b); b.setup(); b.set_process(false); b.R.seed = 5
	for i in 30: b._process(.033); await get_tree().process_frame
	if float(q[1]) <= 0.0: return
	b._go(); var nxt := 0.0
	while b.on and (b.T < float(q[1]) or q.size() > 2):
		if q[0] == "bag": for n in b.notes: if n.hit == 0 and b.T > n.t - .03: b._strike("S" if n.k == "S" else "tap", b.at(b.spot_(n.k))); break
		if q[0] == "bar": b.on_side = {}; if b.way_up: for s in 2: if b.hh[s] <= b.hh[1 - s] + .1: b.on_side[s] = s
		if q[0] == "run" and b.T > nxt: nxt = b.T + .19; b._stamp(b.foot)
		b._process(.033); await get_tree().process_frame
	if q.size() > 2: for i in 30: b._process(.033); await get_tree().process_frame
func s_famous(w: World) -> void:
	await street(w); G.s.min = 13.0 * 60.0; UI.hud.visible = false; Gig.state().fame = 50.0; if OS.get_environment("SEX") == "1": G.s.look.sex = 1; w.player.dress()
	var q: Ped = null; var n := 0
	for z in w.peds: if z.state == "walk" and not z.cop and z != w.dazza: q = z; n += 1; if n > int(OS.get_environment("KEY")): break
	UI.auto = []; w.live = true; w.acts.run("selfie", q); await get_tree().create_timer(.85).timeout; draw(true)
func s_tapped(w: World) -> void: ## KEY: place. Something across the room has just been tapped
	await street(w); G.s.min = 13.0 * 60.0; var k := OS.get_environment("KEY"); await w.go_in(k, w.town.places[k], 0, -1, false, false); await wait_(.8)
	w.player.set_process_mode(Node.PROCESS_MODE_INHERIT); w.live = true; var b: Dictionary = {}; var bd := 0.0
	for q in w.inside.pts:
		var d: float = (q.pos + World.IN).distance_to(w.player.global_position); if d > bd and d < 7.0 and q.get("room", 0) != 1: bd = d; b = q
	for x in 12:
		for y in 8:
			if not w.aim.going.is_empty(): break
			var p := Vector2(w.get_viewport().get_visible_rect().size) * Vector2((x + .5) / 12.0, (7.5 - y) / 9.0); var u: Dictionary = w.aim.under(p); if not u.is_empty() and u.pt == b: w.aim._thing(p)
	await wait_(.5); draw(true); await wait_(.1)
func wait_(t: float) -> void: await get_tree().create_timer(t).timeout
func s_help(w: World) -> void: ## KEY: list, sell, map, street
	var k := OS.get_environment("KEY"); await street(w); G.s.min = 19.0 * 60.0; G.s.loot = {phone = 1, telly = 2}; UI.auto = []
	if k == "list": Guide.open(w)
	elif k == "sell": Guide.sell(w)
	elif k == "map": MapView.open(w)
	else: Guide._t = 0.0; w.live = true; G.s.flags.erase("told"); await get_tree().create_timer(2.0).timeout
	for i in 40: await get_tree().process_frame
	draw(true)

func s_land(w: World) -> void: # out in the county. KEY: x,z,height,way(deg),dip(deg),hour,lens
	await street(w); w.live = true; var K := OS.get_environment("KEY").split_floats(","); var c := Vector3(K[0], Town.height(K[0], K[1]), K[1]); w.place(c); w.town.land.now(c, 330.0); w.town.land.now(c - Vector3(sin(deg_to_rad(K[3])), 0, cos(deg_to_rad(K[3]))) * 150.0, 330.0); w.player.visible = false; UI.hud.visible = false
	if K.size() > 5: G.s.min = K[5] * 60.0; w.refresh()
	c.y += K[2]; var d := Vector3(0, -sin(deg_to_rad(K[4])), -cos(deg_to_rad(K[4]))).rotated(Vector3.UP, deg_to_rad(K[3])); w.cam_over = [Transform3D(Basis(), c).looking_at(c + d, Vector3.UP), K[6] if K.size() > 6 else 58.0]; for i in 40: await get_tree().process_frame
	w.process_mode = Node.PROCESS_MODE_DISABLED; UI.hud.visible = false; UI.menus.visible = false
	for q in UI.get_children(): if "visible" in q: q.visible = false
func s_over(w: World) -> void: # KEY: x,z,height,tilt(deg from straight down),yaw(deg),metres across
	await street(w); w.live = true; var K := OS.get_environment("KEY").split(","); if K[0].begins_with("c"): var q: Vector3 = Closes.lanes[int(K[0].substr(1))].l[int(K[1])]; K[0] = str(q.x); K[1] = str(q.z)
	var c := Bend.at(Vector3(float(K[0]), 0, float(K[1]))); c.y = Town.height(c.x, c.z); var tl := deg_to_rad(float(K[3]) if K.size() > 3 else 0.0); var yw := deg_to_rad(float(K[4]) if K.size() > 4 else 0.0)
	w.town.backs.now(c, float(K[5]) if K.size() > 5 else 200.0); UI.hud.visible = false; w.player.visible = false; var d := Vector3(0, cos(tl), sin(tl)).rotated(Vector3.UP, yw); var e := c + d * float(K[2]); w.cam_over = [Transform3D(Basis(), e).looking_at(c, Vector3.FORWARD.rotated(Vector3.UP, yw)), 40.0]; for i in 45: await get_tree().process_frame
	w.process_mode = Node.PROCESS_MODE_DISABLED; UI.menus.visible = false; UI.hud.visible = false; w.dn.env.fog_enabled = false

func s_eye(w: World) -> void: # KEY: paper x,z,yaw(deg),height: stood in the street, looking along it
	await street(w); var K := OS.get_environment("KEY").split(","); if K[0].begins_with("c"): var q: Vector3 = Closes.lanes[int(K[0].substr(1))].l[int(K[1])]; K[0] = str(q.x); K[1] = str(q.z)
	var c := Bend.at(Vector3(float(K[0]), 0, float(K[1]))); var y := deg_to_rad(float(K[2])); c.y = Town.height(c.x, c.z) + (float(K[3]) if K.size() > 3 else 1.7)
	w.town.backs.now(c, 90.0); UI.hud.visible = false; w.player.global_position = Vector3(c.x, Town.height(c.x, c.z), c.z); w.player.visible = false; var d := Vector3(-sin(y), -.05, -cos(y)); w.cam_over = [Transform3D(Basis(), c).looking_at(c + d, Vector3.UP), 58.0]; for i in 40: await get_tree().process_frame
func s_cmap(w: World) -> void: ## the county on the maps. KEY: x,z,zoom (nothing: the corner map while walking about),brick
	var q := OS.get_environment("KEY").split(","); await street(w); UI.auto = []; var p := Vector3(float(q[0]), 0, float(q[1])); p.y = Town.height(p.x, p.z)
	for i in 60: TownMap.mark(Vector3(-330, 0, -800).lerp(Vector3(2100, 0, -1500), i / 59.0), 260.0)
	G.s.ride_left = {k = "wreck", x = p.x + 30.0, z = p.z + 20.0}; G.s.phone = 0 if q.size() > 3 else 2; w.place(p); await wait_(3.0)
	G.s.flags.wp = [p.x - 60.0, p.z - 70.0]
	if float(q[2]) > 0.0:
		var m := MapView.new(); m.w = w; m.set_meta("covers", true); UI._open(m); m.kw[0] = float(q[2]); m.k[0] = float(q[2]); await wait_(1.8)
	else: w.live = true; UI.pad.set("map_t", 99.0); await wait_(2.0)
	draw(true)
func s_stay(w: World) -> void: ## KEY: door,n | room,n | app
	var q := OS.get_environment("KEY").split(","); await street(w); UI.auto = []; G.s.bank = 5000.0; G.s.phone = 2; Stays.setup(w)
	if q[0] == "app": Stays.open.call_deferred(w); await wait_(1.5); draw(true); return
	var P: Dictionary = w.town.places["stay" + q[1]]; var b: Dictionary = w.town.buildings[int(P.b)]
	if q[0] == "door": w.live = true; w.place(P.pos + P.out * 2.2); w.cam_yaw = atan2(P.out.x, P.out.z); w.player.rotation.y = w.cam_yaw; await wait_(4.0); draw(true); return
	G.s.stay = {x = b.pos.x, z = b.pos.z, nm = P.name, kind = "hotel" if Stays.HOTEL.has(P.name) else "bnb", till = int(G.s.day) + 1, ate = -1}; w.live = true; await Stays.enter(w, b); await wait_(1.5); draw(true)

## Somebody's front door from the pavement. KEY: address,dist,side,hour
func s_sill(w: World) -> void:
	await street(w); UI.hud.visible = false; var q := OS.get_environment("KEY").split(","); G.s.min = float(q[3]) * 60.0; var b: Dictionary
	for c in w.town.buildings: if c.addr.begins_with(q[0]): b = c; break
	var o: Vector3 = b.out; var e: Vector3 = b.door + o * float(q[1]) + o.cross(Vector3.UP) * float(q[2]); e.y = Town.height(e.x, e.z); w.place(e); w.player.visible = false; w.cam_over = [Transform3D(Basis(), e + Vector3(0, 1.7, 0)).looking_at(b.door + Vector3(0, 1.0, 0)), 60.0]; w.cam.global_transform = w.cam_over[0]
	for i in 40: await get_tree().process_frame

## The whole business of a bed, filmed from the side. KEY: item,part (in / rest / up),frames,seconds,camera (side / foot / game),sex
func s_bedfilm(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); var it: String = q[0]; if q.size() > 5 and q[5] == "1": G.become(1); w.player.dress()
	var lay := []; w.start(false); w.place(w.town.places.flat.pos); G.s.min = 13.0 * 60.0; UI.hud.visible = false; await w.go_in("home", w.town.places.flat, 0, -2, false, false)
	for e in G.s.furn["-2"]: if e[0].begins_with("bed"): e[0] = it
	await w.rebuild_home(); var b := []; for e in w.inside.layout: if e[0] == it: b = e
	var x := Plan.xf(b[1], b[2], b[3]); var c := World.IN + x.origin; var sd := 1.0 if w.inside.plan.can_stand(Settle._flat(x * Vector3(float(Plan.bb(it)[1]) + .32, 0, .1))) else -1.0
	var eye: Vector3 = {side = Vector3(sd * 2.7, 1.5, -.9), foot = Vector3(sd * 1.0, 1.55, -2.6), top = Vector3(sd * .5, 3.0, .0), near = Vector3(sd * 1.15, 1.45, -.15), feet = Vector3(sd * 1.5, .75, -.2)}.get(q[4], Vector3.ZERO); var free := []
	if eye != Vector3.ZERO: w.cam_over = [Transform3D(Basis(), World.IN + x * eye).looking_at(World.IN + x * (Vector3(sd * .10, .62, .45) if q[4] == "near" else (Vector3(sd * .75, .25, .10) if q[4] == "feet" else Vector3(sd * .25, .50, .05))), Vector3.UP if q[4] != "top" else x.basis.z), 46.0]
	w.player.global_position = World.IN + x * Vector3(sd * (float(Plan.bb(it)[1]) + .5), 0, -.2); for i in 20: await get_tree().process_frame
	var go := func() -> void: await Settle.to(w, it, {pos = x.origin}, "")
	var n := int(q[2]); var T := float(q[3]); var im := []
	if q[1] != "in": await go.call()
	match q[1]:
		"in": go.call()
		"up": Settle.up(w)
		"phone": w.player.h.play(Settle.phone())
	for i in n:
		var t0 := i * T / n; if i > 0: draw(false); for f in maxi(1, int(T / n * 60.0) - 3): await get_tree().process_frame
		if i == 0 or true: draw(true); for f in 3: await get_tree().process_frame; await RenderingServer.frame_post_draw
		im.append(get_viewport().get_texture().get_image()); print("LOG f ", i, " ", snappedf(t0, .01), " ", w.player.h.cur, " ", (x.affine_inverse() * (w.player.global_position - World.IN)).snappedf(.01))
	var cw: int = im[0].get_width() / 2; var ch: int = im[0].get_height() / 2; var cols := 4; var sheet := Image.create_empty(cw * cols, ch * ceili(n / float(cols)), false, Image.FORMAT_RGB8)
	for i in n: im[i].convert(Image.FORMAT_RGB8); im[i].resize(cw, ch, Image.INTERPOLATE_LANCZOS); sheet.blit_rect(im[i], Rect2i(0, 0, cw, ch), Vector2i(i % cols * cw, i / cols * ch))
	sheet.save_png("res://shots/film_%s_%s.png" % [q[1], q[4]])

## The charger by the bed. KEY: bed,plugged,side metres,up metres
func s_plug(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); w.start(false); w.place(w.town.places.flat.pos); G.s.min = 13.0 * 60.0; UI.hud.visible = false; await w.go_in("home", w.town.places.flat, 0, -2, false, false)
	for e in G.s.furn["-2"]: if e[0].begins_with("bed"): e[0] = q[0]
	G.s.batt = 43.0; G.s.plug = q[1] == "1"; await w.rebuild_home(); var p := {}; for e in w.inside.pts: if e.act == "charger": p = e
	print("LOG at ", p); var t: Vector3 = World.IN + p.top; var o := Vector3(p.pos.x - p.top.x, 0, p.pos.z - p.top.z).normalized(); w.player.global_position = World.IN + Vector3(0, 0, 1.6); w.cam_over = [Transform3D(Basis(), t + o * float(q[2]) + Vector3(.3, float(q[3]), 0)).looking_at(t - Vector3(0, .12, 0), Vector3.UP), 46.0]; await get_tree().create_timer(1.6).timeout

## Rain at the flats, under the canopy. KEY: how hard, x off, z off, looking yaw
func s_porch(w: World) -> void:
	var q := OS.get_environment("KEY").split(","); w.start(false); G.s.min = 13.0 * 60.0; UI.hud.visible = false; w.dn.rainy = float(q[0]); w.dn.wet = 1.0; w.weather_t = 999.0; var f: Dictionary = w.town.places.flat; w.place(f.pos + f.get("out", Vector3(0, 0, 1)) * .3); var o: Vector3 = f.get("out", Vector3(0, 0, 1)); var c: Vector3 = f.pos + o * float(q[1]) + o.cross(Vector3.UP) * float(q[2]) + Vector3(0, 1.9, 0)
	if q.size() > 3: w.dn.rain.process_material.collision_mode = int(q[3])
	if q.size() > 4: G.s.min = 23.0 * 60.0; w.dn.rain.fixed_fps = int(q[4])
	w.cam_over = [Transform3D(Basis(), c).looking_at(f.pos + Vector3(0, 1.5, 0), Vector3.UP), 62.0]; await get_tree().create_timer(1.6).timeout; print("LOG ", f.pos, " ", o, " roof ", Weather.sheltered(w), " rain ", w.dn.rain.global_position, w.dn.rain.emitting, w.dn.rain.amount_ratio, " me ", w.player.global_position, " ", Au.dull.cutoff_hz)

func s_flight(w: World) -> void: # KEY: flight 0-3 (up, down, up two, down two),push,hurry,frames,seconds between,sex[,camera yaw]. A strip of him on the stairs, side on
	var q := OS.get_environment("KEY").split_floats(","); w.start(false); if q[5] > 0: G.become(1); w.player.dress()
	await w.go_in("lobby", w.town.places.flat, 0, -1, false, false); UI.hud.visible = false; var p := w.player; var k := int(q[0]); w.inside.pts = []
	var L: Array = [[Vector3(1.3, 0, 1.3), -1.0], [Vector3(1.3, 1.5, -2.5), 1.0], [Vector3(-1.3, 1.5, -2.5), 1.0], [Vector3(-1.3, 3.0, .95), -1.0]][k]; p.global_position = w.IN + L[0]; p.rotation.y = 0.0 if L[1] < 0 else PI; w.cam_yaw = 0.0; w.live = true
	for n in w.inside.walls: n.node.visible = false
	for n in w.inside.hung.values(): n.visible = false
	for i in 20: await get_tree().process_frame
	if q[2] > 0: UI.pad.held.run = true
	var n := int(q[3]); var out := Image.create(n * 260, 480, false, Image.FORMAT_RGB8); var side := 1.0 if k < 2 else -1.0; var yw := deg_to_rad(q[6]) if q.size() > 6 else 0.0
	for i in n:
		var t := 0.0; draw(false)
		while t < q[4]:
			if t + .04 > q[4]: draw(true)
			w.cam_yaw = 0.0; UI.pad.move = Vector2((q[7] if q.size() > 7 else 0.0) * (1.0 if fmod(i * q[4] + t, .9) < .45 else -1.0), q[1] * L[1]); var c := p.global_position + Vector3(0, .62, 0); w.cam_over = [Transform3D(Basis(), c + Vector3(side * 3.6 * cos(yw), .15, 3.6 * sin(yw))).looking_at(c), 30.0]; w.cam.global_transform = w.cam_over[0]; await get_tree().process_frame; t += get_process_delta_time()
		draw(true); await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var sc := 480.0 / im.get_height(); im.resize(int(im.get_width() * sc), 480); out.blit_rect(im, Rect2i((im.get_width() - 260) / 2, 0, 260, 480), Vector2i(i * 260, 0))
	UI.pad.move = Vector2.ZERO; out.save_png("res://shots/flight_%d.png" % k); print("LOG saved")
func s_coat(w: World) -> void: # KEY: coat off 0/1, hood 0/1, she 0/1, close 0/1[, tee][, jacket]. Four sides of them
	await street(w); var q := OS.get_environment("KEY").split_floats(","); if q[2] > 0: G.become(1)
	w.place(Bend.at(Vector3(-2.5, 0, 79.8))); G.s.min = 13 * 60; UI.hud.visible = false; G.s.look.bare = q[0] > 0; G.s.look.hood = q[1] > 0; if not G.s.look.has("fit"): G.s.look.fit = {}
	if q.size() > 4: G.s.look.fit.tee = int(q[4])
	if q.size() > 5: G.s.look.fit.jacket = int(q[5])
	w.player.dress(); w.live = false; w.player.visible = true; UI.shush(); for e in w.peds: e.visible = false; e.state = "off"
	var out := Image.create(1600, 700, false, Image.FORMAT_RGB8); w.player.rotation.y = 0.0
	for i in 4:
		var y := deg_to_rad([0.0, 40.0, 95.0, 180.0][i]); var p := w.player.global_position + Vector3(0, 1.60 if q[3] > 0 else 1.0, 0); w.cam_over = [Transform3D(Basis(), p + Vector3(sin(y), .03, -cos(y)) * (1.5 if q[3] > 0 else 3.1)).looking_at(p), 28.0 if q[3] > 0 else 40.0]; w.cam.global_transform = w.cam_over[0]; w.cam.fov = w.cam_over[1]
		draw(false); for j in 40: await get_tree().process_frame
		draw(true); for j in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(int(700.0 * im.get_width() / im.get_height()), 700); im = im.get_region(Rect2i((im.get_width() - 400) / 2, 0, 400, 700)); out.blit_rect(im, Rect2i(0, 0, 400, 700), Vector2i(i * 400, 0))
	out.save_jpg(OS.get_environment("FLIGHT"), .9)
func s_press(w: World) -> void: # a clean picture for artwork. KEY: place or x/z;metres out;metres along;hour;camera round from his front (deg);metres away;camera height;height looked at;lens;clip
	var q := OS.get_environment("KEY").split(";"); w.start(false); G.s.min = float(q[3]) * 60.0; var p: Vector3; var o := Vector3(0, 0, -1)
	if w.town.places.has(q[0]): var P: Dictionary = w.town.places[q[0]]; o = P.out; p = P.pos + o * float(q[1]) + o.cross(Vector3.UP) * float(q[2])
	else: var c := q[0].split("/"); p = Vector3(float(c[0]), 0, float(c[1]))
	w.place(p); if q[0].contains("/"): o = Vector3(sin(deg_to_rad(float(q[1]))), 0, cos(deg_to_rad(float(q[1]))))
	w.player.rotation.y = atan2(-o.x, -o.z); w.cam_yaw = w.player.rotation.y + PI; w.live = true
	for i in 90: await get_tree().process_frame
	w.player.rotation.y = atan2(-o.x, -o.z); w.live = false; w.busyact = true; UI.hud.visible = false; UI.shush(); for c in UI.get_children(): if c is CanvasLayer or c is Control: c.visible = false
	var a := deg_to_rad(float(q[4])); var h: Vector3 = w.player.global_position; var dir := o.rotated(Vector3.UP, a); w.player.h.play(q[9] if q.size() > 9 else "idle"); w.cam_over = [Transform3D(Basis(), h + dir * float(q[5]) + Vector3(0, float(q[6]), 0)).looking_at(h + Vector3(0, float(q[7]), 0) + dir.cross(Vector3.UP) * .55), float(q[8])]
	for e in w.peds: if e.global_position.distance_to(h) < 1.4 or (e.global_position - h).normalized().dot(dir) > .3 and e.global_position.distance_to(h) < 7.0: e.visible = false
	if OS.has_environment("NOLAMP"): for l in w.dn.omnis: l.omni_range = .01
	for l in w.dn.omnis: print("LOG omni ", l.visible, " ", (l.global_position - h) if l.global_position.is_finite() else "", " e ", l.light_energy, " att ", l.omni_attenuation)
	for i in 30: await get_tree().process_frame

func s_insides(w: World) -> void: # inside a lot of shops, one after another. KEY: kinds separated by commas
	w.start(false); G.s.min = 14.0 * 60.0; G.s.day = 5; var ks := OS.get_environment("KEY").split(","); var im := []
	for k in ks: # quick: only the last few frames of each are drawn, clocked by --fixed-fps
		RenderingServer.render_loop_enabled = false
		await w.go_in(k, {pos = w.player.global_position, out = Vector3.BACK, name = k}); w.busyact = false; UI.hud.visible = false; var h := w.inside.size * .5; w.player.global_position = World.IN + Vector3(h.x - .5, 0, h.y - .5); w.player.visible = false
		w.cam_hard = func(): return [Transform3D(Basis(), World.IN + Vector3(-h.x * .30, 2.5, h.y - .4)).looking_at(World.IN + Vector3(h.x * .12, .75, -h.y * .55)), 74.0]
		if OS.has_environment("AT"): # stood at one thing in there
			for q in w.inside.pts: if q.act == OS.get_environment("AT"): var c: Vector3 = World.IN + q.pos; var b := c; w.cam_hard = func(): return [Transform3D(Basis(), c.lerp(World.IN + Vector3(0, 0, h.y * .3), .35) + Vector3(0, 1.75, .9)).looking_at(b + Vector3(0, .95, 0)), 70.0]
		for i in 90: await get_tree().process_frame
		RenderingServer.render_loop_enabled = true
		for i in 5: await get_tree().process_frame
		im.append(await _still()); RenderingServer.render_loop_enabled = false; w.cam_hard = Callable(); await w.go_out()
	var W: int = im[0].get_width(); var H: int = im[0].get_height(); var out := Image.create(W * 2, H * ceili(im.size() / 2.0), false, im[0].get_format())
	for i in im.size(): out.blit_rect(im[i], Rect2i(0, 0, W, H), Vector2i(W * (i % 2), H * (i / 2)))
	out.save_png("res://shots/shops_in%s.png" % OS.get_environment("SUF")); print("LOG looked")

func s_lotto(w: World) -> void: # scratch cards half rubbed, picking numbers, and a draw: six pictures on one sheet
	w.start(false); UI.hud.visible = false; G.s.day = 3; var im := []; var r := RandomNumberGenerator.new(); r.seed = 4; var bl := Lotto.balls(2)
	for k in ["pier", "gull", "tide", "seven", "pick", "draw"]:
		var c := Lotto.new(); c.mode = k if k in ["pick", "draw"] else "card"
		if c.mode == "card": c.o = Lotto.print_(k, float(Lotto.CARDS[k][5][4][0]) if k != "gull" else 0.0, r); c.o.k = k
		if k == "draw": c.o = {t = [[2, [bl[0], bl[2], bl[4], 3 if not 3 in bl else 4, 30 if not 30 in bl else 31]]]}
		UI._open(c); c._setup()
		if c.mode == "card":
			var p := c._panel(); if k in ["tide"]: c._go()
			else: for i in 5: c._rub(p.position + Vector2(10, 20 + i * 34), p.position + Vector2(p.size.x * .8, 46 + i * 34))
			c.held = k != "tide"; c.at = p.get_center()
		if k == "pick": c.picks = [7, 12, 23]
		for i in (60 if k != "draw" else 260): await get_tree().process_frame
		im.append(await _still()); UI._close(c); await get_tree().process_frame
	var W: int = im[0].get_width(); var H: int = im[0].get_height(); var out := Image.create(W * 2, H * 3, false, im[0].get_format())
	for i in im.size(): out.blit_rect(im[i], Rect2i(0, 0, W, H), Vector2i(W * (i % 2), H * (i / 2)))
	out.save_png("res://shots/lotto_all.png")
func s_board(w: World) -> void: ## KEY = square (-1 for all nine), which mission
	await street(w); G.s.goals = ["clockout", "foodshop", "eat", "wheels", "study1"]; var T := Tales.all(); T["nettles"] = {s = "won", end = "won", heard = true, way = ["a", "b", "c", "d", "won"]}; T["round"] = {s = "b", end = "", heard = true, got = [], cool = 0.0, way = ["a", "b"], base = 0}; T["donkeys"] = {s = "", heard = true}; G.s.track = "@round"
	var k := OS.get_environment("KEY").split(","); MissionBoard.open(); await get_tree().process_frame
	for q in UI.get_children(): _board(q, k)
	for i in 50: await get_tree().process_frame
func _board(n: Node, k: PackedStringArray) -> void:
	if n is MissionBoard: n.cat = int(k[0]); n.on = int(k[1]) if k.size() > 1 else 0
	for c in n.get_children(): _board(c, k)
func s_brawl(w: World) -> void: ## KEY = lift, hit, sights
	await street(w, "costless"); var P := w.player; var k := OS.get_environment("KEY"); var c := Vector3.RIGHT
	for i in 16: var d := Vector3(0, 0, -1).rotated(Vector3.UP, TAU * i / 16.0); var e := P.global_position + Vector3(0, .8, 0); if not w.wall_between(e - d * 3.5, e + d * 13.0) and not w.wall_between(e - d * 3.0 + d.cross(Vector3.UP), e + d * 13.0 + d.cross(Vector3.UP)): c = d; break
	var q: Ped = w.peds[1]; var q2: Ped = w.peds[2]; G.s.xp.brawling = 3000.0
	for p in [q, q2]: p.reset(); p.visible = true; p.nerve = 1.0; p.hp = 900.0; p.state = "fight"; p.cd = 9.0
	q.global_position = P.global_position + c * (1.3 if k != "sights" else 7.0); q2.global_position = P.global_position + c * 2.6 + c.cross(Vector3.UP) * 1.6; w.cam_yaw = atan2(-c.x, -c.z) + (.5 if k != "sights" else 0.0); w.cam_pitch = -.06
	if k == "sights":
		G.s.weapon = "pistol"; G.s.inv.pistol = 1; P.arm(); q.state = "static"; q2.global_position.y = -60.0; q2.state = "off"; P.sights = true; for i in 30: await get_tree().process_frame
		for i in 25: var d := (q.global_position + Vector3(0, 1.6, 0) - w.cam.global_position).normalized(); var f := -w.cam.global_basis.z; w.cam_yaw += wrapf(atan2(-d.x, -d.z) - atan2(-f.x, -f.z), -PI, PI) * .4; w.cam_pitch += (asin(d.y) - asin(f.y)) * .4; await get_tree().process_frame
		return
	for i in 4: UI.pad.hit.attack = true; for z in 16: await get_tree().process_frame
	Flair.v = 196.0; q2.shows = .46; q2._mark(true)
	if k == "lift": P._attack("lift"); for z in 26: await get_tree().process_frame
	else: P._attack(); for z in 11: await get_tree().process_frame

func s_maps(w: World) -> void: # KEY: 0 town sheet, 1 country; both after a walk to the nearer towns
	await street(w); for q in Land.places.slice(0, 4): TownMap.mark(Vector3(q.x, 0, q.z), 200.0)
	var l := int(OS.get_environment("KEY")); var mv := MapView.new(); mv.w = w; mv.set_meta("covers", true); UI._open(mv); for i in 10: await get_tree().process_frame
	if l == 1: mv._level(1)
	else: mv.kw[0] = float(OS.get_environment("ZOOM") if OS.has_environment("ZOOM") else ".5"); mv.cw[0] = Vector2(300, -500)
	draw(true); for i in 90: await get_tree().process_frame

func s_walkies(w: World) -> void: # every kind of dog with its owner, close to. KEY: x,z
	var q := OS.get_environment("KEY").split_floats(","); var at := Vector3(q[0], 0, q[1]); w.start(false); w.place(at); G.s.min = 720.0; UI.hud.visible = false
	for i in 60: await get_tree().process_frame
	var d: Dictionary = w.life.dogs[int(q[2])]; var p: Ped = null
	for o: Ped in w.peds: if o.state == "walk" and o.visible and not o.cop and not o.dog and (p == null or o.global_position.distance_to(at) < p.global_position.distance_to(at)): p = o
	for e in w.life.dogs: if e != d: e.p = at; e.own = p; p.dog = e
	w.life.walkies(p); d.own = p; p.dog = d; d.st = "heel"; d.p = p.global_position; d.b.visible = true
	w.place(p.global_position + p.global_basis.x * 3.0); for i in 50: await get_tree().process_frame
	var b := Basis.looking_at(Vector3(0, -.28, -1).rotated(Vector3.UP, p.rotation.y + 2.3)); w.cam_over = [Transform3D(b, p.global_position + Vector3(0, .9, 0) + b.z * 4.2), 45.0]; UI.hud.visible = false; draw(true)
	for i in 6: await get_tree().process_frame
	print("LOG ", d.st, " ", d.b.visible, " ", d.b.kind if "kind" in d.b else "", " ", d.b.mi.is_visible_in_tree())

func s_pc(w: World) -> void: # KEY: desk|home|game|site|pad
	await street(w); var k := OS.get_environment("KEY"); G.s.bank = 1840.0; G.s.flags.onl = 62.5; G.s.cash = 340.0
	if k == "pad": Amount.ask("Put money in", 340.0, .1, "In your pocket: £340"); await get_tree().process_frame; (UI.get_children().filter(func(q): return q is Amount) + [null])[0]
	else: var h := Rigs.new(); h.box = "gb_loom"; h.page = k; h.pick = "tl"; Vg.boot(h, {})
	draw(true); for i in 12: await get_tree().process_frame

## Hems: the same garments still and at a run. KEY: top,legs,sex;...
func s_hems(w: World) -> void:
	w.start(false); w.place(Bend.at(Vector3(-60, 0, -372))); var q := OS.get_environment("KEY").split(";"); var o := Vector3(-100, 0, -420); var n := q.size(); UI.hud.visible = false; await get_tree().process_frame
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; fl.position = o; var fm := StandardMaterial3D.new(); fm.albedo_color = Color("a8a49c"); fl.material_override = fm; add_child(fl); var hs := []
	for i in n:
		for r in 2:
			var e := q[i].split(","); var l: Dictionary = Look.default(); l.sex = int(e[2]); l.top = int(e[0]); l.legs = int(e[1]); l.build = 1; var h := Human.make(l, 0); add_child(h); h.position = o + Vector3((i * 2 + r - n + .5) * 1.0, 0, 0); h.rotation.y = deg_to_rad(65); h.ap.stop(); h.ap.play("run", 0.0); h.ap.seek(h.ap.current_animation_length * .3, true); h.ap.speed_scale = 0; hs.append([h, r])
	w.cam_over = [Transform3D(Basis(), o + Vector3(0, 1.0, 14.0)).looking_at(o + Vector3(0, .95, 0)), rad_to_deg(2 * atan(n * 2.0 * .5 / 14.0 / get_viewport().get_visible_rect().size.aspect()))]; w.cam.global_transform = w.cam_over[0]
	for f in 3: await get_tree().process_frame
	for e in hs: e[0].set_process(false); e[0].body.set_shader_parameter("swing", Vector4(0, .04, .42, .01) if e[1] else Vector4.ZERO)

## A crossing with somebody on it, and a bus stop. KEY: which crossing
func s_zebra(w: World) -> void:
	await street(w, "chippy", 6); var z: Array = w.town.zebras[int(OS.get_environment("KEY"))]; var m: Vector3 = z[0]; var a: Vector3 = z[1]; var b: Vector3 = z[2]; var d := (b - a).normalized(); var s := Vector3(-d.z, 0, d.x); UI.toast_box.visible = false
	w.place(a - d * .6); for i in 90: await get_tree().process_frame
	w.player.global_position = m - d * 1.5; w.player.rotation.y = atan2(-d.x, -d.z); w.player.h.play("walk"); w.cam_over = [Transform3D(Basis(), m + s * 9.0 - d * 5.0 + Vector3(0, 2.6, 0)).looking_at(m + Vector3(0, .8, 0)), 48.0]
