class_name Camp
extends Node3D
## His own tent: put up on any clear bit of ground, slept in, and packed away again. Stays where he left it. G.s.tent = [x, y, z, yaw]
const COL := Color("d9782f"); const COL2 := Color("2f5d6e")
var w: World; var body: StaticBody3D; var mi: MeshInstance3D
static var _mesh: ArrayMesh
## A two-man ridge tent: porch to the front (-Z), flysheet, poles, guy ropes and pegs
static func mesh() -> ArrayMesh:
	if _mesh: return _mesh
	var m := MK.new(); var rope := MK.new(); var hw := .82; var hl := 1.12; var ht := 1.18
	var sheet := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void: # a panel that sags a touch in the middle, seen from both sides
		var n := 7; var up := (b - a).cross(d - a).normalized(); var P := []
		for i in n + 1: for j in n + 1: var u := float(i) / n; var v := float(j) / n; P.append(a.lerp(b, u).lerp(d.lerp(c, u), v) - up * sin(PI * u) * sin(PI * v) * .045)
		for i in n: for j in n:
			var q := [P[i * (n + 1) + j], P[(i + 1) * (n + 1) + j], P[(i + 1) * (n + 1) + j + 1], P[i * (n + 1) + j + 1]]
			m.tri(q[0], q[1], q[2], col); m.tri(q[0], q[2], q[3], col); var t := up * -.006; m.tri(q[0] + t, q[2] + t, q[1] + t, col.darkened(.35)); m.tri(q[0] + t, q[3] + t, q[2] + t, col.darkened(.35))
	for s: float in [-1.0, 1.0]:
		var top0 := Vector3(0, ht, -hl); var top1 := Vector3(0, ht * .94, hl); var a := Vector3(s * hw, .03, -hl); var b := Vector3(s * hw, .03, hl)
		if s > 0: sheet.call(top0, top1, b, a, COL)
		else: sheet.call(top1, top0, a, b, COL)
		for z: float in [-hl * .36, hl * .36]: m.cyl(Vector3(s * .006, ht * .97, z), Vector3(s * (hw + .004), .05, z), .006, .006, 4, COL.darkened(.22)) # seams
		m.cyl(a + Vector3(s * .01, .02, 0), b + Vector3(s * .01, .02, 0), .012, .012, 6, COL2) # the hem
		if s > 0: sheet.call(top1, Vector3(0, .02, hl + .10), b, top1.lerp(b, .02), COL2)
		else: sheet.call(Vector3(0, .02, hl + .10), top1, top1.lerp(b, .02), b, COL2)
		# front flaps, tied back
		m.tri(top0, Vector3(s * hw, .03, -hl), Vector3(s * hw * .52, .03, -hl - .02), COL2); m.tri(top0, Vector3(s * hw * .52, .03, -hl - .02), Vector3(s * hw, .03, -hl), COL2.darkened(.3))
		for z: float in [-hl * .92, 0.0, hl * .92]: # ropes and pegs
			var f := Vector3(s * hw * .72, ht * .36, z); var g := Vector3(s * (hw + .52), .0, z * 1.12); rope.cyl(f, g, .0045, .0045, 5, Color("d9d2bd")); m.box(f + Vector3(s * .004, .0, 0), Vector3(.012, .05, .05), COL2); m.cyl(g + Vector3(s * .02, .07, 0), g + Vector3(-s * .02, -.04, 0), .008, .006, 5, Color("9aa4ac"))
	m.cyl(Vector3(0, 0, -hl), Vector3(0, ht + .03, -hl), .013, .013, 8, Color("b9c2c8")); m.cyl(Vector3(0, ht + .02, -hl - .02), Vector3(0, ht * .94 + .02, hl + .02), .012, .012, 6, COL.darkened(.25))
	rope.cyl(Vector3(0, ht, -hl), Vector3(0, .0, -hl - .95), .0045, .0045, 5, Color("d9d2bd"))
	m.box(Vector3(0, .015, 0), Vector3(hw * 1.9, .02, hl * 2.0), Color("3a4148")) # groundsheet, and a bag laid out on it
	m.box(Vector3(.05, .07, .10), Vector3(.62, .09, 1.75), Color("3f6d9a")); m.box(Vector3(.05, .11, -.62), Vector3(.52, .05, .34), Color("8fb4cf"))
	_mesh = m.commit(Mats.toon(.004)); var rm: ArrayMesh = rope.commit(Mats.toon(0.0)); _mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, rm.surface_get_arrays(0)); _mesh.surface_set_material(_mesh.get_surface_count() - 1, rm.surface_get_material(0)); return _mesh
func setup(ww: World) -> void: w = ww; refresh()
func pitched() -> bool: return G.s.get("tent") is Array and (G.s.tent as Array).size() == 4
func refresh() -> void: ## put it where the save says it is
	if mi: mi.queue_free(); body.queue_free(); mi = null; body = null
	if not pitched(): return
	var t: Array = G.s.tent; var x := Transform3D(Basis(Vector3.UP, t[3]), Vector3(t[0], t[1], t[2])); mi = MeshInstance3D.new(); mi.mesh = mesh(); mi.transform = x; mi.visibility_range_end = 140.0; add_child(mi)
	body = StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0; body.transform = x; var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(1.5, 1.1, 2.1); cs.shape = sh; cs.position = Vector3(0, .55, .05); body.add_child(cs); add_child(body)
## Why not here, or "" if it's fine
func no(p: Vector3) -> String:
	if w.inside: return "Not indoors."
	if w.player.car or w.rides.on: return "Get off first."
	for r in w.town.buildings: if (r.door as Vector3).distance_to(p) < 7.0: return "Too close to somebody's door."
	var g := w.roads(); if g.get_point_count() > 0 and g.get_closest_position_in_segment(p).distance_to(p) < 7.5: return "Not on the road."
	var sp := w.get_world_3d().direct_space_state; var c := p - w.player.global_basis.z * 2.3; var q := PhysicsShapeQueryParameters3D.new(); var b := BoxShape3D.new(); b.size = Vector3(2.0, 1.0, 2.6); q.shape = b; q.transform = Transform3D(Basis(Vector3.UP, w.player.rotation.y + PI), c + Vector3(0, .85, 0)); q.exclude = [w.player.get_rid()]; q.collision_mask = 0xffffffff
	if not sp.intersect_shape(q, 1).is_empty(): return "There isn't room. It needs a clear bit of ground, two metres by three."
	var lo := 1e9; var hi := -1e9
	for e in [Vector3(-.9, 0, -1.2), Vector3(.9, 0, -1.2), Vector3(-.9, 0, 1.2), Vector3(.9, 0, 1.2)]: var a: Vector3 = q.transform * e; var y := Town.height(a.x, a.z); lo = minf(lo, y); hi = maxf(hi, y)
	if lo < Town.SEA + .5: return "It'd be under water by midnight."
	return "It's too steep." if hi - lo > .30 else ""
func pitch() -> void:
	if pitched(): UI.toast("It's already up, somewhere else."); return
	var p := w.player; var why := no(p.global_position); if why != "": UI.toast(why, UI.CORAL); Au.play("no"); return
	var c := p.global_position - p.global_basis.z * 2.3; c.y = Town.height(c.x, c.z)
	p.h.flex.act("dust", 1.6); Au.play("cloth", .7, 2); await Settle._hold(w, 1.2); G.s.tent = [c.x, c.y, c.z, p.rotation.y + PI]; refresh()
	mi.scale = Vector3(1, .06, 1); var b0 := mi.transform; await CarDoor.over(w, .8, func(k): mi.transform = b0 * Transform3D(Basis.from_scale(Vector3(1, lerpf(1.0, 1.0 / .06, smoothstep(0, 1, k)), 1)), Vector3.ZERO)); refresh(); Au.play("velcro"); Au.play("good", 1.0, -4); G.advance(15); G.save(); UI.toast("Up in fifteen minutes. One peg left over.", UI.TEAL)
func pack() -> void:
	w.player.h.flex.act("dust", 1.6); Au.play("cloth", .6, 2); await Settle._hold(w, 1.0); G.s.erase("tent"); refresh(); G.advance(10); UI.toast("Back in its bag. It never fits.", UI.TEAL)
func ctx(p: Vector3) -> Array: return _pitch(p) + _roof(p) + _busk(p) + ([["SET UP A STALL", "stall", null, UI.TEAL, "Sell your paintings"]] if Hung.can(p) else [])
func _roof(p: Vector3) -> Array: ## a bus shelter will do, if it has to
	if not (G.is_night() and (Bills.homeless() or Weather.raining(w))) or G.stars() > 0 or not Weather.covered(w, p): return []
	return [["SLEEP UNDER HERE", "shelter", null, UI.PAPER, "Rough, but dry"]]
static func _busk(p: Vector3) -> Array: ## the two or three spots where people stop to listen
	if not G.s.inv.has("guitar") or G.town == null: return []
	for k in ["clock", "park", "station", "bill"]: if G.town.places.has(k) and (G.town.places[k].pos as Vector3).distance_to(p) < 9.0: return [["BUSK HERE", "busk", null, UI.TEAL, "Case down, chin up"]]
	return []
func _pitch(p: Vector3) -> Array:
	if not pitched(): return [["PITCH THE TENT", "camp:pitch", null, UI.PAPER]] if G.s.inv.has("tent") and Bills.homeless() and G.is_night() and no(p) == "" else []
	var t: Array = G.s.tent; if Vector3(t[0], t[1], t[2]).distance_to(p) > 2.7: return []
	return [["GET IN THE TENT", "camp:in", null, UI.ACID], ["PACK IT AWAY", "camp:pack", null, UI.PAPER]]
func run(a: String) -> void:
	match a:
		"pitch": await pitch()
		"pack": await pack()
		"in":
			var p := w.player; var t: Array = G.s.tent; var x := Transform3D(Basis(Vector3.UP, t[3]), Vector3(t[0], t[1], t[2])); var from := p.global_position; var m0 := [p.collision_layer, p.collision_mask]; var door := x * Vector3(0, 0, -1.75)
			await w.steps(door, clampf(p.global_position.distance_to(door) / 1.8, .1, 2.2)); await Settle._turn(w, float(t[3]) + PI, .3); p.collision_layer = 0; p.collision_mask = 0; await Settle._go(w, x * Vector3(0, 0, -.2), float(t[3]) + PI, "sneak", .8); p.visible = false
			await Bills.rough(w, "tent"); p.visible = true; await Settle._go(w, door, float(t[3]), "sneak", .7); p.collision_layer = m0[0]; p.collision_mask = m0[1]; p.h.play("idle"); if p.global_position.distance_to(from) > 6.0: p.global_position = from
