class_name Motors
extends RefCounted
## What a parked car will let you do. Some are old enough to hot-wire. Keyless ones never start without their fob. Boots and back windows are another matter.
const NAMES := {hatch = "Hatchback", saloon = "Saloon", estate = "Estate car", suv = "4x4", sport = "Sports car", van = "Van", taxi = "Taxi", city = "City car", pickup = "Pickup", police = "Police car", ambulance = "Ambulance", bus = "Bus", camper = "Camper van"}
const WORTH := {hatch = 420, saloon = 560, estate = 520, suv = 1150, sport = 2400, van = 640, city = 340, pickup = 780, taxi = 600, camper = 900}
const BOOT := [["jacket", "A decent coat", 14], ["toolbox", "A box of tools", 28], ["golf", "A set of golf clubs", 60], ["wine", "A case of wine", 34], ["headphones", "Headphones, still boxed", 45], ["trainers", "New trainers, wrong size", 38], ["lantern", "Camping gear", 26], ["boots", "Walking boots, muddy", 9], ["teddy", "Somebody's birthday present", 12], ["paintt", "Four tins of paint", 16], ["meatbox", "Somebody's weekly shop", 0]]
const SEAT := [["phone", "A phone on the seat"], ["cash", "Loose change in the cup holder"], ["laptop", "A laptop bag"], ["tablet", "A tablet"], ["watch", "A watch in the door pocket"], ["cash", "A wallet under a jumper"]]

static func key(w: World, q: Node3D) -> String:
	if q is Parking.Stood: return "p%d" % q.at
	return "p%d" % int(q.get_meta("slot")) if q.has_meta("slot") else "i%d" % q.get_instance_id()
static func kind(q: Node3D) -> String: return str(q.get("type")) if q.get("type") != null else "hatch"
static func info(w: World, q: Node3D) -> Dictionary:
	var k := key(w, q); var t := kind(q); var r := RandomNumberGenerator.new(); r.seed = hash([k, 4711]); var x := r.randf()
	var fob: bool = x < ({sport = .85, suv = .70, saloon = .45, city = .40, hatch = .30, estate = .30}.get(t, .10) as float); var held := has_key(k); var mine: bool = q is Car and (q.owned or q == w.my_car)
	var day := RandomNumberGenerator.new(); day.seed = hash([k, G.s.day, 9]); var seat := -1 if day.randf() > .34 else day.randi() % SEAT.size(); var open := day.randf() < .12
	var done: Dictionary = G.s.get("cardone", {}); if int(done.get("day", -1)) != int(G.s.day): done = {day = int(G.s.day)}; G.s.cardone = done
	var line := "Yours" if mine else ("You have the key" if held else ("Keyless. It won't start without its fob" if fob else ("Old enough to hot-wire" if x > .5 else "Steering lock on. Needs a steady hand")))
	return {k = k, name = NAMES.get(t, t.capitalize()), line = line, fob = fob, held = held, mine = mine, seat = -1 if done.has("w" + k) else seat, boot = not done.has("b" + k), open = open, lock = 0 if x > .5 else 1, seed = day.randi(), type = t}
static func options(w: World, q: Node3D) -> Array:
	var i := info(w, q); var o := []
	if q is Car and q.mode != "parked" and not i.mine: return [["DRAG THEM OUT", "car", q, UI.CORAL, "It's running"]]
	if i.mine: o.append(["GET IN", "car", q, UI.ACID])
	elif i.held: o.append(["UNLOCK IT", "car", q, UI.ACID, "You have the key"])
	elif i.fob: pass
	else: o.append(["HOT-WIRE IT", "car", q, UI.CORAL, "Steering lock on" if i.lock else "No alarm that you can see"])
	if i.mine: o.append(["UNDER THE BONNET", "bonnet", q, UI.ACID, "Service it or fit something"])
	if i.mine: o.append(["OPEN THE BOOT", "bootown", q, UI.PAPER])
	if i.mine and not G.s.get("garage", []).is_empty(): o.append(["SWAP CAR", "swapcar", q, UI.PAPER, "%d in the lock-up" % G.s.garage.size()])
	if i.mine: return o
	if i.boot: o.append(["SEARCH THE BOOT", "carboot", q, UI.CORAL, "Not shut properly" if i.open else ""])
	if i.seat >= 0: o.append(["SMASH THE BACK WINDOW", "carwindow", q, UI.CORAL, SEAT[i.seat][1]])
	return o
static func _done(p: String, k: String) -> void: G.s.cardone[p + k] = 1
static func _go_to(w: World, q: Node3D, back: bool) -> void: ## round to the boot or the rear door
	var L: float = q.spec[0]; var W: float = q.spec[1]; var at := q.global_transform * (Vector3(0, 0, L * .5 + .45) if back else Vector3(W * .5 + .42, 0, L * .16)); at.y = Town.height(at.x, at.z); var to := q.global_position - at
	if w.wall_between(w.player.global_position + Vector3(0, 1, 0), at + Vector3(0, 1, 0)): at = w.player.global_position
	var tw := w.create_tween(); var a := w.player.global_position; tw.tween_property(w.player, "global_position", at, clampf(a.distance_to(at) / 3.0, .15, .9)); w.player.h.play("walk", 1.1); w.player.rotation.y = atan2(-(at - a).x, -(at - a).z) if a.distance_to(at) > .3 else w.player.rotation.y; await tw.finished; w.player.velocity = Vector3.ZERO
	if back: to = -q.global_basis.z
	else: to = -q.global_basis.x
	w.player.rotation.y = atan2(-to.x, -to.z); w.player.h.play("idle")
static func boot(w: World, q: Node3D) -> void:
	var i := info(w, q); await _go_to(w, q, true); w.player.h.play("pick", 1.0, true); var need: float = .30 if G.s.inv.has("lockpick") or G.s.inv.has("crowbar") else .52
	if not i.open:
		var sc := await Mini.play("lock", {rounds = 2, zone = .15 + G.lvl("burglary") * .003 + Perk.p("bg_pins", .03), title = "The boot catch"})
		if sc < need:
			w.crime("Tampering with a motor vehicle", .5, 20); G.add_xp("burglary", 8); UI.toast("It won't give, and now it's shouting.", UI.CORAL)
			if q is Parking.Stood: q.alarm = 6.0; q.set_process(true)
			return
	_done("b", i.k); G.add_xp("burglary", 30); w.crime("Theft from a vehicle", .8, 18); var r := RandomNumberGenerator.new(); r.seed = i.seed
	if r.randf() < .22: UI.toast("A spare wheel and a carrier bag full of carrier bags.", UI.MUTE); return
	var g: Array = BOOT[r.randi() % BOOT.size()]
	if g[2] == 0: Pantry.basics(1); UI.toast("%s. In the bag for home" % g[1], UI.TEAL)
	else: G.s.flips = G.s.get("flips", []) + [[g[1], float(g[2])]]; UI.toast("%s. Worth something to somebody" % g[1], UI.TEAL)
static func window(w: World, q: Node3D) -> void:
	var i := info(w, q); await _go_to(w, q, false); w.player.h.play("cross", 1.0, true); await w.get_tree().create_timer(.16).timeout; Au.play("glass"); w.kick(.12)
	if q is Parking.Stood: q.alarm = 9.0; q.set_process(true)
	_done("w", i.k); w.crime("Theft from a vehicle", 1.0, 34); G.add_xp("burglary", 24); await w.get_tree().create_timer(.5).timeout; w.player.h.play("pick", 1.0, true); var g: Array = SEAT[i.seat]
	if g[0] == "cash": var c := snappedf(4 + float(i.seed % 60), .01); G.earn(c, true)
	else: Goods.take(g[0]); UI.toast(DB.LOOT[g[0]][0], UI.TEAL)
# ---- running one
const TANK := 9000.0      # metres to a tank, driven gently
const SERVICE := 16000.0  # metres before it starts to complain
const LITRES := {hatch = 42, saloon = 55, estate = 58, suv = 72, sport = 60, van = 70, city = 35, pickup = 68, taxi = 60, camper = 70}
static func mine(w: World, c: Car) -> bool: return c != null and c == w.my_car and not G.s.car.is_empty()
static func fuel(w: World, c: Car) -> float:
	if mine(w, c): return float(G.s.car.get("fuel", .6))
	if not c.has_meta("fuel"): c.set_meta("fuel", randf_range(.18, .85))
	return c.get_meta("fuel")
static func put_fuel(w: World, c: Car, f: float) -> void:
	if mine(w, c): G.s.car.fuel = clampf(f, 0.0, 1.0)
	else: c.set_meta("fuel", clampf(f, 0.0, 1.0))
static func cond(w: World, c: Car) -> float: return clampf(1.0 - float(G.s.car.get("m", 0.0)) / SERVICE, 0.0, 1.0) if mine(w, c) else .8
static func mot_left() -> int: return 0 if G.s.car.is_empty() else int(G.s.car.get("mot", int(G.s.day) + 28)) - int(G.s.day)
static var cough := 0.0; static var watch := 0.0
## Every frame at the wheel: burn some, wear some. False when it has nothing left to give
static func run_(w: World, c: Car, dt: float) -> bool:
	var m := absf(c.speed) * dt; var f := fuel(w, c); var was := f; f -= (m * (1.0 + .5 * smoothstep(12.0, 24.0, absf(c.speed))) + dt * .25) / (TANK if juice(c) != "electric" else TANK * .72) * Perk.w("dr_eco", .8) * Perk.fx("petrol") * float(LITRES.get(c.type, 50)) / 50.0; put_fuel(w, c, f)
	if was > .15 and f <= .15: UI.pad.tip("Low on charge. %s is nearest" % near_name(w, true) if juice(c) == "electric" else "Low on %s. %s is nearest" % [juice(c), near_name(w)], 7.0); Au.play("beep", .8, -8)
	var bad := wrong(w, c)
	if bad != 0.0:
		var now := bad - m; if bad > 0.0 and now <= 0.0: now = -1.0; Au.play("hiss", .5, -2); UI.toast("It judders, smokes and dies. That was the wrong fuel.", UI.CORAL)
		if bad < 0.0: now = -1.0
		if mine(w, c): G.s.car.wrong = now
		else: c.set_meta("wrong", now)
		if now < 0.0: return false
	if f <= 0.0:
		if was > 0.0: Au.play("hiss", .6, -4); UI.toast({petrol = "It coughs twice and that's the last of the petrol.", diesel = "It shudders to a stop. Not a drop of diesel left.", electric = "Nought percent. It rolls to a stop without a sound."}[juice(c)], UI.CORAL)
		return false
	if not mine(w, c): return true
	var k0 := cond(w, c); G.s.car.m = float(G.s.car.get("m", 0.0)) + m * (1.6 if absf(c.speed) > 20.0 else 1.0) * Perk.w("re_car", .75) * Perk.fx("wear", "car"); var k := cond(w, c)
	if k0 > .3 and k <= .3: UI.pad.tip("There's an orange light on. It wants a service at Kingfisher Motors", 7.0)
	if k <= 0.0 and k0 > 0.0: G.s.car.broke = true; Au.play("crash", .6, -10); Au.play("hiss", .5, -2)
	if G.s.car.get("broke", false): return false
	if k < .2: cough -= dt; if cough < -randf_range(5.0, 11.0): cough = .45; Au.play("thud" if false else "wood", .5, -8)
	watch += dt
	if watch > 3.0:
		watch = 0.0
		if mot_left() < 0 and int(G.s.car.get("fined", -9)) != int(G.s.day) and w.cops.any(func(q): return w.eyes(q, c.global_position, 24.0)): G.s.car.fined = int(G.s.day); _pulled(w)
	return cough <= 0.0
static func _pulled(w: World) -> void:
	var f := 100.0; await UI.talk("OFFICER", ["This car's MOT ran out %d days ago. It came up on the camera." % -mot_left(), "That's a hundred pounds. Kingfisher Motors can test it the same day."], {col = Color("3f7bff")}); var ok := G.can_pay(f); G.fine(f)
	if not ok: G.s.record += .3
static func near_name(w: World, ev := false) -> String: ## the closest place to fill up
	var o := w.outside_pos(); var b := ""; var bd := 1e9
	for k in w.town.places: if str(k).begins_with("fuel"): var d: float = w.town.places[k].pos.distance_squared_to(o); if d < bd: bd = d; b = w.town.places[k].name
	return b
## Stood at a pump
static func at_pump(w: World, c: Car) -> bool: return absf(c.speed) < 1.2 and w.town.pumps.any(func(p): return Vector2(p.x - c.global_position.x, p.z - c.global_position.z).length() < 4.4)
## What it runs on. Fixed by the car itself, so the one you looked at in the street is the one you end up driving
const PRICE := {petrol = 1.429, diesel = 1.519, electric = .79}
static func juice(c: Node3D) -> String:
	var ty := str(c.get("type")); var h := absi(hash([ty, str(c.get("col"))])) % 10
	if ty in ["van", "pickup", "taxi", "camper", "ambulance"]: return "diesel" if h < 9 or ty == "camper" else "electric"
	if ty in ["suv", "estate"]: return "diesel" if h < 6 else ("petrol" if h < 8 else "electric")
	return "electric" if h < (1 if ty == "hatch" else 3) else ("diesel" if h == 9 and ty == "saloon" else "petrol")
static func at_charger(w: World, c: Car) -> bool: return absf(c.speed) < 1.2 and w.town.chargers.any(func(p): return Vector2(p.x - c.global_position.x, p.z - c.global_position.z).length() < 4.6)
static func size(c: Car) -> float: return float(LITRES.get(c.type, 50)) * (1.1 if juice(c) == "electric" else 1.0) ## litres, or units of electricity
static func fill_cost(w: World, c: Car) -> float: return snappedf((1.0 - fuel(w, c)) * size(c) * PRICE[juice(c)], .01)
static func plug(w: World) -> void:
	var c := w.player.car
	if juice(c) != "electric": await UI.note("Charging point", "It's got a filler cap, not a socket. This one's no use to you.", UI.TEAL); return
	var all := fill_cost(w, c); if all < 1.0: UI.toast("It's full.", UI.MUTE); return
	var q := lerpf(4.0, 34.0, 1.0 - fuel(w, c)); var part := maxf(0.0, .8 - fuel(w, c)) * size(c) * PRICE.electric
	var i := await UI.menu("Rapid charger", [{t = "CHARGE TO FULL", sub = "%d minutes. The last bit always drags" % int(q * 1.6), right = G.gbp(all)}, {t = "CHARGE TO 80%", sub = "%d minutes" % int(q), right = G.gbp(part), off = part < 1.0}], {hue = UI.TEAL, sub = "79p a unit. It says %d%% on the dash" % int(fuel(w, c) * 100.0)}); if i < 0: return
	if not G.pay(all if i == 0 else part): return
	await UI.pass_time("Plugged in, watching the number go up", int(q * (1.6 if i == 0 else 1.0)), {energy = 3.0}); put_fuel(w, c, 1.0 if i == 0 else .8); Au.play("clunk"); Au.play("good", 1.0, -4)
static func fill(w: World) -> void:
	var c := w.player.car; var own := juice(c)
	if own == "electric": await UI.note("Pump", "You walk all the way round it looking for the flap. It's electric. There isn't one.", UI.TEAL); return
	var room := (1.0 - fuel(w, c)) * size(c); if room < .8: UI.toast("It's full.", UI.MUTE); return
	var h := await UI.menu("Pump %d" % (1 + randi() % 4), [{t = "UNLEADED", sub = "The green one", right = "142.9 a litre", col = Color("3fae5a")}, {t = "DIESEL", sub = "The black one", right = "151.9 a litre", col = UI.MUTE}], {hue = UI.TEAL, w = .5, sub = "The sticker inside the flap says %s" % own.to_upper()}); if h < 0: return
	var k: String = ["petrol", "diesel"][h]; var all := snappedf(room * PRICE[k], .01)
	var i := await UI.menu("Unleaded" if h == 0 else "Diesel", [{t = "FILL IT UP", sub = "%d litres" % int(room), right = G.gbp(all)}, {t = "£10 WORTH", right = G.gbp(minf(10.0, all)), sub = "Seven litres"}, {t = "FILL UP AND DRIVE OFF", sub = "There are cameras on the roof", col = UI.CORAL}], {hue = UI.TEAL}); if i < 0: return
	var a := all if i != 1 else minf(10.0, all); if i < 2 and not G.pay(a): return
	await UI.pass_time("At the pump", 4); put_fuel(w, c, fuel(w, c) + a / PRICE[k] / size(c)); Au.play("clunk"); Au.play("good", 1.0, -4)
	if k != own: c.set_meta("wrong", 160.0); if mine(w, c): G.s.car.wrong = 160.0
	if i == 2: w.report("Making off without payment", .9, 9.0); G.add_xp("driving", 20)
static func wrong(w: World, c: Car) -> float: return float(G.s.car.get("wrong", 0.0)) if mine(w, c) else float(c.get_meta("wrong", 0.0)) ## metres left before the wrong fuel gets to the engine; below nothing, it has
## Not going anywhere
static func stranded(w: World) -> void:
	var c := w.player.car; var dry := fuel(w, c) <= 0.0; var ev := juice(c) == "electric"; var bad := wrong(w, c) < 0.0; var own := mine(w, c)
	var it := [{t = "RING FOR HELP", sub = "They'll drain the tank at the roadside and put the right stuff in" if bad else ("A van with a big battery in the back" if ev else "A van with an orange light and a can of " + juice(c)) if dry else "They'll get it going and book it in", right = G.gbp(180 if bad else (42 if dry else 95)), off = not own and not dry and not bad}, {t = "MEND IT YOURSELF", sub = "Repair level 15", off = dry or bad or G.lvl("repair") < 15}, {t = "PUSH IT TO THE KERB AND WALK", sub = ""}]
	var i := await UI.menu("Wrong fuel" if bad else ("Out of charge" if ev else "Out of " + juice(c)) if dry else "Broken down", it, {hue = UI.CORAL}); if i < 0: return
	if i == 0:
		if not G.pay(180 if bad else (42 if dry else 95)): return
		await UI.pass_time("Sat on the bonnet, waiting", 40)
		if bad:
			put_fuel(w, c, .35); c.remove_meta("wrong") if c.has_meta("wrong") else null
			if own: G.s.car.erase("wrong")
		elif dry: put_fuel(w, c, .22)
		else: G.s.car.erase("broke"); G.s.car.m = SERVICE * .6
	elif i == 1: await UI.pass_time("Under the bonnet", 70, {hygiene = -16.0}); G.add_xp("repair", 160); G.s.car.erase("broke"); G.s.car.m = SERVICE * .5
	else: w.leave_car(); return
	Au.play("good"); UI.toast("It starts. Say nothing, just drive.", UI.TEAL)
## Kingfisher's workshop
static func workshop(w: World) -> void:
	while true:
		if G.s.car.is_empty(): await UI.note("Workshop", "\"No car, no problem. That's what I always say.\"", UI.TEAL); return
		var k := clampf(1.0 - float(G.s.car.get("m", 0.0)) / SERVICE, 0.0, 1.0); var ml := mot_left(); var hpp: float = w.my_car.hp if w.my_car else 100.0; var mates := .5 if Career.of("garage") else 1.0; var body := snappedf((100.0 - hpp) * 4.2 * mates, 1)
		var i := await UI.menu("Kingfisher workshop", [{t = "SERVICE", sub = "Oil, filters, brakes", right = G.gbp(120 * mates), bar = k}, {t = "MOT TEST", sub = "%d days left" % ml if ml >= 0 else "Ran out %d days ago" % -ml, right = G.gbp(55)}, {t = "KNOCK THE DENTS OUT", sub = "Bodywork and glass", right = G.gbp(body) if body >= 1.0 else "", off = body < 1.0}], {hue = Color("2a3560").lightened(.2), sub = NAMES.get(G.s.car.type, "Your car")}); if i < 0: return
		if i == 0 and G.pay(120 * mates): await UI.pass_time("Two teas and an old magazine", 60); G.s.car.m = 0.0; G.s.car.erase("broke"); Au.play("spanner"); Au.play("good", 1.0, -3); UI.toast("Purrs.", UI.TEAL)
		elif i == 1 and G.pay(55):
			await UI.pass_time("Up on the ramp", 45)
			if "rust" in G.s.car.get("faults", []):
				if await UI.yes("Failed: rusty sills", "Welding both sides is £180, and then it passes.", "WELD IT", "NOT NOW") and G.pay(180): (G.s.car.faults as Array).erase("rust"); G.s.car.mot = int(G.s.day) + 28; await UI.splash("Passed", "Good for another four weeks", UI.TEAL, 1.6)
			elif k < .25 or hpp < 45.0: await UI.note("Failed", "%s Get it seen to and bring it back." % ("Brakes, and an oil leak you could paddle in." if k < .25 else "The bodywork's sharp enough to shave with."), UI.CORAL)
			else: G.s.car.mot = int(G.s.day) + 28; Au.play("good"); await UI.splash("Passed", "Good for another four weeks", UI.TEAL, 1.6)
		elif i == 2 and G.pay(body): await UI.pass_time("Hammering, then spraying", 90); w.my_car.hp = 100.0; UI.toast("Like it never happened.", UI.TEAL)
# ---- keys
static func keys() -> Array:
	if not G.s.has("carkeys"): G.s.carkeys = []
	return G.s.carkeys
static func has_key(k: String) -> bool: return keys().any(func(q): return q.k == k)
static func find_key(w: World, near: Vector3) -> bool: ## a set of keys in somebody's pocket: their car is parked not far away
	var best := []
	for i in w.parking.slots.size(): var s: Array = w.parking.slots[i]; var d := near.distance_to(s[0]); if d > 25.0 and d < 220.0 and not has_key("p%d" % i) and not (w.parking.empty.has(i)): best.append(i)
	if best.is_empty(): return false
	var i: int = best.pick_random(); var s: Array = w.parking.slots[i]; keys().append({k = "p%d" % i, x = s[0].x, z = s[0].z, nm = NAMES.get(s[2], "Car"), day = int(G.s.day)})
	if keys().size() > 4: keys().pop_front()
	UI.toast("Car keys. A %s, parked somewhere near. It's on your map" % (NAMES.get(s[2], "car") as String).to_lower(), UI.TEAL); return true
static func used(k: String) -> void: G.s.carkeys = keys().filter(func(q): return q.k != k)
## Some days somebody drops theirs beside the car. They catch the light
static var lost: Node3D; static var lost_day := -1; static var lost_i := -1
static func drop(w: World) -> void: # once a day, on the pavement next to a parked car
	if lost_day == int(G.s.day): return
	lost_day = int(G.s.day); lost_i = -1
	if lost and is_instance_valid(lost): lost.queue_free(); lost = null
	var r := RandomNumberGenerator.new(); r.seed = hash([lost_day, "keys"]); if r.randf() > .6 or w.parking.slots.is_empty() or int(G.s.flags.get("keyday", -1)) == lost_day: return
	var i := -1; var c := Vector2.ZERO; var best := Vector2.INF
	for go in 12: # some cars stand nowhere near a pavement, so look about for one that does
		i = r.randi() % w.parking.slots.size(); var s: Array = w.parking.slots[i]; c = Vector2(s[0].x, s[0].z); var bd := 6.5; if has_key("p%d" % i): continue
		var cb := Bend.back(c.x, c.y)
		for b in w.town.blocks: var qb: Vector2 = cb.clamp(b.rect.position, b.rect.end); var q := Bend.w(qb.x, qb.y); var d := qb.distance_to(cb); if d > .2 and d < bd: bd = d; best = q
		if best != Vector2.INF: break
	if best == Vector2.INF: return
	best = best.move_toward(c, .9); lost_i = i; lost = MeshInstance3D.new(); lost.mesh = _keyring(); w.add_child(lost); lost.position = Vector3(best.x, Town.height(best.x, best.y) + .012, best.y); lost.rotation.y = r.randf() * TAU; (lost as MeshInstance3D).visibility_range_end = 40.0
static func _keyring() -> Mesh:
	var m := MK.new(); var st := Color("c9d2da"); var bk := Color("20252e")
	for i in 12: var a := TAU * i / 12.0; var b := TAU * (i + 1) / 12.0; m.cyl(Vector3(cos(a) * .017, .004, sin(a) * .017), Vector3(cos(b) * .017, .004, sin(b) * .017), .0016, .0016, 5, st)
	m.box(Vector3(.050, .008, .004), Vector3(.052, .014, .030), bk); m.box(Vector3(.050, .016, .004), Vector3(.012, .003, .012), Color("3fc7dc")); m.box(Vector3(-.004, .005, -.046), Vector3(.010, .003, .052), st); m.box(Vector3(.004, .005, -.064), Vector3(.007, .003, .006), st); m.box(Vector3(.022, .005, -.036), Vector3(.009, .003, .044), Color("b99a55"))
	return m.commit(Mats.toon())
static func lost_near(p: Vector3) -> bool: return lost_i >= 0 and lost != null and is_instance_valid(lost) and lost.global_position.distance_to(p) < 1.7
static func pick_up(w: World) -> void:
	var i := lost_i; var s: Array = w.parking.slots[i]; w.player.h.play("pick", 1.0, true); await w.get_tree().create_timer(.55).timeout; lost.queue_free(); lost = null; lost_i = -1; G.s.flags.keyday = int(G.s.day); Au.play("blip")
	var j := await UI.menu("Somebody's car keys", [{t = "KEEP THEM", sub = "The car's on your map. So is a yard that buys cars", col = UI.CORAL}, {t = "LEAVE THEM ON THE BONNET", sub = "They'll be back for them", col = UI.TEAL}], {info = "A %s, and it's parked right here. Nobody's looking for them yet." % (NAMES.get(s[2], "car") as String).to_lower(), w = .5, back = false})
	if j == 1: G.add_xp("charisma", 25); G.s.needs.social = minf(100, G.s.needs.social + 6); UI.toast("Somebody's morning just got better", UI.TEAL); return
	keys().append({k = "p%d" % i, x = s[0].x, z = s[0].z, nm = NAMES.get(s[2], "Car"), day = int(G.s.day)}); if keys().size() > 4: keys().pop_front()
	UI.toast("Car keys. It's on your map", UI.TEAL)
# ---- the yard that asks no questions
static func yard(w: World) -> Vector3:
	var q: Dictionary = w.town.places.get("haulage", {}); return q.pos + (q.out as Vector3) * 5.0 if q.has("out") else Vector3.INF
static func price(c: Car) -> float: var r := RandomNumberGenerator.new(); r.seed = hash([c.type, c.col, G.s.day]); return snappedf(WORTH.get(c.type, 400) * r.randf_range(.8, 1.15) * clampf(c.hp / 100.0, .25, 1.0) * (1.0 + G.lvl("charisma") * .004), 5)
static func chop(w: World) -> void:
	var c: Car = w.player.car; if c == null or c == w.my_car: return
	if int(G.s.flags.get("chop", -9)) == int(G.s.day): await UI.talk("LENNY", ["Two in a day? No. Tomorrow, when I've got room, and when I've forgotten your face."], {col = UI.BLUE, look = CastLooks.of("lenny")}); return
	var p := price(c); var i := await UI.talk("LENNY", ["I'm not asking where it came from. I'm asking if anybody saw.", "%s, cash. By teatime it's a pile of doors." % G.gbp(p)], {col = UI.BLUE, look = CastLooks.of("lenny"), choices = ["Done", "It's worth more than that", "Forget it"]}); if i == 2 or i < 0: return
	if i == 1:
		if randf() < .3 + G.lvl("charisma") * .012: p = snappedf(p * 1.2, 5); G.add_xp("charisma", 25)
		else: await UI.talk("LENNY", ["Then sell it to somebody who gives receipts. %s." % G.gbp(p)], {col = UI.BLUE, look = CastLooks.of("lenny")})
	G.s.flags.chop = int(G.s.day); w.leave_car(); w.parked.erase(c); w.cars.erase(c); w.taken = null; G.s.erase("last"); c.queue_free(); G.earn(p, true); G.add_xp("dealing", 30); G.add_xp("driving", 15); UI.toast("%s in your hand, and no car" % G.gbp(p), UI.TEAL)
# ---- doing it himself
const PARTS := { # name, price, mechanics level, the game, which number of the car's it changes, by how much, what it says
	pads = ["Fast road pads", 90, 5, "wheel", 7, 1.06, "Stops like it means it"], tyres = ["Sticky tyres", 260, 8, "wheel", 7, 1.10, "Holds on in corners"], filter = ["Cone filter", 75, 5, "torque", 6, 1.06, "Mostly a noise. Partly faster"],
	exhaust = ["Big exhaust", 320, 14, "torque", 6, 1.10, "The whole street knows you're home"], map_ = ["Engine tune", 450, 18, "debug", 5, 1.08, "A laptop, a cable, and some nerve"], drop = ["Lowered springs", 380, 30, "wheel", 7, 1.10, "You'll feel every drain in Dorset"], turbo = ["Turbo", 1400, 45, "torque", 6, 1.28, "It wasn't built for this. Neither were you"]}
static func fitted(c: Car, l: Array) -> void: ## what he's bolted on, in the way it drives
	for k in l: if PARTS.has(k): c.spec[PARTS[k][4]] *= 1.0 + (float(PARTS[k][5]) - 1.0) * Perk.fx("tune")
static func bonnet(w: World) -> void:
	while not G.s.car.is_empty():
		var on: Array = G.s.car.get("tune", []); var lv := G.lvl("mechanics"); var less := Perk.fx("buy", "parts"); var k := clampf(1.0 - float(G.s.car.get("m", 0.0)) / SERVICE, 0.0, 1.0)
		var it := [{t = "SERVICE IT YOURSELF", sub = "Oil, filters, an hour and a half. The workshop wants £120", right = G.gbp(34.0 * less), bar = k}]; var ks := PARTS.keys()
		for q in ks: var p: Array = PARTS[q]; it.append({t = (p[0] as String).to_upper(), sub = p[6], right = "FITTED" if q in on else (G.gbp(p[1] * less) if lv >= p[2] else "MECHANICS %d" % p[2]), off = q in on or lv < p[2], tick = q in on})
		var i := await UI.menu("Under the bonnet", it, {hue = Color("e07a3c"), w = .64, sub = "Your own car, your own knuckles. Mechanics %d." % lv}); if i < 0: return
		if G.s.needs.energy < 10: UI.toast("Too tired to be holding a spanner.", UI.CORAL); return
		var cost: float = (34.0 if i == 0 else float(PARTS[ks[i - 1]][1])) * less; if not G.pay(snappedf(cost, .5)): continue
		var g: String = "torque" if i == 0 else PARTS[ks[i - 1]][3]; w.player.h.play("use"); var sc := await Mini.play(g, {title = "Your own car", who = "car" if g == "wheel" else "", level = clampi(0 if i == 0 else int(PARTS[ks[i - 1]][2]) / 12, 0, 4), slack = Job.knack("mechanics")})
		await UI.pass_time("Under the bonnet", 90, {energy = -7.0, hygiene = -14.0}); w.player.h.play("idle"); Au.play("spanner"); G.add_xp("mechanics", 50 + 90 * sc + (0 if i == 0 else float(PARTS[ks[i - 1]][1]) * .12)); G.s.stats.wrench = int(G.s.stats.get("wrench", 0)) + 1
		if i == 0: G.s.car.m = lerpf(float(G.s.car.get("m", 0.0)) * .5, 0.0, clampf(sc * 1.2, 0, 1)); G.s.car.erase("broke"); UI.toast("Purrs." if sc > .5 else "Better. There's one screw left over.", UI.TEAL); continue
		if sc < .35: UI.toast("It won't go on. You'll need another go, and another gasket.", UI.CORAL); G.earn(snappedf(cost * .7, .5)); continue
		on.append(ks[i - 1]); G.s.car.tune = on; if w.my_car: fitted(w.my_car, [ks[i - 1]])
		await UI.splash("Fitted", PARTS[ks[i - 1]][6], Color("e07a3c"), 1.6)
