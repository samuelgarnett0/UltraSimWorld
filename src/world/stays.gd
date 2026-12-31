class_name Stays
extends RefCounted
## Somewhere to sleep that isn't yours: hotels, bed and breakfasts, and other people's spare rooms off the KIPSTER app.
## State: G.s.stay = {x, z, nm, kind, till, ate} and G.s.guest = [stars added up, how many]. Buildings are remembered by where they stand, so a newer town never moves you next door.
const HOTEL := { # name: a night, stars, how it is inside, what they say about it
	"The Dozy Lodge": [46.0, 2, 0, "Purple carpet. Motorway hum. Free tea bags"],
	"The Royal Dolphin Hotel": [145.0, 4, 0, "Brass, chandeliers and a man who takes your bag"],
	"Durley Sands Hotel": [98.0, 3, 0, "Sea view if you lean"],
	"The Alum Hotel": [112.0, 3, 0, "White as a tooth. Tea dances on Thursdays"],
	"Mermaid Quay Hotel": [124.0, 4, 0, "New, teal, and very proud of its shower"]}
const BNB := [ # near here, kind it has to be, name, a night, what it is like
	[-560.0, 640.0, ["geo"], "The Gannet Guest House", 48.0, "Sheila does breakfast till nine. Not a minute past"],
	[-150.0, 120.0, ["geo", "semi", "terr"], "Bay View B&B", 42.0, "There is no view of the bay"],
	[740.0, -1060.0, ["cott", "terr", "semi"], "The Old Fleece B&B", 58.0, "Beams. You will hit your head on them"],
	[960.0, -1120.0, ["cott", "terr", "semi"], "Duck End Cottage", 64.0, "Eggs from the ducks. The ducks watch you eat them"],
	[-60.0, -2010.0, ["cott", "terr", "semi", "geo"], "Glover's Rest", 46.0, "Every towel has a glove on it"],
	[160.0, -2100.0, ["semi", "terr", "villa"], "Hendford House", 55.0, "Three sorts of marmalade"],
	[2330.0, -1290.0, ["geo", "villa", "semi"], "Seabreeze Guest House", 62.0, "Pebbles in a bowl, and a sign about sand"],
	[1800.0, -1330.0, ["geo", "terr", "semi"], "The Harbour Light", 57.0, "The rigging sings all night. They call it charm"],
	[2480.0, -1590.0, ["semi", "terr", "geo"], "Queens Park B&B", 44.0, "Handy for the football. Loud on Saturdays"]]
const WHAT := ["Whole flat, own front door", "Private room, shared bathroom", "Loft room, mind your head", "Garden annexe, very quiet", "Box room. It really is a box", "Studio with a hob", "Basement flat, cosy means dark", "Top floor, good light, no lift"]
const SAID := ["\"Lovely host, odd smell.\"", "\"Exactly like the photos, which were blurry.\"", "\"Would stay again if I had to.\"", "\"The cat comes with it.\"", "\"Spotless. Suspiciously so.\"", "\"Host left a cake. I cried.\"", "\"Boiler sounds like a man.\"", "\"Best sleep in months.\"", "\"Somebody else had a key.\""]
static var _bnb := {}; static var _town: Town # building id -> its line in BNB

static func setup(w: World) -> void: ## which houses do rooms, and a board outside each
	if _town == w.town: return
	_town = w.town; _bnb.clear(); var n := 0
	for i in BNB.size():
		var q: Array = BNB[i]; var best := -1; var bd := INF
		for b in w.town.buildings:
			if not b.kind in q[2] or b.tier < 1 or b.get("shut", false) or b.get("dodgy", false) or str(b.get("place", "")) != "" or _bnb.has(int(b.id)): continue
			var d := Vector2(b.pos.x - q[0], b.pos.z - q[1]).length_squared(); if d < bd: bd = d; best = int(b.id)
		if best >= 0: _bnb[best] = i; _board(w, w.town.buildings[best], str(q[3])); _spot(w, "stay%d" % n, str(q[3]), w.town.buildings[best]); n += 1
	for b in w.town.buildings: if HOTEL.has(str(b.get("name", ""))): _spot(w, "stay%d" % n, b.name, b); n += 1
static func _spot(w: World, k: String, nm: String, b: Dictionary) -> void: TownMap.KIND[k] = "bed"; w.town.places[k] = {name = nm, pos = b.door, out = b.out, kind = "stay", b = b.id}
static func _board(w: World, b: Dictionary, nm: String) -> void: ## on two posts by the path, the way they all do
	var n := Node3D.new(); w.town.add_child(n); var s := Vector3(-b.out.z, 0, b.out.x); var p: Vector3 = b.door + s * 1.35 + b.out * .25; p.y = b.door.y; n.position = p; n.rotation.y = atan2(b.out.x, b.out.z)
	for q in [[Vector3(-.34, .60, 0), Vector3(.05, 1.2, .05), "f1ece0"], [Vector3(.34, .60, 0), Vector3(.05, 1.2, .05), "f1ece0"], [Vector3(0, .98, .01), Vector3(.86, .50, .05), "24486b"], [Vector3(0, .63, .01), Vector3(.62, .14, .04), "f1ece0"]]:
		var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = q[1]; m.mesh = x; m.material_override = Rides._m(q[2]); m.position = q[0]; m.visibility_range_end = 70.0; n.add_child(m)
	for q in [[nm.to_upper(), 1.02, 30, "ffffff", .74], ["VACANCIES", .63, 22, "24486b", .6]]:
		var l := Label3D.new(); l.text = q[0]; l.font = UI.F_TITLE; l.font_size = q[2]; l.outline_size = 0; l.modulate = Color(q[3]); l.pixel_size = .0038; l.width = q[4] / .0038; l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.line_spacing = -6; l.position = Vector3(0, q[1] - .02, .042); l.double_sided = false; l.shaded = false; l.visibility_range_end = 40.0; l.alpha_cut = Label3D.ALPHA_CUT_DISCARD; n.add_child(l)

# ------------------------------------------------------------ the booking
static func mine() -> Dictionary: ## where he is booked in, if he still is. Everybody wants you out by eleven
	var v: Dictionary = G.s.get("stay", {}); if v.is_empty(): return v
	return v if G.s.day < int(v.till) or (G.s.day == int(v.till) and G.s.min < 11.0 * 60.0) else {}
static func at(b: Dictionary) -> bool: var v := mine(); return not v.is_empty() and Vector2(b.pos.x - v.x, b.pos.z - v.z).length() < 1.0
static func inside(w: World) -> bool: return w.inside != null and w.in_key == "home" and w.in_place.has("stay")
static func left() -> String: var n := int(mine().get("till", G.s.day)) - int(G.s.day); return "Out by eleven this morning" if n < 1 else "Checkout tomorrow, eleven" if n == 1 else "%d more nights" % n
static func stars() -> float: var g: Array = G.s.get("guest", []); return 5.0 if g.is_empty() else float(g[0]) / float(g[1])
static func ctx(w: World, pp: Vector3) -> Array: ## at a front door
	if _town != w.town: setup(w)
	for id in w.town.places:
		if not str(id).begins_with("stay") or w.town.places[id].pos.distance_to(pp) > 2.6: continue
		var b: Dictionary = w.town.buildings[int(w.town.places[id].b)]; if HOTEL.has(str(b.name)): return [] # it has a proper way in, and a desk
		return [["GO UP TO YOUR ROOM", "stayin", b, UI.ACID, left()] if at(b) else ["RECEPTION", "stay", b, UI.ACID, w.town.places[id].name]]
	return []
static func desk(w: World, b: Dictionary) -> void:
	var i: int = _bnb.get(int(b.id), -1); var nm: String = BNB[i][3] if i >= 0 else str(b.name); var pr: float = BNB[i][4] if i >= 0 else HOTEL[nm][0]; var say: String = BNB[i][5] if i >= 0 else HOTEL[nm][3]
	if G.weekday() in [4, 5]: pr = snappedf(pr * 1.2, 1.0)
	await _nights(w, b, nm, pr, "bnb" if i >= 0 else "hotel", ("Breakfast included. " if i >= 0 or HOTEL[nm][1] > 2 else "") + say, UI.NAVY.lightened(.25) if i >= 0 else UI.TEAL)
static func _nights(w: World, b: Dictionary, nm: String, pr: float, kind: String, sub: String, hue: Color) -> bool:
	var it := []; for q in [[1, "ONE NIGHT", 1.0], [3, "THREE NIGHTS", .95], [7, "A WEEK", .85]]: var c: float = snappedf(pr * q[0] * q[2], 1.0); it.append({t = q[1], right = G.gbp(c), off = not G.can_pay(c), sub = ["Out by eleven", "A little off", "The best rate they do"][it.size()]})
	var j := await UI.menu(nm, it, {hue = hue, sub = sub}); if j < 0: return false
	var old := mine(); if not old.is_empty() and not at(b) and not await UI.yes("Already booked in", "You've a bed at %s. You'd lose it, and they don't do refunds." % old.nm, "BOOK THIS ONE", "KEEP THAT ONE", UI.CORAL): return false
	var n: int = [1, 3, 7][j]; if not G.pay(snappedf(pr * n * [1.0, .95, .85][j], 1.0)): return false
	var small: bool = G.s.min < 5.0 * 60.0; G.s.stay = {x = b.pos.x, z = b.pos.z, nm = nm, kind = kind, till = int(G.s.day) + n - (1 if small else 0), ate = -1}; TownMap.mark(b.pos, 60.0); Au.play("good"); G.save() # after midnight, tonight is already last night
	UI.toast("Booked. %s, %s." % [nm, left().to_lower()], UI.TEAL); return true
static func enter(w: World, b: Dictionary) -> void:
	var v := mine(); if v.is_empty(): UI.toast("Your booking's run out.", UI.CORAL); return
	var t: int = HOTEL[v.nm][2] if HOTEL.has(v.nm) else (0 if v.kind == "bnb" else int(b.tier) if int(b.tier) < 3 else 2)
	var hall := ""; for k in w.town.places: if Grand.base(k) == "hotel" and int(w.town.places[k].b) == int(b.id): hall = k
	var P := {pos = b.door, out = b.out, name = v.nm, stay = true, style = "" if v.kind == "room" else ("inn" if v.kind == "bnb" else ("lodge" if v.nm == "The Dozy Lodge" else "suite"))}
	if hall != "": P.hall = hall; P.spot = Vector3(.8, 0, -5.2); P.look = Vector3(0, 0, 1) # back out by the lift
	await w.go_in("home", P, t, -1, false, true, int(b.id))
	if not G.s.flags.has("stayed"): G.s.flags.stayed = 1; UI.toast("Sleep here and it saves, same as home.", UI.TEAL)
## The morning: breakfast if there is one, and what they thought of you
static func woke(w: World, m: float) -> void:
	if not inside(w) or m < 150.0: return
	var v: Dictionary = G.s.get("stay", {}); if v.is_empty(): return
	if v.kind != "room" and v.nm != "The Dozy Lodge" and G.h() >= 6.0 and G.h() < 10.0 and int(v.ate) != int(G.s.day):
		v.ate = int(G.s.day); var i := await UI.menu("Breakfast", [{t = "THE FULL ENGLISH", sub = "Bacon, eggs, beans, a tomato nobody asked for"}, {t = "TOAST AND TINY JAMS", sub = "Three go in your pocket"}, {t = "SKIP IT"}], {hue = UI.TEAL, sub = "It's in the price"})
		if i == 0 or i == 1: await UI.pass_time("Breakfast downstairs", 35 if i == 0 else 20); G.s.needs.hunger = minf(100.0, G.s.needs.hunger + (70.0 if i == 0 else 30.0)); G.s.needs.social = minf(100.0, G.s.needs.social + 6.0)
	if int(v.till) <= int(G.s.day) and G.h() < 11.0: UI.toast("Checkout's at eleven. The road's waiting, or book another night.", UI.TEAL)
static func out(w: World) -> void: ## closing the door for the last time
	var v: Dictionary = G.s.get("stay", {}); if v.is_empty() or int(v.till) > int(G.s.day): return
	var late: bool = mine().is_empty(); var n: float = 5.0 - (1.5 if late else 0.0) - (1.0 if G.s.needs.hygiene < 25.0 else 0.0) - (1.0 if G.stars() > 0 else 0.0)
	if late: var fine := minf(20.0, maxf(0.0, G.s.cash)); G.s.cash -= fine; UI.toast("Past eleven. They've had %s off you for it." % G.gbp(fine), UI.CORAL); G.s.stay = {}
	if v.kind == "room" and not v.get("said", false): v.said = true; var g: Array = G.s.get("guest", [0.0, 0]); G.s.guest = [float(g[0]) + n, int(g[1]) + 1]; UI.pad.tip("Your host gave you %s stars: %s" % [str(n), "\"Left it cleaner than they found it.\"" if n >= 5.0 else "\"Checkout is a time, not a feeling.\"" if late else "\"The towels. My god, the towels.\""], 6.0)

# ------------------------------------------------------------ KIPSTER: a stranger's spare room, by the night
static func rooms(w: World, area: int) -> Array: ## the same few for three days, then others
	setup(w); var r := RandomNumberGenerator.new(); r.seed = hash([int(G.s.day) / 3, area, "kip"]); var l := w.town.buildings.filter(func(b): return b.tier > 0 and not b.kind in ["big", "flat", "static", "shop", "pub"] and str(b.get("place", "")) == "" and not b.get("shut", false) and not _bnb.has(int(b.id)) and not G.s.props.has(str(b.id)) and _area(b.pos) == area); var o := []; var used := {}
	for i in 40:
		if o.size() >= 6 or l.is_empty(): break
		var b: Dictionary = l[r.randi() % l.size()]; if used.has(b.id): continue
		used[b.id] = 1; o.append({b = b, what = WHAT[r.randi() % WHAT.size()], said = SAID[r.randi() % SAID.size()], stars = snappedf(clampf(r.randfn(4.4, .45), 2.1, 5.0), .1), pr = snappedf((16.0 + 11.0 * float(b.tier)) * r.randf_range(.8, 1.35) * (1.25 if area == 0 else 1.0), 1.0)})
	o.sort_custom(func(a, b): return a.pr < b.pr); return o
static func _area(p: Vector3) -> int: return 3 if p.z > TownMap.SEAM else (0 if p.x > 1550.0 else (1 if p.x > 420.0 and p.z > -1330.0 else 2))
static func open(w: World) -> void:
	var hue := Color("d0567a"); setup(w)
	while true:
		var it := []; var v := mine(); if not v.is_empty(): it.append({t = "YOUR BOOKING", sub = "%s. %s" % [v.nm, left()], right = "GUIDE ME", col = UI.ACID})
		for a in [["HAVENBOURNE", "The city, by the pier"], ["LITTLE FLEECE", "The village on the river"], ["GLOVESTOCK", "Market town, inland"], ["WEYMOUTH", "Down the road from your own bed"]]: it.append({t = a[0], sub = a[1]})
		var i := await UI.menu("KIPSTER", it, {hue = hue, w = .55, sub = "Somebody else's spare room. You're a %.1f star guest" % stars()}); if i < 0: return
		if not v.is_empty():
			if i == 0: G.s.flags.wp = [v.x, v.z]; G.s.flags.gps = "own"; UI.toast("Marked: " + str(v.nm), UI.TEAL); continue
			i -= 1
		if stars() < 3.0 and i < 3: UI.toast("Nobody here will have you. Your reviews got round.", UI.CORAL); continue
		var l := rooms(w, i); var j := await UI.menu(["Havenbourne", "Little Fleece", "Glovestock", "Weymouth"][i], l.map(func(q): return {t = str(q.b.addr).to_upper(), sub = "%s  ·  %.1f stars" % [q.what, q.stars], right = G.gbp(q.pr) + " a night"}), {hue = hue, w = .6, sub = "New rooms every few days"}); if j < 0: continue
		var q: Dictionary = l[j]; var h := (w.acts.doors.who(q.b).name as String).split(" ")[0]
		if await _nights(w, q.b, str(q.b.addr), q.pr, "room", "%s, with %s. %s" % [q.what, h, q.said], hue): G.s.flags.wp = [q.b.door.x, q.b.door.z]; G.s.flags.gps = "own"; UI.toast("%s has sent the code for the key safe. It's marked on your map." % h, UI.TEAL); return
