class_name Charger
extends Node3D
## A plug in the wall by the bed, a lead, and somewhere to put the phone down: a cardboard box to begin with, the bedside table once there is one.
## The phone lies there while it charges (G.s.plug), and says how full it is.
const RATE := 1.5 # percent a minute: flat to full in just over an hour
var room: Interior; var pt := {}; var handset := Node3D.new(); var pct: Label3D; var lamp: MeshInstance3D; var _was := -1
static func budge(lay: Array) -> void: ## a pot plant in the only spot by the head of the bed goes to the foot of it
	for e in lay: if Settle.bed(e[0]):
		var x := Plan.xf(e[1], e[2], e[3]); var hw := float(Plan.bb(e[0])[1])
		for f in lay: if (f[0] as String).begins_with("plant"):
			var l := x.affine_inverse() * Vector3(f[1], 0, f[2])
			if absf(l.x) > hw and absf(l.x) < hw + .75 and l.z > -.8: var to := x * Vector3(0, 0, float(Plan.bb(e[0])[3]) - .42); f[1] = to.x; f[2] = to.z
		return
static func near_bed(I: Interior) -> void: ## one for his own home, by the first bed that has room for it
	for e in I.layout: if Settle.bed(e[0]):
		var c := Charger.new(); c.room = I
		if c.place(e): I.add_child(c); return
		c.free()
func place(e: Array) -> bool:
	var x := Plan.xf(e[1], e[2], e[3]); var bb := Plan.bb(e[0]); var top := Vector3.ZERO; var bd := 1e9
	for f in room.layout: if f[0] in ["lamp_n", "bedside", "night"]: var d := Vector2(f[1] - x.origin.x, f[2] - x.origin.z).length(); if d < 1.75 and d < bd: bd = d; top = Vector3(f[1], Interior.TOPS.get(f[0], [.50])[0] if Interior.TOPS.has(f[0]) else .52, f[2])
	var box := top == Vector3.ZERO; var best := 1e9; var wall := []
	if box:
		for s: float in [1.0, -1.0]: for z: float in [.70, .52, -.60]:
			var p := x * Vector3(s * (float(bb[1]) + .25), 0, z); var q := Rect2(p.x - .20, p.z - .18, .40, .36); var ri = room.room_at(p); if ri < 0 or not (room.plan.rooms[ri].r as Rect2).grow(-Plan.T).encloses(q): continue
			var free := true; for f in room.layout: if Plan.box.has(Plan.mesh_of(f[0])) and not Plan.flat(f[0]) and f != e and Plan.rect_of(f[0], f[1], f[2], f[3]).grow(.02).intersects(q): free = false; break
			if not free: continue
			var stands := [Vector3(0, 0, -.45), Vector3(0, 0, .45), Vector3(.45, 0, 0), Vector3(-.45, 0, 0)].any(func(o): return room.plan.can_stand(Vector2(p.x + o.x, p.z + o.z)))
			var sc := (0.0 if stands else 5.0) + (.70 - z) * .4 + (0.0 if s > 0 else .05); if sc < best: best = sc; top = Vector3(p.x, .335, p.z)
		if best > 90.0: return false
	var ri2 = room.room_at(top); if ri2 < 0: return false
	var r := (room.plan.rooms[ri2].r as Rect2).grow(-Plan.T); var head: Vector3 = x.basis.z # the nearest wall, the one behind the pillows if there is little in it
	for w in [[Vector3(r.position.x, 0, top.z), Vector3.RIGHT], [Vector3(r.end.x, 0, top.z), Vector3.LEFT], [Vector3(top.x, 0, r.position.y), Vector3.BACK], [Vector3(top.x, 0, r.end.y), Vector3.FORWARD]]:
		var d := Vector2(w[0].x - top.x, w[0].z - top.z).length() - (.5 if head.dot(w[1]) < -.8 else 0.0); if wall.is_empty() or d < wall[2]: wall = [w[0], w[1], d]
	_build(top, wall[0], wall[1], box, x.basis.get_euler().y); return true
func _build(top: Vector3, wp: Vector3, n: Vector3, box: bool, yaw: float) -> void:
	var m := MK.new(); var B := Basis(Vector3.UP, atan2(n.x, n.z)); var side := B.x; var P := func(a: float, y: float, o: float) -> Vector3: return wp + side * a + n * o + Vector3(0, y, 0)
	var slab := func(c: Vector3, s: Vector3, col: Color) -> void: m.box(c, (side * s.x + n * s.z).abs() + Vector3(0, s.y, 0), col)
	var off := .16 if absf((top - wp).dot(side)) < .1 and Vector2(top.x - wp.x, top.z - wp.z).length() < .5 else 0.0 # beside the box, where it can be seen
	slab.call(P.call(off, .46, .010), Vector3(.150, .090, .020), Color("f2f1ea")); for e: float in [-.035]: for h in [[0, .018], [-.011, -.004], [.011, -.004]]: slab.call(P.call(off + e + h[0], .46 + h[1], .021), Vector3(.004, .010, .002), Color("2a2d33"))
	slab.call(P.call(off - .062, .495, .021), Vector3(.012, .007, .003), Color("c9ccd0")); slab.call(P.call(off + .062, .495, .021), Vector3(.012, .007, .003), Color("d8403c")) # the switch that is on shows red
	slab.call(P.call(off + .035, .455, .046), Vector3(.046, .060, .050), Color("23262d")); slab.call(P.call(off + .035, .470, .0725), Vector3(.010, .010, .003), Color("7fe0a0"))
	if box: # it held crisps once
		var c := Color("b98d5c"); var bx := MK.new(); var hh := .165
		bx.box(Vector3(0, hh, 0), Vector3(.40, hh * 2, .34), c); bx.box(Vector3(0, hh * 2 + .001, 0), Vector3(.402, .004, .052), Color("d9c08a")); bx.box(Vector3(0, hh, .1712), Vector3(.052, hh * 2 - .02, .002), Color("d9c08a")); bx.box(Vector3(0, hh, -.1712), Vector3(.052, hh * 2 - .02, .002), Color("d9c08a"))
		bx.box(Vector3(.2006, .20, 0), Vector3(.002, .090, .20), Color("8a6238")); bx.box(Vector3(-.2006, .20, 0), Vector3(.002, .090, .20), Color("8a6238")); bx.box(Vector3(.11, .10, .1712), Vector3(.10, .05, .002), Color("a87b4b")); bx.box(Vector3(0, hh * 2 + .0035, 0), Vector3(.40, .002, .003), Color("8a6238"))
		var bi := MeshInstance3D.new(); bi.mesh = bx.commit(Mats.toon(.0024)); add_child(bi); bi.transform = Transform3D(Basis(Vector3.UP, yaw + .10), Vector3(top.x, 0, top.z)); room._col(Vector3(top.x, .17, top.z), Vector3(.40, .34, .34))
	# the lead: out of the plug, down to the floor, a loop of slack, up and over the edge
	var s0: Vector3 = P.call(off + .035, .428, .050); var f0 := Vector3(s0.x + n.x * .03, .006, s0.z + n.z * .03); var out := side * signf(off + .001); var lip := Vector3(top.x, 0, top.z) + out * (.205 if box else .17); var end := top + Vector3(0, .006, 0) + out * .075
	var K := [s0, s0 + Vector3(0, -.10, 0) + n * .015, f0 + Vector3(0, .02, 0), (f0 + lip) * .5 + out * .10 + n * .05, lip + out * .03 + Vector3(0, .02, 0), lip + out * .012 + Vector3(0, top.y * .6, 0), lip + Vector3(0, top.y + .010, 0), end]; K[3].y = .006; var last: Vector3 = K[0]
	for i in K.size() - 1: for j in range(1, 6): var q: Vector3 = (K[i] as Vector3).cubic_interpolate(K[i + 1], K[maxi(i - 1, 0)], K[mini(i + 2, K.size() - 1)], j / 5.0); q.y = maxf(q.y, .005); m.cyl(last, q, .0042, .0042, 6, Color("2b2e36")); last = q
	m.box(end - out * .010 + Vector3(0, .001, 0), Vector3(.012, .008, .012), Color("2b2e36"))
	var mi := MeshInstance3D.new(); mi.mesh = m.commit(Mats.toon(.0016)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	add_child(handset); handset.transform = Transform3D(Basis(out, Vector3.UP, out.cross(Vector3.UP)), top + Vector3(0, .008, 0) - out * .010); var pm := MK.new(); var old := int(G.s.phone) == 0
	pm.box(Vector3.ZERO, Vector3(.150 if not old else .112, .011 if not old else .020, .074 if not old else .048), Color(Bills.phone()[5]))
	var ph := MeshInstance3D.new(); ph.mesh = pm.commit(Mats.toon(.0020)); handset.add_child(ph); lamp = MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(.138, .001, .066) if not old else Vector3(.038, .001, .036); lamp.mesh = bm; var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.albedo_color = Color("16324a") if not old else Color("6f9a4a"); lamp.material_override = sm; lamp.position = Vector3(0 if not old else .026, .0062 if not old else .0107, 0); handset.add_child(lamp)
	pct = Label3D.new(); pct.font = UI.F_TITLE; pct.font_size = 64; pct.outline_size = 0; pct.pixel_size = .00052 if not old else .00024; pct.modulate = Color("8ff0b0") if not old else Color("16220e"); pct.position = lamp.position + Vector3(0, .0012, 0); pct.rotation = Vector3(-PI * .5, -PI * .5, 0); pct.alpha_cut = Label3D.ALPHA_CUT_DISCARD; handset.add_child(pct)
	var at := Vector3(top.x, 0, top.z); var stand := at # stood where there is floor
	for o: Vector3 in [Vector3(0, 0, -.5), Vector3(0, 0, .5), Vector3(.5, 0, 0), Vector3(-.5, 0, 0)]: if room.plan.can_stand(Vector2(at.x + o.x, at.z + o.z)): stand = at + o * .5; break
	pt = {pos = stand, label = "CHARGE YOUR PHONE", act = "charger", r = .80, room = room.room_at(at), top = top}; room.pts.append(pt); show_()
func show_() -> void:
	var on := bool(G.s.get("plug", false)); handset.visible = on; pt.label = ("PHONE ON CHARGE  %d%%" if on else "CHARGE YOUR PHONE  %d%%") % ceili(Bills.batt()); pct.text = "%d%%" % ceili(Bills.batt()); _was = ceili(Bills.batt()) + (1000 if on else 0)
func _process(_d: float) -> void: if _was != ceili(Bills.batt()) + (1000 if bool(G.s.get("plug", false)) else 0): show_()

# ---------------------------------------------------------------- what he does with it
static func left() -> String: return Bills._mins(maxf(5.0, (100.0 - Bills.batt()) / RATE))
static func use(w: World, d: Dictionary) -> void:
	if not Bills.power(): await UI.note("Nothing happens", "You plug it in. No light, no beep. The electric's off, so there's nothing in the wall to charge it with.\n\nTop the meter up at a corner shop, or find a socket at a cafe, the library or the station."); return
	var on := bool(G.s.get("plug", false)); var full := Bills.batt() >= 99.5; await _reach(w, d)
	if not on: G.s.plug = true; Au.play("switch"); Au.play("beep", 1.0, -8)
	var it := [{t = "LEAVE IT ON CHARGE", sub = "It fills up while you're here, awake, napping or asleep. Pick it up by using it"}, {t = "WAIT AN HOUR", sub = "Up to %d%%" % int(minf(100.0, Bills.batt() + 60.0 * RATE)), off = full}, {t = "WAIT UNTIL IT'S FULL", sub = "It is full" if full else "About %s" % left(), off = full}, {t = "TAKE IT OFF CHARGE", sub = "Back in your pocket on %s" % Bills.charge_note()}]
	var i := await UI.menu("Your phone's charging" if not full else "Your phone's full", it, {hue = UI.TEAL, bar = Bills.bars(), sub = "%s.%s" % [Bills.charge_note(), "" if full else " Full in about %s." % left()]})
	match i:
		1: await UI.pass_time("Waiting for your phone", 60.0); UI.toast("Phone on %s" % Bills.charge_note(), UI.TEAL)
		2: await UI.pass_time("Waiting for your phone", maxf(5.0, (100.0 - Bills.batt()) / RATE)); Bills.charge(100.0); unplug(true)
		3: await _reach(w, d); unplug(true)
		_: UI.toast("Your phone's on charge. Full in about %s" % left() if not full else "Your phone's full, and still plugged in", UI.TEAL)
	G.save()
static func _reach(w: World, d: Dictionary) -> void:
	var p := w.player; if not d.has("top"): return
	var t: Vector3 = World.IN + d.top; var y0 := p.rotation.y; var y1 := atan2(-(t.x - p.global_position.x), -(t.z - p.global_position.z)); var a := Node3D.new(); w.inside.add_child(a); a.global_position = t; p.h.play("idle")
	await CarDoor.over(w, .75, func(k): p.rotation.y = lerp_angle(y0, y1, smoothstep(0, .35, k)); var g := smoothstep(.1, .5, k) * (1.0 - smoothstep(.72, 1.0, k)); p.h.grasp(0, a, Vector3.ZERO, Vector3.UP, g); p.h.pock.bow = 1.15 * g)
	p.h.grasp(0, a, Vector3.ZERO, Vector3.UP, 0.0); p.h.pock.bow = 0.0; a.queue_free()
static func unplug(tell := false) -> void:
	if not bool(G.s.get("plug", false)): return
	G.s.plug = false; if tell: Au.play("switch", .8); UI.toast("Phone off charge, on %s" % Bills.charge_note(), UI.TEAL)
