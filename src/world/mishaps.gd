class_name Mishaps
extends Node3D
## What goes wrong on the motorway: shunts, breakdowns, lanes coned off, and now and then the police stopping everybody for a look.
## One at a time, set out well ahead of the player and cleared away once it's behind them. Traffic sees the cars and files past on its own.
const KIND := {crash = ["Traffic news: an accident ahead on the M39. One lane open.", 4], works = ["Roadworks ahead on the M39. Nobody appears to be working.", 3], broke = ["Traffic news: a breakdown on the M39. Expect gawping.", 2], check = ["Police check ahead on the M39. Slow down for it.", 2]}
var w: World; var cars: Array = []; var bits := []; var kind := ""; var at := Vector3.ZERO; var dir := Vector3.ZERO; var wait := 12.0; var _t := 0.0; var last := Vector3.ZERO; var through := false
func setup(w_: World) -> void: w = w_
func clear() -> void:
	for c in cars: if is_instance_valid(c): c.queue_free()
	for b in bits: if is_instance_valid(b): b.queue_free()
	cars = []; bits = []; kind = ""; through = false
func tick(dt: float) -> void:
	for c: Car in cars: if c.type == "police": c.flash(true)
	_t -= dt
	if _t > 0.0: return
	_t = .5; var pp := w.player.car.global_position if w.player.car else w.player.global_position
	if kind != "":
		var r := pp - at; if r.length() > 620.0 or (r.dot(dir) > 90.0 and r.length() > 260.0): clear(); wait = randf_range(25.0, 60.0); return
		for c: Car in cars: if c.type != "police": c.shaken = 2.0; c.lamps.x = 1.0 if c.lamps.x < .5 else 0.0; c.lamps.y = c.lamps.x; c._lamp() # hazards
		if kind == "check" and not through and r.length() < 9.0:
			through = true; var v := absf(w.player.car.speed) if w.player.car else 0.0
			if v > 15.0: w.crime("Driving through a police check", 1.4, 30.0); UI.toast("Straight through a police check. That was a choice.", UI.CORAL)
			elif w.player.car: UI.toast("They look at you. You look at them. \"Mind how you go.\"", UI.TEAL)
		return
	var n := w.town.nearest_fast(pp); if n < 0: last = pp; return
	wait -= .5; var go := pp - last; last = pp
	if wait > 0.0 or go.length() < 3.0: return
	set_out(n, go.normalized())
func set_out(n: int, way: Vector3, want := "") -> bool: ## follows the road from here, the way the player is going
	var T := w.town; var i := n; var far := 0.0; var d := way
	while far < 300.0:
		var b := -1; var bd := .2; for j: int in T.tadj[i]: if T.fast.has(j): var u: Vector3 = (T.nodes[j] - T.nodes[i]).normalized(); if u.dot(d) > bd: bd = u.dot(d); b = j
		if b < 0: wait = 8.0; return false
		far += T.nodes[i].distance_to(T.nodes[b]); d = (T.nodes[b] - T.nodes[i]).normalized(); i = b
	at = T.nodes[i]; dir = Vector3(d.x, 0, d.z).normalized(); var bag := []; for k in KIND: for q in KIND[k][1]: bag.append(k)
	kind = want if want != "" else bag.pick_random()
	match kind:
		"crash": _car("hatch", 0.0, 2.5, .32); _car(["saloon", "estate", "suv"].pick_random(), 5.0, 2.7, -.28); _car("police", -13.0, 2.9, .12); _cones(-44.0, -18.0); _man(1.5, 5.6, "phone"); _man(4.0, 5.9, "foldarms")
		"works": _car("van", 8.0, 2.9, 0.0); _cones(-46.0, -14.0); for q in 6: _bit("cone", -14.0 + q * 7.0, .95); _man(3.0, 3.2, "foldarms"); _man(4.4, 3.6, "tea")
		"broke": _car(["city", "hatch", "van"].pick_random(), 0.0, 3.5, .04); _man(3.4, 5.8, "phone")
		"check": _car("police", 0.0, 3.0, .5); _car("police", 16.0, 3.0, -.1); _cones(-40.0, -8.0); _man(-3.4, 2.4, "idle", true); _man(6.0, 2.2, "foldarms", true)
	UI.toast(KIND[kind][0], UI.TEAL); return true
func _spot(along: float, left: float) -> Vector3: var p := at + dir * along + Vector3(dir.z, 0, -dir.x) * left; p.y = Town.height(p.x, p.z); return p
func _car(tp: String, along: float, left: float, turn: float) -> void:
	var c := Car.make(tp); w.add_child(c); c.town = w.town; c.mode = "parked"; c.global_position = _spot(along, left); c.rotation.y = atan2(-dir.x, -dir.z) + turn; cars.append(c)
func _bit(nm: String, along: float, left: float) -> void:
	var m := MeshInstance3D.new(); m.mesh = Kit.mesh(nm); m.visibility_range_end = 220.0; add_child(m); m.global_position = _spot(along, left); m.rotation.y = randf() * TAU; bits.append(m)
func _cones(a: float, b: float) -> void: for q in 7: _bit("cone", lerpf(a, b, q / 6.0), lerpf(3.9, .95, minf(1.0, q / 4.5)))
func _man(along: float, left: float, what: String, cop := false) -> void:
	var l: Dictionary = w.cops[0].look if cop else _somebody(); var h := Human.make(l, 1); add_child(h); h.global_position = _spot(along, left); h.rotation.y = atan2(dir.x, dir.z) + randf_range(-.8, .8); h.play(what); if what == "phone": h.hold("phone")
	bits.append(h)
func _somebody() -> Dictionary: var r := RandomNumberGenerator.new(); r.randomize(); return Look.random(r)
