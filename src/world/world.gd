class_name World
extends Node3D
## Runs the living town: player, camera, crowd, traffic, police, crime and context actions.

const IN := Vector3(0, 400, 0)
var town: Town; var dn: DayNight; var player: Player; var cam: Camera3D; var acts: Acts
var peds := []; var cars := []; var cops := []; var pcars := []; var parked := []; var parking: Parking; var camp: Camp; var boot: Carboot; var trains: Trains; var rail: Rail; var buses: Buses; var cabs: Cabs; var fixer: Fixer; var dates: Dates; var tales: Tales; var harm: Harm; var row: Row; var hunt := Hunt.new(self); var turf := Turf.new(self); var bust_by: Ped; var cam_hard := Callable(); var dazza: Ped
var inside: Interior; var in_key := ""; var in_place := {}; var in_home := -1; var burgle := {}; var raid: Raid; var rides: Rides; var chained: Chained; var aim := Aim.new()
var gulls: Gulls
var life: Life; var herds: Herds
var birds: Birds; var clatter: Clatter
var drift: Drift
var slowest := ["", 0.0] # which job took longest lately, for the hitch test
var ctx_t := 0.0; var pace: Pace; static var sk := 1.0 # how much of this frame the present step covers
var cam_yaw := 0.0; var cam_pitch := -.02; var cam_d := 3.4; var shake := 0.0; var live := false; var bust := 0.0; var hurt_flash := 0.0; var ctx_acts := []; var t := 0.0; var slow := 0.0; var mug_cd := 60.0; var fxq := []; var pops3 := []; var busyact := false; var weather_t := 0.0; var my_car: Car; var npc_scan := 0; var drive_xp := 0.0; var cam_over = null; var scan := 0

func build() -> void:
	G.world = self; town = Town.new(); add_child(town); town.build(); G.town = town
	dn = DayNight.new(); add_child(dn); dn.town = town; cam = Camera3D.new(); add_child(cam); cam.far = 2600; cam.fov = 62; cam.near = .16; cam.current = true; Beast.eye = cam
	aim.w = self; player = Player.new(); player.w = self; add_child(player); player.dress(); acts = Acts.new(); acts.w = self; add_child(acts)
	var so := Soles.new(); add_child(so); so.setup(self)
	rides = Rides.new(); rides.w = self; add_child(rides); rides.visible = false
	gulls = Gulls.new(); add_child(gulls); birds = Birds.new(); add_child(birds); birds.setup(self); herds = Herds.new(); add_child(herds); herds.setup(self); clatter = Clatter.new(self); add_child(clatter); life = Life.new(); add_child(life); life.setup(self); drift = Drift.new(); add_child(drift); drift.setup(self)
	Mats.named("glow"); quality()

var throng: Throng; var mishaps: Mishaps; var outwork: Outwork
func populate(step := Callable()) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 77; var n: int = [15, 27, 40][G.settings.quality]
	var who := _about(r)
	for i in n:
		var id: String = who[i] if i < who.size() and i % 4 != 3 else ""; var p := Ped.make(self, Look.fresh(r) if id == "" else CastLooks.of(id)); p.cast = id; add_child(p); peds.append(p); p.reset(); p.global_position = Vector3(0, -50, 0); if i % 5 == 1 or i % 5 == 4: p.lead = peds[i - 1] # two in every five have somebody with them
		if step.is_valid(): step.call(float(i) / n); await get_tree().process_frame
	throng = Throng.new(); add_child(throng); throng.setup(self); mishaps = Mishaps.new(); add_child(mishaps); mishaps.setup(self); outwork = Outwork.new(); add_child(outwork); outwork.setup(self)
	life.staff(r)
	for i in 5:
		var l := Look.random(r); l.top = 26; l.top_col = 1; l.top_col2 = 1; l.top_pat = [0, 1.0, "ffffff"]; l.leg_pat = [0, 1.0, "ffffff"]; l.legs = 4; l.legs_col = 1; l.shoes = 2; l.shoes_col = 1; l.hat = 7; l.beard = 0; l.glasses = 0; var p := Ped.make(self, l, true); add_child(p); cops.append(p); p.reset(); p.state = "off"; p.visible = false; p.global_position = Vector3(0, -50, 0)
	var dl := Interior.friend_look("dazza"); dazza = Ped.make(self, dl); add_child(dazza); dazza.fid = "dazza"; dazza.hp = 9999; dazza.state = "static"; var fp: Vector3 = town.places.flat.pos; dazza.global_position = Vector3(fp.x - 1.6, 0, fp.z - 6); dazza.rotation.y = PI / 2; dazza.h.play("smoke"); dazza.h.hold("cig")
	for i in [16, 28, 42][G.settings.quality]:
		var c := Car.make(["hatch", "city", "saloon", "estate", "suv", "van", "estate", "taxi"][i % 8]); add_child(c); cars.append(c); c.town = town; c.mode = "traffic"; c.global_position = Vector3(0, -80, i * 9); _respawn_car(c, true)
	camp = Camp.new(); add_child(camp); camp.setup(self); boot = Carboot.new(); add_child(boot); boot.setup(self); parking = Parking.new(); add_child(parking); parking.setup(self); Dealers.scan(self); chained = Chained.new(); add_child(chained); chained.setup(self); rail = Rail.new(); add_child(rail); rail.setup(self); trains = Trains.new(); add_child(trains); trains.setup(self); buses = Buses.new(); add_child(buses); buses.setup(self); cabs = Cabs.new(); add_child(cabs); cabs.setup(self); fixer = Fixer.new(); add_child(fixer); fixer.setup(self); dates = Dates.new(); add_child(dates); dates.setup(self); tales = Tales.new(); add_child(tales); tales.setup(self); harm = Harm.new(); add_child(harm); harm.setup(self); row = Row.new(); add_child(row); row.setup(self)
	for i in 3: var c := Car.make("police"); add_child(c); pcars.append(c); c.town = town; c.mode = "off"; c.visible = false; c.global_position = Vector3(0, -160, i * 9)
	refresh_car()

func quality() -> void:
	var q: int = G.settings.quality; var v := get_viewport(); v.msaa_3d = Viewport.MSAA_DISABLED; v.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q < 2 else Viewport.SCREEN_SPACE_AA_SMAA
	if pace == null: pace = Pace.new(); add_child(pace)
	pace.fresh(); pace.show_rate(G.settings.meter)

## Behind a menu that covers the screen, everybody in town holds still.
func hush(on: bool) -> void: for h in Human.all: if is_instance_valid(h) and is_ancestor_of(h): h.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT

func start(at_home := true) -> void:
	live = true; UI.hud.visible = UI.depth == 0; G.running = true; TownMap.hometown(town)
	if at_home: go_home(true)
	else: place(town.places.flat.pos)
	fill_streets.call_deferred()
	refresh()
func place(p: Vector3) -> void:
	_walk += 1
	if rides.on: rides.hop_off()
	if not Settle.on.is_empty(): Settle.drop(self)
	ctx_t = 0.0; player.letgo(); aim.clear()
	town.backs.now(p); town.land.now(p)
	if parking and not inside and p.y > -20.0: parking.tick(0.0, p, true)
	player.global_position = p + Vector3(0, .05, 0); player.velocity = Vector3.ZERO; player.vy = 0
func outside_pos() -> Vector3: return in_place.get("pos", Vector3.ZERO) if inside else (player.car.global_position if player.car else player.global_position)
func player_yaw() -> float: return player.car.rotation.y if player.car else player.rotation.y
func refresh() -> void: dn.apply(G.h(), IN if inside else player.global_position)
## Two markers that never touch each other: the goal's gold diamond, and the pin the player drops
func own_mark() -> Vector3:
	var m: Array = G.s.flags.get("wp", []); if m.size() != 2: return Vector3.INF
	var v := Vector3(m[0], Town.height(m[0], m[1]), m[1]); if v.distance_to(outside_pos()) > 7: return v
	G.s.flags.erase("wp"); return Vector3.INF
var taken: Car ## the last car he drove that was never his. It stays where he left it for as long as it is the last
func _took_car(c: Car) -> void:
	if c == my_car: G.s.last = {k = "car"}; return
	if is_instance_valid(taken) and taken != c and taken.mode == "parked" and not taken in parked and not taken in cars: parked.append(taken)
	taken = c; G.s.last = {k = "taken", type = c.type, col = c.col}
func _left_car(c: Car) -> void: # written down, so it is still there tomorrow
	var at := [snappedf(c.global_position.x, .01), snappedf(c.global_position.z, .01), snappedf(c.rotation.y, .001)]
	if c == my_car: G.s.car.at = at
	elif c == taken and G.s.get("last", {}).get("k", "") == "taken": G.s.last.at = at
func _find_taken() -> void: # opening a save: the car he was last seen in
	var l: Dictionary = G.s.get("last", {}); if l.get("k", "") != "taken" or not l.has("at") or not Car.T.has(l.get("type", "")): return
	var c := Car.make(l.type, str(l.get("col", ""))); c.town = town; add_child(c); c.mode = "parked"; c.global_position = Vector3(l.at[0], Town.height(l.at[0], l.at[1]), l.at[1]); c.rotation.y = l.at[2]; parked.append(c); taken = c
func owned() -> Array: ## [where, car or bike, what] for everything of his that is stood about outside
	var o := []; var lw: String = G.s.get("last", {}).get("k", ""); if my_car and my_car != player.car: o.append([my_car.global_position, "car", Motors.NAMES.get(my_car.type, "Car"), lw == "car"])
	if is_instance_valid(taken) and taken != player.car: o.append([taken.global_position, "car", Motors.NAMES.get(taken.type, "Car"), lw == "taken"])
	var r: Dictionary = G.s.ride; if not r.is_empty() and rides and not rides.on: o.append([Vector3(r.x, 0, r.z), "bike", Rides.KIND.get(r.get("k", ""), ["Bike"])[0], lw in ["bike", ""]])
	var l: Dictionary = G.s.get("ride_left", {}); if l.has("x"): o.append([Vector3(l.x, 0, l.z), "bike", Rides.KIND.get(l.get("k", ""), ["Bike"])[0], false])
	return o
func goal_mark() -> Vector3:
	if not Row.today().is_empty(): return town.places.law.pos # court comes first
	var dm := Dates.mark(self); if dm != Vector3.INF: return dm # somebody is waiting for him
	var tm := Tales.mark(self); if tm != Vector3.INF: return tm
	var g: Array = G.goal(G.s.track); if g.is_empty() or g[4] == "": return Vector3.INF
	return nearest_shop("news") if g[4] == "news" else town.places[g[4]].pos
func to_goal() -> bool: return G.s.flags.get("gps", "") == "goal" or not G.s.flags.has("wp") # which of the two the route line leads to
func waypoint() -> Vector3:
	var a := own_mark(); var b := goal_mark(); if b != Vector3.INF and to_goal(): return b
	return a if a != Vector3.INF else b
func nearest_shop(k: String) -> Vector3: ## whichever of them is closest
	var o := outside_pos(); var b := Vector3.INF; var bd := 1e9
	for q in town.shops: if q.k == k: var d: float = q.pos.distance_squared_to(o); if d < bd: bd = d; b = q.pos
	return b
func blocked() -> bool: return UI.depth > 0 or busyact

# ---------------------------------------------------------------- frame
## The town moves in step with the picture: once a frame, or in several smaller steps if a frame took long. Nothing is ever drawn between two positions.
func _sim(frame: float) -> void:
	G.running = not blocked() and burgle.is_empty()
	if blocked():
		if UI.depth > 0 and not _still: _still = true; _settle()
		if talking and is_instance_valid(talking): t += minf(frame, .05); player.inv_t = maxf(player.inv_t, .5); if not inside: _crowd(minf(frame, .05), true)
		return
	_still = false
	var left := minf(frame, .1 * Engine.time_scale); var n := maxi(1, ceili(left / .034)); var dt := left / n; sk = dt / maxf(frame, .0001)
	if slow > 0: slow -= left; dt *= .3; sk *= .3
	if hold_t > 0.0: hold_t -= left; dt *= .08; sk *= .08
	t += dt * n; UI.pad.mode = "car" if player.car else ("bike" if rides.on else "foot")
	if UI.pad.tap_at != Vector2.INF: var tp := UI.pad.tap_at; UI.pad.tap_at = Vector2.INF; aim.tap(tp, UI.pad.size)
	aim.tick(); _view()
	Flair.tick(left, fighting()); if player.sights: Flair.sights(self); UI.pad.look *= .55 if Flair.over_ == null else .34
	cam_yaw -= UI.pad.look.x * .0052 * G.settings.sens; cam_pitch = clampf(cam_pitch - UI.pad.look.y * .0036 * G.settings.sens, -1.05 if inside and not roomy() else -.85, .32 if not inside or roomy() else -.18); UI.pad.look = Vector2.ZERO
	var all := dt * n; var two := 2 if all > .055 else 1 # a late frame must not make the next one later: he and his car go in small steps, the rest of the town in one
	for i in n:
		var z := Time.get_ticks_usec(); var first := i == 0
		if player.car: _drive(dt)
		else: player.tick(dt, aim.steer(dt, UI.pad.move), cam_yaw)
		z = _took("player", z)
		if first and mishaps and not inside: mishaps.tick(all); outwork.tick(all); z = _took("mishaps", z)
		if first and throng: throng.tick(all); z = _took("throng", z)
		if not inside and first: _crowd(all); z = _took("crowd", z)
		if not inside and i < two: _traffic(all / two); z = _took("traffic", z)
		if not inside: _police(dt); _hazards(dt); z = _took("police", z)
		if not reports.is_empty(): _reports(dt)
		if not burgle.is_empty(): _burgle(dt)
		if inside: hunt.indoors(dt)
		if inside and not blocked() and inside.at_door(player.position - IN, player.velocity) and UI.pad.move.length() > .3: acts.run("exit", null)
		if blocked(): break
	sk = 1.0; ctx_t -= left; if ctx_t <= 0.0: ctx_t = .07 if UI.pad.move != Vector2.ZERO or player.car or inside else .10; var y := Time.get_ticks_usec(); _context(); y = _took("context", y); Haul.tick(self); Nosy.tick(self); Groceries.tick(self); _took("haul", y)
	_buttons()
func _process(dt: float) -> void:
	if not live: return
	var a0 := Time.get_ticks_usec(); _sim(dt); _took("sim", a0); dt = minf(dt, .1 * Engine.time_scale)
	if not live: return
	if Pace.me and Pace.me.covered: Au.scene(self); return # nobody can see any of the rest
	var y := Time.get_ticks_usec(); _camera(dt); y = _took("camera", y); weather_t -= dt
	shop_t -= dt; if shop_t < 0.0: shop_t = 1.0; Hours.turn(town); _closing()
	if inside: inside.see(cam.global_position, player.global_position, dt)
	if weather_t < 0: # maritime climate
		weather_t = randf_range(70, 160); var how := Weather.next(); var tw := create_tween().set_parallel(); tw.tween_property(dn, "rainy", how, 14.0); tw.tween_property(dn, "wet", smoothstep(0.0, .72, how), 20.0)
	y = _took("hours", y); dn.follow(dt, G.h(), IN if inside else player.global_position); hurt_flash = maxf(0, hurt_flash - dt * 2); shake = maxf(0, shake - dt * .9)
	y = _took("sky", y); dates.beside(dt)
	Car.damp = dn.wet; var a := Time.get_ticks_usec(); town.backs.tick(dt, outside_pos()); town.land.tick(dt, outside_pos()); a = _took("backs", a); if not inside: parking.tick(dt, outside_pos()); boot.tick(dt, outside_pos()); Dealers.tick(self, dt); chained.tick(dt, outside_pos()); Dealers.weekly(self); a = _took("parking", a); trains.tick(dt, outside_pos()); rail.tick(dt, outside_pos()); a = _took("trains", a); buses.tick(dt, outside_pos()); cabs.tick(dt, outside_pos()); fixer.tick(outside_pos()); dates.tick(dt); tales.tick(dt); tales.clock(dt); a = _took("buses", a)
	y = Time.get_ticks_usec(); gulls.fly(dt, outside_pos(), not inside and not G.is_night() and dn.rainy < .5, -Basis(Vector3.UP, cam_yaw).z)
	birds.tick(dt, not inside and not G.is_night() and dn.rainy < .7); herds.tick(dt, not inside); drift.tick(dt, not inside and dn.wet < .5)
	y = _took("birds", y); Au.scene(self); y = _took("sound", y)
	Motors.drop(self)
	if player.car and absf(player.car.speed) > 4.0 and float(G.s.get("units", 0.0)) > 3.0: # driving over the limit, and somebody in uniform has noticed the line he's taking
		over_cd -= dt
		if over_cd <= 0.0: over_cd = 2.0; if cops.any(func(c): return c.visible and c.global_position.distance_to(player.car.global_position) < 26.0) or pcars.any(func(c): return c.visible and c.global_position.distance_to(player.car.global_position) < 30.0): if crime("Driving over the limit", 1, 30.0): over_cd = 60.0
	if inside == null and outside_pos().z > 630.0 and not Nation.been("portland"): Nation.visit("portland")
	y = Time.get_ticks_usec(); if inside == null: TownMap.mark(player.car.global_position if player.car else player.global_position, 104.0 if player.car else 76.0)
	_took("map", y)

static var bill: Variant = null # {} while a test wants to know where the time goes
func _took(nm: String, a: int) -> int:
	var b := Time.get_ticks_usec(); if bill != null: bill[nm] = bill.get(nm, 0) + b - a
	if (b - a) * .001 > slowest[1] * (1.25 if nm in ["sim", "crowd", "life"] else 1.0): # the whole of it only when no part explains it
		slowest = [nm, (b - a) * .001]
	return b
var over_cd := 0.0
var _eyeball: SphereShape3D
func roomy() -> bool: return inside != null and Grand.has(in_key) and in_home == -1 and inside.size.x * inside.size.y > 260.0 ## a hall big enough for the camera to follow him round in, the way it does outdoors
func _camera(dt: float) -> void:
	if talking:
		if is_instance_valid(talking): _eyes(dt); return
		look_away()
	Human.lens = Vector3.INF if cam_over != null or cam_hard.is_valid() else cam.global_position
	if cam_hard.is_valid(): var c: Array = cam_hard.call(); if c.size() == 2: cam.global_transform = c[0]; cam.fov = c[1]; return
	if cam_over != null: cam.global_transform = cam.global_transform.interpolate_with(cam_over[0], 1.0 - exp(-dt * 9)); cam.fov = lerpf(cam.fov, cam_over[1], minf(1.0, minf(1.0, dt * 9))); return
	var foc: Vector3; var want: float
	if player.car:
		foc = player.car.global_position + Vector3(0, 1.5, 0); want = 6.4 + absf(player.car.speed) * .07
		if absf(player.car.speed) > 3 and UI.pad.look_id < 0: cam_yaw = lerp_angle(cam_yaw, player.car.rotation.y + (PI if player.car.speed < -2 else 0.0), 1.0 - exp(-dt * 2.6)); cam_pitch = lerpf(cam_pitch, -.20, dt * 1.5)
		cam.fov = lerpf(cam.fov, 62 + absf(player.car.speed) * .55, minf(1.0, dt * 3))
	elif rides.on:
		foc = player.global_position + Vector3(0, 1.42, 0); want = 3.7 + rides.v * .06; cam.fov = lerpf(cam.fov, 54 + rides.v * 1.1, minf(1.0, dt * 3))
		if rides.v > 1.0 and UI.pad.look_id < 0: cam_yaw = lerp_angle(cam_yaw, player.rotation.y, 1.0 - exp(-dt * 2.2)); cam_pitch = lerpf(cam_pitch, -.13, dt * 1.2)
	elif inside and not roomy(): foc = player.global_position + Vector3(0, 1.15, 0); want = 5.6; cam.fov = lerpf(cam.fov, 50, minf(1.0, dt * 6))
	else: foc = player.global_position + Vector3(0, 1.47 if not player.sneaking else 1.1, 0); want = 3.4 if not player.sneaking else 2.9; cam.fov = lerpf(cam.fov, 50, minf(1.0, dt * 5))
	if player.sights and not player.car: foc += Basis(Vector3.UP, cam_yaw).x * .52 + Vector3(0, .10, 0); want = 1.75; cam.fov = lerpf(cam.fov, 38, minf(1.0, dt * 9))
	var shut := inside != null and not roomy()
	var b := Basis(Vector3.UP, cam_yaw) * Basis(Vector3.RIGHT, cam_pitch - (.24 if shut else 0.0)); var back := b.z; foc += b.x * (.06 if not player.car and not shut else 0.0)
	if not shut:
		if _eyeball == null: _eyeball = SphereShape3D.new(); _eyeball.radius = .22
		var sq := PhysicsShapeQueryParameters3D.new(); sq.shape = _eyeball; sq.transform.origin = foc; sq.motion = back * want; sq.collision_mask = 1; var go := get_world_3d().direct_space_state.cast_motion(sq) # a ball, not a thread: it cannot slip past a corner or sit in a door mirror
		if go.size() == 2 and go[0] < 1.0: want = maxf(.55, want * go[0] - .04)
		var ex: Array[RID] = [player.get_rid()]; if player.car: ex.append(player.car.get_rid())
		var pq := PhysicsPointQueryParameters3D.new(); pq.position = foc + back * want; pq.collision_mask = 2; pq.exclude = ex # never sit the camera shut a bus or a van
		if not get_world_3d().direct_space_state.intersect_point(pq, 1).is_empty():
			var rq := PhysicsRayQueryParameters3D.create(foc, pq.position, 2, ex); var h2 := get_world_3d().direct_space_state.intersect_ray(rq); if not h2.is_empty(): want = maxf(.7, foc.distance_to(h2.position) - .3)
	cam_d = lerpf(cam_d, want, 1.0 - exp(-dt * (18 if want < cam_d else 5)))
	if not shut: cam_d = minf(cam_d, want + .16)
	var p := foc + back * cam_d
	if not shut: p.y = maxf(p.y, (Town.height(p.x, p.z) if inside == null else IN.y) + .3)
	if shake > 0 and G.settings.shake: p += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * shake * .35
	var un := float(G.s.get("units", 0.0)) - 3.0 # a few too many
	if un > 0.0: un = minf(1.0, un / 7.0); b = b * Basis(Vector3.BACK, sin(t * .9) * .055 * un) * Basis(Vector3.UP, sin(t * .63 + 1.0) * .05 * un); cam.fov += sin(t * .5) * 1.2 * un * dt
	cam.global_transform = Transform3D(b, p)

func ray(a: Vector3, b: Vector3) -> Dictionary: var q := PhysicsRayQueryParameters3D.create(a, b, 1); return get_world_3d().direct_space_state.intersect_ray(q)
func wall_between(a: Vector3, b: Vector3) -> bool: return not ray(a, b).is_empty()

# ---------------------------------------------------------------- crowd + traffic
## A menu or a conversation has opened: nobody is left running on the spot.
var _still := false
func _settle() -> void:
	if not player.car and not rides.on and Human.stride(player.h.cur): player.velocity = Vector3.ZERO; player.h.play("idle")
	for q in peds + cops: if q.visible and Human.stride(q.h.cur): q.h.play("idle")
	if inside: for q in inside.people: if is_instance_valid(q) and Human.stride(q.cur): q.play("idle")
	if dazza and Human.stride(dazza.h.cur): dazza.h.play("idle")
## Talking to somebody is seen through his own eyes, with them on the left and what he might say on the right.
var talking: Human = null; var _tk := 0.0; var _eye := Transform3D()
func look_at_them(q: Human) -> void:
	if q == null or not is_instance_valid(q): return
	talking = q; _tk = 0.0; Human.spoken = q; player.h.visible = false
	if q.flex: q.flex.aim = player
func look_away() -> void:
	talking = null; Human.spoken = null; player.h.visible = true
func _eyes(dt: float) -> void:
	var s := talking.skel; var head := s.global_transform * s.get_bone_global_pose(4).origin; var dir := player.global_position - talking.global_position; dir.y = 0.0; dir = dir.normalized() if dir.length() > .1 else -talking.global_basis.z
	var away := clampf(Vector2(player.global_position.x - head.x, player.global_position.z - head.z).length(), 1.12, 1.55); var p := head + dir * away + Vector3(sin(t * .7) * .006, .05 + sin(t * 1.3) * .005, 0); var fv := 40.0; var vs := UI.size()
	var b := Basis.looking_at(head + Vector3(0, -.10, 0) - p); b = Basis(Vector3.UP, -atan(.36 * vs.x / vs.y * tan(deg_to_rad(fv * .5)))) * b
	if _tk <= 0.0: _eye = Transform3D(b, p)
	_tk += dt; _eye = _eye.interpolate_with(Transform3D(b, p), 1.0 - exp(-dt * 5.0)); cam.global_transform = _eye; cam.fov = fv; Human.lens = p
func _crowd(dt: float, calm := false) -> void:
	var pp := player.global_position; var n := crowd(); scan = (scan + 1) % maxi(1, peds.size())
	for i in peds.size():
		var p: Ped = peds[i]; var d := p.global_position.distance_to(pp)
		if calm: pass
		elif p.has_meta("one"): pass # the throng looks after these
		elif d > 64 and i == scan and not p.resident and not p.together and i % 3 == 0: var pt := Time.get_ticks_usec(); _place_ped(p, i < n); _took("place", pt)
		elif d > 64 and i == scan and not p.resident and not p.together and p.state != "off": p.global_position = Vector3(0, -500, 0); p.state = "off"; p.visible = false # spare, for the throng
		elif i >= n and i == scan and not p.resident and p.state == "walk" and d > 34.0 and not on_screen(p.global_position): _place_ped(p, false) # gone home
		p.visible = d < 75 and p.state != "off"; var ap := p.h.ap; ap.active = p.visible and d < 60
		var slow := d > 20.0 # further off, limbs are worked out every second or third frame, and not at all behind your back
		if slow != p.slow: p.slow = slow; ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL if slow else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
		if slow and ap.active: p.owed += dt; if (Engine.get_process_frames() + i) % (2 if d < 38.0 else 3) == 0: if on_screen(p.global_position): ap.advance(p.owed); p.owed = 0.0
		if p.visible and (not calm or p.state in ["walk", "chat", "spot", "static"]):
			p.late += dt # somebody going quietly about their day, far off or behind you, thinks every second or third frame, for all the time gone by
			if d > 7.0 and p.late < .16 and p.lead == null and not p.together and p.slide == Vector3.ZERO and p.bump_t <= 0.0 and p.state in ["walk", "spot", "static"] and (Engine.get_process_frames() + i) % (2 if d < 14.0 else (3 if on_screen(p.global_position) else 5)) != 0:
				if p.state == "walk": p.global_position += p.glide * dt # carries on the way he was going, so nobody can tell
				continue
			var gone := p.late; p.late = 0.0; var tt := Time.get_ticks_usec(); var was := p.at_tick; p.tick(gone); p.at_tick = p.global_position; p.glide = (p.at_tick - was) / maxf(gone, .001) if p.state == "walk" and was.distance_squared_to(p.at_tick) < .25 else Vector3.ZERO; _took("ped " + p.state, tt)
	if not calm: for c in cops: if c.visible: c.tick(dt)
	var lt := Time.get_ticks_usec(); life.tick(dt, true); _took("life", lt); dazza.tick(dt); dazza.visible = dazza.global_position.distance_to(pp) < 90
func _place_ped(p: Ped, on := true, fresh := false) -> void:
	## Drops a pedestrian on a pavement near the player, out of sight unless the scene has just loaded.
	var pp := player.global_position; var near := []
	if p.lead and is_instance_valid(p.lead) and p.lead.state == "walk" and p.lead.visible and not p.lead.dog and on and (fresh or not on_screen(p.lead.global_position)) and p.lead.global_position.distance_to(pp) < 62.0: p.reset(); p.join(); return
	var sum := 0.0
	if on:
		for r: Town.Walk in town.blocks: if r.near(pp, 48): sum += Bustle.pull(r.busy) * (1.6 if r.near(pp - cam.global_basis.z * 26.0, 14) else 1.0); near.append([sum, r])
	for q in 24 if not near.is_empty() else 0:
		var x := randf() * sum; var r: Town.Walk = near[-1][1]; for e in near: if e[0] >= x: r = e[1]; break
		p.reset(); p.on_loop(r, randf() * r.total); var d := p.global_position.distance_to(pp)
		if fresh and q < 6 and not on_screen(p.global_position): continue
		if d > 44.0 and randf() < .55: continue # the street round you comes first
		if d > (6.0 if fresh else 20.0) and d < 62 and (fresh or not on_screen(p.global_position) or (d > 26.0 and wall_between(cam.global_position, p.global_position + Vector3(0, 1.5, 0)))):
			if randf() < .30 and not fresh: life.walkies(p)
			return
	p.global_position = Vector3(0, -500, 0); p.state = "off"; p.visible = false
## The people of the town who aren't at work, in a different order every day
func _about(r: RandomNumberGenerator) -> Array:
	var l := Cast.P.keys().filter(func(k): return Cast.P[k][4] == ""); for i in range(l.size() - 1, 0, -1): var j := r.randi() % (i + 1); var x = l[i]; l[i] = l[j]; l[j] = x
	return l
var _day_of := -1
func _recast() -> void: ## a new day, other faces about: only ever done while nobody can see
	if _day_of == int(G.s.day): return
	var first := _day_of < 0; _day_of = int(G.s.day); if first: return
	var r := RandomNumberGenerator.new(); r.seed = _day_of * 977 + 5; var who := _about(r); var now := peds.map(func(p): return p.cast); who = who.filter(func(k): return not k in now); var n := 0
	for p in peds:
		if p.cast == "" or p.resident or n >= 9 or who.is_empty() or r.randf() < .35: continue
		p.cast = who.pop_back(); p.look = CastLooks.of(p.cast); p.h.build(p.look); n += 1
func fill_streets() -> void: # after a cut or a door, the town is already going about its day
	_recast()
	for i in peds.size(): if not peds[i].resident: _place_ped(peds[i], i < crowd() and (i % 3 == 0 or throng == null), true)
	if throng: throng.fresh()
	life.fresh()
	for i in cars.size():
		if cars[i].mode == "player": continue
		if i < motors(): _respawn_car(cars[i], true)
		else: _garage(i)
	parking.tick(0.0, player.global_position, true)
func crowd() -> int: return maxi(1, roundi((peds.size() - life.folk.size()) * Bustle.now(dn.rainy) * Pace.busy()))
func _garage(i: int) -> void: var c: Car = cars[i]; c.mode = "off"; c.visible = false; c.speed = 0.0; c.global_position = Vector3(0, -80, i * 9)
func motors() -> int: return maxi(1, roundi(cars.size() * Bustle.road(dn.rainy) * Pace.busy()))
func on_screen(p: Vector3) -> bool: return cam.is_position_in_frustum(p + Vector3(0, 1, 0))

var _grid := {} # a hundred metres square -> the road nodes in it
func _respawn_car(c: Car, any := false) -> void:
	var pp := player.global_position if player.car == null else player.car.global_position
	if _grid.is_empty(): for i in town.nodes.size(): if not town.tadj[i].is_empty(): _grid.get_or_add(Vector2i(floori(town.nodes[i].x / 100.0), floori(town.nodes[i].z / 100.0)), []).append(i)
	var fast := town.fast.has(town.nearest_fast(pp)); var far := 300.0 if fast else 185.0; var l := []; var k0 := Vector2i(floori(pp.x / 100.0), floori(pp.z / 100.0)); var R := 3 if fast else 2
	for i in range(-R, R + 1): for j in range(-R, R + 1): l.append_array(_grid.get(k0 + Vector2i(i, j), []))
	if l.is_empty(): return
	for q in 18:
		var a: int = l.pick_random(); if fast and q < 10 and not town.fast.has(a): continue
		var b: int = town.tadj[a].pick_random(); var tt := randf_range(.1, .8); var p: Vector3 = town.nodes[a].lerp(town.nodes[b], tt); var d := p.distance_to(pp)
		if d < (25 if any else 50) or d > far or (d < (170.0 if fast else 90.0) and on_screen(p) and not any): continue
		if q < 8 and not any and not fast and (d < 105.0 or (p - pp).normalized().dot(-cam.global_basis.z) < .80): continue # first choice: coming along the road you are looking up
		if q >= 8 and d > 110.0 and not fast and randf() < .5: continue # the streets round you first
		if (town.fork[a] == 1 and town.nodes[a].distance_to(p) < 9.0) or (town.fork[b] == 1 and town.nodes[b].distance_to(p) < 13.0) and q < 14: continue # not in the middle of a junction
		if cars.any(func(o): return o != c and o.visible and o.global_position.distance_to(p) < (22.0 if fast else 14.0)): continue
		c.hp = 100; c.speed = 20.0 if town.fast.has(a) else 6.0; c.stuck = 0; c.visible = true; c.enter_traffic(town, a, b, tt); return
var zlive := {} ## crossings with somebody on them or waiting, and for how much longer that is known
func ride_free() -> bool: return inside == null
func zebra_by(p: Vector3, by: float, whole := false) -> int: ## the crossing whose kerb is this close. whole: or anywhere on it
	for i in town.zebras.size():
		var z: Array = town.zebras[i]; var m: Vector3 = z[0]; if absf(m.x - p.x) > 9.0 or absf(m.z - p.z) > 9.0: continue
		var a := Vector2(z[1].x, z[1].z); var b := Vector2(z[2].x, z[2].z); var q := Vector2(p.x, p.z)
		if (Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q) < by + .4) if whole else minf(q.distance_to(a), q.distance_to(b)) < by: return i
	return -1
func _traffic(dt: float) -> void:
	var pp := player.global_position if not player.car else player.car.global_position; var block: Array = cars + [player.car if player.car else player]
	if my_car: block.append(my_car)
	for p in pcars: if p.visible: block.append(p)
	block.append_array(buses.blockers()); block.append_array(rail.blockers()); block.append_array(cabs.blockers()); block.append_array(parked); block.append_array(mishaps.cars if mishaps else [])
	for p in peds: if p.visible and p.global_position.y - Hill.here(p.global_position.x, p.global_position.z) < -.04: block.append(p) # anyone in the road
	for i: int in zlive.keys(): zlive[i] -= dt; if zlive[i] <= 0.0: zlive.erase(i)
	if not player.car and ride_free(): var z := zebra_by(pp, 1.5, true); if z >= 0 and (player.velocity.length() < .6 or Town.on_road(pp.x, pp.z)): zlive[z] = .3
	var lot := motors()
	for i in cars.size():
		var c: Car = cars[i]; if c.mode == "player": continue
		var d: float = c.global_position.distance_to(pp)
		if i >= lot and (c.mode == "off" or (c.mode == "traffic" and d > 70.0 and not on_screen(c.global_position))): _garage(i); continue
		var lim := 310.0 if town.fast.has(c.node_a) else 200.0
		if c == taken: continue
		if c.mode == "off" and d < 190.0: continue
		if d > lim or (c.stuck > 14 and d > 30): _respawn_car(c)
		if c.mode == "traffic":
			c.late += dt; if d > 30.0 and c.late < .14 and (Engine.get_process_frames() + i) % (1 if d < 80.0 and on_screen(c.global_position) else 3) != 0: continue
			var ct := c.late; c.late = 0.0; c.near = d < 45.0; c.honk -= ct; c.traffic_step(ct, block); c.lights(dn_night()); c.crew(d)
	for i in parked.size():
		var c: Car = parked[i]
		if c.mode == "player": continue
		var d := c.global_position.distance_to(pp)
		if d > 120 and c != taken: parked.remove_at(i); c.queue_free(); break
		elif d < 25: c._settle(dt)
	if my_car and my_car.mode == "parked": my_car._settle(dt)
	if player.car == null and inside == null: # traffic is solid, and so are you
		for c in cars + pcars:
			if not c.visible or c.mode in ["off", "parked", "player"] or absf(c.speed) < .5 and c.mode == "traffic" and not c.honk > 0.0 and c.stuck < 1.5: continue
			var to: Vector3 = pp - c.global_position
			if to.length_squared() > 60.0: continue
			if absf(c.speed) > 3.4 and hits_car(c, pp): row.knocked(absf(c.speed), player.velocity.length() > 2.2 and player.inv_t <= 0.0) if player.inv_t <= 0.0 else null; player.struck((to.normalized() * .5 - c.global_basis.z * signf(c.speed)).normalized(), absf(c.speed)); c.speed *= .25; Au.play("crash", 1.3, -8)
			elif c.mode == "traffic" and c.stuck > 1.2 and c.honk <= 0.0 and -c.global_basis.z.dot(to.normalized()) > .7: c.honk = randf_range(2.5, 5.0); Au.play("horn", randf_range(.9, 1.15), -4); player.h.flex.act("flinch", .6); player.h.flex.shove(to.normalized(), .5)
func dn_night() -> float: return 1.0 if G.is_night() else 0.0
func refresh_car() -> void: # the car you own waits near home
	if my_car and player.car == my_car: leave_car()
	if my_car: my_car.queue_free(); my_car = null
	if G.s.car.is_empty(): return
	my_car = Car.make(G.s.car.type, G.s.car.col); my_car.owned = true; Dealers.tune(my_car, G.s.car.get("faults", [])); Motors.fitted(my_car, G.s.car.get("tune", [])); my_car.town = town; add_child(my_car); var hp: Vector3 = town.buildings[G.s.home].door if G.s.home >= 0 else town.places.flat.pos
	var o: Vector3 = town.buildings[G.s.home].out if G.s.home >= 0 else town.places.flat.out; var p := hp + o * 6.0
	for i in 14:
		if Town.on_road(p.x, p.z): break
		p += o
	p += o * 1.0; p.y = Town.height(p.x, p.z); my_car.global_position = p; my_car.rotation.y = atan2(-o.z, o.x)
	var at = G.s.car.get("at", null); if at is Array and at.size() == 3: my_car.global_position = Vector3(at[0], Town.height(at[0], at[1]), at[1]); my_car.rotation.y = at[2] # where he left it
	else: _left_car(my_car)

# ---------------------------------------------------------------- driving
const SHUNT := ["My car! That's my actual car!", "I've only just finished paying for that!", "Do you want to swap details, or shall I just cry?", "Brakes, mate! They're the middle one!", "That's coming out of your insurance.", "I had the cat in here!", "Oh, brilliant. Brilliant start to the day.", "Who taught you to drive?", "Right in the bumper. Right in it."]
func enter(c: Car, quiet := false) -> void:
	_took_car(c); player.car = c; c.mode = "player"; c.was_v = c.speed; if c.driver: c.driver.queue_free(); c.driver = null
	player.h.flex.stop(); player.h.hold(""); player.h.play("drive"); _sat(c); player.collision_layer = 0; player.collision_mask = 0; cam_yaw = c.rotation.y
	if not quiet: Au.play("dooropen")
	UI.pad.tip("Right thumb: GO and STOP. Left thumb steers.", 4) if not G.s.flags.has("drove") else null; G.s.flags.drove = true
func _sat(c: Car) -> void: # him, in the driving seat
	var x := c.body.global_transform * c.seat(); player.global_transform = Transform3D(Basis(x.basis.get_rotation_quaternion()), x.origin); player.scale = Vector3.ONE * .9
	if player.h is Hero: (player.h as Hero).locks.aboard(c.body)
func leave_car(at := Vector3.INF) -> void:
	var c := player.car
	if c == null: return
	var side := c.global_basis.x * 1.9
	if wall_between(c.global_position + Vector3(0, 1, 0), c.global_position + side + Vector3(0, 1, 0)): side = -side
	player.car = null; c.mode = "parked"; c.speed = 0; c.lat = 0; c.yawr = 0; c.lights(0); player.visible = true; player.scale = Vector3.ONE; player.rotation = Vector3.ZERO; player.h.play("idle"); player.collision_layer = 2; player.collision_mask = 3; place(c.global_position + side if at == Vector3.INF else at); player.rotation.y = c.rotation.y; cam_d = 5
	_left_car(c); if at == Vector3.INF: Au.play("door")
func _drive(dt: float) -> void:
	var c := player.car; var p := UI.pad; c.steer_in = p.move.x; c.throttle = 1.0 if p.held.has("gas") else 0.0; c.brake = 1.0 if p.held.has("brake") else 0.0; c.hand = p.held.has("hand") or p.held.has("jump")
	if not Motors.run_(self, c, dt): c.throttle = 0.0; if c.brake > 0.0 and c.speed < .3: c.brake = 0.0
	c.fast = Perk.w("dr_fast", 1.05); c.soft_ = Perk.w("dr_knock", .75); var imp := c.drive_step(dt, G.lvl("driving")); player.global_position = c.global_position; _sat(c); c.lights(dn_night())
	if c.bump > .05: Au.play("step", .55, linear_to_db(clampf(c.bump * 5.0, .1, 1))); kick(clampf(c.bump * .5, 0, .12)); c.speed *= 1.0 - clampf(c.bump * .30, 0, .12)
	if imp > 3.0:
		for q in cars: if q.mode == "traffic" and q.shaken < 3.0 and q.global_position.distance_to(c.global_position) < 6.5: q.bumped(q.global_position - c.global_position, imp); bark(q, SHUNT.pick_random(), 2.6); break
	if imp > 1.2: var fd := -c.global_basis.z * signf(c.speed if absf(c.speed) > .1 else 1.0); for sx in [-.6, 0.0, .6]: clatter.hit(c.global_position + fd * 2.3 + c.global_basis.x * sx, fd, maxf(imp, 5.0))
	if imp > 5: birds.startle(c.global_position, 25.0)
	if imp > 5: kick(clampf(imp * .02, .05, .4)); Au.play("crash", 1.0, linear_to_db(clampf(imp / 18.0, .2, 1)))
	if imp > 14: player.hurt(imp * .5, c.global_position)
	drive_xp += absf(c.speed) * dt
	if drive_xp > 260: drive_xp = 0; G.add_xp("driving", 14)
	if c.hp <= 0 and absf(c.speed) > .5: c.speed = move_toward(c.speed, 0, 10 * dt)
	if p.take("horn"):
		Au.play("horn"); birds.startle(c.global_position, 16.0)
		for q in peds: if q.visible and q.state in ["walk", "chat", "static", "spot"] and q.global_position.distance_to(c.global_position) < 14.0: var fl: Flex = q.h.loosen(); fl.active = true; fl.act("flinch", .8); fl.shove(q.global_position - c.global_position, .8); q.look_t = 1.5; fl.aim = c
	if p.take("exit") and absf(c.speed) < 9: acts.run("getout", null); return
	for q in peds + [dazza]: if absf(c.speed) > 4 and q.visible and not (q.state in ["down", "dead", "tumble"]) and hits_car(c, q.global_position): _run_over(q, c)
	for o in cops: if absf(c.speed) > 5 and o.visible and not (o.state in ["down", "dead"]) and hits_car(c, o.global_position): _run_over(o, c)
func hits_car(c: Car, p: Vector3) -> bool: var l := c.global_transform.affine_inverse() * p; return absf(l.x) < c.spec[1] * .5 + .3 and absf(l.z) < c.spec[0] * .5 + .3 and absf(l.y) < 2
func _run_over(q: Ped, c: Car) -> void:
	if q.fid != "": return
	var v := absf(c.speed); q.hurt(v * 7, c.global_position, v > 11); q.tossed(-c.global_basis.z * signf(c.speed), v); c.speed *= .8; kick(.25); Au.play("hit"); crime("Death by dangerous driving" if v > 11 else "Hit and run", 4.0 if v > 11 else 2.0, 40)

# ---------------------------------------------------------------- crime
var reports := []; var beat_t := 30.0 # calls on their way to the police: {t, n, sev, by, p}
## Can this person see him doing it? They have to be looking roughly his way, with nothing in between.
func eyes(q: Ped, pp: Vector3, r: float) -> bool:
	if not q.visible or q.state in ["down", "dead", "off", "tumble", "hands", "tell"]: return false
	r *= Weather.sight(self); var to := pp - q.global_position; var d := Vector2(to.x, to.z).length(); if d > r: return false
	if d > 2.6 and (-q.global_basis.z).dot(to / to.length()) < .05: return false
	return not wall_between(q.global_position + Vector3(0, 1.5, 0), pp + Vector3(0, 1.3, 0))
## Something illegal. Police who see it come straight away. Anybody else who sees it has to tell them first, and can be stopped. True if it was seen at all.
func crime(n: String, sev: float, radius := 22.0) -> bool:
	var pp := outside_pos(); var r := radius * Perk.w("sh_nobody", .85) * (1.0 - minf(.4, G.lvl("stealth") * .01)) * (.75 if G.is_night() else 1.0) * (.85 if Player.masked() else Famous.eyes()) * Coat.veil(); G.s.flags.masked_for = Player.masked() and (G.stars() == 0 or bool(G.s.flags.get("masked_for", false))) # wearing it for all of it, or it was no use
	for c in cops: if eyes(c, pp, maxf(r, 26.0)): _seen_by(n, sev); return true
	for c in pcars: if c.visible and c.global_position.distance_to(pp) < maxf(r, 30.0) * Weather.sight(self) and not wall_between(c.global_position + Vector3(0, 1.5, 0), pp + Vector3(0, 1.3, 0)): _seen_by(n, sev); return true
	for q in reports: if q.by and is_instance_valid(q.by) and q.by.state == "tell" and eyes_on(q.by, pp, r): q.more.append([n, sev]); return true # they are ringing already, and this goes in as well
	var by: Ped = null; var bd := 1e9
	for q in peds:
		if q.state == "fight" or q == dazza: continue
		var d: float = q.global_position.distance_to(pp); if d < bd and (eyes(q, pp, r) or (radius >= 40.0 and q.visible and d < radius * 1.3 and not q.state in ["down", "dead", "off", "hands", "tell"])): bd = d; by = q
	if by == null: return false
	by.tell(); reports.append({t = randf_range(5.5, 8.5) if G.stars() == 0 else 3.0, n = n, sev = sev, by = by, p = pp, more = []})
	if not G.s.flags.has("tip_w"): G.s.flags.tip_w = true; UI.pad.tip("Somebody saw that, and they're about to ring the police. Stop them, or be somewhere else.", 6)
	return true
func eyes_on(q: Ped, pp: Vector3, r: float) -> bool: return q.global_position.distance_to(pp) < r * 1.4
func _seen_by(n: String, sev: float) -> void: G.commit(n, sev); if not G.s.flags.has("tip_c"): G.s.flags.tip_c = true; UI.pad.tip("The police saw that. Get out of sight until the stars fade.", 6)
## Rung in later by whoever found out: a shop, a neighbour, the people who live there
func report(n: String, sev: float, secs: float) -> void: reports.append({t = secs, n = n, sev = sev, by = null, p = outside_pos(), more = []})
func _reports(dt: float) -> void:
	for i in range(reports.size() - 1, -1, -1):
		var q: Dictionary = reports[i]
		if q.by != null and (not is_instance_valid(q.by) or q.by.state != "tell"):
			reports.remove_at(i); if is_instance_valid(q.by) and q.by.state in ["down", "dead", "hands"]: UI.toast("That call isn't getting made.", UI.ACID)
			continue
		if inside and burgle.is_empty() and q.by == null: continue # indoors, minding his own business: it keeps
		q.t -= dt; if q.t > 0.0: continue
		reports.remove_at(i); if q.by: q.by.told()
		if q.by == null and outside_pos().distance_to(q.p) > 150.0: UI.toast("It's been reported. You're nowhere near it.", UI.TEAL); continue
		G.commit(q.n, q.sev); for m in q.more: G.commit(m[0], m[1])
		UI.toast("Reported to the police: " + (q.n as String).to_lower(), UI.CORAL)
## How it went, once he is back outside
func _away() -> void:
	if burgle.is_empty(): return
	if burgle.get("rung", false): return
	if burgle.get("seen", false) or (raid and raid.called): report("Burglary", 2.6, randf_range(18.0, 32.0)); UI.toast("They'll find another phone. Get well away from here.", UI.CORAL)
	elif burgle.got > 0: G.add_xp("stealth", 40 + 20 * int(burgle.tier)); UI.toast("Nobody saw a thing.", UI.ACID)
func _sill_out(sl: Dictionary) -> void:
	var room := inside; player.busy = 0.0; await steps(IN + sl.stand - sl.n * .12, .4); if inside != room: return
	var y0 := player.rotation.y; player.h.play("use", 1.5, true); Au.play("slide", 1.0, -6); var t := 0.0
	while t < .34: t += get_process_delta_time(); player.rotation.y = lerp_angle(y0, atan2(sl.n.x, sl.n.z), smoothstep(0, .3, t)); await get_tree().process_frame
func panic(p: Vector3, r: float) -> void:
	birds.startle(p, r)
	for q in peds: if q.visible and q.state in ["walk", "chat", "spot"] and q.global_position.distance_to(p) < r: q.state = "flee"; q.st = 1; q.h.hold("")
func fighting() -> bool: return nearest_foe(7.0, false, true) != null
func nearest_foe(r: float, aim: bool, hostile := false) -> Ped:
	var b: Ped = null; var bs := 1e9; var pp := player.global_position; var f := -Basis(Vector3.UP, cam_yaw).z if aim else -player.global_basis.z
	for q in peds + cops:
		if not q.visible or q.state in ["down", "dead", "off"]: continue
		if hostile and q.state != "fight": continue
		var d: Vector3 = q.global_position - pp; var L := d.length()
		if L > r: continue
		var s := L * (1.6 - f.dot(d.normalized())) - (3.0 if q.state == "fight" else 0.0)
		if aim and f.dot(d.normalized()) < .8: continue
		if s < bs: bs = s; b = q
	return b
func on_hit(q: Ped, sharp: bool) -> void:
	if q.has_meta("spar"): UI.pad.target_hp = q.hp / 60.0; UI.pad.target_name = "SPARRING"; return # nobody minds
	var fair := not q.cop and row.mine(q) and not sharp
	UI.pad.target_hp = q.hp / (60.0 if not q.cop else 95.0); UI.pad.target_name = "OFFICER" if q.cop else ("SOMEBODY'S NAN" if q.look.hair_col == 10 else "WEYMOUTH LOCAL"); npc_scan = 150
	if q.state == "dead": crime("Murder", 6.0, 40); G.s.stats.fights += 1; panic(q.global_position, 30)
	elif q.state == "down": (null if fair else crime("Assault", 1.2)); G.s.stats.fights += 1; G.add_xp("brawling", 40); slow = .5
	elif not fair: crime("Assaulting an officer" if q.cop else ("Wounding" if sharp else "Assault"), 1.6 if q.cop else (1.6 if sharp else .5), 16)
	if G.lvl("brawling") >= 15 and G.s.weapon == "" and player.hits >= (2 if Perk.on("br_show") else 3) and q.hp > 0 and q.hp < 24: _showtime(q)
func _showtime(q: Ped) -> void:
	player.hits = 0; busyact = true; await UI.splash("SHOWTIME", "Finish them", UI.ACID, .75); busyact = false; q.hurt(999, player.global_position); smack(q.global_position + Vector3(0, 1.4, 0), true); panic(q.global_position, 16); G.add_xp("brawling", 60); on_hit(q, false)

func police_near() -> bool: return hunt.ago < 1.3 or hunt.guest != null ## they have eyes on him, or had a moment ago
func _police(dt: float) -> void:
	var st := G.stars(); var pp := player.global_position; bust = maxf(0, bust - dt * .16)
	for c in cops: if c.visible and c.state == "walk" and st > 0 and c.global_position.distance_to(pp) < 45 and eyes(c, pp, 45.0) and hunt.ago < 40.0: c.state = "fight"
	hunt.tick(dt); turf.tick(dt)
	for c in cops: if c.visible and (c.global_position.distance_to(pp) > 80.0 or st == 0 and c.global_position.distance_to(pp) > 50 or c.state in ["down", "dead"] and c.st > 12) and not on_screen(c.global_position): c.visible = false; c.state = "off"; hunt.U.erase(c)
	if st == 0:
		beat_t -= dt; if beat_t <= 0.0: beat_t = randf_range(70, 170) * (.7 if G.is_night() else 1.0); _beat()
		for c in pcars:
			if c.visible: c.flash(false)
			if c.visible and c.global_position.distance_to(pp) > 70: c.visible = false; c.global_position.y = -160; hunt.crew.erase(c)
		bust = 0; return
	if bust >= 1.0 and not busyact: arrest()
	UI.pad.boss = bust
func _beat() -> void: ## an officer on foot, out of sight round a corner, going about the day
	if cops.any(func(c): return c.visible): return
	var pp := player.global_position
	for q in 12:
		var a := randf() * TAU; var p := pp + Vector3(cos(a), 0, sin(a)) * randf_range(32, 46); if on_screen(p): continue
		var c: Ped = cops[0]; c.reset(); c.armed = false; c.global_position = p; c._rejoin(); p = c.lp(c.along); if on_screen(p) or p.distance_to(pp) < 24 or p.distance_to(pp) > 49: c.state = "off"; c.visible = false; continue
		p.y = Town.height(p.x, p.z); c.global_position = p; c.visible = true; c.state = "walk"; return
func _chase(c: Car, dt: float) -> void:
	c.flash(true); var tgt := player.global_position if hunt.ago < .8 else hunt.at; var d := c.global_position.distance_to(tgt); var goal := tgt
	if d > (30.0 if player.car else 16.0) and c.rev <= 0: # far away: follow the road graph exactly
		c.replan -= dt
		if c.path.is_empty() or c.replan <= 0:
			c.replan = 3.0; c.path = route(c.global_position, tgt)
			if c.path.size() > 1 and (c.path[1] - c.global_position).dot(c.path[0] - c.global_position) < 0 or (c.path.size() > 1 and c.global_position.distance_to(c.path[0]) < 6): c.path.pop_front()
		var n: Vector3 = c.path[0]; var to := n - c.global_position; to.y = 0; var left := to.length()
		c.speed = move_toward(c.speed, clampf(6.0 + left * .7, 9.0, 25.0), 16.0 * dt); var h := to.normalized(); var np := c.global_position + h * minf(c.speed * dt, left); np.y = Town.height(np.x, np.z); c.global_position = np
		c.rotation.y = lerp_angle(c.rotation.y, atan2(-h.x, -h.z), 1.0 - exp(-dt * 7)); c._spin(dt, 0)
		if left < 2.5 and c.path.size() > 1: c.path.pop_front()
		if left > 2.5 or c.path.size() > 1: return
	c.path = []
	var l := c.global_transform.affine_inverse() * goal; var ang := atan2(l.x, -l.z); c.steer_in = clampf(ang * 1.8, -1, 1); c.stuck = c.stuck + dt if absf(c.speed) < 1.2 else maxf(0, c.stuck - dt)
	var lim := 30.0
	if absf(ang) > .35: lim = minf(lim, 9.0)
	if absf(ang) > 1.1: lim = 5.0
	c.throttle = 1.0 if c.speed < lim else 0.0; c.brake = 1.0 if c.speed > lim + 2.0 else 0.0
	if not player.car and d < 9: c.throttle = 0; c.brake = 1.0 if c.speed > 1 else 0.0; c.stuck = 0
	if c.stuck > 1.2: c.stuck = 0; c.rev = 1.4; c.path = []
	if c.rev > 0: c.rev -= dt; c.stuck = 0; c.throttle = 0; c.brake = 1; c.steer_in *= -1
	c.drive_step(dt, 20)
	if player.car and d < 5.5 and absf(player.car.speed) < 2.2: bust += dt * .4
var _roads: AStar3D ## every junction, joined by how far it is to drive, not by how many junctions there are
func roads() -> AStar3D:
	if _roads == null:
		_roads = AStar3D.new(); _roads.reserve_space(maxi(1, town.nodes.size()))
		for n in town.nodes.size(): _roads.add_point(n, town.nodes[n])
		for n in town.nodes.size():
			for x in town.adj[n]: _roads.connect_points(n, x, false)
	return _roads
func road_far(a: Vector3, b: Vector3) -> float: ## metres by road, or INF if there is no way
	var l := roads().get_point_path(town.nearest_node(a), town.nearest_node(b)); if l.is_empty(): return INF
	var d := a.distance_to(l[0])
	for i in range(1, l.size()): d += l[i - 1].distance_to(l[i])
	return d
func route(a: Vector3, b: Vector3) -> Array:
	var e := town.nearest_node(b); var o := Array(roads().get_point_path(town.nearest_node(a), e))
	var bp := Vector3.INF # finish at the spot on the road nearest the target, not at the junction
	for x in town.adj[e]:
		var q2 := Geometry3D.get_closest_point_to_segment(b, town.nodes[e], town.nodes[x])
		if q2.distance_to(b) < bp.distance_to(b): bp = q2
	if bp != Vector3.INF: o.append(bp)
	return o
func _hazards(dt: float) -> void:
	npc_scan -= 1
	if npc_scan <= 0: UI.pad.target_hp = -1
	mug_cd -= dt
	if mug_cd <= 0: # the dodgy end of town after dark
		var full: bool = not Carry.haul().is_empty(); mug_cd = randf_range(80, 170) * (.6 if full else 1.0); var p := player.global_position; var pq := Bend.back(p.x, p.z); var rough: bool = pq.x < -70 and pq.y < -130
		if inside == null and rough and (G.is_night() or full and G.h() > 16.0 and randf() < .5 or full and randf() < .12) and not player.car and not rides.on and G.stars() == 0:
			for q in peds: if q.visible and q.state == "walk" and q.global_position.distance_to(p) < 24: q.state = "fight"; q.nerve = 1; q.hp = 55; row.start(q, "mug"); UI.toast("\"%s\"" % ("Been shopping, have we? Leave the bags." if full else "Oi. Phone. Wallet. Now."), UI.CORAL); break

func on_player_down() -> void:
	await get_tree().create_timer(1.6).timeout
	if G.stars() > 0 and police_near(): arrest(); return
	await harm.out()
func clear_heat() -> void: reports.clear(); G.charges.clear(); G.set_wanted(0); bust = 0; _hide_cops()
func _hide_cops() -> void: hunt.clear(); for c in cops: c.visible = false; c.state = "off"; c.global_position = Vector3(0, -50, 0)
func clear_pcars() -> void: for c in pcars: c.visible = false; c.flash(false); c.global_position = Vector3(0, -160, 0)
func arrest() -> void:
	busyact = true; player.dead = false; Au.play("cuffs")
	if player.car: leave_car()
	player.h.play("cuffed"); await get_tree().create_timer(.5).timeout; burgle = {}; await acts.court(); clear_heat(); clear_pcars(); player.h.play("idle"); busyact = false

# ---------------------------------------------------------------- effects
func kick(a: float) -> void: shake = minf(.6, shake + a); Input.vibrate_handheld(int(a * 140)) if OS.get_name() == "Android" and G.settings.shake else null
func _burst(p: Vector3, n: int, col: Color, sp: float, sz: float, life: float, grav := -9.0) -> void:
	var c := CPUParticles3D.new(); c.one_shot = true; c.explosiveness = 1; c.amount = n; c.lifetime = life; c.direction = Vector3.UP; c.spread = 85; c.initial_velocity_min = sp * .5; c.initial_velocity_max = sp; c.gravity = Vector3(0, grav, 0); c.scale_amount_min = .5; c.scale_amount_max = 1.2; var b := BoxMesh.new(); b.size = Vector3.ONE * sz; var mt := StandardMaterial3D.new(); mt.albedo_color = col; mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; b.material = mt; c.mesh = b; add_child(c); c.global_position = p; c.emitting = true; get_tree().create_timer(life + .3).timeout.connect(c.queue_free)
func blood(p: Vector3, k: float) -> void: _burst(p, int(8 + 18 * k), Color("b3001e"), 3.2, .05, .7)
func muzzle(p: Vector3) -> void: _burst(p, 9, Color("ffd23f"), 5, .07, .12, 0)
var _bark: Label3D
func bark(who: Node3D, l: String, t := 1.9) -> void: # a line over somebody's head
	if _bark and is_instance_valid(_bark): _bark.queue_free()
	var b := Label3D.new(); _bark = b; b.text = l; b.font = UI.F_BODY; b.font_size = 52; b.pixel_size = .0030; b.outline_size = 22; b.modulate = Color.WHITE; b.outline_modulate = Color(.03, .05, .09, .95); b.billboard = BaseMaterial3D.BILLBOARD_ENABLED; b.no_depth_test = true; b.width = 620; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	who.add_child(b); b.position = Vector3(0, 2.02, 0); b.scale = Vector3.ONE * .3; var tw := b.create_tween(); tw.tween_property(b, "scale", Vector3.ONE, .14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(t); tw.tween_property(b, "modulate:a", 0.0, .25); tw.parallel().tween_property(b, "outline_modulate:a", 0.0, .25); tw.tween_callback(b.queue_free)
var front: Ped; var front_t := 0.0
func front_of(q: Ped) -> Ped: ## whose go it is. The rest wait their turn round the edge
	if not is_instance_valid(front) or front.state != "fight" or not front.visible or t > front_t or front.global_position.distance_to(player.global_position) > 6.0: front = q; front_t = t + randf_range(2.0, 3.4)
	return front
var turn := -9.0; var hold_t := 0.0 ## when somebody last had a go at him; how long the blow is held for
var _clear_: Array = []
func _view() -> void: ## nobody stands between you and a fight
	for q in _clear_: if is_instance_valid(q): q.h.visible = true
	_clear_.clear(); if player.car or not (player.sights or fighting()): return
	var a := cam.global_position; var ab := player.global_position + Vector3(0, 1.2, 0) - a; var L := ab.length(); var d := ab / maxf(L, .01)
	for q: Ped in peds:
		if not q.visible or q.state in ["fight", "down", "dead"]: continue
		var to := q.global_position + Vector3(0, 1.2, 0) - a; var k := to.dot(d); if k < -.5 or k > L - .25: continue
		if (to - d * k).length() < .62: q.h.visible = false; _clear_.append(q)
func stop_(s: float) -> void: hold_t = maxf(hold_t, s)
func tracer(a: Vector3, b: Vector3) -> void:
	var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = Vector3(.018, .018, a.distance_to(b)); m.mesh = x; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(1, .93, .62, .85); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m); m.global_position = (a + b) * .5; if a.distance_to(b) > .2: m.look_at(b, Vector3.UP if absf((b - a).normalized().y) < .98 else Vector3.RIGHT)
	var tw := m.create_tween(); tw.tween_property(mt, "albedo_color:a", 0.0, .09); tw.tween_callback(m.queue_free)
func smack(p: Vector3, big: bool) -> void:
	var l := Label3D.new(); l.text = ["WHACK", "THUD", "CRACK", "OOF", "SMACK"].pick_random() if not big else ["KA-BOSH", "NIGHT NIGHT", "GOOD NIGHT, IRENE"].pick_random(); l.font = UI.F_TITLE; l.font_size = 90; l.pixel_size = .0042 if not big else .0062; l.outline_size = 28; l.modulate = UI.ACID if not big else UI.CORAL; l.outline_modulate = UI.INK; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; add_child(l); l.global_position = p + Vector3(randf_range(-.3, .3), .35, 0); var tw := l.create_tween(); l.scale = Vector3.ONE * .4; tw.tween_property(l, "scale", Vector3.ONE, .08); tw.tween_property(l, "position:y", l.position.y + .5, .35); tw.tween_callback(l.queue_free)

# ---------------------------------------------------------------- interiors
## Closing time: a word ten minutes before, and then the lights go off and he is shown out.
var shop_t := 0.0; var warned := ""
func _closing() -> void:
	if inside == null or busyact or in_home != -1 or not burgle.is_empty() or raid != null or not Hours.keeps(in_key) or Hours.always(in_key, in_place): return
	var key: String = in_key if DB.BIZ.has(in_key) else str(in_place.get("uid", in_key)); if G.s.biz.has(key) or on_shift(): return # nobody throws the owner out
	var m := Hours.left(in_key, in_place); var tag := "%s:%d" % [in_key, G.s.day]
	if m > 0.0: in_place.opened = true
	elif not in_place.get("opened", false): return # it was shut when he came in: a scene, or he has no business being here anyway
	if m <= 0.0: UI.toast("They're shutting. Out you go", UI.MUTE); acts.trade.basket = {}
	if m <= 0.0: await go_out()
	elif m <= 10.0 and warned != tag: warned = tag; Au.play("tick"); UI.toast("Last orders. They shut in %d minutes" % maxi(1, int(m)) if in_key in ["pub", "club", "kipper"] else "\"We're shutting in %d minutes, everybody\"" % maxi(1, int(m)), UI.CORAL)
func open_now(k: String, pl := {}) -> bool: return Hours.open(k, pl)
func hours(k: String, pl := {}) -> String: return Hours.say(k, pl)
const ICON := {boot = "cash", bootsell = "cash", shelter = "relax", catch = "cash", fish = "relax", touch = "relax", biketake = "bike", bikecut = "wrench", bikepick = "lock", bikelook = "lock", bikeback = "bike", bikelenny = "bike", lotcar = "car", swapcar = "car", sight = "people", exit = "exit", exitwin = "climb", cabin = "car", fixer = "wrench", petrol = "car", cab = "relax", prizes = "shop", hearing = "law", dosleep = "bed", dotune = "music", practise = "music", selfie = "talk", noselfie = "exit", gigpub = "music", gigneon = "music", dorelax = "relax", dosit = "relax", dolie = "bed", getup = "exit", roughsleep = "sleep", camp = "tent", meter = "bolt", topup = "cash", socket = "bolt", charger = "bolt", date = "people", stranded = "wrench", workshop = "wrench", enter = "enter", shut = "shut", flat = "home", myhouse = "home", openhouse = "enter", usekey = "key", burgle = "lockpick", knock = "knock", snatch = "phone", viewing = "key", backwin = "window", backdoor = "enter", climb = "climb", car = "car", cars = "car", chat = "talk", friend = "talk", viewtalk = "talk", supplier = "deal", deal = "deal", pick = "pick", rob = "rob", mug = "knife", holdup = "gun", pet = "pet", shiftend = "clock", bedsits = "home", shiftlog = "list",
	telly = "relax", fridge = "cook", phoneshop = "shop", bikeshop = "shop", paper = "paper", lotto = "paper", geton = "bike", getoff = "exit", broken = "wrench", carboot = "boot", carwindow = "smash", bootown = "boot", chop = "cash", chatin = "talk", aboutbiz = "biz", keys = "key", shop = "shop", work = "work", library = "study", homestudy = "study", exam = "study", board = "trophy", sleep = "sleep", washself = "wash", wash = "wash", train = "gym", homegym = "gym", relax = "relax", cook = "cook", bank = "cash", pawn = "cash", caution = "cash", safe = "safe", style = "style", heal = "heal", jobs = "work", estate = "home", portfolio = "home", bizlist = "biz", biz = "biz", decorate = "deco", furnhelp = "deco", dance = "music", cage = "fight", barfight = "fight", poolbet = "cash", casino = "cards"}
static func icon_for(act: String) -> String:
	var p := act.split(":"); if p.size() > 1: var x: String = {"shop:pub": "drink", "shop:club": "drink", "shop:offie": "drink", "shop:chippy": "food", "shop:kebab": "food", "shop:cafe": "food", "style:hair": "hair", "style:salon": "hair", "casino:roulette": "wheel", "cab:fruit": "dice"}.get(":".join(p.slice(0, 2)), ""); if x != "": return x
	return "study" if p[0] == "class" else ICON.get(p[0], "enter")
func _drop_inside() -> void:
	raid = null; if inside: inside.queue_free(); inside = null
	hunt._shed(); town.visible = true; in_home = -1; Bills.van = false; dn.indoor = false; dazza.visible = true
func go_in(key: String, pl: Dictionary, tier := 0, home := -1, burg := false, wipe := true, who := -1, spot = null, look := Vector3.ZERO) -> void:
	busyact = true; Crumbs.drop("going into " + key)
	if wipe: Au.play("dooropen"); await UI.close_wipe(.34)
	raid = null; if inside: inside.queue_free()
	if key == "home" and (who if who >= 0 else home) >= 0 and town.buildings[who if who >= 0 else home].kind == "static": tier = 0 # one room and a bathroom you can touch both sides of
	inside = Lobby.new() if key == "lobby" else Interior.new(); add_child(inside); inside.position = IN; inside.dark = burg; if key == "home" and home == -1 and who >= 0: inside.style = pl.style if str(pl.get("style", "")) != "" else acts.doors.who(town.buildings[who]).k
	if home == -2 and not burg and not G.s.furn.has("-2"): G.s.furn["-2"] = Plan.bare()
	if home == -2 and not burg and G.s.furn.has("-2"): Charger.budge(G.s.furn["-2"])
	var layout: Array = G.s.furn.get(str(home), []) if home != -1 and not burg else []; inside.at = pl.get("n", 0); inside.set("own", home if key == "home" and not burg else -1); inside.build(key, tier, layout, burg, who if who >= 0 else home); in_key = key; in_place = pl; in_home = home; Bills.van = home == -3 or pl.has("stay"); town.visible = false; dn.indoor = true
	for a in [peds, cars, parked, cops, pcars, [dazza, my_car, life, herds, parking, trains, rail, buses, cabs, fixer, dates, tales, camp, boot]]: for q in a: if q: q.visible = false
	if spot != null: inside.spawn = spot; inside.way = -look
	place(IN + inside.spawn); player.rotation.y = 0; cam_yaw = 0; cam_pitch = -.30; cam_d = 6; player.sneaking = false; dn.apply(G.h(), IN)
	var sl: Dictionary = inside.sill() if burg and who >= 0 and town.buildings[who].has("back") else {}; in_place = pl.duplicate()
	if not sl.is_empty(): inside.pts.append({pos = sl.stand, label = "CLIMB OUT", act = "exitwin", r = .85, room = sl.room}); in_place.sill = sl # both ways out always work
	if not sl.is_empty() and pl.get("via", "") == "window":
		in_place.pos = town.buildings[who].door; in_place.out = town.buildings[who].out
		inside.spawn = sl.stand; place(IN + sl.stand - sl.n * .22); player.rotation.y = atan2(-sl.n.x, -sl.n.z); cam_yaw = player.rotation.y; player.sneaking = true
		_camera(1.0); if wipe: Au.play("stepin", 1.0, 2); UI.open_wipe(.34); await steps(IN + sl.stand, .5)
	elif wipe: # in through the door, which closes behind him
		var to := IN + inside.spawn; player.global_position = to + inside.way; player.rotation.y = atan2(inside.way.x, inside.way.z); if inside.front and inside.way.z > .5: inside.front.rotation.y = -1.45
		_camera(1.0); UI.open_wipe(.34); await steps(to, .62); inside.swing(false, .30)
	if home != -1 and not burg and not Carry.haul().is_empty(): await Carry.unpack(self)
	busyact = false; hunt.went_in(in_place.pos if in_place.has("pos") else outside_pos())

## Walks him to a spot by himself, a few steps, for doors and short scenes.
var _walk := 0 # only the latest walk goes on; being put somewhere else ends it
func steps(to: Vector3, secs: float) -> void:
	_walk += 1; var me := _walk
	var a := player.global_position; var d := to - a; d.y = 0.0; if d.length() < .05: return
	var y0 := player.rotation.y; var y1 := atan2(-d.x, -d.z); var t := 0.0; player.velocity = Vector3.ZERO; player.h.flex.feet = true; player.h.flex.floor_y = a.y if inside else NAN
	while t < secs and me == _walk:
		var dt := get_process_delta_time(); t += dt; var g := clampf(t / secs, 0, 1); player.global_position = a.lerp(Vector3(to.x, a.y, to.z), g); player.rotation.y = lerp_angle(y0, y1, smoothstep(0, .5, g)); player.h.go(maxf(d.length() / secs, .8)); _camera(dt); await get_tree().process_frame
	if me == _walk: player.h.play("idle")
func _step_out() -> void: # hand to the handle, door swings away, off he goes
	if inside == null: return # already put outside by an arrest, a hospital bed or a load
	var room := inside; var z := IN.z + inside.size.y * .5; var at := Vector3(IN.x + .02, player.global_position.y, z - .62); var d := player.global_position.distance_to(at); if d > 2.2 or player.dead: return
	if d > .22: await steps(at, clampf(d / 1.7, .16, .9))
	var y0 := player.rotation.y; player.h.play("use", 1.7, true); var t := 0.0
	while t < .26: t += get_process_delta_time(); player.rotation.y = lerp_angle(y0, PI, smoothstep(0, .2, t)); await get_tree().process_frame
	if inside != room: return # taken somewhere else while his hand was on the handle
	Au.play("dooropen"); inside.swing(true, .36); t = 0.0
	while t < .14: t += get_process_delta_time(); await get_tree().process_frame
	if inside == room: steps(at + Vector3(0, 0, 1.5), .95)
func go_out(win := false) -> void:
	if inside == null: return
	if acts.trade.count() > 0 and not await acts.trade.at_door():
		if inside: player.position.z -= .9
		return
	busyact = true; Crumbs.drop("coming out of " + in_key); var sl: Dictionary = in_place.get("sill", {}) if win else {}
	if sl.is_empty(): await _step_out()
	else: await _sill_out(sl)
	if inside == null: busyact = false; return
	if sl.is_empty() and (inside.front == null or inside.front.rotation.y > -.01): Au.play("door")
	if in_place.has("hall"): # out of a shop in the mall is the mall; out of a hotel room is the hotel
		var pl := in_place; if inside.back: inside.back.left()
		await go_in(pl.hall, town.places[pl.hall], 0, -1, false, true, -1, pl.spot, pl.look); if pl.has("stay"): Stays.out(self)
		return
	if in_key == "home" and in_home == -2 and G.stars() <= 0: Lobby.top = true; await go_in("lobby", town.places.flat); return # out of the flat is the landing, not the street
	await UI.close_wipe(.34); var p: Vector3 = in_place.pos; var o: Vector3 = in_place.get("out", Vector3.FORWARD); if win and burgle.has("id"): var bb: Dictionary = town.buildings[int(burgle.id)]; p = bb.back.win; o = -bb.out
	if inside.back: inside.back.left()
	var kept: bool = in_place.has("stay")
	_drop_inside(); _away(); burgle = {}; if kept: Stays.out(self)
	place(p + o * .3); player.rotation.y = atan2(-o.x, -o.z); cam_yaw = player.rotation.y; cam_pitch = -.2; hunt.came_out(p, in_place.pos, in_place.get("out", o), win)
	if my_car: my_car.visible = true
	fill_streets()
	for c in cars: c.visible = c.mode != "off"
	for c in parked: c.visible = true
	parking.visible = true; trains.visible = true; rail.visible = true; buses.visible = true; cabs.visible = true; fixer.visible = true; dates.visible = true; tales.visible = true; camp.visible = true; boot.visible = true
	refresh(); var out_ := player.global_position; player.global_position = out_ - o * .5; UI.open_wipe(.34); await steps(out_, .36); busyact = false; G.save()
func home_tier(id: int) -> int: return 0 if id < 0 else int(town.buildings[id].tier)
func go_home(instant := false) -> void:
	var id: int = G.s.home; var b: Dictionary = town.places.flat if id < 0 else {pos = town.buildings[id].door, out = town.buildings[id].out, name = town.buildings[id].addr}
	await go_in("home", b, home_tier(id), id if id >= 0 else -2, false, not instant)
	if in_home == -2: in_home = -2
func rebuild_home() -> void: var p := player.position; var y := player.rotation.y; var cy := cam_yaw; await go_in("home", in_place, home_tier(in_home), in_home, false, false); player.position = p; player.rotation.y = y; cam_yaw = cy

func _burgle(dt: float) -> void:
	npc_scan = 5; burgle.t -= dt; if raid: raid.tick(dt)
	if burgle.is_empty(): return
	var sus := raid.most() if raid else 0.0; UI.pad.target_hp = -1.0
	if burgle.get("rung", false): UI.pad.target_hp = 1.0 - burgle.over / 22.0; UI.pad.target_name = "POLICE ON THE WAY"
	elif sus > .02: UI.pad.target_hp = sus; UI.pad.target_name = "THEY'RE NOTICING YOU" if raid.folk.any(func(o): return not o.trusts) else "WATCH YOUR HANDS"
	elif burgle.why != "back" and burgle.t < 120.0: UI.pad.target_hp = burgle.t / minf(burgle.max, 120.0); UI.pad.target_name = "ALARM" if burgle.why == "alarm" else "SOMEBODY WILL HAVE HEARD"
	if burgle.t <= 0 and burgle.why == "back" and raid: burgle.t = INF; raid.arrive()
	if burgle.t <= 0 and not burgle.get("rung", false): burgle.rung = true; UI.toast("Someone's rung 999. RUN.", UI.CORAL); Au.play("alarm"); G.commit("Burglary", 3.5); burgle.t = 0.0
	if burgle.get("rung", false): burgle.over = burgle.get("over", 0.0) + dt
	if burgle.get("over", 0.0) > 22.0: arrest()

# ---------------------------------------------------------------- context actions
static func gone(q) -> bool: return typeof(q) == TYPE_OBJECT and not is_instance_valid(q) ## what was on offer has been taken away since
func _buttons() -> void:
	var p := UI.pad
	for i in ctx_acts.size(): if p.take("ctx%d" % i):
		var a: Array = ctx_acts[i]; p.hit.clear(); if gone(a[2]): ctx_t = 0.0; return
		if not aim.act(a[1], a[2]): acts.run(a[1], a[2])
		return
	if p.take("use"): # one big button: do the first thing on offer, or choose whatever is nearest
		p.hit.clear()
		if ctx_acts.is_empty():
			if aim.grab(): Au.play("tick")
			return
		var a: Array = ctx_acts[0]; if gone(a[2]): ctx_t = 0.0; return
		if not aim.act(a[1], a[2]): acts.run(a[1], a[2])
		return
	if p.take("phone"): acts.run("phone", null)
	elif p.take("map"): acts.run("map", null)
	elif p.take("swap"): acts.swap()
	elif p.take("mask"): player.mask()
	elif p.take("missions"): acts.run("missions", null)
	elif p.take("hood"): acts.run("hood", null)
	elif p.take("coat"): acts.run("coat", null)
	elif p.take("free"): acts.run("free", null)
	p.hit.erase("ctx0"); p.hit.erase("ctx1")
func on_shift() -> bool: return int(G.s.flags.get("onshift", -1)) == G.s.day and not G.s.flags.has("clocked") and open_now("costless")
static func _l(r) -> Array: return r if r is Array else [] # one thing going wrong must never take the doors and the people with it
var _sh := []; var _shp := Vector3.INF
func _shops(pp: Vector3) -> Array: ## the ones in this street, looked up again every ten metres
	if _shp.distance_squared_to(pp) > 100.0: _shp = pp; _sh = town.shops.filter(func(q): return q.pos.distance_squared_to(pp) < 400.0)
	return _sh
func _context() -> void:
	var o := []; var pp := player.global_position; var wl = acts.doors.climbable(.95 + Vector2(player.velocity.x, player.velocity.z).length() * .24) if player.car == null and not rides.on and inside == null else {}; player.ahead = wl if wl is Dictionary else {}
	if player.car:
		var yd := Motors.yard(self); if player.car != my_car and yd.distance_to(pp) < 14.0 and absf(player.car.speed) < 1.5: o.append(["SELL IT TO LENNY", "chop", null, UI.CORAL, "Cash, no questions"])
		if Motors.at_pump(self, player.car): o.append(["FILL UP", "petrol", null, UI.ACID, "It takes " + Motors.juice(player.car)])
		elif Motors.at_charger(self, player.car): o.append(["PLUG IN", "plug", null, UI.TEAL, "%d%% charged" % int(Motors.fuel(self, player.car) * 100.0) if Motors.juice(player.car) == "electric" else "Electric cars only"])
		if absf(player.car.speed) < .6 and (Motors.fuel(self, player.car) <= 0.0 or Motors.wrong(self, player.car) < 0.0 or player.car == my_car and G.s.car.get("broke", false)): o.append(["IT WON'T GO", "stranded", null, UI.CORAL])
	elif rides.on: pass
	elif not Settle.on.is_empty(): o = Settle.ctx(self)
	elif inside:
		var b = null; var bd := 99.0
		var at = inside.room_at(pp - IN)
		for q in inside.pts:
			var d: float = Vector2(q.pos.x + IN.x - pp.x, q.pos.z + IN.z - pp.z).length() - q.r
			if d >= 0 or (q.get("room", -1) != -1 and q.room != at): continue
			if q.get("first", false): d -= 2.0
			if d < bd: bd = d; b = q
		if b: o.append([b.label, b.act, b, UI.PAPER if b.act != "exit" else UI.ACID])
		if b and burgle.is_empty(): # two things within reach: both can be chosen
			var c = null; bd = 99.0
			for q in inside.pts: var d: float = Vector2(q.pos.x + IN.x - pp.x, q.pos.z + IN.z - pp.z).length() - q.r; if d < 0 and d < bd and q.act != b.act and (q.get("room", -1) == -1 or q.room == at): bd = d; c = q
			if c: o.append([c.label, c.act, c, UI.PAPER if c.act != "exit" else UI.ACID])
		if b and not b.act.begins_with("exit") and not burgle.is_empty(): for q in inside.pts: if q.act.begins_with("exit") and Vector2(q.pos.x + IN.x - pp.x, q.pos.z + IN.z - pp.z).length() < q.r: o.append([q.label, q.act, q, UI.ACID]) # the way out never hides behind a laptop
		var cl = raid.caller(pp) if raid else null; if cl: o.push_front(["TAKE THE PHONE OFF THEM", "snatch", cl, UI.CORAL])
		if aim.on: o = aim.options() + o
		if in_key == "home" and in_home != -1 and burgle.is_empty() and o.is_empty(): o.append(["DECORATE", "decorate", null, UI.TEAL])
	else:
		o.append_array(_l(tales.ctx(pp))); o.append_array(_l(outwork.ctx(pp))); o.append_array(_l(camp.ctx(pp))); o.append_array(_l(boot.ctx(pp))); o.append_array(_l(dates.ctx(pp))); o.append_array(_l(row.ctx(pp)))
		if fixer.near(pp): o.append(["THE MAN WITH THE VAN", "fixer", null, UI.TEAL, "Phones, cheap"])
		if cabs.can_board(pp): o.append(["GET IN", "cabin", null, UI.ACID, "To " + str(cabs.stops[1].nm)])
		if rail.near(pp) > 0: o.append(["GET A TRAIN", "railgo", rail.near(pp), UI.ACID, "Tickets from " + G.gbp(3.2)])
		if buses.can_board(pp): o.append(["BOARD THE BUS", "busboard", null, UI.ACID, G.gbp(Buses.FARE)])
		if Motors.lost_near(pp): o.append(["PICK UP THE KEYS", "lostkeys", null, UI.ACID, "Somebody dropped them"])
		var shift: bool = on_shift() and town.places.costless.pos.distance_to(pp) < 9.0
		# whoever has been chosen comes first. Without choosing: only pockets, behind somebody's back at a crouch or once they are on the floor
		if aim.on: o = aim.options()
		elif turf.hot(): o = turf.ctx()
		var fw := -player.global_basis.z
		for q: Ped in peds:
			if not o.is_empty() or not q.visible or q.robbed or not (q.state in ["down", "dead", "hands", "walk", "spot", "chat", "static"]): continue
			var to: Vector3 = q.global_position - pp; if absf(to.y) > 1.6: continue
			to.y = 0; var d := to.length(); if d > 2.1 or (d > .8 and fw.dot(to / d) < .35): continue
			if q.state in ["down", "dead"]: o.append(["GO THROUGH POCKETS", "rob", q, UI.CORAL])
			elif q.state == "hands": o.append(["TAKE THEIR WALLET", "rob", q, UI.CORAL])
			elif player.sneaking and (to / maxf(d, .01)).dot(-q.global_basis.z) > .3: o.append(["PICKPOCKET", "pick", q, UI.CORAL, "They haven't noticed you"])
		var gate := []
		if o.is_empty() or o[0][1] != "pick":
			var k := ""; var kd := 2.4 # the nearest door, not every door in reach
			for j in town.places: var d: float = town.places[j].pos.distance_to(pp); if d < kd + (3.0 if j in Sights.AT else 0.0) and (j in ["flat", "clock"] or Sights.AT.has(j) or Interior.has(j)): kd = d; k = j
			var pl := {}; if k != "": pl = town.places[k]
			for q in _shops(pp): var d: float = q.pos.distance_to(pp); if d < kd - .01: kd = d; k = q.k; pl = q
			if k != "":
				if k == "flat": gate.append(["GO IN", "enter:lobby", pl, UI.ACID, "Gull Court" + ("  ·  home" if G.s.home < 0 else "")])
				elif k == "clock": gate.append(["BURGER VAN PITCH", "biz:van", pl, UI.PAPER])
				elif Sights.AT.has(k): gate.append([Sights.AT[k][0], "sight:" + k, pl, UI.ACID, pl.name + "  ·  " + Sights.when(k)])
				elif open_now(k, pl): gate.append(["ENTER", "enter:" + k, pl, UI.ACID, pl.name + "  ·  " + hours(k, pl)])
				else:
					gate.append(["SHUT", "shut", pl, UI.MUTE, pl.name + "  ·  " + hours(k, pl).trim_prefix("Shut. ")])
					if Backroom.can(k, pl): gate.append(["BREAK IN", "shopbreak:" + k, pl, UI.CORAL])
		gate.append_array(Stays.ctx(self, pp))
		o = gate + o if aim.on == null or aim.on is Aim.Spot or not aim.by_hand else o + gate # a door you are standing at comes first, unless somebody has been chosen
		if shift and not player.sneaking:
			o = o.filter(func(e): return not str(e[1]).begins_with("enter")); o.append(["CLOCK OUT / WORK", "shiftend", null, UI.ACID, "Your shift ends at 18:00"]); o.append(["VIEW HOUSING", "bedsits", null, UI.PAPER]); o.append(["SHIFT LOG", "shiftlog", null, UI.PAPER])
		elif o.size() < 3:
			var pet := life.near_pet(pp); if not pet.is_empty(): o.append(["FUSS " + (pet.name as String).to_upper(), "pet", pet, UI.TEAL])
		if not G.s.get("ride_gone", {}).is_empty(): chained.missed(pp)
		if rides.near(pp) and Motors.yard(self).distance_to(pp) < 14.0 and G.s.ride.k != "wreck" and not G.s.ride.get("broke", false): o.append(["SELL IT TO LENNY", "bikelenny", null, UI.CORAL, G.gbp(Chained.value(G.s.ride.k)) + " or so"])
		if rides.near(pp): o.append(["GET ON", "geton", null, UI.ACID, Rides.KIND[G.s.ride.k][0]] if not G.s.ride.get("broke", false) else ["LOOK AT THE BIKE", "broken", null, UI.MUTE, "It's had it" if G.s.ride.k == "wreck" else "Needs mending"])
		if o.is_empty():
			var bb = null; var bd := 2.3
			for b in town.near(pp): if (b.tier > 0 or G.s.props.has(str(b.id))) and b.kind != "flat": var d: float = b.door.distance_to(pp); if d < bd: bd = d; bb = b
			if bb:
				var own: bool = G.s.props.has(str(bb.id))
				if Stays.at(bb): o.append(["LET YOURSELF IN", "stayin", bb, UI.ACID, "The code's on your phone. " + Stays.left()])
				elif Seaspray.mine(int(bb.id)): o.append(["GO IN", "myhouse", bb, UI.ACID, "%s. Yours %s" % [bb.addr, "tonight" if Seaspray.left() < 1 else "for %d nights" % (Seaspray.left() + 1)]])
				elif own: o.append(["GO IN" if not G.s.props[str(bb.id)].let else "LET TO TENANTS", "myhouse", bb, UI.ACID, bb.addr])
				else:
					if not acts.views.at_door(bb).is_empty(): o.append(["VIEW IT WITH TOBIAS", "viewing", bb, UI.ACID, bb.addr])
					var wh := acts.doors.who(bb); var nw: String = (wh.name as String).split(" ")[0].to_upper(); o.append(["KNOCK", "knock", bb, UI.PAPER, ("%s, %s" % [nw.capitalize(), bb.addr]) if G.s.flags.has("met%d" % bb.id) else str(bb.addr)])
					if bb.get("shut", false): o.pop_back(); o.append(["TRY THE BOARDS", "boards", bb, UI.CORAL, "Empty. Sealed up by the council."])
					elif int(G.s.flags.get("open%d" % bb.id, -9)) == int(G.s.day): o.append(["THE DOOR'S OPEN", "openhouse", bb, UI.CORAL])
					elif G.s.flags.has("key%d" % bb.id): o.append(["USE THE KEY", "usekey", bb, UI.TEAL])
					elif G.s.inv.has("lockpick"): o.append(["PICK THE LOCK", "burgle", bb, UI.CORAL])
		if o.is_empty():
			var bk := acts.doors.near_back(pp); if not bk.is_empty(): o.append(["BACK WINDOW" if bk[1] == "win" else "BACK DOOR", "backwin" if bk[1] == "win" else "backdoor", bk[0], UI.CORAL])
		if o.is_empty(): # your own car, or one you hold the key to
			for c in parked + ([my_car] if my_car else []): if c.visible and c.global_position.distance_to(pp) < 3.1 and absf(c.speed) < 7 and (c == my_car or c.owned):
				o.append(["GET IN", "car", c, UI.ACID])
				if c == my_car and c.type == "camper" and absf(c.speed) < .2: o.append(["IN THE BACK", "camper", c, UI.TEAL, "Bed, kettle, view"])
				break
		if o.is_empty() and not Motors.keys().is_empty(): var st := parking.close(pp); if st and Motors.has_key("p%d" % st.at): o.append(["UNLOCK IT", "car", st, UI.ACID, "You have the key"])
		if o.size() < 3 and not player.sneaking and player.velocity.length() < 2.6: o.append_array(_l(Touch.ctx(self, pp)))
		if o.size() < 3 and player.velocity.length() < 2.6: o.append_array(_l(Angling.ctx(pp)))
		if o.size() < 4 and buses.near(pp) >= 0 and not buses.can_board(pp): o.append(["BUS TIMES", "busstop", buses.near(pp), UI.PAPER])
	ctx_acts = o.slice(0, 4); UI.pad.ctx = ctx_acts.map(func(a): var ent: String = a[1]; return {label = a[0], col = a[3], sub = a[4] if a.size() > 4 else "", icon = icon_for(ent), bad = ent == "shut", place = ent.trim_prefix("enter:") if ent.begins_with("enter:") or ent == "flat" else (town.places.find_key(a[2]) if ent == "shut" else "")})
