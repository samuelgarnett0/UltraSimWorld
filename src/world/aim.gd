class_name Aim
extends RefCounted
## Tap somebody, a door or a car, to choose them. Only then does the screen offer things to do with them. Pick something from further off and he walks over first.
var w: World
var on: Node3D = null:       # who or what is chosen. Never hands back something that has since been taken away
	get: return on if is_instance_valid(on) else null
var hint: Node3D = null:     # somebody close enough to choose, marked with a small ring
	get: return hint if is_instance_valid(hint) else null
var by_hand := false        # tapped, rather than picked for him
## A door that has been chosen: a marker standing where he would stand
class Spot extends Node3D:
	var nm := ""
	var sub := ""
	var out := Vector3.FORWARD
	var public := false
	var wide := false # double doors
## Something indoors: a shelf, a till, a machine, a bed. What it does is one of the room's own points
class Thing extends Spot:
	var pt := {}
	var c := Vector3.ZERO # the middle of it, to turn towards
const ASK := ["back:", "rummage", "loot:", "exit", "work:", "sleep", "steal"] ## these wait to be pressed: he only walks over
var going := {}             # walking over to do something: {act, d, t}
const FAR := 16.0

func ok(q) -> bool: return q != null and is_instance_valid(q) and (q as Node3D).is_visible_in_tree()
func clear() -> void: _pick(null); hint = null; going = {}
func _pick(q: Node3D) -> void:
	if on != q and on is Spot and is_instance_valid(on): on.queue_free()
	on = q
func door(q) -> bool: return q is Spot
static func auto() -> bool: return Gamepad.on or G.settings.get("autoaim", false)
## Every door from here that opens to somebody: [where he stands, which way it faces, name, line under it, is it a shop or a public place]
func doors(far: float) -> Array:
	var o := []; if w.inside: return o
	var pp := w.player.global_position
	for j in w.town.places:
		var p: Dictionary = w.town.places[j]; if p.has("out") and (j == "flat" or Interior.has(j)) and (p.pos as Vector3).distance_to(pp) < far: o.append([p.pos, p.out, p.name if j != "flat" else "Gull Court", w.hours(j) if j != "flat" else "", true])
	for q in w.town.shops: if q.has("out") and (q.pos as Vector3).distance_to(pp) < far and Interior.has(q.k): o.append([q.pos, q.out, q.name, w.hours(q.k, q), true])
	for b in w.town.buildings: if b.tier > 0 and b.kind != "flat" and (b.door as Vector3).distance_to(pp) < far: o.append([b.door, b.out, b.addr, "Your place" if G.s.props.has(str(b.id)) else "", false])
	return o
func _spot(e: Array) -> Spot: var s := Spot.new(); w.add_child(s); s.global_position = e[0]; s.nm = e[2]; s.sub = e[3]; s.out = e[1]; s.public = e[4]; s.wide = w.town.buildings.any(func(b): return b.kind == "big" and (b.door as Vector3).distance_to(e[0]) < 1.0); return s
## The INTERACT button with nothing chosen: whoever is in front of him, or the nearest door
func grab() -> bool:
	if hint: _pick(hint); by_hand = true; w.ctx_t = 0.0; w._context(); return true
	var b := []; var bd := 7.0
	for e in doors(7.0): var d: float = (e[0] as Vector3).distance_to(w.player.global_position); if d < bd: bd = d; b = e
	if b.is_empty(): return false
	_pick(_spot(b)); by_hand = true; w.ctx_t = 0.0; w._context(); return true
func _mid(q: Node3D) -> Vector3: return q.global_position + Vector3(0, .6 if bike(q) else .75 if car(q) else (.4 if q is Ped and q.state in ["down", "dead", "tumble"] else 1.1), 0)
func bike(q) -> bool: return q is Chained.Bike
func car(q) -> bool: return q is Car or q is Parking.Stood
func person(q) -> bool: return q is Ped or q is Human
func all() -> Array: ## everything that could be tapped from here
	var o := []
	if w.inside: o = w.inside.people.filter(func(h): return is_instance_valid(h) and h.visible)
	else:
		for q in w.peds + w.cops + [w.dazza]: if q.visible and q.state != "off": o.append(q)
		for i in w.parking.here: o.append(w.parking.here[i])
		o.append_array(w.chained.here.values()); if w.chained.left: o.append(w.chained.left)
		o.append_array(w.parked + w.cars); if w.my_car: o.append(w.my_car)
	return o.filter(func(q): return ok(q))
## A tap on the glass, in the pad's own coordinates. True if it landed on something.
func tap(p: Vector2, sz: Vector2) -> bool:
	if w.player.car or w.rides.on or w.cam == null: return false
	var k := sz / Vector2(w.get_viewport().get_visible_rect().size); var best: Node3D = null; var bs := 1e9; var pp := w.player.global_position
	for q: Node3D in all():
		var d := q.global_position.distance_to(pp); if d > FAR or w.cam.is_position_behind(_mid(q)): continue
		var a := w.cam.unproject_position(q.global_position + Vector3(0, .1, 0)) * k; var hi := 1.75 if person(q) else 1.3
		if q is Ped and q.state in ["down", "dead", "tumble"]: hi = .5
		var b := w.cam.unproject_position(q.global_position + Vector3(0, hi, 0)) * k; var tall := absf(a.y - b.y); var near := Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p); var room := maxf(tall * (.30 if person(q) else 1.15), 34.0)
		if near > room or w.wall_between(w.cam.global_position, _mid(q)) and w.wall_between(pp + Vector3(0, 1.4, 0), _mid(q)): continue
		var sc := near / room + d * .05 + (0.0 if person(q) else .35); if sc < bs: bs = sc; best = q
	if best and bs > .55 and w.inside and _thing(p / k): return true # a shelf with somebody stood near it
	if best == null or bs > .55: # a door, unless a finger was plainly on somebody
		var de := []; var ds := bs - .25 if best else 1e9
		for e in doors(FAR):
			var f: Vector3 = e[0] - (e[1] as Vector3) * .9; if w.cam.is_position_behind(f + Vector3(0, 1, 0)): continue
			var a := w.cam.unproject_position(f + Vector3(0, .1, 0)) * k; var b := w.cam.unproject_position(f + Vector3(0, 2.1, 0)) * k; var room := maxf(absf(a.y - b.y) * .42, 40.0); var near := Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p); if near > room: continue
			if (e[1] as Vector3).dot(w.cam.global_position - f) < 0.0: continue # the far side of the house
			var sc: float = near / room + (e[0] as Vector3).distance_to(pp) * .05; if sc < ds: ds = sc; de = e
		if not de.is_empty():
			going = {}
			if on is Spot and (on as Spot).global_position.distance_to(de[0]) < .3: _pick(null)
			else: _pick(_spot(de))
			by_hand = true; Au.play("tick"); w.ctx_t = 0.0; w._context(); G.s.flags.tapped = 1; return true
	if best == null:
		if w.inside and _thing(p / k): return true
		if on: clear(); w.ctx_t = 0.0
		return false
	going = {}; _pick(null if best == on else best); by_hand = true; Au.play("tick"); w.ctx_t = 0.0; w._context(); G.s.flags.tapped = 1; return true
## What a finger landed on indoors: down the line of sight until it meets a piece of furniture or the floor, then whatever that is for
func under(p: Vector2) -> Dictionary: ## {pt, c} or {}
	var I := w.inside; var o := w.cam.project_ray_origin(p) - World.IN; var n := w.cam.project_ray_normal(p); var L := []; var half := I.size * .5 + Vector2(.05, .05)
	for it in I.layout: if not Plan.flat(it[0]): L.append([Plan.rect_of(it[0], it[1], it[2], it[3]).grow(.03), float(Plan.bb(it[0])[2])])
	var at := Vector3.INF; var hit := []; var s := 0.0
	while s < 22.0 and at == Vector3.INF:
		s += .06; var q := o + n * s; if absf(q.x) > half.x or absf(q.z) > half.y or q.y > 3.2: continue
		if q.y <= 0.0: at = q; break
		for e in L: if q.y < e[1] and (e[0] as Rect2).has_point(Vector2(q.x, q.z)): at = q; hit = e; break
	if at == Vector3.INF: return {}
	var b := {}; var bd := 1e9; var h := Vector2(at.x, at.z)
	for q in I.pts:
		var v := Vector2(q.pos.x, q.pos.z); var d := v.distance_to(h); if hit.is_empty() and d > .75: continue
		if not hit.is_empty(): var r: Rect2 = hit[0]; var e := v.clamp(r.position, r.end).distance_to(v); if e > 1.45: continue; d = d * .6 + e
		if d < bd: bd = d; b = q
	if b.is_empty(): return {}
	return {pt = b, c = Vector3((hit[0] as Rect2).get_center().x, 0, (hit[0] as Rect2).get_center().y) if not hit.is_empty() and minf((hit[0] as Rect2).size.x, (hit[0] as Rect2).size.y) * 2.5 > maxf((hit[0] as Rect2).size.x, (hit[0] as Rect2).size.y) else at}
var _g: Raid; var _of: Interior
func _way(to: Vector3) -> PackedVector2Array: ## round the furniture, not through it
	var I := w.inside; var g: Raid = I.crowd.g if I.crowd else null
	if g == null:
		if _of != I or _g == null: I.plan._walkable(I.layout); _g = Raid.new(); _g.w = w; _g.I = I; _g._grid(); _of = I; I.tree_exiting.connect(func(): if _of == I: _g.free(); _g = null; _of = null)
		g = _g
	return g.way(w.player.global_position - World.IN, to)
func _round(to: Vector3, me: Vector2) -> PackedVector2Array: ## somebody is stood in the way
	var I := w.inside; var g: Raid = I.crowd.g if I.crowd else _g; var shut := []; if g == null: return PackedVector2Array()
	for h in I.people:
		if not is_instance_valid(h) or not h.visible: continue
		var c := Vector2(h.position.x, h.position.z); if c.distance_to(me) > 2.4: continue
		var m := g._cell(c); for x in range(-3, 4): for y in range(-3, 4):
			var q := m + Vector2i(x, y); if Vector2(x, y).length() > 2.6 or not g.g.is_in_boundsv(q) or g.g.is_point_solid(q) or q == g._cell(me): continue
			g.g.set_point_solid(q, true); shut.append(q)
	var o := g.way(Vector3(me.x, 0, me.y), to); for q in shut: g.g.set_point_solid(q, false)
	return o if not o.is_empty() else g.way(Vector3(me.x, 0, me.y), to)
func _thing(p: Vector2) -> bool:
	var u := under(p); if u.is_empty(): return false
	var path := _way(u.pt.pos); if path.is_empty(): return false
	going = {}; var s := Thing.new(); w.add_child(s); s.pt = u.pt; s.c = u.c; s.nm = str(u.pt.label).capitalize(); s.global_position = World.IN + (u.c as Vector3) * .35 + (u.pt.pos as Vector3) * .65; _pick(s); by_hand = true; going = {act = u.pt.act, d = s, t = 0.0, path = path, i = 0}
	Au.play("tick"); w.ctx_t = 0.0; w._context(); G.s.flags.tapped = 1; return true
func _to_thing(mv: Vector2) -> Vector2:
	var s: Thing = going.d; var pp := w.player.global_position - World.IN; pp.y = 0
	if w.inside == null or mv.length() > .25 or going.t > 14.0 or w.busyact: going = {}; _pick(null); return mv
	var P: PackedVector2Array = going.path; var me := Vector2(pp.x, pp.z)
	while going.i < P.size() and P[going.i].distance_to(me) < (.16 if going.i == P.size() - 1 else .24): going.i += 1
	if going.i >= P.size():
		var a: String = going.act; var pt: Dictionary = s.pt; var f := s.c - pp; f.y = 0; going = {}; w.player.velocity = Vector3.ZERO
		if f.length() > .2: w.player.rotation.y = atan2(-f.x, -f.z)
		_pick(null); w.ctx_t = 0.0; w._context()
		if not ASK.any(func(q): return a.begins_with(q)) and w.burgle.is_empty() and w.inside.pts.has(pt): w.acts.run(a, pt)
		return Vector2.ZERO
	var dt: float = going.t - float(going.get("lt", 0.0)); going.lt = going.t; going.slow = float(going.get("slow", 0.0)) + dt if w.player.velocity.length() < .3 and going.t > .5 else 0.0
	if going.slow > .35: going.slow = -.6; going.path = _round(s.pt.pos, me); going.i = 0; P = going.path; if P.is_empty(): return Vector2.ZERO
	return (P[going.i] - me).normalized().rotated(w.cam_yaw) * .72
## Every few hundredths of a second: is the choice still any good, and who else is close enough to be worth a mark?
func tick() -> void:
	if on and (not ok(on) or on.global_position.distance_to(w.player.global_position) > FAR + 4.0 or (on is Ped and on.state == "off")): _pick(null); going = {}
	if on and not by_hand and going.is_empty() and on.global_position.distance_to(w.player.global_position) > 3.8: _pick(null) # picked for him, and he has walked on
	hint = null; if (on and (by_hand or not going.is_empty())) or w.player.car or w.rides.on or w.player.sneaking: return
	var pp := w.player.global_position; var f := -Basis(Vector3.UP, w.cam_yaw).z; var bs := 1e9
	for q: Node3D in all():
		var to := q.global_position - pp; to.y = 0; var d := to.length(); if d > (3.4 if person(q) else 2.7) or f.dot(to / maxf(d, .01)) < .2: continue
		if q is Ped and q.state in ["flee", "fight", "down", "dead"]: continue
		var sc := d + (0.0 if person(q) else 1.2); if sc < bs: bs = sc; hint = q
	if auto() and hint and not w.fighting():
		if hint != on: _pick(hint); by_hand = false; w.ctx_t = 0.0
		hint = null
## Close enough to do it now?
func reach(q: Node3D) -> float: return 1.2 if door(q) else 1.5 if bike(q) else 1.95 if person(q) else 3.2
func act(a: String, d) -> bool: ## true if he has to walk there first
	if not (d is Node3D) or not ok(d) or w.player.car: return false
	var q: Node3D = d; if q.global_position.distance_to(w.player.global_position) <= reach(q) + .5: return false
	if not (person(q) or car(q) or bike(q) or door(q)): return false
	going = {act = a, d = d, t = 0.0}; return true
func steer(dt: float, mv: Vector2) -> Vector2: ## the thumbstick, or his own feet when he has been told to walk over
	if going.is_empty(): return mv
	going.t += dt; var q = going.d
	if q is Thing and ok(q): return _to_thing(mv)
	if mv.length() > .25 or going.t > 9.0 or not ok(q): going = {}; return mv
	var to: Vector3 = q.global_position - w.player.global_position; to.y = 0
	if q is Ped and to.length() < 7.0 and q.state in ["walk", "spot"]: q.wait = maxf(q.wait, .6); q.minding = w.player # they see him coming
	if to.length() <= reach(q):
		var g := going; going = {}
		if q is Spot: # there: straight in if it is open, otherwise he stands and the choices come up
			var pub: bool = (q as Spot).public; w.player.velocity = Vector3.ZERO; _pick(null); w._context()
			if pub: for c in w.ctx_acts: if str(c[1]).begins_with("enter:"): w.acts.run(c[1], c[2]); break
			return Vector2.ZERO
		w.acts.run(g.act, g.d); return Vector2.ZERO
	var v := Vector2(to.x, to.z).normalized().rotated(w.cam_yaw); return v * (.95 if to.length() > 2.6 else .7)

const WHOM := {lobby = "Neighbour", home = "Lives here", hospital = "Patient", vet = "Pet owner", school = "Student", college = "Student", uni = "Student", library = "Reader", gym = "Member", police = "Visitor", court = "Visitor", cell = "Inmate", station = "Passenger", casino = "Punter", arcade = "Punter", bingo = "Punter", bookies = "Punter", hotel = "Guest", bnb = "Guest", jobs = "Jobseeker", clubhouse = "Member", hope = "Visitor", lighthouse = "Visitor", dentist = "Patient", chemist = "Customer", pub = "Regular", docks = "Docker", haulage = "Driver", storage = "Visitor", church = "Visitor"}
static func whom(k: String, w: World) -> String: ## a customer is somebody in a shop
	if k == "home": return "Guest" if w.in_home != -1 or w.in_place.has("stay") else "Lives here"
	if Grand.has(k): return {meridian = "Punter", hotel = "Guest", royal = "Patient", uni = "Student", highschool = "Student", block = "Neighbour", leisure = "Member", offices = "Visitor", townhall = "Visitor"}.get(Grand.base(k), "Customer")
	if WHOM.has(k): return WHOM[k]
	return "Customer" if Hours.keeps(k) or Trades.has(k) else "Visitor"
func title(q: Node3D) -> Array: ## the name over their head, and a line under it
	if q is Ped:
		if q == w.dazza: return ["Dazza Pike", "Boxing gloves, bad ideas"]
		if q.cop: return ["Police officer", ""]
		var kn: Dictionary = G.s.known.get("h%d" % hash(var_to_str(q.look)), {}); return [kn.name, (Folk.rank(kn) as String).capitalize()] if kn.get("named", false) else ["Stranger", ""]
	if q is Human:
		var m: Dictionary = q.get_meta("who", {}); if m.get("friend", "") != "": return [DB.FRIENDS[m.friend].name, "Rank %d" % int(G.s.friends[m.friend][0])]
		var c: String = m.get("cast", ""); if c != "" and Cast.P.has(c): return [Cast.P[c][0], Cast.P[c][3]]
		if m.get("on", false): return ["Staff", ""]
		return [whom(w.in_key, w), ""]
	if q is Spot: return [q.nm, q.sub]
	if bike(q): return w.chained.title(q)
	var i := Motors.info(w, q); return [i.name, i.line]
## What can be done with whoever is chosen
func options() -> Array:
	var o := []; if not ok(on): return o
	if on is Thing: return []
	if on is Spot:
		if on.global_position.distance_to(w.player.global_position) > 2.0: return [["GO IN" if on.public else "GO TO THE DOOR", "walkup", on, UI.ACID, on.nm]]
		return []
	if on is Ped:
		var q: Ped = on
		if q.state in ["down", "dead", "tumble"]: return [["GO THROUGH POCKETS", "rob", q, UI.CORAL]] if not q.robbed else []
		if q.state == "hands": return [["TAKE THEIR WALLET", "rob", q, UI.CORAL]]
		if q == w.dazza: return [["TALK TO DAZZA", "friend:dazza", q, UI.ACID], ["DAZZA'S STOCK", "supplier", q, UI.PAPER]]
		if q.cop or q.state in ["flee", "fight"]: return []
		o.append_array(Famous.ctx(q)); if not o.is_empty(): return o
		o.append(["TALK", "chat", q, UI.ACID])
		if q.buyer and G.s.stash.values().any(func(v): return v > 0): o.append(["SELL TO THEM", "deal", q, UI.ACID])
		if G.s.weapon != "": o.append(["MUG THEM", "mug", q, UI.CORAL])
	elif on is Human:
		var m: Dictionary = on.get_meta("who", {})
		if m.get("friend", "") != "": o.append(["TALK TO " + (DB.FRIENDS[m.friend].name as String).split(" ")[0].to_upper(), "friend:" + str(m.friend), on, UI.ACID])
		else: o.append(["TALK", "chatin", on, UI.ACID])
		if m.get("on", false) and w.burgle.is_empty():
			var key: String = w.in_key if DB.BIZ.has(w.in_key) else str(w.in_place.get("uid", w.in_key)); if not Trades.deal(key).is_empty() and w.in_key != "costless": o.append(["RUN THE BUSINESS" if G.s.biz.has(key) else "ABOUT THE BUSINESS", "aboutbiz:" + w.in_key, on, UI.PAPER])
			if G.s.weapon != "" and not Trades.hold(w.in_key).is_empty(): o.append(["HOLD THEM UP", "holdup:" + w.in_key, on, UI.CORAL])
	elif bike(on): o = w.chained.options(on)
	else: o = Dealers.options(w, on, Motors.options(w, on))
	return o
