class_name Chained
extends Node3D
## Other people's bikes, stood against walls all over town, and what happens to his own if he leaves it about.
const LOCK := [["No lock on it", 0], ["Cable lock", 1], ["Steel D-lock", 2]]
const PAINT := ["2f7f9a", "a4574c", "3f7f4c", "d8b23a", "5a3f78", "23262e", "b7c2cc", "c46a2e", "33507c"]
var w: World; var slots := []; var here := {}; var left: Node3D; var chk := 0.0; var hr := 0.0; var trace := {}

class Bike extends Node3D:
	var d := {}
static var _still := {}
static func still(k: String, col: String) -> ArrayMesh: ## a whole bike in one piece, for standing still
	var key := k + col; if _still.has(key): return _still[key]
	var r := Rides.new(); r.make(k, col); var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array()
	for q: MeshInstance3D in r.find_children("*", "MeshInstance3D", true, false):
		var x := q.transform; var up := q.get_parent()
		while up != r: x = (up as Node3D).transform * x; up = up.get_parent()
		var a: Array = q.mesh.surface_get_arrays(0) if q.mesh is ArrayMesh else (q.mesh as PrimitiveMesh).get_mesh_arrays(); var c := (q.material_override as StandardMaterial3D).albedo_color; var o := V.size(); var nb := x.basis.inverse().transposed()
		for v: Vector3 in a[Mesh.ARRAY_VERTEX]: V.append(x * v); C.append(c)
		for n: Vector3 in a[Mesh.ARRAY_NORMAL]: N.append((nb * n).normalized())
		for i: int in a[Mesh.ARRAY_INDEX]: I.append(i + o)
	r.free(); var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var mt := Rides._m("ffffff"); mt.vertex_color_use_as_albedo = true; mt.vertex_color_is_srgb = true; m.surface_set_material(0, mt); _still[key] = m; return m

func setup(world: World) -> void:
	w = world; G.hour.connect(func(h: int) -> void: hourly(); Lotto.hourly(h)); G.day_started.connect(func(_r: Dictionary) -> void: daily()); var r := RandomNumberGenerator.new(); r.seed = 8123; var last := Vector3.INF
	for q: Dictionary in w.town.shops:
		var o: Vector3 = q.out; var s := -1.0 if r.randf() < .5 else 1.0; var p: Vector3 = q.pos + o * .62 + Vector3(-o.z, 0, o.x) * s * 2.05
		if r.randf() < .42 and p.distance_to(last) > 9.0 and not w.town.shops.any(func(e): return e.pos.distance_to(p) < 1.5): slots.append([p, atan2(-o.z * s, o.x * s) + (PI if r.randf() < .5 else 0.0), o]); last = p
	var st: Dictionary = w.town.places.get("station", {}); if not st.is_empty(): for i in 3: var o: Vector3 = st.out; slots.append([st.pos + o * 1.2 + Vector3(-o.z, 0, o.x) * (4.0 + i * 1.3), atan2(o.x, o.z), o])
## What stands in a slot today. The same all day, gone once it is taken
func at(i: int) -> Dictionary:
	var day := int(G.s.day); var g: Dictionary = G.s.get("biked", {}); if int(g.get("day", -1)) != day: g = {day = day, gone = []}; G.s.biked = g
	var r := RandomNumberGenerator.new(); r.seed = hash([i, day, 551]); if r.randf() < .38 or (g.gone as Array).any(func(e): return int(e) == i): return {}
	var x := r.randf(); var k := "bike" if x < .66 else ("bike2" if x < .84 else "scoot"); var y := r.randf()
	return {i = i, k = k, col = PAINT[r.randi() % PAINT.size()] if k != "scoot" else "35b6c4", lock = 0 if y < .10 else (1 if y < (.72 if k == "bike" else .45) else 2), tag = r.randf() < (.12 if k == "bike" else .40), owner = r.randf()}
func tick(dt: float, pp: Vector3) -> void:
	chk -= dt; if chk > 0.0: return
	chk = .5
	for i in slots.size():
		var near: bool = (slots[i][0] as Vector3).distance_to(pp) < (46.0 if here.has(i) else 42.0) and w.inside == null
		if near and not here.has(i):
			var d := at(i); if d.is_empty(): continue
			here[i] = _stand(d, slots[i][0], slots[i][1])
		elif here.has(i) and (not near or at(i).is_empty()): (here[i] as Node3D).queue_free(); here.erase(i)
	for i in w.town.racks.size(): # rows of them, every one with a lock round it
		var q: Vector3 = w.town.racks[i][0]; var k := "r%d" % i; var near: bool = q.distance_to(pp) < 30.0 and w.inside == null
		if near and not here.has(k): var b := Bike.new(); b.d = {rack = w.town.racks[i][1]}; add_child(b); b.position = Vector3(q.x, Town.height(q.x, q.z), q.z); here[k] = b
		elif not near and here.has(k): (here[k] as Node3D).queue_free(); here.erase(k)
	var o: Dictionary = G.s.get("ride_left", {})
	if o.is_empty() == (left != null) or left and Vector2(left.position.x - o.x, left.position.z - o.z).length() > .1:
		if left: left.queue_free(); left = null
		if not o.is_empty(): left = _stand({k = o.k, col = o.get("col", ""), mine = true}, Vector3(o.x, 0, o.z), o.get("y", 0.0))
	if not trace.is_empty(): _traced()
func _stand(d: Dictionary, p: Vector3, y: float) -> Bike:
	var b := Bike.new(); b.d = d; var m := MeshInstance3D.new(); m.mesh = still(d.k, d.col); m.visibility_range_end = 46.0; b.add_child(m); add_child(b); b.position = Vector3(p.x, Town.height(p.x, p.z), p.z); b.rotation = Vector3(0, y, .10)
	if int(d.get("lock", 0)) > 0: # round the frame and the front wheel
		var t := TorusMesh.new(); var big: bool = d.lock == 1; t.outer_radius = .150 if big else .105; t.inner_radius = t.outer_radius - (.017 if big else .026); t.rings = 14; t.ring_segments = 6; var l := MeshInstance3D.new(); l.mesh = t; l.material_override = Rides._m("3f6fae" if big else "1b1c21"); l.position = Vector3(.0, .42, -.20) if d.k != "scoot" else Vector3(0, .22, -.44); l.rotation = Vector3(.3, 0, PI * .5 + .3); l.visibility_range_end = 20.0; b.add_child(l)
	return b
static func value(k: String) -> int: return {bike = 38, bike2 = 135, scoot = 95}.get(k, 5)
func title(q: Bike) -> Array:
	if q.d.get("mine", false): return ["Your " + (Rides.KIND[q.d.k][0] as String).to_lower(), "Where you left it"]
	if q.d.has("rack"): return {one = ["Somebody's bike", "Padlocked"], trike = ["A child's trike", "Too small, and too low"]}.get(q.d.rack, ["Parked bikes", "All of them padlocked"])
	return [Rides.KIND[q.d.k][0], LOCK[q.d.lock][0]]
func options(q: Bike) -> Array:
	if q.d.get("mine", false): return [["GET ON", "bikeback", q, UI.ACID, "Leave the other one here" if not (G.s.ride as Dictionary).is_empty() and w.rides.global_position.distance_to(q.global_position) < 40.0 else ""]]
	if q.d.has("rack"): return [["LOOK AT IT" if q.d.rack in ["one", "trike"] else "LOOK AT THE LOCKS", "bikelook", q, UI.MUTE, "Padlocked" if q.d.rack != "trike" else ""]]
	if q.d.lock == 0: return [["TAKE IT", "biketake", q, UI.CORAL, "Nobody locked it"]]
	var o := []
	if G.s.inv.has("cutters"): o.append(["CUT THE LOCK", "bikecut", q, UI.CORAL, "Quick, and loud" if q.d.lock == 1 else "A D-lock takes some cutting"])
	if G.s.inv.has("lockpick"): o.append(["PICK THE LOCK", "bikepick", q, UI.CORAL, "Slow, and quiet"])
	if o.is_empty(): o.append(["LOOK AT THE LOCK", "bikelook", q, UI.MUTE])
	return o
func take(how: String, q: Bike) -> void:
	var p := w.player; var d := q.d; var to := q.global_position - p.global_position; p.rotation.y = atan2(-to.x, -to.z)
	match how:
		"bikelook" when d.has("rack"): await UI.note("A child's trike", "You'd get as far as the gate, and you'd deserve everything that happened next.", UI.BLUE) if d.rack == "trike" else await UI.note("Padlocked", ["Chained to the wall, with a tarpaulin over the saddle.", "There's a padlock on it, and rust on the padlock. Nobody's ridden this in a while."].pick_random() if d.rack == "one" else ["Every one of them. Chains, cables, and on the end one a lock that cost more than the bike.", "All padlocked. Somebody has even locked up a wheel with no bike on it.", "Locked, front and back. They've been nicked before, this lot."].pick_random(), UI.BLUE); return
		"bikelook": await UI.note(LOCK[d.lock][0], "A pair of bolt cutters goes through a cable in one bite, and a D-lock in a few. The hardware shop sells them. Somebody patient with a set of picks would make less noise."); return
		"bikeback": _swap(d); return
		"bikecut", "bikepick":
			var cut := how == "bikecut"; p.h.flex.feet = true; p.h.play("browse"); var hard: int = d.lock; var sc := await Mini.play("lift" if cut else "lock", {rounds = (2 if hard == 1 else 4) if cut else (2 if hard == 1 else 3), zone = (.20 if cut else .14) + G.lvl("burglary") * .003, title = "Through the lock" if cut else "Pick the lock", sub = "Tap in the zone to squeeze" if cut else "Tap in the zone"}); p.h.play("idle")
			if cut: Au.play("crash", 2.2, -10)
			w.crime("Bike theft", 1.0, 24.0 if cut else 13.0)
			if sc < .5: UI.toast("The lock's still winning.", UI.MUTE); return
	if d.lock == 0: w.crime("Bike theft", 1.0, 15.0)
	G.add_xp("burglary", [12, 26, 48][d.lock]); Au.play("tick"); (G.s.biked.gone as Array).append(int(d.i)); var at_ := q.global_position; var y := q.rotation.y; here.erase(d.i); q.queue_free(); w.aim.clear()
	if not (G.s.ride as Dictionary).is_empty(): G.s.ride_left = (G.s.ride as Dictionary).duplicate()
	G.s.ride = {k = d.k, x = at_.x, z = at_.z, y = y, m = 0.0, col = d.col, hot = true}; w.rides.refresh(); G.s.flags["bikes_nicked"] = int(G.s.flags.get("bikes_nicked", 0)) + 1
	if d.tag:
		if G.lvl("tech") + G.lvl("burglary") * .5 >= 14.0: UI.toast("There was a tracker taped under the saddle. It's in a drain now.", UI.TEAL); G.add_xp("tech", 20)
		else: trace = {at = G.s.day * 1440.0 + G.s.min + randf_range(25, 70)}
	elif d.owner < .22: w.report("Bike theft", 1.0, randf_range(14, 40))
	await w.rides.mount()
func _swap(d: Dictionary) -> void:
	var o: Dictionary = G.s.ride_left; var cur: Dictionary = G.s.ride; w.aim.clear(); var far: bool = cur.is_empty() or w.rides.global_position.distance_to(Vector3(o.x, w.rides.global_position.y, o.z)) > 40.0
	if left: left.queue_free(); left = null
	if far: G.s.erase("ride_left") # whoever finds the other one can keep it
	else: G.s.ride_left = cur.duplicate()
	G.s.ride = o; w.rides.refresh(); await w.rides.mount()
func _traced() -> void: # the owner has been watching a dot on a map
	if G.s.day * 1440.0 + G.s.min < float(trace.at) or w.inside != null: return
	trace = {}; if not (G.s.ride as Dictionary).get("hot", false): return
	if w.rides.global_position.distance_to(w.player.global_position) < 30.0: UI.toast("A light is blinking under the saddle. Somebody knows where this bike is.", UI.CORAL); w.report("Bike theft", 1.0, 12.0)
	else: G.s.ride = {}; w.rides.refresh(); UI.toast("The bike you took had a tracker on it. Its owner has it back.", UI.MUTE)

## Every hour: might somebody help themselves to his?
func hourly() -> void:
	var r: Dictionary = G.s.ride; if r.is_empty() or r.k == "wreck" or r.get("broke", false) or w.rides.on or w.rides.global_position.distance_to(w.outside_pos()) < 60.0: return
	var c := (.030 if G.is_night() else .014) * ({bike = 1.0, bike2 = 1.8, scoot = 1.8}.get(r.k, 1.0) as float); if G.s.inv.has("bikelock"): c *= .08
	if randf() < c: lose()
func lose() -> void:
	G.s.ride_gone = {k = G.s.ride.k, x = G.s.ride.x, z = G.s.ride.z, col = G.s.ride.get("col", ""), hot = G.s.ride.get("hot", false), day = int(G.s.day)}; G.s.ride = {}; w.rides.refresh()
func missed(pp: Vector3) -> void: ## he comes back to where it was
	var g: Dictionary = G.s.get("ride_gone", {}); if g.is_empty() or w.inside or Vector2(g.x - pp.x, g.z - pp.z).length() > 7.0 or w.blocked(): return
	G.s.erase("ride_gone"); Au.play("back"); w.player.h.express("shock"); var had: bool = G.s.inv.has("bikelock"); var i := await UI.menu("The bike's gone", [{t = "REPORT IT", sub = "They'll give you a number. Perhaps more", off = g.hot}, {t = "ASK ABOUT", sub = "Somebody always sees something"}, {t = "LEAVE IT", sub = "It was only a bike"}], {info = ("You left it right here. There's half a lock on the ground." if had else "You left it right here, with nothing round it. The bicycle shop sells locks."), hue = UI.BLUE})
	w.player.h.express("rest")
	if i == 0: G.advance(25); G.add_xp("law", 15); G.s.flags.bikeback = {k = g.k, col = g.col, day = int(G.s.day) + 1 + randi() % 3, ok = randf() < .35}; UI.toast("Crime number 4471. They'll ring if it turns up.", UI.TEAL)
	elif i == 1:
		G.advance(40)
		if randf() < .25 + G.lvl("charisma") * .012:
			G.add_xp("charisma", 25); var a := await UI.talk("A LAD ON A WALL", ["%s? Went up the back lane ten minutes ago. He's trying to sell it round the corner for thirty quid." % (Rides.KIND[g.k][0] as String), "I could go and get it. If there's a tenner in it."], {choices = ["Give him a tenner", "Leave it"]}); if a == 0 and G.pay(10): _return(g)
		else: UI.toast("Nobody saw a thing. Three of them were looking at your feet.", UI.MUTE)
func _return(g: Dictionary) -> void: var o := w.outside_pos(); G.s.ride = {k = g.k, x = o.x + 1.0, z = o.z + .4, y = 0.0, m = 900.0, col = g.col, hot = g.get("hot", false)}; w.rides.refresh(); UI.toast("Your bike's back.", UI.TEAL)
func daily() -> void:
	var f = G.s.flags.get("bikeback"); if not f is Dictionary or int(f.day) > int(G.s.day): return
	G.s.flags.erase("bikeback"); if not f.ok: UI.toast("The police have closed the case of your bike.", UI.MUTE); return
	if (G.s.ride as Dictionary).is_empty(): var p: Vector3 = w.town.places.flat.pos + (w.town.places.flat.out as Vector3) * 1.6; G.s.ride = {k = f.k, x = p.x + .8, z = p.z, y = 0.0, m = 900.0, col = f.col}; w.rides.refresh(); UI.toast("The police found your bike. It's outside the flat.", UI.TEAL)
## Lenny takes bikes too
func lenny() -> void:
	var r: Dictionary = G.s.ride; var p := int(value(r.k) * (1.0 + G.lvl("charisma") * .004)); var i := await UI.talk("LENNY", ["Two wheels? I had a feeling today would be small.", "%s. It'll be a different colour by tonight." % G.gbp(p)], {col = UI.BLUE, look = CastLooks.of("lenny"), choices = ["Done", "No thanks"]})
	if i == 0: G.s.ride = {}; w.rides.refresh(); G.earn(p, true); G.add_xp("dealing", 12); UI.toast("%s for a bike" % G.gbp(p), UI.TEAL)
