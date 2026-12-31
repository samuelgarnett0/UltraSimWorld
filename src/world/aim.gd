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
		if on: clear(); w.ctx_t = 0.0
		return false
	going = {}; _pick(null if best == on else best); by_hand = true; Au.play("tick"); w.ctx_t = 0.0; w._context(); G.s.flags.tapped = 1; return true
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

func title(q: Node3D) -> Array: ## the name over their head, and a line under it
	if q is Ped:
		if q == w.dazza: return ["Dazza Pike", "Boxing gloves, bad ideas"]
		if q.cop: return ["Police officer", ""]
		var kn: Dictionary = G.s.known.get("h%d" % hash(var_to_str(q.look)), {}); return [kn.name, (Folk.rank(kn) as String).capitalize()] if kn.get("named", false) else ["Stranger", ""]
	if q is Human:
		var m: Dictionary = q.get_meta("who", {}); if m.get("friend", "") != "": return [DB.FRIENDS[m.friend].name, "Rank %d" % int(G.s.friends[m.friend][0])]
		var c: String = m.get("cast", ""); if c != "" and Cast.P.has(c): return [Cast.P[c][0], Cast.P[c][3]]
		return ["Staff" if m.get("on", false) else "Customer", ""]
	if q is Spot: return [q.nm, q.sub]
	if bike(q): return w.chained.title(q)
	var i := Motors.info(w, q); return [i.name, i.line]
## What can be done with whoever is chosen
func options() -> Array:
	var o := []; if not ok(on): return o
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
