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
	if i.mine: o.append(["OPEN THE BOOT", "bootown", q, UI.PAPER]); return o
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
		var sc := await Mini.play("lock", {rounds = 2, zone = .15 + G.lvl("burglary") * .003, title = "The boot catch"})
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
	else: G.s.loot[g[0]] = int(G.s.loot.get(g[0], 0)) + 1; UI.toast(DB.LOOT[g[0]][0], UI.TEAL)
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
	var i := r.randi() % w.parking.slots.size(); var s: Array = w.parking.slots[i]; var c := Vector2(s[0].x, s[0].z); var best := Vector2.INF; var bd := 6.5
	for b in w.town.blocks: var q := c.clamp(b.rect.position, b.rect.end); var d := q.distance_to(c); if d > .2 and d < bd: bd = d; best = q
	if best == Vector2.INF or has_key("p%d" % i): return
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
	G.s.flags.chop = int(G.s.day); w.leave_car(); w.parked.erase(c); w.cars.erase(c); c.queue_free(); G.earn(p, true); G.add_xp("dealing", 30); G.add_xp("driving", 15); UI.toast("%s in your hand, and no car" % G.gbp(p), UI.TEAL)
