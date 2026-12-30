class_name HotWire
extends Control
## Starting somebody else's car. No panel and no dial: he is bent under the wheel with two wires in his hands, and you hold a finger down to touch
## them together. The starter turns faster and faster; let go as the engine catches. Too long and the wires bite. A locked column has to be broken first,
## by hauling the wheel hard one way and then the other.
signal done(ok: bool)
const NEED := 2; const COL := [Color("e8503a"), Color("3fb7e8")]
var w: World; var c: Car; var hard := 0; var zone := .2; var mode := "wires"; var held := false; var rev := 0.0; var band := .7; var got := 0; var miss := 0; var t := 0.0; var over := false; var flash := 0.0; var glow := 0.0; var pull := 0.0; var side := 0; var hauls := 0; var x0 := 0.0; var said := ""; var said_t := 0.0; var R := RandomNumberGenerator.new()
var hands := []; var wires := []; var root: Node3D; var lamp: OmniLight3D; var knot := Vector3.ZERO; var bits := []; var tip := 1.0

static func play(ww: World, car: Car, o := {}) -> bool:
	if not UI.auto.is_empty(): var a = UI.auto.pop_front(); await UI.get_tree().process_frame; return (a if a is float else .8) >= .5
	var h := HotWire.new(); h.w = ww; h.c = car; h.zone = o.get("zone", .2); h.mode = "wheel" if o.get("lock", false) else "wires"; UI._open(h); h._setup(); var r: bool = await h.done; h._end(); UI._close(h); return r
func _setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; R.randomize(); var b: Node3D = c.body; root = Node3D.new(); b.add_child(root); var s: Array = Array(c.L.seat); knot = Vector3(s[0] + .05, float(s[1]) + .20, float(s[2]) - .40)
	for i in 2:
		var n := Node3D.new(); root.add_child(n); hands.append(n); n.position = _rest(i)
		var m := MeshInstance3D.new(); m.mesh = ImmediateMesh.new(); var mt := StandardMaterial3D.new(); mt.albedo_color = COL[i]; mt.roughness = .6; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(m); wires.append(m)
	lamp = OmniLight3D.new(); lamp.light_color = Color("bfe8ff"); lamp.omni_range = 1.1; lamp.light_energy = 0.0; lamp.shadow_enabled = false; root.add_child(lamp); lamp.position = knot
	w.cam_hard = _view; _band(); tip = 1.0 if int(G.s.flags.get("wired", 0)) < 3 else 0.0; UI._back(self, func(): if not over: _finish(false)); _wires()
func _end() -> void:
	w.cam_hard = Callable(); w.cam_yaw = c.rotation.y; var h := w.player.h
	if h.pock: h.pock.hold = Vector2.ZERO; h.pock.grab = [null, null]; h.pock.bow = 0.0
	if is_instance_valid(root): root.queue_free()
func _rest(i: int) -> Vector3: return knot + Vector3(.075 if i == 0 else -.075, 0, .015)
## Through the open door: low, close, looking in at his hands
func _view() -> Array:
	var X := c.body.global_transform; var hw := float(c.L.W) * .5; var j := Vector3(R.randf_range(-1, 1), R.randf_range(-1, 1), 0) * glow * .006; var e := smoothstep(0.0, .8, t); var a := X * (Vector3(hw + lerpf(1.9, 1.05, e), knot.y + .52, knot.z + .72) + Vector3(sin(t * .7) * .012, sin(t * .9) * .008, 0) + j)
	return [Transform3D(Basis(), a).looking_at(X * (knot + Vector3(.04, .12, .16))), lerpf(50.0, 40.0, e)]
func _band() -> void: band = R.randf_range(.58, .86); rev = 0.0
func _say(s: String) -> void: said = s; said_t = 1.1
func _gui_input(e: InputEvent) -> void:
	if over: return
	if e is InputEventMouseButton and e.button_index == 1:
		if mode == "wheel": held = e.pressed; x0 = e.position.x
		elif e.pressed: held = true; rev = maxf(rev, .04); _spark(5)
		elif held: held = false; _let_go()
	elif e is InputEventMouseMotion and held and mode == "wheel": _haul(e.position.x - x0, e.position.x)
func _unhandled_input(e: InputEvent) -> void: # a pad or a keyboard
	if over or mode != "wires": return
	if e.is_action_pressed("ui_accept"): held = true; rev = maxf(rev, .04); _spark(5)
	elif e.is_action_released("ui_accept") and held: held = false; _let_go()
func _haul(dx: float, at: float) -> void:
	pull = clampf(dx / 190.0, -1.0, 1.0)
	if absf(pull) < 1.0 or int(signf(pull)) == side: return
	side = int(signf(pull)); hauls += 1; x0 = at; glow = 1.0; Au.play("wood", .55 + hauls * .08); Input.vibrate_handheld(25)
	if hauls >= 4 + hard: mode = "wires"; held = false; pull = 0.0; Au.play("crash", 1.6, -12); _say("THE LOCK'S GONE")
func _let_go() -> void:
	var d := absf(rev - band)
	if d < zone * .5: got += 1; glow = 1.0; Au.play("train" if false else "purr", 1.6); _spark(14); _say("SO CLOSE" if got < NEED else ""); if got >= NEED: _finish(true)
	elif rev > .22: _miss()
	if not over: _band()
func _miss() -> void:
	miss += 1; Au.play("back", .7)
	if miss >= 3: _finish(false)
func _finish(ok: bool) -> void:
	if over: return
	over = true; held = false; if ok: G.s.flags.wired = int(G.s.flags.get("wired", 0)) + 1; Au.play("good", .8)
	var tw := create_tween(); tw.tween_interval(.75 if ok else .35); tw.tween_callback(func(): done.emit(ok)); if ok: rev = 1.0
func _spark(n: int) -> void:
	flash = 1.0; Au.play("tick", 1.9, -4); for i in n: bits.append([Vector2.ZERO, Vector2.from_angle(R.randf() * TAU) * R.randf_range(90, 330), R.randf_range(.12, .34)])
func _process(d: float) -> void:
	t += d; said_t -= d; flash = maxf(0.0, flash - d * 7.0); glow = maxf(0.0, glow - d * 3.0)
	if held and mode == "wires":
		rev += d * lerpf(.34, .62, rev) * (1.0 + got * .22); glow = maxf(glow, .35); if fmod(t, .13) < d: _spark(2)
		if rev >= 1.0: held = false; miss += 1; glow = 1.6; _spark(22); Au.play("hurt", 1.2, -6); Input.vibrate_handheld(60); _say("OW"); w.player.h.flex.act("flinch", .5); _band(); if miss >= 3: _finish(false)
	elif not over: rev = maxf(0.0, rev - d * 1.6)
	Au._loop("engine", (.10 + rev * .30) if held or over and rev >= 1.0 else 0.0, .42 + rev * .55)
	for q in bits: q[0] += q[1] * d; q[1] = q[1] * (1.0 - d * 3.0) + Vector2(0, 520) * d; q[2] -= d
	bits = bits.filter(func(q): return q[2] > 0.0)
	c.body.rotation.z = sin(t * 58.0) * .0022 * (rev if held or over else 0.0) + pull * .012 * float(mode == "wheel"); lamp.light_energy = flash * 1.8
	var near := 1.0 if held and mode == "wires" else 0.0; for i in 2:
		var to := _rest(i); if mode == "wheel": to = knot + Vector3((.15 if i == 0 else -.15), .16 + pull * (.07 if i == 0 else -.07), .02)
		else: to.x = lerpf(to.x, knot.x + (.030 if i == 0 else -.030), near); to += Vector3(sin(t * 31.0 + i), cos(t * 27.0 + i), 0) * .003 * rev * near
		hands[i].position = hands[i].position.lerp(to, 1.0 - exp(-d * 16.0))
	var h := w.player.h; var k := smoothstep(0.0, .5, t); for i in 2: h.grasp(i, hands[i], Vector3.ZERO, Vector3(0, -.3, 1.0), k)
	h.pock.bow = lerpf(h.pock.bow, .20 if mode == "wheel" else .42, 1.0 - exp(-d * 6.0)); _wires(); queue_redraw()
func _wires() -> void: # each hangs out of the column and ends, bare, between a finger and a thumb
	for i in 2:
		var im: ImmediateMesh = wires[i].mesh; im.clear_surfaces(); if mode == "wheel": continue
		var a := knot + Vector3(.03 if i == 0 else -.03, .20, -.10); var b: Vector3 = hands[i].position + Vector3(-.014 if i == 0 else .014, .012, -.012); var m := (a + b) * .5 + Vector3(.05 if i == 0 else -.05, -.09, .02); var last := a; im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for s in range(1, 11):
			var u := s / 10.0; var p := a.lerp(m, u).lerp(m.lerp(b, u), u); var f := (p - last).normalized(); var x := f.cross(Vector3.FORWARD).normalized() * .0042; var y := f.cross(x).normalized() * .0042; var K := [x, y, -x, -y]
			for q in 4: var g: Vector3 = K[q]; var g2: Vector3 = K[(q + 1) % 4]; for v in [[last + g, g], [p + g, g], [p + g2, g2], [last + g, g], [p + g2, g2], [last + g2, g2]]: im.surface_set_normal((v[1] as Vector3).normalized()); im.surface_add_vertex(v[0])
			last = p
		im.surface_end()
func _draw() -> void:
	var at := w.cam.unproject_position(c.body.global_transform * knot) * size / Vector2(get_viewport_rect().size); var r := size.y * .165
	for q in bits: var p: Vector2 = at + q[0]; draw_line(p, p - (q[1] as Vector2) * .05, Color(1, .93, .7, clampf(q[2] * 5.0, 0, 1)), 3.0, true)
	if flash > .1: draw_circle(at, 26.0 * flash, Color(.85, .96, 1.0, .5 * flash), true, -1, true)
	if mode == "wires" and not over: # one thin arc round his hands. The bright bit is where she catches
		var a0 := -PI * .30; var sp := PI * .60; var al := clampf(t * 1.6 - .5, 0, 1); draw_arc(at, r, a0, a0 + sp, 48, Color(1, 1, 1, .30 * al), 3.0, true)
		draw_arc(at, r, a0 + sp * (1.0 - band - zone * .5), a0 + sp * (1.0 - band + zone * .5), 16, Color(UI.ACID, al), 7.0, true); var n := a0 + sp * (1.0 - clampf(rev, 0, 1)); draw_circle(at + Vector2.from_angle(n) * r, 8.0, Color(UI.INK, al), true, -1, true); draw_circle(at + Vector2.from_angle(n) * r, 5.5, Color(1, 1, 1, al), true, -1, true)
	var s := ""; if said_t > 0.0: s = said
	elif tip > 0.0 and not over: s = "Haul the wheel left, then right" if mode == "wheel" else "Hold to touch the wires. Let go as it catches"
	if s != "": var l := UI.F_BOLD.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; var p := Vector2((size.x - l) * .5, size.y - 54); draw_string_outline(UI.F_BOLD, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 9, Color(0, 0, 0, .8)); draw_string(UI.F_BOLD, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UI.PAPER)
